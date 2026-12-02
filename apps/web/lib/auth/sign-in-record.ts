import "server-only";

import { randomBytes } from "node:crypto";
import { cookies } from "next/headers";
import { sha256Hex } from "@/lib/security/hash";
import { secureCookieName } from "@/lib/security/cookie-name";

/** Random per-browser id; only its hash reaches identity, which remembers devices and sends new-device alerts. */
export const DEVICE_COOKIE = secureCookieName("sk_did");
const DEVICE_MAX_AGE = 400 * 24 * 60 * 60;

/** This browser's device hash (64 hex), minting the device cookie on first use. */
export async function deviceHash(): Promise<string> {
  const store = await cookies();
  let id = store.get(DEVICE_COOKIE)?.value;
  if (!id || !/^[0-9a-f]{64}$/.test(id)) {
    id = randomBytes(32).toString("hex");
    store.set(DEVICE_COOKIE, id, { httpOnly: true, secure: process.env.NODE_ENV === "production", sameSite: "lax", path: "/", maxAge: DEVICE_MAX_AGE });
  }
  return sha256Hex(id);
}
