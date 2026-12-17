/**
 * Address codes on both transports (December 2026 rework, part 3.2): community asks identity to email a 6-digit code
 * to an address that has no account (a guest registering for an event), then checks what the visitor typed. A code
 * lasts 15 minutes and five tries, works once, and a newer code replaces the older one. Only community may ask.
 */
import { ConnectError } from "@connectrpc/connect";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { refusalReason } from "@skilient/platform";
import { describeTransports } from "@skilient/testing";
import { afterAll, expect, it } from "vitest";
import { memoryOutbox } from "../../src/deps";
import { identityWorld, stopWorlds, type World } from "./world";

const worlds: World[] = [];
let world: World;
afterAll(() => stopWorlds(worlds));

const reason = (e: unknown) => refusalReason(e) ?? `code ${ConnectError.from(e).code}`;
const codeIn = (email: string) => /Your code is (\d{6})/.exec(memoryOutbox.filter((m) => m.to === email && m.kind === "address_code").at(-1)!.text)![1]!;

describeTransports(
  ["identity"],
  (env) => {
    const asCommunity = () => env().client(IdentityService, "community");
    const call = () => ({ ...env().call(), headers: { "idempotency-key": crypto.randomUUID() } });
    const t = () => env().transport;

    it("emails a code for an event, checks it once, and counts wrong tries", async () => {
      const email = `guest-${t()}@gmail.com`;
      const { challengeId } = await asCommunity().sendAddressCode({ email, purpose: "event_guest", about: "Robotics night" }, call());
      const mail = memoryOutbox.filter((m) => m.to === email).at(-1)!;
      expect(mail.kind).toBe("address_code");
      expect(mail.text).toContain("register for Robotics night");
      const code = codeIn(email);
      const wrong = code === "000000" ? "111111" : "000000";
      expect((await asCommunity().checkAddressCode({ challengeId, email, purpose: "event_guest", code: wrong }, call())).result).toBe("wrong");
      // Another address or purpose never matches.
      expect((await asCommunity().checkAddressCode({ challengeId, email: `x${email}`, purpose: "event_guest", code }, call())).result).not.toBe("ok");
      expect((await asCommunity().checkAddressCode({ challengeId, email, purpose: "event_guest", code }, call())).result).toBe("ok");
      expect((await asCommunity().checkAddressCode({ challengeId, email, purpose: "event_guest", code }, call())).result).toBe("expired");
      // Stored as hashes only.
      const [row] = await world.sql<{ code_hash: string; email_key: string }[]>`select code_hash, email_key from identity.address_codes where id = ${challengeId}`;
      expect(row!.code_hash).not.toContain(code);
      expect(row!.email_key).not.toContain("@");
    });

    it("a newer code replaces the older one; five wrong tries end a code", async () => {
      const email = `again-${t()}@gmail.com`;
      const first = await asCommunity().sendAddressCode({ email, purpose: "event_guest", about: "Chai and code" }, call());
      const firstCode = codeIn(email);
      const second = await asCommunity().sendAddressCode({ email, purpose: "event_guest", about: "Chai and code" }, call());
      expect((await asCommunity().checkAddressCode({ challengeId: first.challengeId, email, purpose: "event_guest", code: firstCode }, call())).result).toBe("expired");
      const code = codeIn(email);
      const wrong = code === "000000" ? "111111" : "000000";
      for (let i = 0; i < 5; i++) await asCommunity().checkAddressCode({ challengeId: second.challengeId, email, purpose: "event_guest", code: wrong }, call());
      expect((await asCommunity().checkAddressCode({ challengeId: second.challengeId, email, purpose: "event_guest", code }, call())).result).toBe("expired");
    });

    it("limits codes per address and refuses any caller but community", async () => {
      const email = `limit-${t()}@gmail.com`;
      for (let i = 0; i < 5; i++) await asCommunity().sendAddressCode({ email, purpose: "event_guest", about: "Fair" }, call());
      await expect(asCommunity().sendAddressCode({ email, purpose: "event_guest", about: "Fair" }, call())).rejects.toSatisfy((e) => reason(e) === "rate_limited");
      await expect(env().client(IdentityService).sendAddressCode({ email: `web-${t()}@gmail.com`, purpose: "event_guest", about: "Fair" }, call())).rejects.toBeInstanceOf(ConnectError);
    });
  },
  identityWorld((w) => (world = w), worlds),
);
