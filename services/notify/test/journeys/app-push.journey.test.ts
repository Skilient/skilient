/**
 * Journey: the Android app's pushes (docs/mobile/plan.md §6), through the real producers' contracts on both
 * transports, with Firebase Cloud Messaging faked: the fake checks the service account's token and opens each push with
 * the phone's own keys (test/fakes.ts), so what the phone would show is what's asserted. Two messages in a chat replace
 * each other, a muted chat sends none, a phone Google has forgotten is removed, and someone with a browser and a phone
 * gets one push on each.
 */
import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { describeTransports } from "@skilient/testing";
import { afterAll, describe, expect, it } from "vitest";
import { helpers } from "../../../community/test/contract/helpers";
import { friendRequestId, usernameOf } from "../../../people/test/contract/world";
import { drain, notifyWorld, stopWorlds, type NotifyWorld } from "../contract/world";
import { fakeFcm, fakePushService, fcmError, makeDevice, makePhone, type Phone } from "../fakes";
import { runNotifyJobs } from "../world";

const worlds: NotifyWorld[] = [];
let w: NotifyWorld;
afterAll(() => stopWorlds(worlds));

describeTransports(
  ["identity", "people", "content", "messaging", "realtime", "work", "ranking", "community", "credentials", "media", "notify"],
  (env) => {
    const h = helpers(env, () => w);
    const as = (token: string) => ({ ...env().call({ userToken: token }), headers: { "idempotency-key": crypto.randomUUID() } });
    const settle = () => drain(w, env().host);
    const notify = () => env().client(NotifyService);
    const messaging = () => env().client(MessagingService);

    /** Two friends with a chat: `a` has the app on a phone, `b` writes. */
    async function friends(name: string) {
      const a = await h.onboarded(`Ayla ${name}`);
      const b = await h.onboarded(`Babar ${name}`);
      await env().client(PeopleService).sendFriendRequest({ username: await usernameOf(w, a.id) }, as(b.token));
      await settle();
      await env().client(PeopleService).respondFriendRequest({ requestId: await friendRequestId(w, b.id, a.id), accept: true }, as(a.token));
      await settle();
      const phone = await makePhone(a.id);
      await save(a.token, phone);
      const { threadId } = await messaging().getOrCreateDm({ username: await usernameOf(w, a.id) }, as(b.token));
      const say = async (body: string) => {
        await messaging().sendMessage({ threadId, body, replyToId: "" }, as(b.token));
        await settle();
      };
      return { a, b, phone, threadId, say };
    }
    const save = (token: string, p: Phone) => notify().saveAppDevice({ platform: "android", fcmToken: p.token, p256dh: p.p256dh, auth: p.authB64, appVersion: "1.0.0+1" }, as(token));
    // As in a preview: no VAPID keys, so only the app's pushes can go.
    const run = (fcm: ReturnType<typeof fakeFcm>) => runNotifyJobs(w, env().host, { fetch: fcm.impl, fcm: fcm.send, vapid: null }, ["push-drain"]);
    const queued = async (userId: string) => (await w.notify<{ n: number }[]>`select count(*)::int as n from notify.push_queue where payload ->> 'user_id' = ${userId}`)[0]!.n;
    const phones = async (userId: string) => (await w.notify<{ n: number }[]>`select count(*)::int as n from notify.push_devices where user_id = ${userId}`)[0]!.n;

    describe("App push", () => {
      it("two messages in a chat reach someone with only the app, grouped by the chat; a muted chat sends none", async () => {
        const { a, b, phone, threadId, say } = await friends("App");
        const fcm = fakeFcm([phone]);
        await say("Plover count moved to 6am");
        await run(fcm);
        await say("and bring tea");
        await run(fcm);
        const url = `/chat/${threadId}`;
        const tag = `thread:${threadId}`;
        expect(fcm.delivered.map((d) => d.message)).toEqual([
          { title: "Babar App", body: "Plover count moved to 6am", url, tag },
          { title: "Babar App", body: "and bring tea", url, tag },
        ]);
        const collapse_key = `c${threadId.replace(/-/g, "").slice(0, 24)}`;
        for (const d of fcm.delivered) expect(d.android).toEqual({ priority: "HIGH", ttl: "86400s", collapse_key });
        // The sender has no device: nothing waits for them.
        expect(await queued(b.id)).toBe(0);

        await messaging().muteThread({ threadId, hours: 8 }, as(a.token));
        await settle();
        await say("you there?");
        expect(await queued(a.id)).toBe(0);
        await run(fcm);
        expect(fcm.delivered).toHaveLength(2);

        await messaging().muteThread({ threadId, hours: 0 }, as(a.token));
        await settle();
        await say("back again");
        await run(fcm);
        expect(fcm.delivered).toHaveLength(3);
      });

      it("a phone Google has forgotten is removed, and a browser beside it gets its own push", async () => {
        const { a, phone, say } = await friends("Both");
        const browser = await makeDevice(a.id);
        await notify().savePushSubscription({ endpoint: browser.endpoint, p256dh: browser.p256dh, auth: browser.authB64, userAgent: "" }, as(a.token));
        const web = fakePushService(w.vapid, [browser]);
        const fcm = fakeFcm([phone]);
        const both = (f: ReturnType<typeof fakeFcm>) => runNotifyJobs(w, env().host, { fetch: web.impl, fcm: f.send }, ["push-drain"]);
        await say("one on each");
        await both(fcm);
        expect([web.delivered.length, fcm.delivered.length]).toEqual([1, 1]);
        expect(fcm.delivered[0]!.message).toEqual(web.delivered[0]!.message);

        await say("the app is gone");
        await both(fakeFcm([phone], [fcmError(404, "UNREGISTERED")]));
        expect(web.delivered).toHaveLength(2);
        expect(await phones(a.id)).toBe(0);
        expect(await queued(a.id)).toBe(0);
      });
    });
  },
  notifyWorld((x) => (w = x), worlds),
);
