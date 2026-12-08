import type { Metadata } from "next";
import Link from "next/link";
import { CategoryForm } from "@/components/categories/category-form";
import { DeleteForm } from "@/components/forms/delete-form";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { listCategories } from "@/lib/services/categories";
import { requireUser } from "@/lib/session";
import { createCategoryAction, deleteCategoryAction } from "./actions";

export const metadata: Metadata = { title: "Catégories" };

export default async function CategoriesPage() {
  const user = await requireUser();
  const categories = await listCategories(user.id);

  return (
    <div className="space-y-6">
      <h1 className="text-2xl font-semibold">Catégories</h1>

      <Card>
        <CardHeader>
          <CardTitle>Nouvelle catégorie</CardTitle>
        </CardHeader>
        <CardContent>
          <CategoryForm action={createCategoryAction} />
        </CardContent>
      </Card>

      <div className="overflow-x-auto rounded-md border">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Nom</TableHead>
              <TableHead>Type</TableHead>
              <TableHead className="hidden text-right sm:table-cell">Transactions</TableHead>
              <TableHead>Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {categories.length === 0 ? (
              <TableRow>
                <TableCell colSpan={4} className="text-muted-foreground">
                  Aucune catégorie.
                </TableCell>
              </TableRow>
            ) : (
              categories.map((category) => (
                <TableRow key={category.id}>
                  <TableCell>
                    <span className="flex items-center gap-2">
                      <span
                        aria-hidden
                        className="size-3 rounded-full"
                        style={{ backgroundColor: category.color }}
                      />
                      {category.name}
                    </span>
                  </TableCell>
                  <TableCell>{category.kind === "INCOME" ? "Revenu" : "Dépense"}</TableCell>
                  <TableCell className="hidden text-right sm:table-cell">{category._count.transactions}</TableCell>
                  <TableCell>
                    <div className="flex flex-wrap items-center gap-1">
                      <Button asChild variant="ghost" size="sm">
                        <Link href={`/categories/${category.id}`}>Modifier</Link>
                      </Button>
                      <DeleteForm
                        id={category.id}
                        action={deleteCategoryAction}
                        confirmText={`Supprimer la catégorie « ${category.name} » ?`}
                      />
                    </div>
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}
