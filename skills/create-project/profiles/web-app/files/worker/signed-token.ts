import { z } from "zod";

export const DAY_MS = 86_400_000;

const tokenPayloadSchema = z.object({
  subject: z.string().min(1),
  issuedAtMs: z.number().int().nonnegative(),
  expiresAtMs: z.number().int().positive(),
});

export type TokenPayload = z.infer<typeof tokenPayloadSchema>;

const encoder = new TextEncoder();

export function encodeBase64url(bytes: Uint8Array): string {
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

export function decodeBase64url(text: string): Uint8Array<ArrayBuffer> {
  if (!/^[A-Za-z0-9_-]*$/.test(text)) throw new Error("not base64url");
  const binary = atob(text.replace(/-/g, "+").replace(/_/g, "/"));
  return Uint8Array.from(binary, (char) => char.charCodeAt(0));
}

function importHmacKey(secret: string | Uint8Array<ArrayBuffer>): Promise<CryptoKey> {
  const rawKey = typeof secret === "string" ? encoder.encode(secret) : secret;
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
  secret: string,
  subject: string,
  lifetimeMs: number,
  nowMs = Date.now(),
): Promise<{ token: string; payload: TokenPayload }> {
  const payload: TokenPayload = { subject, issuedAtMs: nowMs, expiresAtMs: nowMs + lifetimeMs };
  const payloadPart = encodeBase64url(encoder.encode(JSON.stringify(payload)));
  const signature = await crypto.subtle.sign("HMAC", await importHmacKey(secret), encoder.encode(payloadPart));
  return { token: `${payloadPart}.${encodeBase64url(new Uint8Array(signature))}`, payload };
}

export async function verifyToken(secret: string, token: string, nowMs = Date.now()): Promise<TokenPayload | null> {
  if (secret === "") return null;
  const parts = token.split(".");
  if (parts.length !== 2) return null;
  const [payloadPart, signaturePart] = parts as [string, string];
  try {
    const signature = decodeBase64url(signaturePart);
    if (encodeBase64url(signature) !== signaturePart) return null;
    const isSignedByUs = await crypto.subtle.verify(
      "HMAC",
      await importHmacKey(secret),
      signature,
      encoder.encode(payloadPart),
    );
    if (!isSignedByUs) return null;
    const parsed = tokenPayloadSchema.safeParse(JSON.parse(new TextDecoder().decode(decodeBase64url(payloadPart))));
    if (!parsed.success || parsed.data.expiresAtMs <= nowMs) return null;
    return parsed.data;
  } catch {
    // Malformed base64 or JSON means a forged or truncated token; rejecting it is the correct outcome.
    return null;
  }
}
