"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { signUpInput } from "@budgethero/validation";
import { authClient } from "@/lib/auth-client";
import { Button } from "@/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";

const DUPLICATE_CODES: Record<string, true> = {
  USER_ALREADY_EXISTS: true,
  USER_ALREADY_EXISTS_USE_ANOTHER_EMAIL: true,
};
const DUPLICATE_ERROR = "Un compte existe déjà avec cet e-mail.";
const GENERIC_ERROR = "Inscription impossible. Vérifiez les champs et réessayez.";

export function SignUpForm() {
  const router = useRouter();
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);

  async function onSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);

    const parsed = signUpInput.safeParse(Object.fromEntries(new FormData(event.currentTarget)));
    if (!parsed.success) {
      setError(parsed.error.issues[0].message);
      return;
    }

    setPending(true);
    const { error: authError } = await authClient.signUp.email(parsed.data);
    setPending(false);

    if (authError) {
      setError(DUPLICATE_CODES[String(authError.code)] ? DUPLICATE_ERROR : GENERIC_ERROR);
      return;
    }
    router.push("/tableau-de-bord");
    router.refresh();
  }

  return (
    <Card>
      <CardHeader>
        <CardTitle>
          <h1>Inscription</h1>
        </CardTitle>
        <CardDescription>Créez votre compte BudgetHero.</CardDescription>
      </CardHeader>
      <CardContent>
        <form noValidate onSubmit={onSubmit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name">Nom</Label>
            <Input id="name" name="name" type="text" autoComplete="name" />
          </div>
          <div className="space-y-2">
            <Label htmlFor="email">E-mail</Label>
            <Input id="email" name="email" type="email" autoComplete="email" />
          </div>
          <div className="space-y-2">
            <Label htmlFor="password">Mot de passe</Label>
            <Input id="password" name="password" type="password" autoComplete="new-password" />
          </div>
          {error ? (
            <p role="alert" className="text-sm text-destructive">
              {error}
            </p>
          ) : null}
          <Button type="submit" disabled={pending} className="w-full">
            {pending ? "Création…" : "Créer un compte"}
          </Button>
        </form>
        <p className="mt-4 text-sm text-muted-foreground">
          Déjà un compte ?{" "}
          <Link href="/connexion" className="underline underline-offset-4">
            Se connecter
          </Link>
        </p>
      </CardContent>
    </Card>
  );
}
