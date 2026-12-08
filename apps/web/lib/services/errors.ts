/**
 * A business-rule error whose message is safe to show to the user (French).
 * `status` is the HTTP status the REST API answers with (400 by default).
 */
export class UserError extends Error {
  constructor(
    message: string,
    public status: 400 | 404 | 409 = 400,
  ) {
    super(message);
  }
}
