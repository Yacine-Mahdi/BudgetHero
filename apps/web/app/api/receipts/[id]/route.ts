import { getApiUser, apiError, notFound, unauthorized } from "@/lib/api";
import { readReceipt } from "@/lib/services/receipts";

/** Serves a receipt to its owner only. The bucket itself is private. */
export async function GET(request: Request, { params }: { params: Promise<{ id: string }> }) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();

  try {
    const result = await readReceipt(user.id, (await params).id);
    if (!result) return notFound();

    return new Response(Buffer.from(result.bytes), {
      headers: {
        "Content-Type": result.receipt.mime,
        "Content-Disposition": "inline",
        "Cache-Control": "private, no-store",
        // Even if a file lies about its type, it cannot run scripts in our origin.
        "Content-Security-Policy": "sandbox",
      },
    });
  } catch (error) {
    return apiError(error);
  }
}
