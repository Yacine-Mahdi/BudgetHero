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

  return (
    <nav aria-label="Pagination" className="flex items-center justify-between gap-2">
      <Button asChild variant="outline" size="sm" className={page <= 1 ? "pointer-events-none opacity-50" : ""}>
        <Link href={hrefFor(page - 1)} aria-disabled={page <= 1}>
          Précédent
        </Link>
      </Button>
      <span className="text-sm text-muted-foreground">
        Page {page} sur {pageCount}
      </span>
      <Button asChild variant="outline" size="sm" className={page >= pageCount ? "pointer-events-none opacity-50" : ""}>
        <Link href={hrefFor(page + 1)} aria-disabled={page >= pageCount}>
          Suivant
        </Link>
      </Button>
    </nav>
  );
}
