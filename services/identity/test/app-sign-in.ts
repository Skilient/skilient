/**
 * The world the Android app signs in to, as a preview has it: Google's public client id with no client secret, a
 * Turnstile secret so that a captcha is really asked for, and Play Integrity on, against the fake Google.
 */
import { refusalReason } from "@skilient/platform";
import type { TransportOptions } from "@skilient/testing";
import { ConnectError } from "@connectrpc/connect";
import { memoryOutbox } from "../src/deps";
import { applyDomainsChanged, applyPortalsChanged } from "../src/store/gate-copies";
import { identityWorld, stopWorlds, type World } from "./contract/world";
import { APP_CLIENT_ID, startFakeGoogle, type FakeGoogle } from "./fake-google";

export const UNI = "9a000000-0000-4000-8000-0000000000c1";
export const DOMAIN = "app-uni.test";
export const PERSONAL = "app-mail.test";

export const reason = (e: unknown) => refusalReason(e) ?? `code ${ConnectError.from(e).code}`;
export const refusedWith = (r: string) => (e: unknown) => reason(e) === r;
export const mailsTo = (to: string, kind: string) => memoryOutbox.filter((m) => m.to === to && m.kind === kind);

export function appWorld(): { options: () => Promise<TransportOptions>; world: () => World; google: () => FakeGoogle; stop: () => Promise<void> } {
  const worlds: World[] = [];
  let current: World;
  let google: FakeGoogle | undefined;
  const start = identityWorld((w) => (current = w), worlds);
  return {
    world: () => current,
    google: () => google!,
    async options() {
      google ??= await startFakeGoogle();
      process.env["SKILIENT_ENV"] = "preview";
      process.env["GOOGLE_CLIENT_ID"] = APP_CLIENT_ID;
      process.env["GOOGLE_JWKS_URL"] = google.jwksUrl;
      process.env["PLAY_INTEGRITY_URL"] = google.url;
      process.env["PLAY_INTEGRITY_TOKEN_URL"] = google.tokenUrl;
      // Answers 404: the breached-password check then lets every password through, without the network.
      process.env["IDENTITY_HIBP_URL"] = `${google.url}/range/`;
      const o = await start();
      await current.sql.begin(async (tx) => {
        await applyPortalsChanged(tx, { recruiter: false, university: false });
        await applyDomainsChanged(tx, { university_id: UNI, live_at: "2026-01-01T00:00:00Z", domains: [{ domain: DOMAIN, kind: "both" }] });
        await tx`insert into identity.personal_email_domains (domain) values (${PERSONAL})`;
        await tx`insert into identity.agreement_versions (version, title, published_at) values (1, 'v1', now() - interval '1 day')`;
      });
      return { ...o, secrets: { ...o.secrets, "identity-play-integrity": google.integritySecret, "turnstile-secret-key": "never-asked" } };
    },
    async stop() {
      await stopWorlds(worlds);
      await google?.close();
    },
  };
}
