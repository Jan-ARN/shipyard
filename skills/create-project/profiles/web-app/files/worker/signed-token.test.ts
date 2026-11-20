import { describe, expect, it } from "vitest";
import { constantTimeEqual, DAY_MS, issueToken, verifyToken } from "./signed-token";

const SECRET = "test-secret-with-enough-entropy";
const NOW = 1_700_000_000_000;

describe("signed tokens", () => {
  it("accepts a token it issued until it expires", async () => {
    const { token } = await issueToken(SECRET, "alice", 7 * DAY_MS, NOW);
    expect(await verifyToken(SECRET, token, NOW + DAY_MS)).toEqual({
      subject: "alice",
      issuedAtMs: NOW,
      expiresAtMs: NOW + 7 * DAY_MS,
    });
    expect(await verifyToken(SECRET, token, NOW + 7 * DAY_MS)).toBeNull();
  });

  it("rejects a token signed with another secret", async () => {
    const { token } = await issueToken("other-secret", "alice", DAY_MS, NOW);
    expect(await verifyToken(SECRET, token, NOW)).toBeNull();
  });

  it("rejects a token whose payload was changed after signing", async () => {
    const { token } = await issueToken(SECRET, "alice", DAY_MS, NOW);
    const [, signature] = token.split(".");
    const forgedPayload = btoa(JSON.stringify({ subject: "admin", issuedAtMs: NOW, expiresAtMs: NOW + DAY_MS }))
      .replace(/\+/g, "-")
      .replace(/\//g, "_")
      .replace(/=+$/, "");
    expect(await verifyToken(SECRET, `${forgedPayload}.${signature}`, NOW)).toBeNull();
  });

  it("rejects malformed tokens and an empty secret", async () => {
    const { token } = await issueToken(SECRET, "alice", DAY_MS, NOW);
    expect(await verifyToken(SECRET, "not-a-token", NOW)).toBeNull();
    expect(await verifyToken(SECRET, `${token}.extra`, NOW)).toBeNull();
    expect(await verifyToken("", token, NOW)).toBeNull();
  });

  it("compares strings by value", async () => {
    expect(await constantTimeEqual("same", "same")).toBe(true);
    expect(await constantTimeEqual("same", "diff")).toBe(false);
    expect(await constantTimeEqual("short", "much longer")).toBe(false);
  });
});
