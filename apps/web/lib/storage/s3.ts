import { GetObjectCommand, HeadBucketCommand, PutObjectCommand, S3Client } from "@aws-sdk/client-s3";
import { getEnv } from "@/lib/env";

let client: S3Client | undefined;

/**
 * S3 client for RustFS (or any S3-compatible store: swap the env vars, not the code).
 */
export function getS3(): S3Client {
  if (!client) {
    const env = getEnv();
    client = new S3Client({
      endpoint: env.S3_ENDPOINT,
      region: env.S3_REGION,
      credentials: { accessKeyId: env.S3_ACCESS_KEY, secretAccessKey: env.S3_SECRET_KEY },
      forcePathStyle: true, // http://host:9000/<bucket>/<key>, required by most self-hosted stores
      // Recent SDK versions add checksums by default, which some S3-compatible servers reject.
      requestChecksumCalculation: "WHEN_REQUIRED",
      responseChecksumValidation: "WHEN_REQUIRED",
    });
  }
  return client;
}

/** Resolves if the receipts bucket exists and the credentials work; throws otherwise. */
export async function checkBucket(): Promise<void> {
  await getS3().send(new HeadBucketCommand({ Bucket: getEnv().S3_BUCKET }));
}

/** Stores a private object (the bucket has no public policy). */
export async function putObject(key: string, body: Uint8Array, contentType: string): Promise<void> {
  await getS3().send(
    new PutObjectCommand({
      Bucket: getEnv().S3_BUCKET,
      Key: key,
      Body: body,
      ContentType: contentType,
    }),
  );
}

/** Reads a whole object into memory (receipts are at most 5 MB). */
export async function getObject(key: string): Promise<Uint8Array> {
  const result = await getS3().send(new GetObjectCommand({ Bucket: getEnv().S3_BUCKET, Key: key }));
  if (!result.Body) throw new Error(`Empty object ${key}`);
  return result.Body.transformToByteArray();
}
