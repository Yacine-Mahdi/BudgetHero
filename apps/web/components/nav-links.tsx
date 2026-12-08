"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";

const links = [
  { href: "/tableau-de-bord", label: "Tableau de bord" },
  { href: "/transactions", label: "Transactions" },
  { href: "/categories", label: "Catégories" },
  { href: "/objectifs", label: "Objectifs" },
];

/**
 * Main navigation. The link of the current section is marked with aria-current="page"
 * (read by screen readers) and styled from that same attribute, so both always agree.
 */
export function NavLinks({ isAdmin }: { isAdmin: boolean }) {
  const pathname = usePathname();
  const all = isAdmin ? [...links, { href: "/admin/utilisateurs", label: "Administration" }] : links;

  return (
    <nav aria-label="Navigation principale" className="-mx-2 flex flex-wrap gap-1 text-sm">
      {all.map((link) => {
        // "/transactions/nouvelle" still belongs to the "Transactions" section.
        const active = pathname === link.href || pathname.startsWith(`${link.href}/`);
        return (
          <Link
            key={link.href}
            href={link.href}
            aria-current={active ? "page" : undefined}
            className="rounded-md px-2 py-1.5 whitespace-nowrap text-muted-foreground hover:text-foreground aria-[current=page]:bg-muted aria-[current=page]:font-medium aria-[current=page]:text-foreground"
          >
            {link.label}
          </Link>
        );
      })}
    </nav>
  );
}
