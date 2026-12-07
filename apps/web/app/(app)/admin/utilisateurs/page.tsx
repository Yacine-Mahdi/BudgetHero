import type { Metadata } from "next";
import { requireAdmin } from "@/lib/session";
import { listUsers } from "@/lib/services/users";
import { toggleBanAction } from "./actions";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";

export const metadata: Metadata = { title: "Administration" };

const dateFormat = new Intl.DateTimeFormat("fr-TN", { dateStyle: "medium" });

export default async function AdminUtilisateursPage() {
  const admin = await requireAdmin();
  const users = await listUsers();

  return (
    <div className="space-y-4">
      <h1 className="text-2xl font-semibold tracking-tight">Utilisateurs</h1>
      <div className="overflow-x-auto rounded-md border">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Nom</TableHead>
              <TableHead>E-mail</TableHead>
              <TableHead>Rôle</TableHead>
              <TableHead>Inscrit le</TableHead>
              <TableHead>Statut</TableHead>
              <TableHead>Action</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {users.map((user) => (
              <TableRow key={user.id}>
                <TableCell>{user.name}</TableCell>
                <TableCell>{user.email}</TableCell>
                <TableCell>{user.role === "ADMIN" ? "Administrateur" : "Utilisateur"}</TableCell>
                <TableCell>{dateFormat.format(user.createdAt)}</TableCell>
                <TableCell>
                  {user.banned ? (
                    <Badge variant="destructive">Désactivé</Badge>
                  ) : (
                    <Badge variant="secondary">Actif</Badge>
                  )}
                </TableCell>
                <TableCell>
                  {user.id === admin.id ? null : (
                    <form action={toggleBanAction}>
                      <input type="hidden" name="userId" value={user.id} />
                      <input type="hidden" name="banned" value={String(!user.banned)} />
                      <Button type="submit" variant="outline" size="sm">
                        {user.banned ? "Réactiver" : "Désactiver"}
                      </Button>
                    </form>
                  )}
                </TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}
