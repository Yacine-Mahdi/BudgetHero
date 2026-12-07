import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getCurrentUser } from "@/lib/session";
import { SignUpForm } from "@/components/auth/sign-up-form";

export const metadata: Metadata = { title: "Inscription" };

export default async function InscriptionPage() {
  const user = await getCurrentUser();
  if (user) redirect("/tableau-de-bord");
  return <SignUpForm />;
}
