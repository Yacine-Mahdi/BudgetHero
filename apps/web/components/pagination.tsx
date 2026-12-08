import Link from "next/link";
import { Button } from "@/components/ui/button";

/**
 * Previous / next links that keep the current filters in the URL.
 * Next hands `searchParams` values as string or string[] (repeated ?key=a&key=b).
 */
export function Pagination({
  page,
  pageCount,
  searchParams,
}: {
  page: number;
  pageCount: number;
  searchParams: Record<string, string | string[] | undefined>;
}) {
  if (pageCount <= 1) return null;

  function hrefFor(target: number) {
    const params = new URLSearchParams();
    for (const [key, value] of Object.entries(searchParams)) {
      if (value === undefined) continue;
      if (Array.isArray(value)) for (const v of value) params.append(key, v);
      else params.set(key, value);
    }
    params.set("page", String(target));
    return `?${params.toString()}`;
  }

  // On the first or last page the button is a real disabled <button>, not a link:
  // a link stays reachable with the keyboard even when it looks disabled.
  return (
    <nav aria-label="Pagination" className="flex items-center justify-between gap-2">
      {page <= 1 ? (
        <Button variant="outline" size="sm" disabled>
          Précédent
        </Button>
      ) : (
        <Button asChild variant="outline" size="sm">
          <Link href={hrefFor(page - 1)}>Précédent</Link>
        </Button>
      )}
      <span className="text-sm text-muted-foreground">
        Page {page} sur {pageCount}
      </span>
      {page >= pageCount ? (
        <Button variant="outline" size="sm" disabled>
          Suivant
        </Button>
      ) : (
        <Button asChild variant="outline" size="sm">
          <Link href={hrefFor(page + 1)}>Suivant</Link>
        </Button>
      )}
    </nav>
  );
}
