"use client";

import { useActionState } from "react";
import { RECEIPT_MIME_TYPES, receiptInput } from "@budgethero/validation";
import {
  removeReceiptAction,
  uploadReceiptAction,
  verifyReceiptAction,
} from "@/app/(app)/transactions/receipt-actions";
import { Field } from "@/components/forms/field";
import { FormError } from "@/components/forms/form-error";
import { useValidatedAction } from "@/components/forms/use-validated-action";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { initialState } from "@/lib/action-state";

type Receipt = { id: string; mime: string; sizeBytes: number; sha256: string };

/** Attach, view, verify or remove the receipt of one transaction. */
export function ReceiptCard({
  transactionId,
  receipt,
}: {
  transactionId: string;
  receipt: Receipt | null;
}) {
  const upload = useValidatedAction(receiptInput, uploadReceiptAction);
  const [verifyState, verifyAction, verifying] = useActionState(verifyReceiptAction, initialState);
  const [removeState, removeAction] = useActionState(removeReceiptAction, initialState);

  return (
    <Card className="max-w-3xl">
      <CardHeader>
        <CardTitle className="text-base">Justificatif</CardTitle>
      </CardHeader>
      <CardContent className="space-y-4">
        {receipt ? (
          <div className="space-y-3 text-sm">
            <p>
              {receipt.mime === "application/pdf" ? "PDF" : "Image"} ·{" "}
              {Math.ceil(receipt.sizeBytes / 1024)} Ko
            </p>
            <p className="break-all text-xs text-muted-foreground">SHA-256 : {receipt.sha256}</p>
            <div className="flex flex-wrap gap-2">
              <Button asChild variant="outline" size="sm">
                <a href={`/api/receipts/${receipt.id}`} target="_blank" rel="noopener">
                  Voir
                </a>
              </Button>
              <form action={verifyAction}>
                <input type="hidden" name="receiptId" value={receipt.id} />
                <Button type="submit" variant="outline" size="sm" disabled={verifying}>
                  Vérifier l&apos;intégrité
                </Button>
              </form>
              <form action={removeAction}>
                <input type="hidden" name="transactionId" value={transactionId} />
                <Button type="submit" variant="ghost" size="sm" className="text-destructive">
                  Retirer
                </Button>
              </form>
            </div>
            {verifyState.message && <p className="text-green-700">{verifyState.message}</p>}
            <FormError message={verifyState.error ?? removeState.error} />
          </div>
        ) : (
          <p className="text-sm text-muted-foreground">Aucun justificatif.</p>
        )}

        <form
          action={upload.formAction}
          onSubmit={upload.onSubmit}
          noValidate
          className="space-y-3"
        >
          <input type="hidden" name="transactionId" value={transactionId} />
          <Field
            id="file"
            label={
              receipt
                ? "Remplacer le fichier"
                : "Joindre un fichier (JPEG, PNG, WebP ou PDF, 5 Mo max.)"
            }
            errors={upload.fieldErrors.file}
          >
            <Input id="file" name="file" type="file" accept={RECEIPT_MIME_TYPES.join(",")} />
          </Field>
          <FormError message={upload.error} />
          <Button type="submit" size="sm" disabled={upload.pending}>
            {upload.pending ? "Envoi…" : "Envoyer"}
          </Button>
        </form>
      </CardContent>
    </Card>
  );
}
