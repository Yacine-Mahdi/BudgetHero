import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: { default: "BudgetHero", template: "%s · BudgetHero" },
  description: "Suivi de budget étudiant en dinars tunisiens : transactions, catégories et objectifs d'épargne.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="fr">
      <body className="min-h-screen bg-background font-sans text-foreground antialiased">
        {children}
      </body>
    </html>
  );
}
