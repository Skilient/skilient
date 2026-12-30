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
export interface PresenceEntry {
  online: boolean;
  last_active_at: string | null;
}
type PresenceHandler = (users: Record<string, PresenceEntry>) => void;

const HIDDEN_CLOSE_MS = 60_000;
const handlers = new Map<string, Set<Handler>>();
const presenceHandlers = new Set<PresenceHandler>();
let presenceOptOut = false;
let ws: WebSocket | null = null;
let ready = false;
let connecting = false;
let retries = 0;
let hiddenTimer: ReturnType<typeof setTimeout> | null = null;
let reconnectTimer: ReturnType<typeof setTimeout> | null = null;
let listening = false;

function socketUrl(): string | null {
  const base = process.env.NEXT_PUBLIC_REALTIME_URL;
  if (!base) return null;
  return `${base.replace(/\/$/, "").replace(/^http/, "ws")}/realtime`;
}

/** The access token: null when signed out, undefined when the request itself failed (worth another try). */
async function token(): Promise<string | null | undefined> {
  try {
    const res = await fetch("/api/session/token", { cache: "no-store", credentials: "same-origin", signal: AbortSignal.timeout(10_000) });
    if (!res.ok) return res.status >= 500 ? undefined : null;
    return ((await res.json()) as { token: string | null }).token;
  } catch {
    return undefined;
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
  // Several parts of a page subscribe as it loads. They share the attempt under way: without this each one, finding no
  // socket while the token was on its way, opened its own.
  if (!url || ws || connecting || handlers.size === 0) return;
  connecting = true;
  const t = await token();
  connecting = false;
  if (t === undefined) schedule();
  if (!t || handlers.size === 0) return;
  const socket = new WebSocket(url);
  ws = socket;
  ready = false;
  socket.onopen = () => socket.send(JSON.stringify({ type: "auth", token: t }));
  socket.onmessage = (e) => {
    let frame: { type?: string; users?: Record<string, PresenceEntry> } & Partial<RealtimeMessage>;
    try {
      frame = JSON.parse(String(e.data));
    } catch {
      return;
    }
    if (frame.type === "ready") {
      ready = true;
      retries = 0;
      if (presenceOptOut) send({ type: "presence_opt_out", hidden: true });
      for (const topic of handlers.keys()) send({ type: "subscribe", topic });
    } else if (frame.type === "presence" && frame.users) {
      for (const h of presenceHandlers) h(frame.users);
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

/** Requests live online / last-active presence for up to 50 user ids (part 5). */
export function requestPresence(userIds: string[]): void {
  if (ready && userIds.length) send({ type: "presence", user_ids: userIds.slice(0, 50) });
}

/** Tells realtime whether this user hides their online / last-active presence (part 5). */
export function setPresenceOptOut(hidden: boolean): void {
  presenceOptOut = hidden;
  if (ready) send({ type: "presence_opt_out", hidden });
}

/** Subscribes to presence lookup responses from the realtime hub. */
export function subscribePresence(handler: PresenceHandler): () => void {
  presenceHandlers.add(handler);
  return () => {
    presenceHandlers.delete(handler);
  };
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
