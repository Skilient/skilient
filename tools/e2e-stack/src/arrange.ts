// pnpm tsx src/arrange.ts <task> '<json>': arranges what an E2E spec needs through the owning service's own store
// functions, as that service's own tests do (W13). Runs under tsx because the services are ESM and Playwright loads
// fixtures as CommonJS. Prints one JSON line with the result.
//   org       {userId, email, staffId, name, domain}  a verified organisation with the user as its admin
//   uni-owner {userId, universityId}                   the user owns the university's portal
//   graduate-rollover {}                              people's daily graduation rule, now (students whose batch has passed)
import postgres from "postgres";
import { createOrganization, decideOrg } from "../../../services/market/src/store/orgs";
import { publish } from "../../../services/market/src/store/db";
import { seatChanged } from "../../../services/market/src/store/uni";
import { graduateRollover } from "../../../services/people/src/store/universities";
import { readState } from "./state";

const [task, raw] = process.argv.slice(2);
const p = JSON.parse(raw ?? "{}") as Record<string, string>;
const state = readState();
if (!state) throw new Error("no E2E stack running");
const market = postgres(state.serviceDbUrls["market"]!, { max: 1, onnotice: () => {} });
try {
  if (task === "org") {
    const orgId = await market.begin(async (tx) => {
      const id = await createOrganization(tx as never, {
        me: p["userId"]!,
        aal: "aal2",
        email: p["email"]!,
        personal: false,
        universityDomain: false,
        input: { name: p["name"], website: `https://${p["domain"]}`, size: "1-10", industry: "Software", city: "Lahore", signer_role: "CEO" },
      });
      await decideOrg(tx as never, { me: p["staffId"]!, orgId: id, action: "verify", reason: "E2E" });
      return id;
    });
    const [org] = await market<{ slug: string }[]>`select slug from market.organizations where id = ${orgId}`;
    console.log(JSON.stringify({ orgId, slug: org?.slug }));
  } else if (task === "uni-owner") {
    await market.begin(async (tx) => {
      await tx`insert into market.university_admins (user_id, university_id, role) values (${p["userId"]!}, ${p["universityId"]!}, 'owner')`;
      await tx`insert into market.university_owners (university_id, owner_id) values (${p["universityId"]!}, ${p["userId"]!})`;
      await publish(tx as never, [seatChanged(p["userId"]!, p["universityId"]!, "owner")]);
    });
    console.log(JSON.stringify({ ok: true }));
  } else if (task === "graduate-rollover") {
    const people = postgres(state.serviceDbUrls["people"]!, { max: 1, onnotice: () => {} });
    try {
      console.log(JSON.stringify({ graduated: await people.begin((tx) => graduateRollover(tx as never)) }));
    } finally {
      await people.end({ timeout: 2 });
    }
  } else throw new Error(`unknown task ${task}`);
} finally {
  await market.end({ timeout: 2 });
}
