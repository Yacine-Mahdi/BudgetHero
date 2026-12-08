import type { Metadata } from "next";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { TransactionForm } from "@/components/transactions/transaction-form";
import { listCategories } from "@/lib/services/categories";
import { requireUser } from "@/lib/session";
import { createTransactionAction } from "../actions";

export const metadata: Metadata = { title: "Nouvelle transaction" };

export default async function NewTransactionPage() {
  const user = await requireUser();
  const categories = await listCategories(user.id);

  return (
    <div className="mx-auto max-w-2xl space-y-6">
      <Card>
        <CardHeader>
          <CardTitle>
            <h1>Nouvelle transaction</h1>
          </CardTitle>
        </CardHeader>
        <CardContent>
          <TransactionForm action={createTransactionAction} categories={categories} />
        </CardContent>
      </Card>
    </div>
  );
}
