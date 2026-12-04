import { describe, expect, it } from "vitest";
import { memoryStore } from "@skilient/media";
import { buildDerivedAndCopies, departmentHash } from "../src/copies";
import { ALL_BUCKETS, memoryBlobTarget, memoryStorageSource, sha256Hex, syncStorageFiles } from "../src/file-sync";
import { runReverseCopy } from "../src/rollback";
import { generateServiceSql, generateStagingInitSql } from "../src/sql-gen";
import { loadTableMap } from "../src/table-map";

const U1 = "0190f0b2-0000-7000-8000-000000000001";
const U2 = "0190f0b2-0000-7000-8000-000000000002";
const UNI1 = "0190f0b2-0000-7000-8000-000000000010";
const ORG1 = "0190f0b2-0000-7000-8000-000000000020";
const V1 = "0190f0b2-0000-7000-8000-000000000030";
const SOC1 = "0190f0b2-0000-7000-8000-000000000040";

describe("SQL generation from table-map.yaml", () => {
  const doc = loadTableMap();

  it("generates staging schema init SQL", () => {
    const init = generateStagingInitSql("stage_w14");
    expect(init).toContain('create schema if not exists "stage_w14_public";');
    expect(init).toContain('create schema if not exists "stage_w14_private";');
  });

  it("generates per-service extract SQL with split predicates for events and secrets", () => {
    const communitySql = generateServiceSql(doc, "community", { stagingPrefix: "stage" });
    const marketSql = generateServiceSql(doc, "market", { stagingPrefix: "stage" });

    const commEvents = communitySql.find((s) => s.source === "public.events");
    const mktEvents = marketSql.find((s) => s.source === "public.events");
    expect(commEvents?.selectSql).toContain("where society_id is not null");
    expect(mktEvents?.selectSql).toContain("where society_id is null");

    const commSecrets = communitySql.find((s) => s.source === "private.event_secrets");
    expect(commSecrets?.selectSql).toContain("where event_id in");
    expect(marketSql.find((s) => s.source === "private.event_secrets")).toBeUndefined();
  });
});

describe("derived owner tables and event-fed copy builders", () => {
  it("builds department_hash, split owner tables, and ordered dm_allowances", () => {
    const out = buildDerivedAndCopies({
      universities: [{ id: UNI1, province: "ICT", billing_ntn: "1234567", billing_address: "H-12, Islamabad", owner_id: U1, claimed_at: "2026-01-01T00:00:00Z", live_at: "2026-01-01T00:00:00Z" }],
      university_domains: [{ university_id: UNI1, domain: "nust.edu.pk", kind: "student" }],
      organizations: [{ id: ORG1, domain: "acme.pk", province: "Punjab", billing_ntn: "7654321", billing_address: "Gulberg, Lahore" }],
      org_members: [{ org_id: ORG1, user_id: U2, role: "admin" }],
      profiles: [
        { user_id: U1, role: "student", university_id: UNI1, department: "Computer Science", graduation_year: 2027, visibility: "public", status: "active", onboarding_complete: true, availability: ["internship"], city: "Islamabad", remote_ok: true },
        { user_id: U2, role: "recruiter", university_id: null, department: null, graduation_year: null, visibility: "public", status: "active", onboarding_complete: true, availability: [], city: "Lahore", remote_ok: false },
      ],
      onboarding_state: [{ user_id: U1, step: 5 }],
      application_threads: [{ id: "app-1", candidate_id: U2, owner_id: U1, status: "accepted", created_at: "2026-01-02T00:00:00Z" }],
      society_members: [{ society_id: SOC1, user_id: U1, role: "president", left_at: null }],
      ventures: [{ id: V1, owner_id: U1, university_id: UNI1, status: "active", visibility: "public" }],
      platform_config: [
        { key: "ranking.formula", version: 1, value: { w: 1 }, created_at: "2026-01-01T00:00:00Z", reason: "initial" },
        { key: "ranking.formula", version: 2, value: { w: 2 }, created_at: "2026-02-01T00:00:00Z", reason: "tuned" },
      ],
      sanctions: [{ id: "s1", org_id: ORG1, user_id: null, kind: "throttle", per_day: 5, created_at: "2026-01-03T00:00:00Z", lifted_at: null }],
    });

    expect(out.extra.billing_details).toHaveLength(2);
    expect(out.extra.billing_details.find((r) => r.subject_id === ORG1)?.subject_type).toBe("org");
    expect(out.extra.billing_details.find((r) => r.subject_id === UNI1)?.subject_type).toBe("university");
    expect(out.extra.market_university_owners).toEqual([{ university_id: UNI1, owner_id: U1, claimed_at: "2026-01-01T00:00:00Z" }]);
    expect(out.extra.market_recruiter_prefs.find((r) => r.user_id === U1)).toMatchObject({ availability: ["internship"], city: "Islamabad", remote_ok: true });

    expect(out.copies.content?.members?.[0]?.department_hash).toBe(departmentHash("Computer Science"));
    expect(out.copies.identity?.recruiter_org_domains).toHaveLength(1);
    expect(out.copies.messaging?.dm_allowances).toEqual([{ user_id_a: U1, user_id_b: U2, reason: "application" }]);
    expect(out.copies.credentials?.society_officers).toEqual([{ society_id: SOC1, user_id: U1, role: "president" }]);
    expect(out.copies.ranking?.formulas).toHaveLength(2);
    expect(out.copies.market?.sanctions).toHaveLength(1);
  });
});

describe("file sync and rollback safety guards", () => {
  it("syncs objects across all 13 buckets preserving paths and SHA-256 hashes", async () => {
    expect(ALL_BUCKETS).toHaveLength(13);
    const items = ALL_BUCKETS.map((bucket, idx) => {
      const ext = bucket === "cv-exports" ? "pdf" : "webp";
      const sub = bucket === "event-receipts" ? `${U1}/${U2}/${U1}.${ext}` : `${U1}/${U2}.${ext}`;
      return {
        bucket,
        path: sub,
        ownerId: U1,
        mime: ext === "pdf" ? "application/pdf" : "image/webp",
        data: new Uint8Array(Buffer.from(`payload-${idx}-${bucket}`)),
      };
    });
    const source = memoryStorageSource(items);
    const store = memoryStore();
    const target = memoryBlobTarget(store);

    // Fake mediaSql capturing importFiles calls via sql.begin
    const inserted: unknown[] = [];
    const fakeSql = {
      begin: async (fn: (tx: unknown) => Promise<void>) => {
        const tx = () => {
          inserted.push(1);
          return Promise.resolve({ count: 1 });
        };
        await fn(tx);
      },
    } as unknown as Parameters<typeof syncStorageFiles>[0]["mediaSql"];

    const report = await syncStorageFiles({ source, target, mediaSql: fakeSql });
    expect(report.failed).toEqual([]);
    expect(report.copied).toBe(13);
    expect(report.mediaRowsImported).toBe(13);
    for (const entry of report.manifest) {
      const got = await target.get(entry.bucket, entry.path);
      expect(got).not.toBeNull();
      expect(got!.data.byteLength).toBe(entry.bytes);
      expect(sha256Hex(got!.data)).toBe(entry.sha256);
    }
  });

  it("refuses rollback reverse-copy past the 24-hour window unless explicitly overridden", async () => {
    const fakeSql = {} as Parameters<typeof runReverseCopy>[0]["supabaseSql"];
    const since = new Date("2026-12-01T00:00:00Z");
    const now = new Date("2026-12-02T01:00:00Z"); // 25 hours later
    await expect(
      runReverseCopy({ azureSqls: {}, supabaseSql: fakeSql, since, now }),
    ).rejects.toThrow(/exceeds the 24h reverse-copy window/);
  });
});
