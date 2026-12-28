import { randomUUID } from "node:crypto";
import { join } from "node:path";
import type { DescService } from "@bufbuild/protobuf";
import { Code, ConnectError, type CallOptions, type Client } from "@connectrpc/connect";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { codeFrom, createStudent, enrolTwoFactor, latestEmail, PASSWORD, serviceSql, sql, stack, totpCode, uniqueEmail, type TestAccount } from "@skilient/e2e-stack/fixtures";
import sharp from "sharp";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { appClient } from "../unit/app-gateway-support";

/**
 * The Android app's journey through the gateway, on the real services (vitest.app-gateway.config.mts says how to run
 * it): sign-up, sign-in, reads and writes, a refusal, the gate, an upload, a refresh and sign-out.
 */
const REMOTE = process.env.APP_GATEWAY_URL;
const BASE = `${REMOTE ?? "http://gateway.test"}/api/app`;
const PHONE = "Skilient Android 1.0 (Pixel 7)";
const INSTALL = "stack-test-install-0001";

async function gateway(request: Request): Promise<Response> {
  if (REMOTE) return fetch(request);
  const path = new URL(request.url).pathname.replace("/api/app/", "");
  const route = path.startsWith("rpc/") ? "rpc/[...method]" : path;
  const handlers = (await import(join(process.cwd(), "app/api/app", route, "route.ts"))) as Record<string, (r: Request) => Promise<Response>>;
  return handlers[request.method]!(request);
}

interface Session {
  access_token: string;
  refresh_token: string;
  expires_in_seconds: number;
}

async function post(path: string, body: unknown, token?: string): Promise<{ status: number; body: { session?: Session; error?: { service: string; reason: string } } }> {
  const headers = { "content-type": "application/json", "user-agent": PHONE, ...(token ? { authorization: `Bearer ${token}` } : {}) };
  const response = await gateway(new Request(`${BASE}${path}`, { method: "POST", headers, body: JSON.stringify(body) }));
  return { status: response.status, body: (await response.json()) as Awaited<ReturnType<typeof post>>["body"] };
}

function rpc<S extends DescService>(service: S, token?: string): Client<S> {
  return appClient(service, gateway, { "user-agent": PHONE, ...(token ? { authorization: `Bearer ${token}` } : {}) }, undefined, `${BASE}/rpc`);
}

const refusalOf = (call: Promise<unknown>) =>
  call.then(
    () => {
      throw new Error("expected a refusal");
    },
    (e: unknown) => {
      const error = ConnectError.from(e);
      return { code: error.code, reason: error.metadata.get("x-refusal"), service: error.metadata.get("x-refusal-service"), values: error.metadata.get("x-refusal-values"), requestId: error.metadata.get("x-request-id") };
    },
  );

const signIn = async (account: TestAccount): Promise<Session> => {
  const reply = await post("/auth/password", { email: account.email, password: account.password, install_id: INSTALL, integrity_token: "" });
  expect(reply.status).toBe(200);
  return reply.body.session!;
};

let student: TestAccount;
let session: Session;

beforeAll(async () => {
  if (!REMOTE) Object.assign(process.env, stack().webEnv, { APP_GATEWAY: "on" });
  student = await createStudent({ domain: "nutech.edu.pk", fullName: "Gateway Student" });
  session = await signIn(student);
});
// The fixtures keep their connections open; these are the ones createStudent used.
afterAll(async () => {
  await Promise.all([sql(), ...["work", "content", "community", "ranking", "messaging"].map(serviceSql)].map((c) => c.end()));
});

describe("the app gateway on the E2E stack", () => {
  it("signs in by password as a phone the person can recognise", async () => {
    const { sessions } = await rpc(IdentityService, session.access_token).listSessions({});
    expect(sessions.find((s) => s.current)?.userAgent).toBe(PHONE);
    const wrong = await post("/auth/password", { email: student.email, password: "not the password", install_id: INSTALL });
    expect([wrong.status, wrong.body.error?.service, wrong.body.error?.reason]).toEqual([401, "identity", "invalid_credentials"]);
  });

  it("reads as the signed-in student", async () => {
    const shell = await rpc(PeopleService, session.access_token).getShell({});
    expect(shell.me?.fullName).toBe("Gateway Student");
  });

  it("does a write once for a repeated idempotency key", async () => {
    const content = rpc(ContentService, session.access_token);
    const once: CallOptions = { headers: { "idempotency-key": randomUUID() } };
    const post1 = { type: "general", audience: "university", body: `From the app ${randomUUID()}` };
    const first = await content.createPost(post1, once);
    const again = await content.createPost(post1, once);
    expect(again.postId).toBe(first.postId);
    const mine = await content.listPosts({ scope: "author", filter: "all", authorId: student.id, limit: 20 });
    expect(mine.posts.map((p) => p.id)).toEqual([first.postId]);
    expect(await refusalOf(content.createPost({ ...post1, body: "Something else" }, once))).toMatchObject({ reason: "idempotency_key_reused", service: "content" });
  });

  it("keeps a service's refusal", async () => {
    const refused = await refusalOf(rpc(PeopleService, session.access_token).sendFriendRequest({ username: student.username }));
    expect(refused).toMatchObject({ code: Code.InvalidArgument, reason: "self_request", service: "people" });
    expect(refused.requestId).toMatch(/^[0-9a-f-]{36}$/);
  });

  it("signs up, confirms the address and holds the new account at onboarding", async () => {
    const email = uniqueEmail("nutech.edu.pk", "gateway");
    const since = Date.now();
    const created = await post("/auth/signup", { full_name: "New Student", email, password: PASSWORD, university_id: "", accept_agreement: true, integrity_token: "" });
    expect(created).toEqual({ status: 200, body: {} });
    const early = await post("/auth/password", { email, password: PASSWORD, install_id: INSTALL });
    expect([early.status, early.body.error?.reason]).toEqual([412, "email_not_confirmed"]);
    const { subject } = await latestEmail(email, since);
    let verified = await post("/auth/verify-email", { email, code: codeFrom(subject) });
    // Signing in early asked for a second code, which replaces the first once its email arrives.
    for (let i = 0; i < 10 && verified.status !== 200; i++) {
      await new Promise((r) => setTimeout(r, 1000));
      verified = await post("/auth/verify-email", { email, code: codeFrom((await latestEmail(email, since)).subject) });
    }
    const token = verified.body.session!.access_token;
    expect(await refusalOf(rpc(PeopleService, token).listFriends({}))).toMatchObject({ code: Code.FailedPrecondition, reason: "gate", service: "app", values: '["onboarding:university"]' });
    expect((await rpc(IdentityService, token).getGateState({})).agreementAccepted).toBe(true);
  });

  it("holds an account with two-factor to its code, then lets it in with the new session", async () => {
    const careful = await createStudent({ domain: "nutech.edu.pk", fullName: "Careful Student" });
    const { secret } = await enrolTwoFactor(careful.email);
    const first = await signIn(careful);
    expect(await refusalOf(rpc(PeopleService, first.access_token).listFriends({}))).toMatchObject({ reason: "gate", values: '["two_factor"]' });
    expect(await refusalOf(rpc(IdentityService, first.access_token).requestAccountDeletion({}))).toMatchObject({ reason: "gate", values: '["two_factor"]' });
    // A code works once, and enrolling used this window's.
    const next = await rpc(IdentityService, first.access_token).verifyTotp({ factorId: "", code: totpCode(secret, Date.now() + 30_000) });
    await rpc(PeopleService, next.session!.accessToken).listFriends({});
  });

  it("stores an image the owning service then accepts", async () => {
    const bytes = await sharp({ create: { width: 900, height: 700, channels: 3, background: "#0e0d0b" } }).png().toBuffer();
    const response = await gateway(
      new Request(`${BASE}/upload?kind=avatar`, { method: "POST", headers: { authorization: `Bearer ${session.access_token}`, "content-type": "image/png" }, body: new Uint8Array(bytes) }),
    );
    const image = (await response.json()) as { path: string; width: number; height: number };
    expect(image).toMatchObject({ width: 512, height: 512 });
    const people = rpc(PeopleService, session.access_token);
    await people.setProfileImage({ kind: "avatar", path: image.path });
    expect((await people.getShell({})).me?.avatarPath).toBe(image.path);
  });

  it("answers config without a token", async () => {
    const response = await gateway(new Request(`${BASE}/config`));
    expect(await response.json()).toMatchObject({ realtime_url: stack().webEnv.NEXT_PUBLIC_REALTIME_URL, media_url: stack().mediaUrl, portals: { recruiter: false, university: false } });
  });

  it("refreshes a session, then signs it out for good", async () => {
    const mine = await signIn(student);
    const refreshed = (await post("/auth/refresh", { refresh_token: mine.refresh_token })).body.session!;
    expect(refreshed.refresh_token).not.toBe(mine.refresh_token);
    expect((await rpc(PeopleService, refreshed.access_token).getShell({})).me?.username).toBe(student.username);
    expect((await post("/auth/signout", {}, refreshed.access_token)).status).toBe(200);
    const ended = await post("/auth/refresh", { refresh_token: refreshed.refresh_token });
    expect([ended.status, ended.body.error?.reason]).toEqual([401, "session_ended"]);
  });
});
