/**
 * /ops/config/plans (the trust ops journey's W12 part, in its own file: trust's world can't host billing). Plans and
 * prices are billing's since W12 (`OpsPlans`, `OpsSetPlanPrice`, `OpsPlanHistory`): any staff member reads them; only a
 * super admin on two-factor changes a price, audited before and after with a reason and copied to trust's /ops audit
 * view; the history names who changed it; new checkouts use the new price.
 */
import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { helpers } from "../../../billing/test/contract/helpers";
import { billingWorld, HOSTED, stopWorlds, type BillingWorld } from "../../../billing/test/contract/world";
import { setBeta } from "../../../billing/test/world";
import { auditRowsOf } from "../world";

const worlds: BillingWorld[] = [];
let w: BillingWorld;
afterAll(() => stopWorlds(worlds));

describeTransports(
  HOSTED,
  (env) => {
    const h = helpers(env, () => w);
    const b = () => env().client(BillingService);

    describe("/ops/config/plans (billing's, W12)", () => {
      it("staff read plans; a super admin changes a price with a reason, audited and in the history; checkout uses it", async () => {
        const boss = await h.staff("Sami Prices", ["super_admin"]);
        const accounts = await h.staff("Aliya Prices", ["accounts"]);
        const plans = h.json<{ id: string; price_pkr: number | null; changes: number }[]>(await b().opsPlans({}, h.read(accounts.token)));
        expect(plans.find((p) => p.id === "student_pro_monthly")).toMatchObject({ price_pkr: 399, changes: 0 });
        expect(plans.find((p) => p.id === "recruiter_enterprise_yearly")).toMatchObject({ price_pkr: null });

        await expect(b().opsSetPlanPrice({ planId: "student_pro_monthly", pricePkr: 449, reason: "New price" }, h.as(accounts.token))).rejects.toThrow(/super_admins_only_with_two_factor_on/);
        await expect(b().opsSetPlanPrice({ planId: "recruiter_enterprise_yearly", pricePkr: 1, reason: "New price" }, h.as(boss.token))).rejects.toThrow(/a_plan_keeps_the_currencies_it_has_staff/);
        await b().opsSetPlanPrice({ planId: "student_pro_monthly", pricePkr: 449, reason: "Annual review" }, h.as(boss.token));
        await expect(b().opsSetPlanPrice({ planId: "student_pro_monthly", pricePkr: 449, reason: "Annual review" }, h.as(boss.token))).rejects.toThrow(/nothing_changed/);
        await h.settle();

        const history = h.json<{ before: unknown; after: unknown; reason: string; staff_name: string }[]>(await b().opsPlanHistory({ planId: "student_pro_monthly" }, h.read(accounts.token)));
        expect(history).toEqual([{ before: { price_pkr: 399, price_usd: null }, after: { price_pkr: 449, price_usd: null }, reason: "Annual review", staff_name: "Sami Prices", at: expect.any(String) }]);
        expect((await auditRowsOf(w, "billing")).filter((r) => r.action === "plan.price")).toEqual([expect.objectContaining({ target_type: "plan", target_id: "student_pro_monthly", staff_id: boss.id })]);

        await setBeta(w, false);
        const s = await h.student("Pricey Student");
        expect(await h.checkout(s, "user", "student_pro_monthly")).toMatchObject({ amount: 449 });
      });
    });
  },
  billingWorld((x) => (w = x), worlds),
);
