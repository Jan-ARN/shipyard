import { describe, expect, it } from "vitest";
import { constantTimeEqual, DAY_MS, issueToken, type SigningKey, verifyToken } from "./signed-token";

const KEY: SigningKey = { id: "k1", secret: "test-secret-with-at-least-32-bytes!" };
const OTHER_KEY: SigningKey = { id: "k1", secret: "another-secret-with-32-bytes-or-more" };
const SESSION = { subject: "alice", purpose: "session" };
const NOW = 1_700_000_000_000;

describe("signed tokens", () => {
  it("accepts a token it issued until it expires", async () => {
    const { token } = await issueToken(KEY, SESSION, 7 * DAY_MS, NOW);
    expect(await verifyToken([KEY], token, "session", NOW + DAY_MS)).toEqual({
      subject: "alice",
      purpose: "session",
      issuedAtMs: NOW,
      expiresAtMs: NOW + 7 * DAY_MS,
    });
    expect(await verifyToken([KEY], token, "session", NOW + 7 * DAY_MS)).toBeNull();
  });

  it("rejects a token issued for another purpose", async () => {
    const { token } = await issueToken(KEY, { subject: "alice", purpose: "magic-link" }, DAY_MS, NOW);
    expect(await verifyToken([KEY], token, "session", NOW)).toBeNull();
  });

  it("verifies against an older key after rotation and rejects unknown key ids", async () => {
    const newKey: SigningKey = { id: "k2", secret: "the-rotated-secret-with-32-bytes-or-more" };
    const { token } = await issueToken(KEY, SESSION, DAY_MS, NOW);
    expect(await verifyToken([newKey, KEY], token, "session", NOW)).toMatchObject({ subject: "alice" });
    expect(await verifyToken([newKey], token, "session", NOW)).toBeNull();
  });

  it("rejects a token signed with another secret", async () => {
    const { token } = await issueToken(OTHER_KEY, SESSION, DAY_MS, NOW);
    expect(await verifyToken([KEY], token, "session", NOW)).toBeNull();
  });

  it("rejects a token whose payload was changed after signing", async () => {
    const { token } = await issueToken(KEY, SESSION, DAY_MS, NOW);
    const [keyId, , signature] = token.split(".");
    const forgedPayload = btoa(
      JSON.stringify({ subject: "admin", purpose: "session", issuedAtMs: NOW, expiresAtMs: NOW + DAY_MS }),
    )
      .replace(/\+/g, "-")
      .replace(/\//g, "_")
      .replace(/=+$/, "");
    expect(await verifyToken([KEY], `${keyId}.${forgedPayload}.${signature}`, "session", NOW)).toBeNull();
  });

  it("rejects malformed tokens", async () => {
    const { token } = await issueToken(KEY, SESSION, DAY_MS, NOW);
    expect(await verifyToken([KEY], "not-a-token", "session", NOW)).toBeNull();
    expect(await verifyToken([KEY], `${token}.extra`, "session", NOW)).toBeNull();
  });

  it("refuses a secret shorter than 32 bytes", async () => {
    const weakKey: SigningKey = { id: "k1", secret: "short" };
    await expect(issueToken(weakKey, SESSION, DAY_MS, NOW)).rejects.toThrow(/32 bytes/);
    const { token } = await issueToken(KEY, SESSION, DAY_MS, NOW);
    await expect(verifyToken([weakKey], token, "session", NOW)).rejects.toThrow(/32 bytes/);
  });

  it("refuses a lifetime over 30 days", async () => {
    await expect(issueToken(KEY, SESSION, 365 * DAY_MS, NOW)).rejects.toThrow(/30 days/);
  });

  it("compares strings by value", async () => {
    expect(await constantTimeEqual("same", "same")).toBe(true);
    expect(await constantTimeEqual("same", "diff")).toBe(false);
    expect(await constantTimeEqual("short", "much longer")).toBe(false);
  });
});
