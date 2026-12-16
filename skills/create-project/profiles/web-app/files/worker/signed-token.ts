import { z } from "zod";

export const DAY_MS = 86_400_000;
const MIN_SECRET_BYTES = 32;
const MAX_LIFETIME_MS = 30 * DAY_MS;

// `id` goes into every token so keys can rotate: sign with the newest, verify against all still trusted.
export type SigningKey = { id: string; secret: string };

const tokenPayloadSchema = z.object({
  subject: z.string().min(1),
  purpose: z.string().min(1),
  issuedAtMs: z.number().int().nonnegative(),
  expiresAtMs: z.number().int().positive(),
});

type TokenPayload = z.infer<typeof tokenPayloadSchema>;

const encoder = new TextEncoder();

function encodeBase64url(bytes: Uint8Array): string {
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function decodeBase64url(text: string): Uint8Array<ArrayBuffer> {
  if (!/^[A-Za-z0-9_-]*$/.test(text)) throw new Error("not base64url");
  const binary = atob(text.replace(/-/g, "+").replace(/_/g, "/"));
  return Uint8Array.from(binary, (char) => char.charCodeAt(0));
}

function importHmacKey(secret: string | Uint8Array<ArrayBuffer>): Promise<CryptoKey> {
  const rawKey = typeof secret === "string" ? encoder.encode(secret) : secret;
  if (rawKey.length < MIN_SECRET_BYTES) throw new Error(`signing secret must be at least ${MIN_SECRET_BYTES} bytes`);
  return crypto.subtle.importKey("raw", rawKey, { name: "HMAC", hash: "SHA-256" }, false, ["sign", "verify"]);
}

// Both inputs are HMACed under a throwaway key so the comparison runs in constant time regardless of length.
export async function constantTimeEqual(a: string, b: string): Promise<boolean> {
  const throwawayKey = await importHmacKey(crypto.getRandomValues(new Uint8Array(32)));
  const [digestA, digestB] = await Promise.all([
    crypto.subtle.sign("HMAC", throwawayKey, encoder.encode(a)),
    crypto.subtle.sign("HMAC", throwawayKey, encoder.encode(b)),
  ]);
  const bytesA = new Uint8Array(digestA);
  const bytesB = new Uint8Array(digestB);
  let difference = 0;
  for (let i = 0; i < bytesA.length; i++) difference |= bytesA[i]! ^ bytesB[i]!;
  return difference === 0;
}

export async function issueToken(
  key: SigningKey,
  claims: { subject: string; purpose: string },
  lifetimeMs: number,
  nowMs = Date.now(),
): Promise<{ token: string; payload: TokenPayload }> {
  if (!/^[A-Za-z0-9_-]+$/.test(key.id)) throw new Error("key id must be base64url characters");
  if (!(lifetimeMs > 0 && lifetimeMs <= MAX_LIFETIME_MS)) throw new Error("token lifetime must be between 0 and 30 days");
  const payload: TokenPayload = { ...claims, issuedAtMs: nowMs, expiresAtMs: nowMs + lifetimeMs };
  const signedPart = `${key.id}.${encodeBase64url(encoder.encode(JSON.stringify(payload)))}`;
  const signature = await crypto.subtle.sign("HMAC", await importHmacKey(key.secret), encoder.encode(signedPart));
  return { token: `${signedPart}.${encodeBase64url(new Uint8Array(signature))}`, payload };
}

export async function verifyToken(
  keys: SigningKey[],
  token: string,
  expectedPurpose: string,
  nowMs = Date.now(),
): Promise<TokenPayload | null> {
  const parts = token.split(".");
  if (parts.length !== 3) return null;
  const [keyId, payloadPart, signaturePart] = parts as [string, string, string];
  const key = keys.find((k) => k.id === keyId);
  if (!key) return null;
  const hmacKey = await importHmacKey(key.secret);
  try {
    const signature = decodeBase64url(signaturePart);
    if (encodeBase64url(signature) !== signaturePart) return null;
    const isSignedByUs = await crypto.subtle.verify("HMAC", hmacKey, signature, encoder.encode(`${keyId}.${payloadPart}`));
    if (!isSignedByUs) return null;
    const parsed = tokenPayloadSchema.safeParse(JSON.parse(new TextDecoder().decode(decodeBase64url(payloadPart))));
    if (!parsed.success || parsed.data.purpose !== expectedPurpose || parsed.data.expiresAtMs <= nowMs) return null;
    return parsed.data;
  } catch {
    // Malformed base64 or JSON means a forged or truncated token; rejecting it is the correct outcome.
    return null;
  }
}
