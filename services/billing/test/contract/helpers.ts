/**
 * Accounts and money for billing's contract tests and journeys: market's helpers for people, organisations and
 * university seats (made the way their owners make them), with billing's drain; organisations verified by staff
 * without market's payload-only plan grants (billing's own commands grant plans here); and payments through the
 * simulated gateway exactly as web drives it (CreateCheckout, then the checkout page's CompleteSimulatedCheckout).
 */
import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import type { ContractEnv } from "@skilient/testing";
import { helpers as marketHelpers, type Person } from "../../../market/test/contract/helpers";
import { NU } from "../../../people/test/contract/world";
import { drain, type BillingWorld } from "./world";

export type { Person } from "../../../market/test/contract/helpers";

export function helpers(env: () => ContractEnv, world: () => BillingWorld) {
  const mh = marketHelpers(env, world);
  const settle = () => drain(world(), env().host);
  const b = (caller?: string) => env().client(BillingService, caller);
  const json = <T = Record<string, unknown>>(r: { json: string }) => JSON.parse(r.json) as T;

  const then = async <T>(p: Promise<T>): Promise<T> => {
    const v = await p;
    await settle();
    return v;
  };
  const student = (fullName: string, opts: { year?: number } = {}) => then(mh.student(fullName, opts));
  const recruiter = (fullName: string, domain: string) => then(mh.recruiter(fullName, domain));
  const official = (fullName: string, uni?: { id: string; domain: string }) => then(mh.official(fullName, uni));
  const staff = (fullName: string, roles: string[]) => then(mh.staff(fullName, roles));
  const account = (o: Parameters<typeof mh.account>[0]) => then(mh.account(o));

  /** Every portal on (trust's /ops config), as staff turn them on. */
  async function portalsOn(boss: Person): Promise<void> {
    await mh.portals(boss, { recruiter: true, university: true, faculty: true });
    await settle();
  }

  /** A verified organisation (no plan: billing grants plans) with its admin, in a province. */
  async function organisation(name: string, domain: string, boss: Person, province = "Sindh") {
    const admin = await recruiter(`${name} Admin`, domain);
    const { orgId } = await mh.m().createOrganization(
      { json: JSON.stringify({ name, website: `https://${domain}`, size: "11-50", industry: "Software", city: "Karachi", signer_role: "Founder" }) },
      mh.as(admin.token),
    );
    await settle();
    await mh.m().decideOrg({ orgId, action: "verify", reason: "" }, mh.as(boss.token));
    await settle();
    if (province) await b().saveBillingDetails({ subject: "org", json: JSON.stringify({ province }) }, mh.as(admin.token));
    return { orgId, admin };
  }

  /** The university's owner (staff assign one, as on /ops/universities). */
  async function owner(fullName: string, boss: Person, uni: { id: string; domain: string } = NU): Promise<Person> {
    const p = await official(fullName, uni);
    await mh.m().opsAssignUniOwner({ universityId: uni.id, email: p.email, reason: "Signed claim letter" }, mh.as(boss.token));
    await settle();
    return p;
  }

  /** A checkout opened as web opens it (the reply is the session and the gateway's page). */
  async function checkout(who: Person, subject: string, planId: string, currency = "PKR") {
    const r = await b().createCheckout({ subject, planId, currency, key: `checkout-${crypto.randomUUID()}`, origin: "https://app.test" }, mh.as(who.token));
    return { ...json<{ session_id: string; amount: number; currency: string; quote: Record<string, unknown> }>(r), redirect: r.redirectUrl };
  }

  /** Pays (or fails, or cancels) a session on the simulated gateway's page, then lets every copy catch up. */
  async function complete(who: Person, sessionId: string, outcome: "paid" | "failed" | "cancelled" = "paid"): Promise<string> {
    const r = await b().completeSimulatedCheckout({ sessionId, outcome }, mh.as(who.token));
    await settle();
    return r.outcome;
  }

  /** Buys a plan with the simulated gateway. */
  async function buy(who: Person, subject: string, planId: string, currency = "PKR") {
    const s = await checkout(who, subject, planId, currency);
    expectOutcome(await complete(who, s.session_id), "paid");
    return s;
  }

  return { ...mh, b, json, settle, student, recruiter, official, staff, account, portalsOn, organisation, owner, checkout, complete, buy };
}

function expectOutcome(actual: string, expected: string): void {
  if (actual !== expected) throw new Error(`the simulated payment ended "${actual}", not "${expected}"`);
}
