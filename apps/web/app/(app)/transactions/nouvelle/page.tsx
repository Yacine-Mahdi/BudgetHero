import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { TransactionForm } from "@/components/transactions/transaction-form";
import { listCategories } from "@/lib/services/categories";
import { requireUser } from "@/lib/session";
import { createTransactionAction } from "../actions";

export default async function NewTransactionPage() {
  const user = await requireUser();
  const categories = await listCategories(user.id);

  return (
    <div className="mx-auto max-w-2xl space-y-6">
      <Card>
        <CardHeader>
          <CardTitle>Nouvelle transaction</CardTitle>
        </CardHeader>
        <CardContent>
          <TransactionForm action={createTransactionAction} categories={categories} />
        </CardContent>
      </Card>
    </div>
  );
}
