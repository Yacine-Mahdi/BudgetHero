import Link from "next/link";
import type { TransactionFilter } from "@budgethero/validation";
import { Field, selectClassName } from "@/components/forms/field";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";

type Props = {
  filter: TransactionFilter;
  categories: { id: string; name: string; kind: "EXPENSE" | "INCOME" }[];
};

/** A plain GET form: the filters live in the URL, so a filtered list can be bookmarked. */
export function Filters({ filter, categories }: Props) {
  return (
    <form
      method="get"
      // Phones and tablets: two columns (search and buttons take a full row), so the list starts on the
      // first screen. lg: one row, the search gets more room and the buttons only the width they need.
      className="grid grid-cols-2 gap-3 lg:grid-cols-[2fr_1fr_1fr_1fr_1fr_auto] lg:gap-4"
    >
      <div className="col-span-2 lg:col-span-1">
        <Field id="q" label="Recherche">
          <Input id="q" name="q" placeholder="Commerçant ou note" defaultValue={filter.q ?? ""} maxLength={100} />
        </Field>
      </div>

      <Field id="kind" label="Type">
        <select id="kind" name="kind" defaultValue={filter.kind ?? ""} className={selectClassName}>
          <option value="">Tous</option>
          <option value="EXPENSE">Dépenses</option>
          <option value="INCOME">Revenus</option>
        </select>
      </Field>

      <Field id="categoryId" label="Catégorie">
        <select id="categoryId" name="categoryId" defaultValue={filter.categoryId ?? ""} className={selectClassName}>
          <option value="">Toutes</option>
          {categories.map((category) => (
            <option key={category.id} value={category.id}>
              {category.name}
            </option>
          ))}
        </select>
      </Field>

      <Field id="from" label="Du">
        <Input id="from" name="from" type="date" defaultValue={filter.from ?? ""} />
      </Field>

      <Field id="to" label="Au">
        <Input id="to" name="to" type="date" defaultValue={filter.to ?? ""} />
      </Field>

      <div className="col-span-2 flex items-end gap-2 lg:col-span-1">
        <Button type="submit">Filtrer</Button>
        <Button asChild variant="outline">
          <Link href="/transactions">Réinitialiser</Link>
        </Button>
      </div>
    </form>
  );
}
