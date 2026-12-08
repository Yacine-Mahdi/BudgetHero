import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { CategoryForm } from "@/components/categories/category-form";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { getCategory } from "@/lib/services/categories";
import { requireUser } from "@/lib/session";
import { updateCategoryAction } from "../actions";

export const metadata: Metadata = { title: "Modifier la catégorie" };

export default async function EditCategoryPage({ params }: { params: Promise<{ id: string }> }) {
  const user = await requireUser();
  const { id } = await params;
  // A missing id and another user's id both return null: both give 404.
  const category = await getCategory(user.id, id);
  if (!category) notFound();

  return (
    <div className="mx-auto max-w-2xl space-y-6">
      <Card>
        <CardHeader>
          <CardTitle>
            <h1>Modifier la catégorie</h1>
          </CardTitle>
        </CardHeader>
        <CardContent>
          <CategoryForm action={updateCategoryAction} category={category} />
        </CardContent>
      </Card>
    </div>
  );
}
