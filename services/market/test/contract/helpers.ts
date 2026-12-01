/**
 * Accounts and switches for market's contract tests and journeys: recruiters (a company domain), university officials
 * and faculty (their university's domain), students (findable by recruiters or not), staff; the portals flag through
 * trust's /ops config (a super admin with two-factor). Accounts are made the way people's world makes them: identity's
 * row, people's user.created, then the profile and profile.updated.
 */
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import type { ContractEnv } from "@skilient/testing";
import { account as peopleAccount, NU } from "../../../people/test/contract/world";
import { drain, type MarketWorld } from "./world";

export interface Person {
  id: string;
  email: string;
  token: string;
}

export function helpers(env: () => ContractEnv, world: () => MarketWorld) {
  const m = (caller?: string) => env().client(MarketService, caller);
  const as = (token: string) => ({ ...env().call({ userToken: token }), headers: { "idempotency-key": crypto.randomUUID() } });
  const read = (token: string) => env().call({ userToken: token });
  const settle = () => drain(world(), env().host);
  const json = <T = Record<string, unknown>>(r: { json: string }) => JSON.parse(r.json) as T;

  async function account(o: {
    role: "student" | "recruiter" | "university_admin" | "faculty";
    fullName: string;
    domain?: string;
    uni?: { id: string; domain: string };
    staffRoles?: string[];
    aal2?: boolean;
    findable?: boolean;
    department?: string;
    year?: number;
  }): Promise<Person> {
    const { findable, ...rest } = o;
    const p = await peopleAccount(world(), { ...rest, uni: o.role === "recruiter" ? null : (o.uni ?? NU), ...(findable !== undefined ? { recruiterVisible: findable } : {}) });
    await settle();
    return p;
  }
  const student = (fullName: string, opts: { findable?: boolean; department?: string; year?: number } = {}) => account({ role: "student", fullName, ...opts });
  const recruiter = (fullName: string, domain: string) => account({ role: "recruiter", fullName, domain });
  const official = (fullName: string, uni: { id: string; domain: string } = NU) => account({ role: "university_admin", fullName, uni });
  const staff = (fullName: string, roles: string[]) => account({ role: "student", fullName, staffRoles: roles });

  /** The portals flag, set as staff set it (trust's /ops config, config.portals_changed). */
  async function portals(boss: Person, value: { recruiter: boolean; university: boolean; faculty: boolean }): Promise<void> {
    const t = env().client(TrustService);
    const keys = json<{ key: string; version: number }[]>(await t.opsConfigKeys({}, read(boss.token)));
    const k = keys.find((x) => x.key === "portals.enabled")!;
    await t.opsSetConfig({ key: "portals.enabled", valueJson: JSON.stringify(value), reason: "Contract test", expectedVersion: k.version }, as(boss.token)).catch((e: unknown) => {
      // Already so (trust refuses an unchanged value).
      if (!String(e).includes("config_unchanged")) throw e;
    });
    await settle();
  }

  /** A verified organisation with a paid plan, its admin and the boss who verified it. */
  async function organisation(name: string, domain: string, accounts: Person) {
    const admin = await recruiter(`${name} Admin`, domain);
    const { orgId } = await m().createOrganization(
      { json: JSON.stringify({ name, website: `https://${domain}`, size: "11-50", industry: "Software", city: "Lahore", signer_role: "Founder" }) },
      as(admin.token),
    );
    await settle();
    await m().decideOrg({ orgId, action: "verify", reason: "" }, as(accounts.token));
    const { recruiterPlan } = await import("../world");
    await recruiterPlan(world(), orgId);
    await settle();
    return { orgId, admin };
  }

  return { m, as, read, settle, json, account, student, recruiter, official, staff, portals, organisation };
}
