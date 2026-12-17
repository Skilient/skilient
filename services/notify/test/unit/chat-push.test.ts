import { describe, expect, it } from "vitest";
import { build, emptyWants, want, type Facts } from "../../src/domain/notices";
import { pushRequest } from "../../src/domain/webpush";
import { emptyCommunity, emptyCredentials, emptyWork } from "../../src/ports";
import { topicFor } from "../../src/store/push";
import { fakePushService, makeDevice, makeVapid } from "../fakes";

const SENDER = "99b00000-0000-4000-8000-000000000001";
const RECIP_1 = "99b00000-0000-4000-8000-000000000002";
const RECIP_2 = "99b00000-0000-4000-8000-000000000003";
const THREAD = "99c00000-0000-4000-8000-000000000010";
const MSG = "99c00000-0000-4000-8000-000000000020";
const VENTURE = "99c00000-0000-4000-8000-000000000030";

const makeFacts = (f: Partial<Facts> = {}): Facts => ({
  comments: new Map(),
  messages: new Map([[MSG, { threadId: THREAD, excerpt: "See you at the lab at 5pm", ventureId: null }]]),
  work: emptyWork(),
  community: emptyCommunity(),
  credentials: emptyCredentials(),
  names: new Map([[SENDER, { name: "Amina Tariq", username: "amina" }]]),
  ...f,
});

describe("grouped chat Web Push without bell notifications (UX-081 / Part 5)", () => {
  it("requests message excerpt and sender card in want()", () => {
    const w = emptyWants();
    want({ type: "message.sent", payload: { message_id: MSG, thread_id: THREAD, sender_id: SENDER, recipient_ids: [SENDER, RECIP_1] } }, w);
    expect([...w.messages]).toEqual([MSG]);
    expect([...w.cards]).toEqual([SENDER]);
  });

  it("DM: builds grouped push payload with sender title, excerpt body, thread tag, and zero bell notices", () => {
    const ops = build(
      { type: "message.sent", payload: { message_id: MSG, thread_id: THREAD, sender_id: SENDER, recipient_ids: [SENDER, RECIP_1, RECIP_1] } },
      makeFacts(),
    );
    expect(ops.filter((o) => o.op === "notify" || o.op === "chat")).toEqual([]);
    expect(ops).toEqual([
      {
        op: "push",
        user: RECIP_1,
        actor: SENDER,
        category: "messages",
        type: "chat_message",
        threadId: THREAD,
        title: "Amina Tariq",
        body: "See you at the lab at 5pm",
        url: `/chat/${THREAD}`,
        tag: `thread:${THREAD}`,
      },
    ]);
  });

  it("message request: titles 'Message request from <sender>' with excerpt or fallback body, no bell notices", () => {
    const withExcerpt = build(
      { type: "message.sent", payload: { message_id: MSG, thread_id: THREAD, sender_id: SENDER, recipient_ids: [RECIP_1], request: true } },
      makeFacts(),
    );
    expect(withExcerpt.filter((o) => o.op === "notify" || o.op === "chat")).toEqual([]);
    expect(withExcerpt).toEqual([
      {
        op: "push",
        user: RECIP_1,
        actor: SENDER,
        category: "messages",
        type: "chat_message",
        threadId: THREAD,
        title: "Message request from Amina Tariq",
        body: "See you at the lab at 5pm",
        url: `/chat/${THREAD}`,
        tag: `thread:${THREAD}`,
      },
    ]);

    const withoutExcerpt = build(
      { type: "message.sent", payload: { message_id: MSG, thread_id: THREAD, sender_id: SENDER, recipient_ids: [RECIP_1], request: true } },
      makeFacts({ messages: new Map() }),
    );
    expect(withoutExcerpt).toHaveLength(1);
    expect(withoutExcerpt[0]).toMatchObject({
      op: "push",
      title: "Message request from Amina Tariq",
      body: "Wants to send you a message",
      tag: `thread:${THREAD}`,
      url: `/chat/${THREAD}`,
    });
  });

  it("event, society, and venture chats: titles with group name and prefixes body with '<sender>: <excerpt>'", () => {
    const eventOps = build(
      {
        type: "message.sent",
        payload: {
          message_id: MSG,
          thread_id: THREAD,
          sender_id: SENDER,
          recipient_ids: [RECIP_1, RECIP_2],
          thread_type: "event",
          thread_title: "Robotics Build Night",
        },
      },
      makeFacts(),
    );
    expect(eventOps.filter((o) => o.op === "notify" || o.op === "chat")).toEqual([]);
    expect(eventOps).toHaveLength(2);
    expect(eventOps[0]).toMatchObject({
      op: "push",
      user: RECIP_1,
      title: "Robotics Build Night",
      body: "Amina Tariq: See you at the lab at 5pm",
      url: `/chat/${THREAD}`,
      tag: `thread:${THREAD}`,
    });

    const societyOps = build(
      {
        type: "message.sent",
        payload: {
          message_id: MSG,
          thread_id: THREAD,
          sender_id: SENDER,
          recipient_ids: [RECIP_1],
          thread_type: "society",
          thread_title: "ACM NUST",
        },
      },
      makeFacts(),
    );
    expect(societyOps.filter((o) => o.op === "notify" || o.op === "chat")).toEqual([]);
    expect(societyOps[0]).toMatchObject({
      op: "push",
      title: "ACM NUST",
      body: "Amina Tariq: See you at the lab at 5pm",
      tag: `thread:${THREAD}`,
    });

    const work = { ...emptyWork(), ventures: new Map([[VENTURE, { title: "Plover Map", ownerId: SENDER, memberIds: [SENDER, RECIP_1] }]]) };
    const ventureOps = build(
      { type: "message.sent", payload: { message_id: MSG, thread_id: THREAD, sender_id: SENDER, recipient_ids: [RECIP_1] } },
      makeFacts({
        messages: new Map([[MSG, { threadId: THREAD, excerpt: "Shipped v1", ventureId: VENTURE }]]),
        work,
      }),
    );
    expect(ventureOps.filter((o) => o.op === "notify" || o.op === "chat")).toEqual([]);
    expect(ventureOps[0]).toMatchObject({
      op: "push",
      title: "Plover Map",
      body: "Amina Tariq: Shipped v1",
      tag: `thread:${THREAD}`,
    });
  });

  it("encrypts thread:<id> tag in Web Push payload and sets RFC 8030 Topic header", async () => {
    const vapid = await makeVapid();
    const device = await makeDevice("chat");
    const push = fakePushService(vapid, [device]);
    const message = { title: "Amina Tariq", body: "Hello!", url: `/chat/${THREAD}`, tag: `thread:${THREAD}` };
    const topic = topicFor("chat_message", THREAD);
    const req = await pushRequest({ endpoint: device.endpoint, p256dh: device.p256dh, auth: device.authB64 }, vapid.keys, message, { topic });
    const res = await push.impl(req.url, req.init);
    expect(res.status).toBe(201);
    expect(push.delivered[0]!.message).toEqual(message);
    expect(push.delivered[0]!.headers["topic"]).toBe(topic);
  });
});
