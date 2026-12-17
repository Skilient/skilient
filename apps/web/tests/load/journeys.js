/**
 * W15 Azure Load Testing k6 suite (docs/azure/prd.md, PRD 10 "Load test before launch").
 *
 * Modes (`LOAD_MODE`):
 *   - `api` (default, in-VNet Container Apps job, `LOAD_VITALS_VUS=0`):
 *       Exercises ConnectRPC services over HTTP/1.1 JSON (`CORE_URL`) and native WebSockets (`REALTIME_URL`)
 *       with the 4-scenario traffic mix:
 *         browse  51.7%  people.GetShell, content.FeedPage (first + next pages), RecordViews,
 *                        SurveyForPosts + AnswerSurvey, market Openings, credentials.MyRecord,
 *                        ranking.MyScore, profile/venture reads, notifications, 2% real identity.SignInPassword
 *         social  20.0%  DM page + multiplexed WebSocket (thread:<id> + user:<id>) for SendMessage
 *                        delivery (`chat_delivered`) and AddComment notification badge (`badge_update`)
 *         search  13.3%  Explore + SearchPeople, SearchVentures, SearchChats, ListIdeas (`search_results`)
 *         events  15.0%  25-seat race registration (`event_registered`), ticket read, officer CheckInScan
 *                        (`event_checked_in`), 10% double-scan refusal (`double_checkin`)
 *       `teardown()` audits every race event via `community.EventManage` to assert `oversold == 0`.
 *   - `vitals` (external Chromium pass against `APP_URL`, optional Cloudflare Access service token):
 *       Signs in via `${APP_URL}/signin` (obtaining the real HttpOnly identity session cookie),
 *       measures LCP/INP/CLS on `/feed`, `/openings`, `/me/record`, `/events/<id>` under Lighthouse
 *       mobile throttling, and fetches `POST /api/record/pdf` (`pdf_ready`).
 *   - `all`: runs both API scenarios and browser `vitals`.
 *
 * Load profiles (`LOAD_PROFILE`):
 *   smoke (10 VUs) | beta (30 VUs) | launch (100 VUs) | busy (300 VUs) | stress-1k (1000 VUs)
 *   Overridable with LOAD_PEAK_VUS, LOAD_SCALE, LOAD_RAMP, LOAD_HOLD, LOAD_RAMP_DOWN.
 *
 * Threshold profiles (`LOAD_THRESHOLDS`):
 *   prd (default, PRD 10 launch gates) | strict (W15 Azure server p95 budgets) | none
 */
import { browser } from "k6/browser";
import { SharedArray } from "k6/data";
import exec from "k6/execution";
import { check, fail, sleep } from "k6";
import { Counter, Trend } from "k6/metrics";
import {
  APP_URL,
  AUTH_MODE,
  PASSWORD,
  exerciseSignIn,
  jsonBody,
  page,
  resolveSession,
  rpc,
  wrappedJson,
} from "./lib/api.js";
import { runRealtimeSession } from "./lib/realtime.js";
import { thresholdsFor } from "./lib/thresholds.js";
import { partnerOf, userEmail, username } from "./lib/users.js";

// ---------------------------------------------------------------------------
// Fixtures (SharedArray keeps memory flat across up to 1,000 VUs)
// ---------------------------------------------------------------------------

const FIXTURES_PATH = __ENV.LOAD_FIXTURES || __ENV.FIXTURES_PATH || "/tmp/fixtures.json";

let rawFixturesCache = null;
function loadRawFixtures() {
  if (!rawFixturesCache) {
    rawFixturesCache = JSON.parse(open(FIXTURES_PATH));
  }
  return rawFixturesCache;
}

const META_BOX = new SharedArray("load_meta", () => {
  const f = loadRawFixtures();
  return [
    {
      domain: f.domain || "nutech.edu.pk",
      universityId: f.universityId || "",
      universityName: f.universityName || "",
      users: Number(f.users || (f.students ? f.students.length : 0)),
      authMode: f.authMode || "signin",
      societies: f.societies || [],
      searchTerms:
        Array.isArray(f.searchTerms) && f.searchTerms.length
          ? f.searchTerms
          : ["load_000", "Timetable", "Campus", "Computer Science", "Study group", "shuttle"],
    },
  ];
});
const STUDENTS = new SharedArray("load_students", () => loadRawFixtures().students || []);
const OFFICERS = new SharedArray("load_officers", () => loadRawFixtures().officers || []);
const CHAT_PAIRS = new SharedArray("load_chat_pairs", () => loadRawFixtures().chatPairs || []);
const RACE_EVENTS = new SharedArray("load_race_events", () => {
  const f = loadRawFixtures();
  return f.raceEvents && f.raceEvents.length ? f.raceEvents : f.events || [];
});
const EVENTS = new SharedArray("load_events", () => loadRawFixtures().events || []);
const VENTURES = new SharedArray("load_ventures", () => loadRawFixtures().ventures || []);
const IDEAS = new SharedArray("load_ideas", () => loadRawFixtures().ideas || []);
rawFixturesCache = null;

const META = META_BOX[0];
const USERS = META.users || STUDENTS.length;

// ---------------------------------------------------------------------------
// Load profile, mode & scenario sizing
// ---------------------------------------------------------------------------

const LOAD_PROFILES = {
  smoke: { peakVus: 10, ramp: "30s", hold: "2m", rampDown: "15s" },
  beta: { peakVus: 30, ramp: "1m", hold: "10m", rampDown: "30s" },
  launch: { peakVus: 100, ramp: "2m", hold: "15m", rampDown: "1m" },
  busy: { peakVus: 300, ramp: "5m", hold: "30m", rampDown: "1m" },
  "busy-hour": { peakVus: 300, ramp: "5m", hold: "30m", rampDown: "1m" },
  "stress-1k": { peakVus: 1000, ramp: "5m", hold: "15m", rampDown: "1m" },
};

const LOAD_MODE = (__ENV.LOAD_MODE || "api").trim().toLowerCase();
const PROFILE_NAME = (__ENV.LOAD_PROFILE || "busy").trim().toLowerCase();
const PRESET = LOAD_PROFILES[PROFILE_NAME];
if (!PRESET) {
  throw new Error(`Unknown LOAD_PROFILE "${PROFILE_NAME}" (expected: smoke, beta, launch, busy, stress-1k)`);
}

const SCALE = Number(__ENV.LOAD_SCALE || "1");
const BASE_PEAK_VUS = __ENV.LOAD_PEAK_VUS ? Number(__ENV.LOAD_PEAK_VUS) : PRESET.peakVus;
const EFFECTIVE_PEAK_VUS = Math.max(4, Math.round(BASE_PEAK_VUS * SCALE));
const RAMP = __ENV.LOAD_RAMP || PRESET.ramp;
const HOLD = __ENV.LOAD_HOLD || PRESET.hold;
const RAMP_DOWN = __ENV.LOAD_RAMP_DOWN || PRESET.rampDown;

const DEFAULT_VITALS_VUS = LOAD_MODE === "api" ? "0" : "2";
const VITALS_VUS = Math.max(0, Number(__ENV.LOAD_VITALS_VUS !== undefined ? __ENV.LOAD_VITALS_VUS : DEFAULT_VITALS_VUS));
const THRESHOLDS_PROFILE = (__ENV.LOAD_THRESHOLDS || "prd").trim().toLowerCase();

// Exact traffic mix weights: browse 51.7%, social 20%, search 13.3%, events 15%.
const browseVus = Math.max(1, Math.round(EFFECTIVE_PEAK_VUS * 0.517));
const socialVus = Math.max(1, Math.round(EFFECTIVE_PEAK_VUS * 0.2));
const searchVus = Math.max(1, Math.round(EFFECTIVE_PEAK_VUS * 0.133));
const eventsVus = Math.max(1, EFFECTIVE_PEAK_VUS - browseVus - socialVus - searchVus);
const MIX = { browse: browseVus, social: socialVus, search: searchVus, events: eventsVus };
const TOTAL_API_VUS = browseVus + socialVus + searchVus + eventsVus;

// ---------------------------------------------------------------------------
// Custom k6 metrics
// ---------------------------------------------------------------------------

const feedFirstPage = new Trend("feed_first_page", true);
const feedNextPage = new Trend("feed_next_page", true);
const surveySaved = new Trend("survey_saved", true);
const chatDelivered = new Trend("chat_delivered", true);
const searchResults = new Trend("search_results", true);
const badgeUpdate = new Trend("badge_update", true);
const pdfReady = new Trend("pdf_ready", true);
const openingsReady = new Trend("openings_ready", true);
const recordReady = new Trend("record_ready", true);
const eventRegistered = new Trend("event_registered", true);
const eventCheckedIn = new Trend("event_checked_in", true);
const oversold = new Counter("oversold");
const doubleCheckin = new Counter("double_checkin");

const ramping = (name, vus) => ({
  executor: "ramping-vus",
  exec: name,
  startVUs: 0,
  stages: [
    { duration: RAMP, target: vus },
    { duration: HOLD, target: vus },
    { duration: RAMP_DOWN, target: 0 },
  ],
  gracefulRampDown: "30s",
});

const scenarios = {};
if (LOAD_MODE === "api" || LOAD_MODE === "all") {
  for (const [name, vus] of Object.entries(MIX)) {
    scenarios[name] = ramping(name, vus);
  }
}
if (LOAD_MODE === "vitals" || (LOAD_MODE === "all" && VITALS_VUS > 0) || (LOAD_MODE === "api" && VITALS_VUS > 0)) {
  const vus = Math.max(1, VITALS_VUS);
  scenarios.vitals = {
    executor: "constant-vus",
    exec: "vitals",
    vus,
    duration: __ENV.LOAD_VITALS_DURATION || HOLD,
    startTime: LOAD_MODE === "vitals" ? "0s" : RAMP,
    options: { browser: { type: "chromium" } },
  };
}

export const options = {
  setupTimeout: "5m",
  teardownTimeout: "5m",
  thresholds: thresholdsFor({
    profile: THRESHOLDS_PROFILE,
    vitals: Boolean(scenarios.vitals),
    mode: LOAD_MODE,
  }),
  summaryTrendStats: ["avg", "med", "p(75)", "p(95)", "p(99)", "max", "count"],
  scenarios,
};

// ---------------------------------------------------------------------------
// Per-VU session & fixture lookup helpers
// ---------------------------------------------------------------------------

const sessions = Object.create(null);

function studentRecord(n) {
  const idx = ((n - 1) % USERS + USERS) % USERS;
  const fromFixture = STUDENTS[idx];
  if (fromFixture) return fromFixture;
  const oneBased = idx + 1;
  return {
    index: oneBased,
    userId: "",
    email: userEmail(oneBased, META.domain),
    username: username(oneBased),
    handle: username(oneBased),
    samplePostId: null,
    accessToken: "",
  };
}

function asStudent(n) {
  const key = `s:${n}`;
  if (!sessions[key]) {
    sessions[key] = resolveSession(studentRecord(n));
  }
  return sessions[key];
}

function think(lo, hi) {
  sleep(lo + Math.random() * (hi - lo));
}

function delay(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function me() {
  return exec.vu.idInTest;
}

function findChatPair(idxA, idxB, userAId, userBId) {
  if (!CHAT_PAIRS.length) return null;
  const lo = Math.min(idxA, idxB);
  const direct = CHAT_PAIRS[(lo - 1) % CHAT_PAIRS.length];
  if (
    direct &&
    ((direct.userA === userAId && direct.userB === userBId) ||
      (direct.userA === userBId && direct.userB === userAId) ||
      (direct.indexA === idxA && direct.indexB === idxB) ||
      (direct.indexA === idxB && direct.indexB === idxA))
  ) {
    return direct;
  }
  return null;
}

function officerForEvent(data, event) {
  if (data && data.officersBySociety && event.societyId && data.officersBySociety[event.societyId]) {
    return data.officersBySociety[event.societyId];
  }
  if (data && Array.isArray(data.officersByIndex) && event.societyIndex !== undefined && data.officersByIndex[event.societyIndex]) {
    return data.officersByIndex[event.societyIndex];
  }
  return null;
}

// ---------------------------------------------------------------------------
// Setup: resolve society officer sessions (preminted or SignInPassword)
// ---------------------------------------------------------------------------

export function setup() {
  if (LOAD_MODE === "vitals") {
    return { officersBySociety: {}, officersByIndex: [] };
  }

  const officersBySociety = Object.create(null);
  const officersByIndex = [];

  for (let i = 0; i < OFFICERS.length; i++) {
    const off = OFFICERS[i];
    if (!off || !off.societyId) continue;
    // Prefer the non-president officer if present; fall back to whichever officer we see first.
    if (!officersBySociety[off.societyId] || off.role === "officer") {
      officersBySociety[off.societyId] = resolveSession(off);
    }
  }

  for (let s = 0; s < META.societies.length; s++) {
    const soc = META.societies[s];
    if (!officersBySociety[soc.id] && soc.officerEmail) {
      officersBySociety[soc.id] = resolveSession({
        userId: soc.officerId || "",
        email: soc.officerEmail,
        username: "",
        accessToken: "",
      });
    }
    officersByIndex[s] = officersBySociety[soc.id] || null;
  }

  return { officersBySociety, officersByIndex };
}

// ---------------------------------------------------------------------------
// Scenario 1: browse (51.7%)
// ---------------------------------------------------------------------------

export function browse() {
  const myIdx = me();
  const who = asStudent(myIdx);
  const iter = exec.scenario.iterationInTest;

  // 2% live identity.SignInPassword slice even in preminted mode (continuously exercises Argon2id + session issuance).
  if (AUTH_MODE !== "signin" && PASSWORD && iter % 50 === 0) {
    exerciseSignIn(who);
  }

  // 1. /feed first page: <= 3 parallel calls (people.GetShell + content.FeedPage + people.TodoCounts).
  const [feedRes] = page(who, "feed", [
    ["content", "FeedPage", { audience: "university", filter: "all", cursor: "", limit: 20, withCards: true }, { idempotency: false }],
    ["people", "TodoCounts", {}, { idempotency: false }],
  ]);
  if (feedRes && feedRes.status === 200) {
    feedFirstPage.add(feedRes.timings.duration);
  }

  const firstBody = jsonBody(feedRes);
  let nextCursor = firstBody.nextCursor || firstBody.next_cursor || "";
  let currentItems = Array.isArray(firstBody.items) ? firstBody.items : [];

  // 2. Feed paging (up to 2 pages), view tracking, and micro-survey saves.
  for (let p = 0; p < 2 && nextCursor; p++) {
    think(2, 5);
    const nextRes = rpc(
      who,
      "content",
      "FeedPage",
      { audience: "university", filter: "all", cursor: nextCursor, limit: 20, withCards: true },
      { idempotency: false },
    );
    if (nextRes.status === 200) {
      feedNextPage.add(nextRes.timings.duration);
    }
    const nextBody = jsonBody(nextRes);
    nextCursor = nextBody.nextCursor || nextBody.next_cursor || "";
    currentItems = Array.isArray(nextBody.items) ? nextBody.items : [];

    const postIds = currentItems.map((it) => it.postId || it.post_id).filter(Boolean);
    if (postIds.length > 0) {
      think(1, 2);
      const batchIds = postIds.slice(0, 6);
      rpc(who, "content", "RecordViews", { postIds: batchIds });
      const stripRes = rpc(who, "content", "SurveyForPosts", { postIds: batchIds });
      const entries = jsonBody(stripRes).entries || [];
      let answered = 0;
      for (let j = 0; j < entries.length && answered < 2; j++) {
        const entry = entries[j];
        const qId = Number(entry.questionId || entry.question_id || 0);
        const alreadyAnswered = Boolean(entry.answeredAt || entry.answered_at);
        const postId = entry.postId || entry.post_id;
        if (qId > 0 && !alreadyAnswered && postId) {
          const ansRes = rpc(who, "content", "AnswerSurvey", {
            postId,
            answer: Math.random() < 0.7,
            latencyMs: 900 + Math.floor(Math.random() * 2000),
          });
          if (ansRes.status === 200) {
            surveySaved.add(ansRes.timings.duration);
          }
          answered += 1;
        }
      }
    }
  }

  // 3. Openings overview + category.
  think(3, 6);
  page(
    who,
    "openings",
    [
      ["market", "OpeningsOverview", {}, { idempotency: false }],
      ["people", "LearnState", { tour: "student" }, { idempotency: false }],
    ],
    openingsReady,
  );

  think(2, 4);
  const categories = ["events", "inductions", "venture_roles", "this_week"];
  const category = categories[iter % categories.length];
  page(
    who,
    "openings_category",
    category === "this_week"
      ? [["market", "OpeningsThisWeek", {}, { idempotency: false }]]
      : [["market", "Openings", { category, sort: "newest", matchedOnly: false, query: "", after: 0 }, { idempotency: false }]],
  );

  // 4. My Record + Score.
  think(3, 6);
  page(
    who,
    "record",
    [
      ["credentials", "MyRecord", {}, { idempotency: false }],
      ["ranking", "MyScore", {}, { idempotency: false }],
    ],
    recordReady,
  );

  // 5. Profile & Venture reads (every 2nd iteration; <= 3 parallel calls).
  if (iter % 2 === 0) {
    think(2, 4);
    const partnerIdx = partnerOf(myIdx, USERS);
    const partnerRec = studentRecord(partnerIdx);
    const profileCalls = [["people", "GetProfile", { username: partnerRec.username || username(partnerIdx) }]];
    if (VENTURES.length > 0) {
      const venture = VENTURES[(myIdx + iter) % VENTURES.length];
      if (venture && venture.id) {
        profileCalls.push(["work", "GetVenture", { ventureId: venture.id }, { idempotency: false }]);
      }
    }
    page(who, "profile_venture", profileCalls);
  }

  // 6. Notifications bell + occasional Idea vote (every 3rd iteration).
  if (iter % 3 === 0) {
    think(2, 4);
    page(who, "notifications", [["notify", "MyNotifications", { before: "", limit: 50 }, { idempotency: false }]]);
    if (IDEAS.length > 0) {
      const idea = IDEAS[(myIdx + iter) % IDEAS.length];
      if (idea && idea.id && idea.authorId !== who.userId) {
        rpc(who, "work", "VoteIdea", { ideaId: idea.id, value: iter % 6 === 0 ? 1 : 0 });
      }
    }
  }

  think(4, 8);
}

// ---------------------------------------------------------------------------
// Scenario 2: social (20%) — DM delivery + notification badge over ONE socket
// ---------------------------------------------------------------------------

export function social() {
  const idxA = me();
  const idxB = partnerOf(idxA, USERS);
  const a = asStudent(idxA);
  const b = asStudent(idxB);
  const iter = exec.scenario.iterationInTest;

  // Resolve pre-seeded DM threadId (O(1) fixture lookup, fallback to GetOrCreateDm).
  if (!a.threadId) {
    const pair = findChatPair(idxA, idxB, a.userId, b.userId);
    if (pair && pair.threadId) {
      a.threadId = pair.threadId;
    } else {
      const dmRes = rpc(a, "messaging", "GetOrCreateDm", { username: b.username || username(idxB) });
      const dmBody = jsonBody(dmRes);
      a.threadId = dmBody.threadId || dmBody.thread_id || "";
    }
  }

  // Resolve partner B's post for comment -> notification badge test.
  if (a.partnerPostId === undefined) {
    const recB = studentRecord(idxB);
    if (recB && recB.samplePostId) {
      a.partnerPostId = recB.samplePostId;
    } else if (b.userId) {
      const listRes = rpc(
        a,
        "content",
        "ListPosts",
        { scope: "author", filter: "", before: "", beforeId: "", authorId: b.userId, limit: 1 },
        { idempotency: false },
      );
      const posts = jsonBody(listRes).posts || [];
      a.partnerPostId = posts.length > 0 ? posts[0].id : null;
    } else {
      a.partnerPostId = null;
    }
  }

  if (!a.threadId || !b.userId) {
    think(3, 6);
    return;
  }

  // Open chat page (<= 3 parallel calls: people.GetShell + MyThreads + ThreadMessages).
  page(a, "chat_thread", [
    ["messaging", "MyThreads", {}, { idempotency: false }],
    ["messaging", "ThreadMessages", { threadId: a.threadId, before: "", limit: 50 }, { idempotency: false }],
  ]);

  const markers = [
    `k6 ${idxA}.${iter}.0 see you at the lab`,
    `k6 ${idxA}.${iter}.1 pushing the build now`,
    `k6 ${idxA}.${iter}.2 ready for demo`,
  ];

  // Multiplex thread:<threadId> + user:<b.userId> on ONE WebSocket for B.
  const rt = runRealtimeSession({
    recipient: b,
    threadId: a.threadId,
    chatMarkers: markers,
    messageSpacingMs: 2500,
    connectTimeoutMs: 10000,
    deliveryTimeoutMs: 5000,
    overallTimeoutMs: 30000,
    onSendMessage: (marker) => {
      const sent = rpc(a, "messaging", "SendMessage", {
        threadId: a.threadId,
        body: marker,
        replyToId: "",
      });
      const body = jsonBody(sent);
      return {
        ok: sent.status === 200,
        messageId: body.messageId || body.message_id || "",
      };
    },
    onTriggerBadge: a.partnerPostId
      ? () => {
          const res = rpc(a, "content", "AddComment", {
            postId: a.partnerPostId,
            parentId: "",
            body: `Nice work (${idxA}.${iter}), see you at the lab.`,
          });
          return { ok: res.status === 200 };
        }
      : null,
  });

  check(rt, {
    "realtime connected": (r) => r.connected,
    "realtime ready": (r) => r.ready,
    "realtime subscribed": (r) => r.subscribedAll,
    "chat delivered": (r) => r.chatLatencies.length === markers.length && r.chatMisses === 0,
    "badge event delivered": (r) => r.badgeLatency !== null && !r.badgeTimedOut,
  });

  for (let i = 0; i < rt.chatLatencies.length; i++) {
    chatDelivered.add(rt.chatLatencies[i]);
  }
  if (rt.badgeLatency !== null) {
    badgeUpdate.add(rt.badgeLatency);
  }

  think(5, 10);
}

// ---------------------------------------------------------------------------
// Scenario 3: search (13.3%) — Explore, People, Ventures, Chats, Ideas
// ---------------------------------------------------------------------------

export function search() {
  const who = asStudent(me());
  const iter = exec.scenario.iterationInTest;
  const terms = META.searchTerms;

  // Explore page (<= 3 parallel calls: people.GetShell + SearchPeople + ListIdeas).
  page(who, "explore", [
    ["people", "SearchPeople", { q: "load", department: "", skill: "", university: "", offset: 0, batch: 0 }],
    ["work", "ListIdeas", { sort: "top_week", skillId: "", q: "", limit: 20, offset: 0 }, { idempotency: false }],
  ]);

  const queries = [
    () =>
      rpc(who, "people", "SearchPeople", {
        q: `load_${String(1 + Math.floor(Math.random() * Math.min(USERS, 999))).padStart(5, "0").slice(0, 4)}`,
        department: "",
        skill: "",
        university: "",
        offset: 0,
        batch: 0,
      }),
    () =>
      rpc(
        who,
        "work",
        "SearchVentures",
        {
          q: terms[(iter + 1) % terms.length],
          type: "project",
          skillId: "",
          universityId: "",
          offset: 0,
        },
        { idempotency: false },
      ),
    () =>
      rpc(
        who,
        "messaging",
        "SearchChats",
        { q: "lab", threadId: "" },
        { idempotency: false },
      ),
    () =>
      rpc(
        who,
        "work",
        "ListIdeas",
        {
          sort: ["top_week", "top_all", "new"][iter % 3],
          skillId: "",
          q: terms[(iter + 2) % terms.length],
          limit: 20,
          offset: 0,
        },
        { idempotency: false },
      ),
  ];

  for (let i = 0; i < queries.length; i++) {
    think(2, 4);
    const res = queries[i]();
    if (res.status === 200) {
      searchResults.add(res.timings.duration);
    }
  }

  think(5, 10);
}

// ---------------------------------------------------------------------------
// Scenario 4: events (15%) — 25-seat race registration + officer check-in
// ---------------------------------------------------------------------------

export function events(data) {
  const pool = RACE_EVENTS.length > 0 ? RACE_EVENTS : EVENTS;
  if (!pool.length) {
    think(10, 15);
    return;
  }

  const state = (sessions.eventsState = sessions.eventsState || { k: 0, done: Object.create(null) });
  const n = me() + state.k * TOTAL_API_VUS;
  if (n > USERS) {
    think(20, 30);
    return;
  }

  const who = asStudent(n);
  const remaining = [];
  for (let i = 0; i < pool.length; i++) {
    const ev = pool[i];
    if (!state.done[`${n}:${ev.id}`]) remaining.push(ev);
  }
  if (!remaining.length) {
    state.k += 1;
    return;
  }

  const event = remaining[Math.floor(Math.random() * remaining.length)];
  state.done[`${n}:${event.id}`] = true;

  // 1. Event page load (<= 3 parallel calls: people.GetShell + community.EventPage).
  page(who, "event", [["community", "EventPage", { eventId: event.id }, { idempotency: false }]]);
  think(2, 5);

  // 2. Register under the ticket type's row lock.
  const regRes = rpc(who, "community", "RegisterEvent", {
    eventId: event.id,
    ticketTypeId: event.ticketTypeId || event.ticket || "",
    answersJson: "[]",
    teamCreate: "",
    teamCode: "",
  });
  if (regRes.status === 200) {
    eventRegistered.add(regRes.timings.duration);
  }
  const regBody = jsonBody(regRes);
  const status = regRes.status === 200 ? regBody.status : null;
  check(status, { "registered or waitlisted": (s) => ["confirmed", "waitlisted", "pending"].includes(s) });

  // 3. Confirmed seat: open signed ticket + officer CheckInScan (+ 10% double-scan refusal check).
  if (status === "confirmed") {
    think(1, 3);
    const [ticketRes] = page(who, "ticket", [["community", "EventTicket", { eventId: event.id }, { idempotency: false }]]);
    const ticketDoc = wrappedJson(ticketRes);
    const officer = officerForEvent(data, event);

    if (check(Boolean(ticketDoc.payload && officer), { "ticket payload and officer ready": (ok) => ok })) {
      const scanRes = rpc(officer, "community", "CheckInScan", {
        eventId: event.id,
        sessionId: event.sessionId || "",
        payload: ticketDoc.payload,
      });
      if (scanRes.status === 200) {
        eventCheckedIn.add(scanRes.timings.duration);
      }
      const scanDoc = wrappedJson(scanRes);
      check(scanDoc, { "first scan green": (r) => Boolean(r && r.result === "green") });

      // 10% double-scan check: second scan MUST be refused (amber), never green.
      if (Math.random() < 0.1) {
        const againRes = rpc(officer, "community", "CheckInScan", {
          eventId: event.id,
          sessionId: event.sessionId || "",
          payload: ticketDoc.payload,
        });
        const againDoc = wrappedJson(againRes);
        const refusedDouble = Boolean(againDoc && againDoc.result !== "green");
        check(refusedDouble, { "double scan refused": (ok) => ok });
        if (!refusedDouble) {
          doubleCheckin.add(1);
        }
      }
    }
  }

  think(4, 10);
}

// ---------------------------------------------------------------------------
// Scenario 5: vitals (external Chromium pass via k6/browser against APP_URL)
// ---------------------------------------------------------------------------

export async function vitals() {
  const vitalsVus = Math.max(1, VITALS_VUS);
  const vitalsPoolSize = STUDENTS.length > 0 ? STUDENTS.length : Math.max(1, Math.min(USERS, 60));
  const vitalsIter =
    typeof exec.vu.iterationInScenario === "number"
      ? exec.vu.iterationInScenario
      : exec.scenario.iterationInTest || 0;
  const studentIdx = (((me() - 1) + vitalsIter * vitalsVus) % vitalsPoolSize + vitalsPoolSize) % vitalsPoolSize;
  const student = STUDENTS.length > 0 ? STUDENTS[studentIdx] : studentRecord(studentIdx + 1);
  const cfClientId = (__ENV.CF_ACCESS_CLIENT_ID || "").trim();
  const cfClientSecret = (__ENV.CF_ACCESS_CLIENT_SECRET || "").trim();

  const contextOptions = {
    viewport: { width: 412, height: 915 },
    isMobile: true,
    hasTouch: true,
  };
  if (cfClientId && cfClientSecret) {
    contextOptions.extraHTTPHeaders = {
      "CF-Access-Client-Id": cfClientId,
      "CF-Access-Client-Secret": cfClientSecret,
    };
  }

  const context = await browser.newContext(contextOptions);
  const tab = await context.newPage();

  try {
    // Obtain the real identity session cookie on APP_URL (`__Secure-skl-at` / `skl-at` + refresh).
    // SigninForm submits via a Next.js Server Action (soft RSC redirect without a full `load` event),
    // so poll `tab.url()` instead of `tab.waitForNavigation({ waitUntil: "load" })`.
    if (PASSWORD) {
      await tab.goto(`${APP_URL}/signin`, { waitUntil: "networkidle" });
      await tab.locator("#email").waitFor({ state: "visible", timeout: 15000 });
      await delay(400);

      let signedInOk = false;
      let lastAlert = "";
      for (let attempt = 1; attempt <= 2 && !signedInOk; attempt++) {
        await tab.locator("#email").fill(student.email);
        await tab.locator("#password").fill(PASSWORD);
        await tab.locator('button[type="submit"]').click();
        const attemptStart = Date.now();
        const attemptTimeoutMs = 15000;
        while (tab.url().includes("/signin") && Date.now() - attemptStart < attemptTimeoutMs) {
          await delay(200);
        }
        signedInOk = !tab.url().includes("/signin");
        if (!signedInOk) {
          lastAlert = await tab
            .evaluate(() => {
              const el = document.querySelector('[role="alert"]');
              return el ? (el.textContent || "").trim().slice(0, 160) : "";
            })
            .catch(() => "");
          if (attempt < 2) {
            console.warn(
              `vitals sign-in attempt ${attempt} stayed on ${tab.url()} for ${student.email}${lastAlert ? ` alert="${lastAlert}"` : ""}; retrying`,
            );
            await tab.goto(`${APP_URL}/signin`, { waitUntil: "networkidle" });
            await tab.locator("#email").waitFor({ state: "visible", timeout: 15000 });
            await delay(400);
          }
        }
      }
      if (!check(signedInOk, { "browser signed in": (ok) => ok })) {
        fail(
          `browser sign-in stayed on ${tab.url()} for ${student.email}${lastAlert ? ` alert="${lastAlert}"` : ""}`,
        );
      }
    } else if (student.accessToken) {
      const isHttps = APP_URL.startsWith("https://");
      const host = APP_URL.replace(/^https?:\/\//, "").split(/[:/]/)[0];
      const cookieName = __ENV.LOAD_ACCESS_COOKIE || (isHttps ? "__Secure-skl-at" : "skl-at");
      await context.addCookies([
        {
          name: cookieName,
          value: student.accessToken,
          domain: host,
          path: "/",
          httpOnly: true,
          secure: isHttps,
          sameSite: "Lax",
        },
      ]);
    } else {
      fail("vitals mode requires LOAD_PASSWORD (preferred) or preminted student.accessToken in fixtures");
    }

    // Mobile network + configurable CPU throttle (default 2x on shared 2-vCPU CI runners; override via LOAD_CPU_THROTTLE).
    const cpuThrottle = Number(__ENV.LOAD_CPU_THROTTLE || 2);
    if (typeof tab.throttleNetwork === "function") {
      await tab.throttleNetwork({ latency: 150, download: (1.6 * 1024 * 1024) / 8, upload: (750 * 1024) / 8 });
    }
    if (cpuThrottle > 1 && typeof tab.throttleCPU === "function") {
      await tab.throttleCPU({ rate: cpuThrottle });
    }

    const eventPool = EVENTS.length > 0 ? EVENTS : RACE_EVENTS;
    const event = eventPool.length > 0 ? eventPool[exec.scenario.iterationInTest % eventPool.length] : null;
    const paths = ["/feed", "/openings", "/me/record"];
    if (event && event.id) paths.push(`/events/${event.id}`);

    for (const path of paths) {
      await tab.goto(`${APP_URL}${path}`, { waitUntil: "load" });

      if (path === "/me/record") {
        let status = 0;
        let ms = 0;
        let bodySnippet = "";
        for (let attempt = 1; attempt <= 2; attempt++) {
          [status, ms, bodySnippet] = await tab.evaluate(async () => {
            const t0 = performance.now();
            const res = await fetch("/api/record/pdf", {
              method: "POST",
              headers: { "Content-Type": "application/json" },
              body: JSON.stringify({ kind: "transcript" }),
            });
            const buf = await res.arrayBuffer();
            let snippet = "";
            if (res.status !== 200) {
              try {
                snippet = new TextDecoder().decode(buf).slice(0, 160);
              } catch {
                snippet = "";
              }
            }
            return [res.status, performance.now() - t0, snippet];
          });
          if (status === 200 || (status !== 502 && status !== 503)) break;
          await delay(500);
        }
        if (check(status, { "record pdf 200": (s) => s === 200 })) {
          pdfReady.add(ms);
        } else {
          console.warn(`record pdf failed for ${student.email}: status=${status} body=${bodySnippet}`);
        }
      }

      // Lightweight non-navigating keyboard interaction on every page so INP captures real UI responsiveness.
      await tab.keyboard.press("Tab");
      await tab.keyboard.press("Escape");
      await delay(1000);
    }
  } finally {
    await tab.close();
    await context.close();
  }

  await delay(5000);
}

// ---------------------------------------------------------------------------
// Teardown: audit every race event via community.EventManage (oversold == 0)
// ---------------------------------------------------------------------------

export function teardown(data) {
  if (LOAD_MODE === "vitals") return;

  // Ensure correctness counters always appear in summary-export JSON even when 0.
  oversold.add(0);
  doubleCheckin.add(0);

  for (let i = 0; i < RACE_EVENTS.length; i++) {
    const ev = RACE_EVENTS[i];
    const officer = officerForEvent(data, ev);
    if (!officer) {
      console.warn(`teardown: missing officer session for race event ${ev.id} (society ${ev.societyId})`);
      continue;
    }
    const res = rpc(officer, "community", "EventManage", { eventId: ev.id }, { idempotency: false });
    const doc = wrappedJson(res);
    const stats = doc.stats || {};
    const registered = Number(stats.registered || 0);
    const capacity = Number(stats.capacity || ev.capacity || 25);
    if (registered > capacity) {
      console.error(`OVERSOLD event=${ev.id} registered=${registered} capacity=${capacity}`);
      oversold.add(1);
    }
  }
}
