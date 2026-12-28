import { Code, ConnectError } from "@connectrpc/connect";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { afterAll, beforeAll, beforeEach, describe, expect, it } from "vitest";
import { POST } from "@/app/api/app/rpc/[...method]/route";
import { appClient, refusal, startWorld, USER, type World } from "./app-gateway-support";

let world: World;
beforeAll(async () => {
  world = await startWorld();
});
afterAll(() => world.close());
beforeEach(() => world.reset());

const REQUEST_ID = "3f0c1a52-8f55-4d0e-9f6b-0a9a4c1d2e3f";
const KEY = "7b1d3c9e-0f0a-4a55-8c3e-5a2f6d7e8f90";
const bearer = async (claims?: Parameters<World["token"]>[0]) => ({ authorization: `Bearer ${await world.token(claims)}` });

async function failure(call: Promise<unknown>): Promise<{ code: Code; reason: string | null; service: string | null; values: string | null; requestId: string | null }> {
  const error = await call.then(
    () => {
      throw new Error("expected a refusal");
    },
    (e: unknown) => ConnectError.from(e),
  );
  const get = (name: string) => error.metadata.get(name);
  return { code: error.code, reason: get("x-refusal"), service: get("x-refusal-service"), values: get("x-refusal-values"), requestId: get("x-request-id") };
}

describe("the app gateway's rpc: passing calls on", () => {
  it("answers a read, calling the service as web with the app's token and request id", async () => {
    world.fakes["PeopleService/GetShell"] = () => ({ me: { fullName: "Ayesha Khan" } });
    const headers = { ...(await bearer()), "x-request-id": REQUEST_ID, "x-app-build": "42" };
    const seen: Response[] = [];
    const shell = await appClient(PeopleService, POST, headers, (r) => seen.push(r)).getShell({});
    expect(shell.me?.fullName).toBe("Ayesha Khan");
    const [call] = world.callsTo("PeopleService/GetShell");
    expect(call!.caller).toBe("web");
    expect(call!.headers.get("authorization")).toBe(headers.authorization);
    expect(call!.headers.get("x-request-id")).toBe(REQUEST_ID);
    expect(seen[0]!.headers.get("x-request-id")).toBe(REQUEST_ID);
    expect(seen[0]!.headers.get("cache-control")).toBe("no-store");
    expect(seen[0]!.headers.get("set-cookie")).toBeNull();
    expect(world.logs).toHaveLength(1);
    expect(world.logs[0]).toMatchObject({ action: "app.rpc", rpc: "skilient.people.v1.PeopleService/GetShell", outcome: "ok", request_id: REQUEST_ID, user_id: USER, app_build: 42 });
    expect(typeof world.logs[0]!.duration_ms).toBe("number");
  });

  it("replaces a request id that isn't a UUID", async () => {
    world.fakes["PeopleService/GetShell"] = () => ({});
    await appClient(PeopleService, POST, { ...(await bearer()), "x-request-id": "not a uuid" }).getShell({});
    const id = world.callsTo("PeopleService/GetShell")[0]!.headers.get("x-request-id");
    expect(id).toMatch(/^[0-9a-f-]{36}$/);
    expect(world.logs[0]!.request_id).toBe(id);
  });

  it("passes the app's idempotency key through, the same on a repeat, and makes one when it is missing", async () => {
    world.fakes["ContentService/CreatePost"] = () => ({ postId: "p1" });
    const token = await bearer();
    const client = appClient(ContentService, POST, { ...token, "idempotency-key": KEY });
    await client.createPost({ type: "general", audience: "university", body: "hello" });
    await client.createPost({ type: "general", audience: "university", body: "hello" });
    await appClient(ContentService, POST, token).createPost({ type: "general", audience: "university", body: "hello" });
    const keys = world.callsTo("ContentService/CreatePost").map((c) => c.headers.get("idempotency-key"));
    expect(keys.slice(0, 2)).toEqual([KEY, KEY]);
    expect(keys[2]).toMatch(/^[0-9a-f-]{36}$/);
    expect(keys[2]).not.toBe(KEY);
  });

  it("keeps a refusal's code, reason and values, and says whose it is", async () => {
    const values = '[3,"Caf\\u00e9 \\u0645"]';
    world.fakes["PeopleService/SendFriendRequest"] = () => {
      throw refusal(Code.AlreadyExists, "request_exists", values);
    };
    const refused = await failure(appClient(PeopleService, POST, { ...(await bearer()), "x-request-id": REQUEST_ID }).sendFriendRequest({ username: "ali" }));
    expect(refused).toEqual({ code: Code.AlreadyExists, reason: "request_exists", service: "people", values, requestId: REQUEST_ID });
    expect(world.logs[0]).toMatchObject({ outcome: "refused", error_code: "request_exists" });
  });

  it("passes on a token the service has seen revoked, as unauthenticated", async () => {
    world.fakes["PeopleService/ListFriends"] = () => {
      throw refusal(Code.Unauthenticated, "user_token_invalid");
    };
    expect(await failure(appClient(PeopleService, POST, await bearer()).listFriends({}))).toMatchObject({ code: Code.Unauthenticated, reason: "user_token_invalid", service: "people" });
  });

  it("gives an outage no reason and no detail", async () => {
    world.fakes["PeopleService/ListFriends"] = () => {
      throw new Error("connection to 10.0.0.4 failed for ayesha@nutech.edu.pk");
    };
    let body = "";
    const refused = await failure(appClient(PeopleService, POST, await bearer(), (r) => void r.text().then((t) => (body = t))).listFriends({}));
    expect(refused).toMatchObject({ code: Code.Internal, reason: null, service: "people" });
    expect(body).not.toContain("ayesha");
    expect(world.logs[0]).toMatchObject({ outcome: "error" });
  });

  it("fills the IP hash and the user agent itself, whatever the app sends", async () => {
    world.fakes["IdentityService/AcceptAgreement"] = () => ({});
    world.fakes["IdentityService/LogSecurityEvent"] = () => ({});
    const client = appClient(IdentityService, POST, { ...(await bearer()), "x-forwarded-for": "203.0.113.9", "user-agent": "Skilient Android 1.0 (Pixel 7)" });
    await client.acceptAgreement({ version: 1, ipHash: "f".repeat(64) });
    await client.logSecurityEvent({ kind: "mfa_enrolled", ipHash: "f".repeat(64), userAgent: "someone else" });
    const accepted = world.callsTo("IdentityService/AcceptAgreement")[0]!.message;
    const logged = world.callsTo("IdentityService/LogSecurityEvent")[0]!.message;
    expect(accepted).toMatchObject({ version: 1 });
    expect(accepted.ipHash).toMatch(/^[0-9a-f]{64}$/);
    expect(accepted.ipHash).not.toBe("f".repeat(64));
    expect(logged).toMatchObject({ kind: "mfa_enrolled", ipHash: accepted.ipHash, userAgent: "Skilient Android 1.0 (Pixel 7)" });
  });

  it("accepts JSON too, and refuses another content type or a body it can't read", async () => {
    world.fakes["PeopleService/UsernameAvailable"] = (m) => ({ available: m.username === "free" });
    const token = await bearer();
    const post = (type: string, body: string) =>
      POST(new Request("https://pr-1.skilient.com/api/app/rpc/skilient.people.v1.PeopleService/UsernameAvailable", { method: "POST", headers: { ...token, "content-type": type }, body }));
    expect(await (await post("application/json", '{"username":"free"}')).json()).toEqual({ available: true });
    expect((await post("text/plain", "username=free")).status).toBe(415);
    expect((await post("application/json", "{")).status).toBe(400);
    expect(world.logs.map((l) => l.error_code)).toEqual([undefined, "http_415", "http_400"]);
  });
});

describe("the app gateway's rpc: who may call", () => {
  it("answers a public method without a token, and as a visitor when the token has expired", async () => {
    world.fakes["PeopleService/ListUniversities"] = () => ({ universities: [{ id: "u1", name: "NUTECH", live: true }] });
    expect((await appClient(PeopleService, POST).listUniversities({ domain: "nutech.edu.pk" })).universities).toHaveLength(1);
    await appClient(PeopleService, POST, await bearer({ expired: true })).listUniversities({ domain: "" });
    expect(world.callsTo("PeopleService/ListUniversities").map((c) => c.headers.get("authorization"))).toEqual([null, null]);
  });

  it("refuses a missing, expired or forged token before any service is called", async () => {
    const none = await failure(appClient(PeopleService, POST).getShell({}));
    const expired = await failure(appClient(PeopleService, POST, await bearer({ expired: true })).getShell({}));
    const forged = await failure(appClient(PeopleService, POST, { authorization: `Bearer ${await world.forgedToken()}` }).getShell({}));
    for (const refused of [none, expired, forged]) expect(refused).toMatchObject({ code: Code.Unauthenticated, reason: "token_invalid", service: "app", values: null });
    expect(world.calls).toEqual([]);
  });

  it("never reads a cookie: a valid session cookie and no header is refused", async () => {
    const token = await world.token();
    const cookie = `skl-at=${token}; __Secure-skl-at=${token}; skl-rt=refresh; __Secure-skl-rt=refresh`;
    const response = await POST(
      new Request("https://pr-1.skilient.com/api/app/rpc/skilient.people.v1.PeopleService/GetShell", { method: "POST", headers: { cookie, "content-type": "application/json" }, body: "{}" }),
    );
    expect([response.status, response.headers.get("x-refusal")]).toEqual([401, "token_invalid"]);
    expect(world.calls).toEqual([]);
  });

  it("holds an app method back until the stage is ready, naming the stage", async () => {
    const at = async (claims: Parameters<World["token"]>[0]) => failure(appClient(PeopleService, POST, await bearer(claims)).listFriends({}));
    expect(await at({ gate: { agreement_accepted: false } })).toMatchObject({ code: Code.FailedPrecondition, reason: "gate", service: "app", values: '["agreement"]' });
    expect((await at({ gate: { onboarding_complete: false, onboarding_step: 2 } })).values).toBe('["onboarding:profile"]');
    expect((await at({ gate: { status: "deleting" } })).values).toBe('["deleting"]');
    expect((await at({ gate: { has_factor: true } })).values).toBe('["two_factor"]');
    expect((await at({ gate: { email_allowed: false } })).values).toBe('["email_not_allowed"]');
    expect((await at({ gate: null })).values).toBe('["email_not_allowed"]');
    expect(world.calls).toEqual([]);
    world.fakes["PeopleService/ListFriends"] = () => ({});
    await appClient(PeopleService, POST, await bearer({ aal: "aal2", gate: { has_factor: true } })).listFriends({});
    expect(world.calls).toHaveLength(1);
  });

  it("lets a student with something left to do call a preGate method", async () => {
    world.fakes["PeopleService/GetOnboarding"] = () => ({});
    world.fakes["IdentityService/CancelAccountDeletion"] = () => ({});
    await appClient(PeopleService, POST, await bearer({ gate: { onboarding_complete: false, onboarding_step: 1 } })).getOnboarding({});
    await appClient(IdentityService, POST, await bearer({ gate: { status: "deleting" } })).cancelAccountDeletion({});
    expect(world.calls).toHaveLength(2);
  });

  it("holds an account that owes its two-factor code to that step: a password alone can't delete it", async () => {
    world.fakes["IdentityService/VerifyTotp"] = () => ({ session: { accessToken: "a", refreshToken: "r", expiresInSeconds: 600 } });
    const client = appClient(IdentityService, POST, await bearer({ gate: { has_factor: true } }));
    expect((await client.verifyTotp({ factorId: "", code: "123456" })).session?.accessToken).toBe("a");
    expect(await failure(client.requestAccountDeletion({}))).toMatchObject({ reason: "gate", values: '["two_factor"]' });
    expect(await failure(client.createBackupCodes({}))).toMatchObject({ reason: "gate", values: '["two_factor"]' });
    expect(world.calls.map((c) => c.method)).toEqual(["IdentityService/VerifyTotp"]);
  });

  it("sends an account that isn't a student to the website, on preGate and app methods", async () => {
    const client = appClient(PeopleService, POST, await bearer({ gate: { role: "recruiter" } }));
    expect(await failure(client.getShell({}))).toMatchObject({ code: Code.PermissionDenied, reason: "use_website", service: "app", values: null });
    expect(await failure(client.listFriends({}))).toMatchObject({ reason: "use_website" });
    expect(world.calls).toEqual([]);
  });

  it("answers not_available for what isn't listed, and never logs the path", async () => {
    const listed = await failure(appClient(ContentService, POST, await bearer()).visiblePosts({ viewerId: USER, postIds: [] }));
    expect(listed).toMatchObject({ code: Code.Unimplemented, reason: "not_available", service: "app" });
    const response = await POST(new Request("https://pr-1.skilient.com/api/app/rpc/ayesha@nutech.edu.pk/toString", { method: "POST" }));
    expect(response.headers.get("x-refusal")).toBe("not_available");
    expect(world.calls).toEqual([]);
    expect(JSON.stringify(world.logs)).not.toContain("ayesha");
  });
});
