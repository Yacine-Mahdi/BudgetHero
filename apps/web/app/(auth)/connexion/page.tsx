import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { getCurrentUser } from "@/lib/session";
import { SignInForm } from "@/components/auth/sign-in-form";

export const metadata: Metadata = { title: "Connexion" };

export default async function ConnexionPage() {
  const user = await getCurrentUser();
  if (user) redirect("/tableau-de-bord");
  return <SignInForm />;
}
