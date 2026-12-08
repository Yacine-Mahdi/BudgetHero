import "server-only";
import { createHash, randomUUID } from "node:crypto";
import { getPrisma } from "@budgethero/db";
import { getEnv } from "@/lib/env";
import { getObject, putObject } from "@/lib/storage/s3";
import { UserError } from "./errors";

/** SHA-256 fingerprint in hex: any change to the file gives a different value. */
export function sha256(bytes: Uint8Array) {
  return createHash("sha256").update(bytes).digest("hex");
}

async function getOwnTransaction(userId: string, transactionId: string) {
  const transaction = await getPrisma().transaction.findFirst({
    where: { id: transactionId, userId },
  });
  if (!transaction) throw new UserError("Transaction introuvable.", 404);
  return transaction;
}

/**
 * Stores the file in RustFS under a random key and links it to the transaction.
 * An older receipt of the same transaction is soft-deleted (kept as evidence, no longer shown).
 */
export async function attachReceipt(userId: string, transactionId: string, file: File) {
  const transaction = await getOwnTransaction(userId, transactionId);
  const bytes = new Uint8Array(await file.arrayBuffer());
  // Random key: the name the user chose is never used in the storage path.
  const objectKey = `${userId}/${randomUUID()}`;
  // The upload happens before the DB write, so a failed write leaves an unreachable orphan object
  // (private bucket, random key, no row pointing at it) rather than a dangling row pointing nowhere.
  await putObject(objectKey, bytes, file.type);

  const prisma = getPrisma();
  await prisma.$transaction(async (tx) => {
    if (transaction.receiptId) {
      await tx.receipt.update({
        where: { id: transaction.receiptId },
        data: { deletedAt: new Date() },
      });
    }
    const receipt = await tx.receipt.create({
      data: {
        userId,
        bucket: getEnv().S3_BUCKET,
        objectKey,
        sha256: sha256(bytes),
        sizeBytes: bytes.byteLength,
        mime: file.type,
      },
    });
    await tx.transaction.update({ where: { id: transaction.id }, data: { receiptId: receipt.id } });
  });
}

/**
 * The receipt metadata shown to its owner. Only the four fields the UI needs are selected, so the
 * storage key never reaches the browser. Only if not deleted.
 */
export async function getReceipt(userId: string, receiptId: string) {
  return getPrisma().receipt.findFirst({
    where: { id: receiptId, userId, deletedAt: null },
    select: { id: true, mime: true, sizeBytes: true, sha256: true },
  });
}

/** The file bytes, after the ownership check. */
export async function readReceipt(userId: string, receiptId: string) {
  const receipt = await getPrisma().receipt.findFirst({
    where: { id: receiptId, userId, deletedAt: null },
  });
  if (!receipt) return null;
  return { receipt, bytes: await getObject(receipt.objectKey) };
}

/** Downloads the file again and compares its SHA-256 with the one saved at upload. */
export async function verifyReceipt(userId: string, receiptId: string) {
  const result = await readReceipt(userId, receiptId);
  if (!result) throw new UserError("Justificatif introuvable.", 404);
  return sha256(result.bytes) === result.receipt.sha256;
}

/** Soft delete: the file and its row stay (proof of spending), the transaction no longer points to it. */
export async function removeReceipt(userId: string, transactionId: string) {
  const transaction = await getOwnTransaction(userId, transactionId);
  if (!transaction.receiptId) return;
  const prisma = getPrisma();
  await prisma.$transaction([
    prisma.receipt.update({
      where: { id: transaction.receiptId },
      data: { deletedAt: new Date() },
    }),
    prisma.transaction.update({ where: { id: transaction.id }, data: { receiptId: null } }),
  ]);
}
