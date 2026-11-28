/**
 * The W10 hand-off from portal.journey.test.ts (its world can't host trust): feedback from the student portal, on
 * both transports. A student sends feedback from a page, follows its status, and reads the staff reply; the bell
 * says it was answered. Feedback is trust's; the student's name on the staff queue is people's.
 */
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { helpers } from "../../../community/test/contract/helpers";
import { noticesOf } from "../../../notify/test/world";
import { drain, HOSTED, stopWorlds, trustWorld, type TrustWorld } from "../../../trust/test/contract/world";

const worlds: TrustWorld[] = [];
let w: TrustWorld;
afterAll(() => stopWorlds(worlds));

describeTransports(
  HOSTED,
  (env) => {
    const h = helpers(env, () => w);
    const t = () => env().client(TrustService);
    const json = <T>(r: { json: string }) => JSON.parse(r.json) as T;

    describe("student-portal.spec (W10 feedback)", () => {
      it("send feedback, follow its status, read the reply", async () => {
        const student = await h.onboarded("Feedback Student");
        const staff = await h.onboarded("Feedback Staff", { staffRoles: ["trust_reviewer"] });
        const { feedbackId } = await t().submitFeedback(
          { type: "confusing", body: "I can't tell where my tasks went after onboarding.", screenshotPath: "", page: "/me", device: "phone", appVersion: "1.0" },
          h.as(student.token),
        );
        const status = async () => json<{ id: string; status: string; staff_reply: string | null }[]>(await t().myFeedback({}, h.read(student.token))).find((f) => f.id === feedbackId)!;
        expect(await status()).toMatchObject({ status: "received", staff_reply: null });
        const queued = json<{ id: string; student_name: string }[]>(await t().feedbackQueue({ open: true }, h.read(staff.token))).find((f) => f.id === feedbackId)!;
        expect(queued.student_name).toBe("Feedback Student");
        await t().claimFeedback({ feedbackId, claim: true }, h.as(staff.token));
        await t().respondFeedback({ feedbackId, status: "reviewing", reply: "" }, h.as(staff.token));
        expect(await status()).toMatchObject({ status: "reviewing", staff_reply: null });
        await t().respondFeedback({ feedbackId, status: "shipped", reply: "Tasks now live under Me, Tasks." }, h.as(staff.token));
        expect(await status()).toMatchObject({ status: "shipped", staff_reply: "Tasks now live under Me, Tasks." });
        await drain(w, env().host);
        expect((await noticesOf(w, student.id)).filter((n) => n.type === "feedback_update").map((n) => n.data)).toEqual([
          { status: "reviewing", replied: false },
          { status: "shipped", replied: true },
        ]);
      });
    });
  },
  trustWorld((x) => (w = x), worlds),
);
