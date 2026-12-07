import type { Metadata } from "next";
import { requireUser } from "@/lib/session";

export const metadata: Metadata = { title: "Tableau de bord" };

export default async function TableauDeBordPage() {
  const user = await requireUser();
  // Placeholder until the real dashboard lands in task 4 of the roadmap.
  return <h1 className="text-2xl font-semibold tracking-tight">Bonjour {user.name}</h1>;
}
