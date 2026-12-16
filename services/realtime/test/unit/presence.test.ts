/**
 * Live presence on the realtime hub (Part 5: DM & Chat Overhaul):
 * - authenticated sockets mark a user online and record last_active_at
 * - multiple sockets for the same user keep them online until the last socket closes
 * - disconnecting records an ISO last_active_at timestamp
 * - presence_opt_out hides online status and last_active_at (returns { online: false, last_active_at: null })
 */
import http from "node:http";
import type { AddressInfo } from "node:net";
import type { User, UserTokenVerifier } from "@skilient/platform";
import type postgres from "postgres";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { WebSocket } from "ws";
import { createHub, type Hub } from "../../src/hub";

const ALICE = "11111111-1111-4111-8111-111111111111";
const BOB = "22222222-2222-4222-8222-222222222222";
const CAROL = "33333333-3333-4333-8333-333333333333";

let hub: Hub;
let server: http.Server;
let url: string;

const users: UserTokenVerifier = {
  async verify(token) {
    const id = token === "alice" ? ALICE : token === "bob" ? BOB : token === "carol" ? CAROL : null;
    return id ? ({ id, aal: "aal1" } as User) : null;
  },
};

beforeEach(async () => {
  const sql = {
    async listen() {
      return { unlisten: async () => {} };
    },
  } as unknown as postgres.Sql;
  hub = createHub({
    sql,
    users,
    canListenThread: async () => false,
    canListenFeed: async () => false,
    canListenEvent: async () => false,
    authTimeoutMs: 500,
  });
  await hub.start();
  server = http.createServer();
  server.on("upgrade", (req, socket, head) => hub.handleUpgrade(req, socket, head));
  await new Promise<void>((r) => server.listen(0, "127.0.0.1", () => r()));
  url = `ws://127.0.0.1:${(server.address() as AddressInfo).port}/realtime`;
});

afterEach(async () => {
  await hub.close();
  await new Promise<void>((r) => server.close(() => r()));
});

async function client(token: string) {
  const ws = new WebSocket(url);
  const frames: Record<string, unknown>[] = [];
  let closed: number | null = null;
  ws.on("message", (raw) => frames.push(JSON.parse(String(raw)) as Record<string, unknown>));
  ws.on("close", (code) => (closed = code));
  await new Promise<void>((r) => ws.once("open", () => r()));
  const wait = async (pred: () => boolean) => {
    for (let i = 0; i < 100 && !pred(); i++) await new Promise((r) => setTimeout(r, 10));
  };
  ws.send(JSON.stringify({ type: "auth", token }));
  await wait(() => frames.some((f) => f["type"] === "ready") || closed !== null);
  return {
    ws,
    frames,
    closed: () => closed,
    wait,
    async presence(userIds: string[]) {
      const before = frames.filter((f) => f["type"] === "presence").length;
      ws.send(JSON.stringify({ type: "presence", user_ids: userIds }));
      await wait(() => frames.filter((f) => f["type"] === "presence").length > before);
      const reply = frames.filter((f) => f["type"] === "presence").at(-1)!;
      return reply["users"] as Record<string, { online: boolean; last_active_at: string | null }>;
    },
    async close() {
      ws.close();
      await wait(() => closed !== null);
      await new Promise((r) => setTimeout(r, 20));
    },
  };
}

describe("realtime live presence", () => {
  it("tracks online/offline transitions across multiple sockets and records last_active_at on disconnect", async () => {
    const a = await client("alice");
    const b1 = await client("bob");
    const b2 = await client("bob");

    // Bob is online, Carol has never connected.
    const initial = await a.presence([BOB, CAROL]);
    expect(initial[BOB]!.online).toBe(true);
    expect(typeof initial[BOB]!.last_active_at).toBe("string");
    expect(initial[CAROL]).toEqual({ online: false, last_active_at: null });

    // Closing one of Bob's two tabs keeps Bob online.
    await b1.close();
    const stillOnline = await a.presence([BOB]);
    expect(stillOnline[BOB]!.online).toBe(true);

    // Closing Bob's last tab marks Bob offline with an ISO last_active_at timestamp.
    await b2.close();
    const offline = await a.presence([BOB]);
    expect(offline[BOB]!.online).toBe(false);
    expect(offline[BOB]!.last_active_at).toMatch(/^\d{4}-\d{2}-\d{2}T/);
  });

  it("hides online status and last_active_at when presence_opt_out is enabled, and restores it when disabled", async () => {
    const a = await client("alice");
    const b = await client("bob");

    expect((await a.presence([BOB]))[BOB]!.online).toBe(true);

    // Opt out: appears offline with null last_active_at even while connected or after disconnect.
    b.ws.send(JSON.stringify({ type: "presence_opt_out", hidden: true }));
    await new Promise((r) => setTimeout(r, 20));
    expect((await a.presence([BOB]))[BOB]).toEqual({ online: false, last_active_at: null });

    // Opt back in: immediately visible online again.
    b.ws.send(JSON.stringify({ type: "presence_opt_out", hidden: false }));
    await new Promise((r) => setTimeout(r, 20));
    const restored = await a.presence([BOB]);
    expect(restored[BOB]!.online).toBe(true);
    expect(restored[BOB]!.last_active_at).not.toBeNull();

    // Opt out again and disconnect: stays hidden with null last_active_at.
    b.ws.send(JSON.stringify({ type: "presence_opt_out", hidden: true }));
    await new Promise((r) => setTimeout(r, 20));
    await b.close();
    expect((await a.presence([BOB]))[BOB]).toEqual({ online: false, last_active_at: null });
  });
});
