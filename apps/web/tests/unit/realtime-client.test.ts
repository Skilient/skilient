// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

class FakeSocket {
  static OPEN = 1;
  static all: FakeSocket[] = [];
  readyState = 0;
  sent: Record<string, unknown>[] = [];
  onopen: (() => void) | null = null;
  onmessage: ((e: { data: string }) => void) | null = null;
  onclose: (() => void) | null = null;
  onerror: (() => void) | null = null;
  constructor(readonly url: string) {
    FakeSocket.all.push(this);
  }
  send(frame: string) {
    this.sent.push(JSON.parse(frame) as Record<string, unknown>);
  }
  close() {
    this.readyState = 3;
    this.onclose?.();
  }
  /** The server accepts the connection and the token. */
  accept() {
    this.readyState = 1;
    this.onopen?.();
    this.onmessage?.({ data: JSON.stringify({ type: "ready" }) });
  }
}

const fetchMock = vi.fn();
const reply = (status = 200) => new Response(JSON.stringify({ token: "t" }), { status });
const topics = (s: FakeSocket) => s.sent.filter((f) => f["type"] === "subscribe").map((f) => f["topic"]);

describe("one realtime socket per tab (decisions 2026-12-30)", () => {
  let subscribe: typeof import("@/lib/realtime/client").subscribe;
  const stops: (() => void)[] = [];
  const listen = (topic: string) => stops.push(subscribe(topic, () => undefined));

  beforeEach(async () => {
    vi.useFakeTimers();
    vi.stubEnv("NEXT_PUBLIC_REALTIME_URL", "https://rt.example");
    vi.stubGlobal("WebSocket", FakeSocket);
    vi.stubGlobal("fetch", fetchMock.mockReset().mockImplementation(async () => reply()));
    FakeSocket.all = [];
    vi.resetModules();
    ({ subscribe } = await import("@/lib/realtime/client"));
  });
  afterEach(() => {
    for (const stop of stops.splice(0)) stop();
    vi.useRealTimers();
    vi.unstubAllGlobals();
    vi.unstubAllEnvs();
  });
  const settle = (ms = 0) => vi.advanceTimersByTimeAsync(ms);

  it("parts of a page that subscribe together share one socket, and each topic is asked for once", async () => {
    listen("user:me");
    listen("feed:uni");
    listen("user:me");
    await settle();
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(FakeSocket.all).toHaveLength(1);
    FakeSocket.all[0]!.accept();
    expect(topics(FakeSocket.all[0]!)).toEqual(["user:me", "feed:uni"]);
  });

  it("opens a new socket after the first one drops", async () => {
    listen("user:me");
    await settle();
    FakeSocket.all[0]!.accept();
    FakeSocket.all[0]!.close();
    await settle(1_000);
    expect(FakeSocket.all).toHaveLength(2);
  });

  it("tries again when the token request fails", async () => {
    fetchMock.mockRejectedValueOnce(new TypeError("offline")).mockResolvedValueOnce(reply(503));
    listen("user:me");
    listen("feed:uni");
    await settle();
    expect(FakeSocket.all).toHaveLength(0);
    await settle(3_000);
    expect(fetchMock).toHaveBeenCalledTimes(3);
    expect(FakeSocket.all).toHaveLength(1);
  });

  it("does not keep asking when signed out", async () => {
    fetchMock.mockImplementation(async () => reply(401));
    listen("user:me");
    await settle(60_000);
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(FakeSocket.all).toHaveLength(0);
  });

  it("still connects when everyone left and someone new came while the token was on its way", async () => {
    listen("user:me");
    stops.splice(0).forEach((stop) => stop());
    listen("thread:1");
    await settle();
    expect(FakeSocket.all).toHaveLength(1);
    FakeSocket.all[0]!.accept();
    expect(topics(FakeSocket.all[0]!)).toEqual(["thread:1"]);
  });
});
