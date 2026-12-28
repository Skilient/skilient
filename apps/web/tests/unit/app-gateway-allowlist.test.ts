import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { ALLOWLIST, TWO_FACTOR_STEP } from "@/lib/app-gateway/allowlist";

const root = join(process.cwd(), "..", "..");
const LISTED = ALLOWLIST.flatMap(({ service, methods }) =>
  Object.entries(methods).map(([localName, tag]) => ({ service, name: service.typeName.split(".")[1]!, localName, tag: tag!, method: service.method[localName]! })),
);
const by = (tag: string) => LISTED.filter((m) => m.tag === tag).map((m) => `${m.name}.${m.localName}`);

function sources(dir: string): string[] {
  return readdirSync(dir).flatMap((name) => {
    const full = join(dir, name);
    if (statSync(full).isDirectory()) return ["node_modules", "app-gateway", "ops"].includes(name) ? [] : sources(full);
    return /\.tsx?$/.test(name) && !/^ops[-.]/.test(name) ? [readFileSync(full, "utf8")] : [];
  });
}

describe("the app gateway's allowlist (docs/mobile/gateway.md)", () => {
  it("lists only methods whose service accepts web", async () => {
    const refused: string[] = [];
    for (const { service } of ALLOWLIST) {
      const name = service.typeName.split(".")[1]!;
      const { callers } = (await import(join(root, "services", name, "src", "authorize.ts"))) as { callers: Record<string, readonly string[]> };
      for (const m of LISTED.filter((l) => l.service === service)) if (!callers[m.localName]?.includes("web")) refused.push(`${name}.${m.localName}`);
    }
    expect(refused).toEqual([]);
  });

  it("lists no staff method: none named ops*, and each one is called by web outside its staff pages", () => {
    expect(LISTED.filter((m) => /^ops/i.test(m.localName))).toEqual([]);
    const known = new Set([
      // New with the app, so web has no call to them.
      ...["saveAppDevice", "deleteAppDevice"],
      // The student's own notice (/moderation/[id]); its read sits beside the staff ones in lib/data/ops.ts.
      "myModerationNotice",
    ]);
    const web = [...sources("app"), ...sources("lib"), ...sources("components")].join("\n");
    expect(LISTED.filter((m) => !known.has(m.localName) && !web.includes(`.${m.localName}(`)).map((m) => m.localName)).toEqual([]);
  });

  it("lists nothing of the organisers', recruiters', universities' or billing's, and no way round the auth and upload routes", () => {
    expect(ALLOWLIST.map((s) => s.service.typeName.split(".")[1]).filter((s) => ["market", "billing", "media"].includes(s!))).toEqual([]);
    const names = new Set(LISTED.map((m) => m.localName));
    const never = [
      ...["signUp", "signInPassword", "signInWithCode", "signInWithGoogle", "signInWithGoogleIdToken", "verifyEmail", "requestEmailCode", "requestPasswordReset", "resetPassword", "refresh", "signinStatus"],
      ...["resolveEmails", "staffRolesOf", "grantStaffRole", "revokeStaffRole", "visiblePosts", "ventureCards", "openSharedCv", "openRecordShare", "checkRateLimit"],
      ...["saveSocietyEvent", "publishEvent", "cancelSocietyEvent", "eventManage", "decideRegistration", "checkInScan", "messageRegistrants", "answerCohost", "moderateThread"],
      ...["claimCase", "resolveCase", "claimCredential", "reviewCredential", "claimRankingFlag", "reviewRankingFlag", "decideSociety", "rankingFlagQueue"],
      ...["startPaidTicketCheckout", "submitReceipt", "ticketPayment"],
    ];
    expect(never.filter((n) => names.has(n))).toEqual([]);
  });

  it("lists no method that takes the reader's identity from its caller", () => {
    const trusted = new Set(["viewer_id", "viewer_key", "subject_hash", "actor_id", "owner_id", "device_hash", "captcha_token"]);
    expect(LISTED.flatMap((m) => m.method.input.fields.filter((f) => trusted.has(f.name)).map((f) => `${m.localName}.${f.name}`))).toEqual([]);
  });

  it("needs no token only for what the sign-up screens read", () => {
    expect(by("public").sort()).toEqual(["identity.currentAgreementVersion", "identity.personalEmailDomains", "people.domainDirectory", "people.listUniversities"]);
    expect(LISTED.filter((m) => m.tag === "public" && m.method.idempotency !== 1)).toEqual([]);
  });

  it("lets an account that owes its two-factor code do nothing but that step", () => {
    const listed = new Map(LISTED.map((m) => [`${m.service.typeName}/${m.method.name}`, m.tag]));
    expect(TWO_FACTOR_STEP.map((p) => listed.get(p))).toEqual(["preGate", "preGate", "preGate", "preGate"]);
  });

  it("is unary throughout", () => {
    expect(LISTED.filter((m) => m.method.methodKind !== "unary")).toEqual([]);
  });
});
