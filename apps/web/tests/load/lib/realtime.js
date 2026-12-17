/**
 * Native `services/realtime` WebSocket client for k6 (`k6/ws`).
 *
 * Protocol (services/realtime/src/hub.ts):
 *   Endpoint: `ws(s)://<REALTIME_URL>/realtime`
 *   1. Client -> `{"type":"auth","token":"<ed25519-jwt>"}`
 *      Server -> `{"type":"ready"}` (or closes 4401)
 *   2. Client -> `{"type":"subscribe","topic":"thread:<threadId>"}`
 *      Client -> `{"type":"subscribe","topic":"user:<userId>"}`  (multiplexed on ONE socket)
 *      Server -> `{"type":"subscribed","topic":"..."}` (or `{"type":"refused","topic":"...","reason":"..."}`)
 *   3. Server -> `{"type":"message","topic":"thread:<id>","event":"message.sent","payload":{...},"id":"..."}`
 *      Server -> `{"type":"message","topic":"user:<id>","event":"badge","payload":{"key":"notifications"|"chat","count":...},"id":"..."}`
 */
import ws from "k6/ws";
import { check } from "k6";

export const REALTIME_URL = (__ENV.REALTIME_URL || "http://skilprev-load-rt:8081").replace(/\/$/, "");

/** Normalizes an http(s)/ws(s) base URL to the exact `/realtime` WebSocket endpoint. */
export function realtimeWsUrl(rawUrl = REALTIME_URL) {
  const base = String(rawUrl || "").trim().replace(/\/+$/, "");
  const wsBase = base.replace(/^https:\/\//i, "wss://").replace(/^http:\/\//i, "ws://");
  return wsBase.endsWith("/realtime") ? wsBase : `${wsBase}/realtime`;
}

/**
 * Opens ONE multiplexed WebSocket for `recipient` (`thread:<threadId>` + `user:<recipient.userId>`),
 * performs the `auth` -> `ready` -> `subscribe` handshake, drives the DM sends and optional comment
 * notification through caller callbacks, measures `chat_delivered` and `badge_update` latencies,
 * and always closes the socket cleanly (zero hung handles).
 *
 * @param {object} opts
 * @param {{ userId: string, token: string }} opts.recipient
 * @param {string} opts.threadId
 * @param {string[]} opts.chatMarkers        Unique message bodies to send via `onSendMessage(marker)`
 * @param {(marker: string) => { ok: boolean, messageId?: string }} opts.onSendMessage
 * @param {(() => { ok: boolean }) | null} [opts.onTriggerBadge] Optional comment/action triggering `user:<id>` notification badge
 * @param {number} [opts.messageSpacingMs=2500]
 * @param {number} [opts.connectTimeoutMs=10000]
 * @param {number} [opts.deliveryTimeoutMs=5000]
 * @param {number} [opts.overallTimeoutMs=30000]
 * @returns {{
 *   connected: boolean,
 *   ready: boolean,
 *   subscribedAll: boolean,
 *   chatLatencies: number[],
 *   chatMisses: number,
 *   badgeLatency: number | null,
 *   badgeTimedOut: boolean,
 *   refused: string[],
 *   error: string | null,
 * }}
 */
export function runRealtimeSession({
  recipient,
  threadId,
  chatMarkers = [],
  onSendMessage,
  onTriggerBadge = null,
  messageSpacingMs = 2500,
  connectTimeoutMs = 10000,
  deliveryTimeoutMs = 5000,
  overallTimeoutMs = 30000,
}) {
  const url = realtimeWsUrl();
  const threadTopic = `thread:${threadId}`;
  const userTopic = `user:${recipient.userId}`;
  const requiredTopics = [threadTopic, userTopic];

  const result = {
    connected: false,
    ready: false,
    subscribedAll: false,
    chatLatencies: [],
    chatMisses: 0,
    badgeLatency: null,
    badgeTimedOut: false,
    refused: [],
    error: null,
  };

  const subscribed = new Set();
  let closed = false;
  let started = false;
  let chatIndex = 0;
  let pendingChat = null; // { marker, messageId, sentAt, seq }
  let pendingBadge = null; // { key, sentAt, seq }
  let fallbackChatBadgeLatency = null;
  let stepSeq = 0;

  const wsRes = ws.connect(url, { tags: { name: "realtime.ws", kind: "ws" } }, (socket) => {
    const safeClose = (reason) => {
      if (closed) return;
      closed = true;
      if (reason && !result.error) result.error = reason;
      try {
        socket.close();
      } catch {
        // already closed
      }
    };

    const sendFrame = (frame) => {
      if (closed) return;
      socket.send(JSON.stringify(frame));
    };

    const finishOrBadge = () => {
      if (closed) return;
      if (!onTriggerBadge) {
        if (fallbackChatBadgeLatency !== null) {
          result.badgeLatency = fallbackChatBadgeLatency;
        }
        safeClose();
        return;
      }

      const seq = ++stepSeq;
      const sentAt = Date.now();
      pendingBadge = { key: "notifications", sentAt, seq };

      socket.setTimeout(() => {
        if (!closed && pendingBadge && pendingBadge.seq === seq) {
          pendingBadge = null;
          result.badgeTimedOut = true;
          safeClose("badge_timeout");
        }
      }, deliveryTimeoutMs);

      const trigger = onTriggerBadge();
      if (!trigger || !trigger.ok) {
        pendingBadge = null;
        safeClose("badge_trigger_failed");
      }
    };

    const sendNextChat = () => {
      if (closed) return;
      if (chatIndex >= chatMarkers.length) {
        finishOrBadge();
        return;
      }

      const marker = chatMarkers[chatIndex++];
      const seq = ++stepSeq;
      const sentAt = Date.now();
      pendingChat = { marker, messageId: "", sentAt, seq };

      socket.setTimeout(() => {
        if (!closed && pendingChat && pendingChat.seq === seq) {
          pendingChat = null;
          result.chatMisses += 1;
          sendNextChat();
        }
      }, deliveryTimeoutMs);

      const sent = onSendMessage(marker);
      if (pendingChat && pendingChat.seq === seq) {
        if (!sent || !sent.ok) {
          pendingChat = null;
          result.chatMisses += 1;
          socket.setTimeout(sendNextChat, 250);
          return;
        }
        if (sent.messageId) pendingChat.messageId = sent.messageId;
      }
    };

    // Hard ceiling so a stalled server or dropped frame can never hang a VU.
    socket.setTimeout(() => {
      if (!closed) safeClose("overall_timeout");
    }, overallTimeoutMs);

    // Handshake ceiling: auth + both topic subscriptions must complete promptly.
    socket.setTimeout(() => {
      if (!closed && !result.subscribedAll) safeClose("handshake_timeout");
    }, connectTimeoutMs);

    socket.on("open", () => {
      result.connected = true;
      sendFrame({ type: "auth", token: recipient.token });
    });

    socket.on("message", (raw) => {
      let frame;
      try {
        frame = JSON.parse(raw);
      } catch {
        return;
      }
      if (!frame || typeof frame !== "object") return;

      if (frame.type === "ready") {
        result.ready = true;
        // Multiplex BOTH thread:<id> and user:<id> on this single socket.
        for (const topic of requiredTopics) {
          sendFrame({ type: "subscribe", topic });
        }
        return;
      }

      if (frame.type === "subscribed" && typeof frame.topic === "string") {
        subscribed.add(frame.topic);
        if (!started && requiredTopics.every((t) => subscribed.has(t))) {
          result.subscribedAll = true;
          started = true;
          sendNextChat();
        }
        return;
      }

      if (frame.type === "refused") {
        result.refused.push(`${frame.topic || "unknown"}:${frame.reason || "refused"}`);
        safeClose("topic_refused");
        return;
      }

      if (frame.type === "message") {
        const payload = frame.payload || {};

        // 1. Incoming chat message on thread:<threadId>
        if (frame.topic === threadTopic && frame.event === "message.sent" && pendingChat) {
          const bodyMatches = payload.body === pendingChat.marker;
          const idMatches = Boolean(pendingChat.messageId) && payload.id === pendingChat.messageId;
          if (bodyMatches || idMatches) {
            result.chatLatencies.push(Math.max(0, Date.now() - pendingChat.sentAt));
            pendingChat = null;
            if (chatIndex < chatMarkers.length) {
              const jitter = Math.floor(Math.random() * Math.max(1, Math.floor(messageSpacingMs * 0.4)));
              socket.setTimeout(sendNextChat, messageSpacingMs + jitter);
            } else {
              socket.setTimeout(finishOrBadge, 300);
            }
          }
          return;
        }

        // 2. Incoming badge update on user:<userId>
        if (frame.topic === userTopic && frame.event === "badge") {
          if (pendingBadge && payload.key === pendingBadge.key) {
            result.badgeLatency = Math.max(0, Date.now() - pendingBadge.sentAt);
            pendingBadge = null;
            safeClose();
            return;
          }
          if (!onTriggerBadge && pendingChat && payload.key === "chat" && fallbackChatBadgeLatency === null) {
            fallbackChatBadgeLatency = Math.max(0, Date.now() - pendingChat.sentAt);
          }
        }
      }
    });

    socket.on("error", (err) => {
      safeClose(err && err.error ? String(err.error()) : "ws_error");
    });

    socket.on("close", () => {
      closed = true;
    });
  });

  const upgraded = check(wsRes, { "realtime ws upgrade 101": (r) => Boolean(r && r.status === 101) });
  if (!upgraded) {
    const status = wsRes ? wsRes.status : "none";
    const err = wsRes && wsRes.error ? wsRes.error : result.error || "";
    const body = wsRes && typeof wsRes.body === "string" ? wsRes.body.slice(0, 160) : "";
    console.warn(`realtime ws upgrade failed: url=${url} status=${status} err=${err} body=${body}`);
  }
  return result;
}
