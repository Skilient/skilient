/**
 * The push queue and drain with two channels, over notify's own schema: a browser and the app's phone each get theirs
 * whatever is wrong with the other, nobody is queued for without a device, and no device gets a push twice.
 */
import { join } from "node:path";
import { createLogger } from "@skilient/platform";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, beforeEach, describe, expect, it } from "vitest";
import type { FcmSender } from "../../src/domain/fcm";
import type { VapidKeys } from "../../src/domain/webpush";
import type { Ports } from "../../src/ports";
import { saveAppDevice, savePushSubscription } from "../../src/store/bell";
import { runPushDrain } from "../../src/store/push";
import { apply, notify } from "../../src/store/write";
import { fakeFcm, fakePushService, fcmError, makeDevice, makePhone, makeVapid } from "../fakes";

const ACTOR = "99b00000-0000-4000-8000-000000000001";
const THREAD = "99c00000-0000-4000-8000-000000000010";
const EVENT = "99e00000-0000-4000-8000-000000000010";

describe("the push queue's two channels", () => {
  let pg: TestDatabase;
  let sql: postgres.Sql;
  let vapid: Awaited<ReturnType<typeof makeVapid>>;
  let user: string;
  let lines: Record<string, unknown>[];
  beforeAll(async () => {
    pg = await startPostgres();
    sql = await pg.service("notify", join(import.meta.dirname, "../../migrations"));
    vapid = await makeVapid();
  });
  beforeEach(async () => {
    await sql`delete from notify.push_queue`;
    user = crypto.randomUUID();
    lines = [];
  });
  afterAll(async () => {
    await pg?.stop();
  });

  const chat = (to = user) =>
    sql.begin((tx) =>
      apply(tx, [
        { op: "push", user: to, actor: ACTOR, category: "messages", type: "chat_message", threadId: THREAD, title: "Amina Tariq", body: "At 5pm", url: `/chat/${THREAD}`, tag: `thread:${THREAD}` },
      ]),
    );
  const queued = () => sql<{ attempts: number; payload: Record<string, unknown> | null }[]>`select attempts, payload from notify.push_queue order by id`;
  const phonesOf = (id = user) => sql<{ failures: number }[]>`select failures from notify.push_devices where user_id = ${id}`;
  async function browser() {
    const d = await makeDevice(user.slice(0, 8));
    await sql.begin((tx) => savePushSubscription(tx, user, { endpoint: d.endpoint, p256dh: d.p256dh, auth: d.authB64, userAgent: "" }));
    return d;
  }
  async function phone(owner = user) {
    const p = await makePhone(owner.slice(0, 8));
    await sql.begin((tx) => saveAppDevice(tx, owner, { platform: "android", token: p.token, p256dh: p.p256dh, auth: p.authB64, appVersion: "1.0.0+1" }));
    return p;
  }
  const none = (async () => {
    throw new Error("nothing should be sent here");
  }) as unknown as typeof fetch;
  /** One run, with every row due. */
  async function drain(outside: { keys?: VapidKeys | null; fcm?: FcmSender; fetch?: typeof fetch }) {
    await sql`update notify.push_queue set not_before = now()`;
    return sql.begin((tx) =>
      runPushDrain({
        tx,
        keys: outside.keys === undefined ? vapid.keys : outside.keys,
        fcm: outside.fcm ?? null,
        ports: { cards: async () => new Map() } as unknown as Ports,
        fetch: outside.fetch ?? none,
        logger: createLogger({ write: (l) => lines.push(JSON.parse(l) as Record<string, unknown>) }),
      }),
    );
  }
  const logged = () => lines.map(({ time: _time, ...line }) => line);

  it("queues for a browser or a phone, and for nobody without either", async () => {
    const reminder = () => sql.begin((tx) => notify(tx, { user, actor: null, type: "event_reminder", entityType: "event", entityId: EVENT, data: {} }));
    await chat();
    await reminder();
    expect(await queued()).toHaveLength(0);
    await phone();
    await chat();
    await reminder();
    expect(await queued()).toHaveLength(2);
    user = crypto.randomUUID();
    await browser();
    await chat();
    await reminder();
    expect(await queued()).toHaveLength(4);
  });

  it("a notice reaches a phone too, one per type and target", async () => {
    const p = await phone();
    const fcm = fakeFcm([p]);
    await sql.begin((tx) => notify(tx, { user, actor: null, type: "event_reminder", entityType: "event", entityId: EVENT, data: { event_title: "Dawn Count" } }));
    expect(await drain({ fcm: fcm.send })).toMatchObject({ sent: 1 });
    const key = `event${EVENT.replace(/-/g, "").slice(0, 24)}`;
    expect(fcm.delivered).toMatchObject([{ android: { priority: "HIGH", ttl: "3600s", collapse_key: key }, message: { tag: key } }]);
  });

  it("someone with only a browser: the same sends, results and log lines whether or not Firebase is set up", async () => {
    const d = await browser();
    for (const fcm of [undefined, fakeFcm([]).send]) {
      const web = fakePushService(vapid, [d], [201, 503]);
      await chat();
      expect(await drain({ fetch: web.impl, fcm })).toEqual({ sent: 1, skipped: 0, deferred: 0, failed: 0, removed: 0 });
      await chat();
      expect(await drain({ fetch: web.impl, fcm })).toEqual({ sent: 0, skipped: 0, deferred: 1, failed: 0, removed: 0 });
      expect((await queued())[0]!.payload).not.toHaveProperty("only");
      expect(logged()).toEqual([
        { level: "info", msg: "notify.push_sent", action: "push.drain", outcome: "ok", type: "chat_message", devices: 1 },
        { level: "warn", msg: "notify.push_failed", action: "push.drain", outcome: "error", status: 503 },
      ]);
      await sql`delete from notify.push_queue`;
      lines = [];
    }
  });

  it("without VAPID keys (a preview) phones still get theirs", async () => {
    const [d, p] = [await browser(), await phone()];
    const fcm = fakeFcm([p]);
    const web = fakePushService(vapid, [d]);
    await chat();
    expect(await drain({ keys: null, fcm: fcm.send, fetch: web.impl })).toMatchObject({ sent: 1 });
    expect(fcm.delivered).toHaveLength(1);
    expect(web.delivered).toHaveLength(0);
    expect(lines).toMatchObject([{ msg: "notify.push_not_configured", count: 1 }, { msg: "notify.push_sent", devices: 1 }]);
  });

  it("without Firebase's key browsers still get theirs, and the phone's push is dropped and logged", async () => {
    const [d] = [await browser(), await phone()];
    const web = fakePushService(vapid, [d]);
    await chat();
    expect(await drain({ fetch: web.impl })).toMatchObject({ sent: 1 });
    expect(web.delivered).toHaveLength(1);
    expect(lines).toMatchObject([{ msg: "notify.app_push_not_configured", count: 1 }, { msg: "notify.push_sent", devices: 1 }]);
    expect(await phonesOf()).toEqual([{ failures: 0 }]);

    user = crypto.randomUUID();
    await phone();
    await chat();
    expect(await drain({})).toMatchObject({ sent: 0, skipped: 1 });
    expect(await queued()).toHaveLength(0);
  });

  it("with neither, the queue is emptied and logged once", async () => {
    await browser();
    await chat();
    await chat();
    expect(await drain({ keys: null })).toMatchObject({ skipped: 2 });
    expect(logged()).toEqual([{ level: "warn", msg: "notify.push_not_configured", action: "push.drain", outcome: "refused", count: 2 }]);
    expect(await queued()).toHaveLength(0);
  });

  it("a retry goes only to the channel that failed", async () => {
    const [d, p] = [await browser(), await phone()];
    let web = fakePushService(vapid, [d]);
    let fcm = fakeFcm([p], [fcmError(503, "UNAVAILABLE")]);
    await chat();
    expect(await drain({ fetch: web.impl, fcm: fcm.send })).toMatchObject({ sent: 1, deferred: 1 });
    expect(await drain({ fetch: web.impl, fcm: fcm.send })).toMatchObject({ sent: 1, deferred: 0 });
    expect([web.delivered.length, fcm.delivered.length]).toEqual([1, 1]);

    // The other way round, for a notice, whose queue row has no payload of its own.
    web = fakePushService(vapid, [d], [503, 503, 201]);
    fcm = fakeFcm([p]);
    await sql.begin((tx) => notify(tx, { user, actor: null, type: "event_reminder", entityType: "event", entityId: EVENT, data: {} }));
    expect(await drain({ fetch: web.impl, fcm: fcm.send })).toMatchObject({ sent: 1, deferred: 1 });
    expect(await drain({ fetch: web.impl, fcm: fcm.send })).toMatchObject({ sent: 0, deferred: 1 });
    expect(await drain({ fetch: web.impl, fcm: fcm.send })).toMatchObject({ sent: 1, deferred: 0 });
    // The fake records each attempt on a browser: two refused, then the one it took.
    expect([web.delivered.length, fcm.delivered.length]).toEqual([3, 1]);
    expect(await queued()).toHaveLength(0);
  });

  it("when Google refuses notify itself, no phone is dropped or blamed, and the run stops asking", async () => {
    await phone();
    const first = user;
    user = crypto.randomUUID();
    const second = await phone();
    let asked = 0;
    const refused: FcmSender = async () => {
      asked++;
      return { outcome: "unavailable", code: "send_403" };
    };
    await chat(first);
    await chat();
    for (const expected of [{ deferred: 2 }, { deferred: 2 }, { failed: 2 }]) expect(await drain({ fcm: refused })).toMatchObject(expected);
    expect(asked).toBe(3);
    expect(lines.filter((l) => l["msg"] === "notify.app_push_unavailable")).toHaveLength(3);
    expect([...(await phonesOf(first)), ...(await phonesOf())]).toEqual([{ failures: 0 }, { failures: 0 }]);
    // Set right, the next push goes.
    const fcm = fakeFcm([second]);
    await chat();
    expect(await drain({ fcm: fcm.send })).toMatchObject({ sent: 1 });
  });

  it("a phone goes after five failures in a row, or at once when Google refuses its token", async () => {
    const p = await phone();
    const fcm = fakeFcm([p], Array.from({ length: 5 }, () => fcmError(503, "UNAVAILABLE")));
    for (const failures of [1, 2, 3, 4]) {
      await sql`delete from notify.push_queue`;
      await chat();
      await drain({ fcm: fcm.send });
      expect(await phonesOf()).toEqual([{ failures }]);
    }
    expect(await drain({ fcm: fcm.send })).toMatchObject({ removed: 1 });
    expect(await phonesOf()).toEqual([]);

    await phone();
    await chat();
    expect(await drain({ fcm: fakeFcm([p], [fcmError(400, "INVALID_ARGUMENT")]).send })).toMatchObject({ removed: 1 });
    expect(await phonesOf()).toEqual([]);
  });
});
