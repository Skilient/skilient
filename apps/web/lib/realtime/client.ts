"use client";

/**
 * One realtime socket per visible tab (prd.md "Realtime"; decision 4 of 2026-11-22), replacing Supabase
 * Realtime (W13). The socket authenticates with the access token from /api/session/token, subscribes to the
 * topics the page asks for (`user:`, `thread:`, `feed:`, `event:`; realtime checks each with its owner), and
 * closes 60 seconds after the tab is hidden; it reconnects with backoff and resubscribes. Address:
 * NEXT_PUBLIC_REALTIME_URL (its `/realtime` path).
 */
export interface RealtimeMessage {
  topic: string;
  event: string;
  payload: Record<string, unknown>;
  id: string;
}

type Handler = (message: RealtimeMessage) => void;

const HIDDEN_CLOSE_MS = 60_000;
const handlers = new Map<string, Set<Handler>>();
let ws: WebSocket | null = null;
let ready = false;
let retries = 0;
let hiddenTimer: ReturnType<typeof setTimeout> | null = null;
let reconnectTimer: ReturnType<typeof setTimeout> | null = null;
let listening = false;

function socketUrl(): string | null {
  const base = process.env.NEXT_PUBLIC_REALTIME_URL;
  if (!base) return null;
  return `${base.replace(/\/$/, "").replace(/^http/, "ws")}/realtime`;
}

async function token(): Promise<string | null> {
  try {
    const res = await fetch("/api/session/token", { cache: "no-store", credentials: "same-origin" });
    if (!res.ok) return null;
    return ((await res.json()) as { token: string | null }).token;
  } catch {
    return null;
  }
}

function send(frame: Record<string, unknown>) {
  if (ws && ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify(frame));
}

function schedule() {
  if (reconnectTimer || handlers.size === 0 || document.visibilityState === "hidden") return;
  const delay = Math.min(30_000, 500 * 2 ** retries) * (0.5 + Math.random() / 2);
  retries++;
  reconnectTimer = setTimeout(() => {
    reconnectTimer = null;
    void connect();
  }, delay);
}

async function connect() {
  const url = socketUrl();
  if (!url || ws || handlers.size === 0) return;
  const t = await token();
  if (!t || handlers.size === 0) return;
  const socket = new WebSocket(url);
  ws = socket;
  ready = false;
  socket.onopen = () => socket.send(JSON.stringify({ type: "auth", token: t }));
  socket.onmessage = (e) => {
    let frame: { type?: string } & Partial<RealtimeMessage>;
    try {
      frame = JSON.parse(String(e.data));
    } catch {
      return;
    }
    if (frame.type === "ready") {
      ready = true;
      retries = 0;
      for (const topic of handlers.keys()) send({ type: "subscribe", topic });
    } else if (frame.type === "message" && frame.topic) {
      for (const h of handlers.get(frame.topic) ?? []) h(frame as RealtimeMessage);
    } else if (frame.type === "subscribed" && frame.topic) {
      // Live from here on: a page may catch up on what happened while it was subscribing.
      for (const h of handlers.get(frame.topic) ?? []) h({ topic: frame.topic, event: "subscribed", payload: {}, id: "" });
    }
  };
  socket.onclose = () => {
    if (ws === socket) ws = null;
    ready = false;
    schedule();
  };
  socket.onerror = () => socket.close();
}

function onVisibility() {
  if (document.visibilityState === "hidden") {
    hiddenTimer ??= setTimeout(() => {
      hiddenTimer = null;
      ws?.close(1000, "hidden");
      ws = null;
    }, HIDDEN_CLOSE_MS);
  } else {
    if (hiddenTimer) clearTimeout(hiddenTimer);
    hiddenTimer = null;
    void connect();
  }
}

/** A page-to-page ping on a thread this tab listens to (the typing indicator); the hub drops it otherwise and limits it to once a second. */
export function signal(topic: string, event: "typing"): void {
  if (ready) send({ type: "signal", topic, event });
}

/** Listens to one topic; returns the function that stops listening. */
export function subscribe(topic: string, handler: Handler): () => void {
  if (typeof window === "undefined") return () => {};
  if (!listening) {
    document.addEventListener("visibilitychange", onVisibility);
    listening = true;
  }
  let set = handlers.get(topic);
  const fresh = !set;
  if (!set) handlers.set(topic, (set = new Set()));
  set.add(handler);
  if (fresh && ready) send({ type: "subscribe", topic });
  void connect();
  return () => {
    const s = handlers.get(topic);
    s?.delete(handler);
    if (s && s.size === 0) {
      handlers.delete(topic);
      send({ type: "unsubscribe", topic });
    }
    if (handlers.size === 0) {
      ws?.close(1000, "idle");
      ws = null;
    }
  };
}
