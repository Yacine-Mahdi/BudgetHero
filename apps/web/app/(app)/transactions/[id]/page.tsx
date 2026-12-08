import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { ReceiptCard } from "@/components/transactions/receipt-card";
import { TransactionForm } from "@/components/transactions/transaction-form";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { millimesToInput, toIsoDate } from "@/lib/format";
import { listCategories } from "@/lib/services/categories";
import { getReceipt } from "@/lib/services/receipts";
import { getTransaction } from "@/lib/services/transactions";
import { requireUser } from "@/lib/session";
import { updateTransactionAction } from "../actions";

export const metadata: Metadata = { title: "Modifier la transaction" };

export default async function EditTransactionPage({ params }: { params: Promise<{ id: string }> }) {
  const user = await requireUser();
  const { id } = await params;
  // A missing id and another user's id both return null: both give 404.
  const [transaction, categories] = await Promise.all([
    getTransaction(user.id, id),
    listCategories(user.id),
  ]);
  if (!transaction) notFound();
  const receipt = transaction.receiptId ? await getReceipt(user.id, transaction.receiptId) : null;

  return (
    <div className="mx-auto max-w-2xl space-y-6">
      <Card>
        <CardHeader>
          <CardTitle>
            <h1>Modifier la transaction</h1>
          </CardTitle>
        </CardHeader>
        <CardContent>
          <TransactionForm
            action={updateTransactionAction}
            categories={categories}
            transaction={{
              id: transaction.id,
              kind: transaction.kind,
              amount: millimesToInput(transaction.amountMillimes),
              occurredOn: toIsoDate(transaction.occurredOn),
              categoryId: transaction.categoryId,
              merchant: transaction.merchant ?? "",
              note: transaction.note ?? "",
            }}
          />
        </CardContent>
      </Card>
      <ReceiptCard transactionId={transaction.id} receipt={receipt} />
    </div>
  );
}
