import { z } from "zod";
import { categoryInput, goalInput, transactionInput } from "@budgethero/validation";

/**
 * OpenAPI 3.1 description of /api/v1. Request bodies are generated from the same Zod schemas
 * the API uses to validate, so the documentation cannot drift from the real rules.
 */
const body = (schema: z.ZodType, example: object) => ({
  required: true,
  content: { "application/json": { schema: z.toJSONSchema(schema, { io: "input" }), example } },
});

const idParam = { name: "id", in: "path", required: true, schema: { type: "string" } };

const errors = {
  "400": { description: "Données invalides (détail par champ dans `fields`)." },
  "401": { description: "Pas de session : cookie ou en-tête `Authorization: Bearer <token>` requis." },
  "404": { description: "Introuvable (ou appartient à un autre utilisateur)." },
};

const transactionExample = {
  kind: "EXPENSE",
  amount: "12,500",
  occurredOn: "2026-12-01",
  categoryId: "<id de catégorie>",
  merchant: "Monoprix",
  note: "Courses",
};
const categoryExample = { name: "Café", color: "#ea580c", kind: "EXPENSE" };
const goalExample = { name: "Nouvel ordinateur", target: "1500", saved: "250", deadline: "2027-06-30" };

export type Operation = {
  summary: string;
  description?: string;
  parameters?: object[];
  requestBody?: { content: { "application/json": { example: object } } };
  responses: Record<string, { description: string }>;
};

export const openApiSpec = {
  openapi: "3.1.0",
  info: {
    title: "BudgetHero API",
    version: "1.0.0",
    description:
      "API REST de BudgetHero. Montants envoyés en texte, en dinars (\"12,500\"), et renvoyés en millimes entiers " +
      "(amountMillimes, 1 TND = 1000 millimes). Dates au format AAAA-MM-JJ. Chaque utilisateur ne voit que ses données.",
  },
  servers: [{ url: "/api/v1" }],
  components: {
    securitySchemes: {
      cookie: { type: "apiKey", in: "cookie", name: "better-auth.session_token" },
      bearer: { type: "http", scheme: "bearer", description: "Jeton renvoyé par POST /api/auth/sign-in/email" },
    },
  },
  security: [{ cookie: [] }, { bearer: [] }],
  paths: {
    "/transactions": {
      get: {
        summary: "Lister les transactions (recherche, filtres, pagination)",
        parameters: [
          { name: "q", in: "query", description: "Texte cherché dans le commerçant et la note", schema: { type: "string" } },
          { name: "kind", in: "query", schema: { type: "string", enum: ["EXPENSE", "INCOME"] } },
          { name: "categoryId", in: "query", schema: { type: "string" } },
          { name: "from", in: "query", description: "Date de début incluse", schema: { type: "string", format: "date" } },
          { name: "to", in: "query", description: "Date de fin incluse", schema: { type: "string", format: "date" } },
          { name: "page", in: "query", schema: { type: "integer", default: 1 } },
          { name: "pageSize", in: "query", schema: { type: "integer", default: 10, maximum: 100 } },
        ],
        responses: { "200": { description: "{ items, total, page, pageSize, pageCount }" }, "401": errors["401"] },
      },
      post: {
        summary: "Créer une transaction",
        requestBody: body(transactionInput, transactionExample),
        responses: { "201": { description: "La transaction créée" }, "400": errors["400"], "401": errors["401"] },
      },
    },
    "/transactions/export": {
      get: {
        summary: "Exporter les transactions filtrées en CSV",
        description: "Mêmes filtres que la liste, sans pagination. Séparateur « ; », encodage UTF-8 avec BOM.",
        parameters: [
          { name: "q", in: "query", description: "Texte cherché dans le commerçant et la note", schema: { type: "string" } },
          { name: "kind", in: "query", schema: { type: "string", enum: ["EXPENSE", "INCOME"] } },
          { name: "categoryId", in: "query", schema: { type: "string" } },
          { name: "from", in: "query", description: "Date de début incluse", schema: { type: "string", format: "date" } },
          { name: "to", in: "query", description: "Date de fin incluse", schema: { type: "string", format: "date" } },
        ],
        responses: { "200": { description: "Fichier CSV (text/csv)" }, "401": errors["401"] },
      },
    },
    "/transactions/{id}": {
      get: { summary: "Lire une transaction", parameters: [idParam], responses: { "200": { description: "La transaction" }, "401": errors["401"], "404": errors["404"] } },
      put: {
        summary: "Modifier une transaction",
        parameters: [idParam],
        requestBody: body(transactionInput, transactionExample),
        responses: { "200": { description: "La transaction modifiée" }, ...errors },
      },
      delete: { summary: "Supprimer une transaction", parameters: [idParam], responses: { "204": { description: "Supprimée" }, "401": errors["401"], "404": errors["404"] } },
    },
    "/categories": {
      get: { summary: "Lister les catégories", responses: { "200": { description: "Tableau de catégories" }, "401": errors["401"] } },
      post: {
        summary: "Créer une catégorie",
        requestBody: body(categoryInput, categoryExample),
        responses: { "201": { description: "La catégorie créée" }, "400": errors["400"], "401": errors["401"], "409": { description: "Nom déjà utilisé" } },
      },
    },
    "/categories/{id}": {
      get: { summary: "Lire une catégorie", parameters: [idParam], responses: { "200": { description: "La catégorie" }, "401": errors["401"], "404": errors["404"] } },
      put: {
        summary: "Modifier une catégorie",
        parameters: [idParam],
        requestBody: body(categoryInput, categoryExample),
        responses: { "200": { description: "La catégorie modifiée" }, ...errors, "409": { description: "Nom déjà utilisé" } },
      },
      delete: {
        summary: "Supprimer une catégorie",
        parameters: [idParam],
        responses: { "204": { description: "Supprimée" }, "401": errors["401"], "404": errors["404"], "409": { description: "La catégorie contient des transactions" } },
      },
    },
    "/goals": {
      get: { summary: "Lister les objectifs d'épargne", responses: { "200": { description: "Tableau d'objectifs" }, "401": errors["401"] } },
      post: {
        summary: "Créer un objectif",
        requestBody: body(goalInput, goalExample),
        responses: { "201": { description: "L'objectif créé" }, "400": errors["400"], "401": errors["401"] },
      },
    },
    "/goals/{id}": {
      get: { summary: "Lire un objectif", parameters: [idParam], responses: { "200": { description: "L'objectif" }, "401": errors["401"], "404": errors["404"] } },
      put: {
        summary: "Modifier un objectif",
        parameters: [idParam],
        requestBody: body(goalInput, goalExample),
        responses: { "200": { description: "L'objectif modifié" }, ...errors },
      },
      delete: { summary: "Supprimer un objectif", parameters: [idParam], responses: { "204": { description: "Supprimé" }, "401": errors["401"], "404": errors["404"] } },
    },
    "/summary": {
      get: {
        summary: "Chiffres du tableau de bord",
        parameters: [{ name: "month", in: "query", description: "AAAA-MM, mois courant par défaut", schema: { type: "string" } }],
        responses: { "200": { description: "{ month, totals, trend, byCategory }" }, "401": errors["401"] },
      },
    },
  } as Record<string, Record<string, Operation>>,
};
