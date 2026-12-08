import { describe, expect, it } from "vitest";
import {
  SESSION_RENEWAL_INTERVAL_SECONDS,
  SESSION_TTL_SECONDS,
  shouldRenewSession,
} from "./session";

describe("shouldRenewSession", () => {
  const ttl = SESSION_TTL_SECONDS;
  const interval = SESSION_RENEWAL_INTERVAL_SECONDS * 1000;
  const issuedAt = 1_000_000_000_000;
  const expiresAt = issuedAt + ttl * 1000;

  it("does not renew within the renewal interval", () => {
    expect(shouldRenewSession(expiresAt, issuedAt, ttl)).toBe(false);
    expect(shouldRenewSession(expiresAt, issuedAt + interval - 1, ttl)).toBe(
      false,
    );
  });

  it("renews once the renewal interval has elapsed", () => {
    expect(shouldRenewSession(expiresAt, issuedAt + interval, ttl)).toBe(true);
    expect(shouldRenewSession(expiresAt, expiresAt - 1, ttl)).toBe(true);
  });
});
