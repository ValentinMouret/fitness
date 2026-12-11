import { z } from "zod";

export const SESSION_COOKIE_NAME = "fitness-rr-session";
// Browsers cap persistent cookie lifetime at 400 days.
export const SESSION_TTL_SECONDS = 400 * 24 * 60 * 60;
export const SESSION_RENEWAL_INTERVAL_SECONDS = 24 * 60 * 60;

export const sessionSchema = z.object({
  username: z.string(),
  expiresAt: z.number().int().positive(),
});

export function isSessionValid(
  value: unknown,
  username: string,
  now: number,
): boolean {
  const session = sessionSchema.safeParse(value);
  return (
    session.success &&
    session.data.username === username &&
    session.data.expiresAt > now
  );
}

// Sliding expiry: renew at most once per interval so activity keeps the session alive.
export function shouldRenewSession(
  expiresAt: number,
  now: number,
  ttlSeconds: number,
): boolean {
  const issuedAt = expiresAt - ttlSeconds * 1000;
  return now - issuedAt >= SESSION_RENEWAL_INTERVAL_SECONDS * 1000;
}
