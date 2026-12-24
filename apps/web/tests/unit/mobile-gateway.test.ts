import { createHmac } from "node:crypto";
import { create } from "@bufbuild/protobuf";
import { Code, ConnectError, type CallOptions } from "@connectrpc/connect";
import {
  AccountRole,
  AcceptAgreementRequestSchema,
  AcceptAgreementResponseSchema,
  GetGateStateResponseSchema,
  SignInPasswordRequestSchema,
  SignInPasswordResponseSchema,
} from "@skilient/contracts/identity/v1/identity_pb";
import { CreateUploadRequestSchema, CreateUploadResponseSchema } from "@skilient/contracts/media/v1/media_pb";
import {
  GetProfileResponse_FullSchema,
  GetProfileResponseSchema,
  ProfileCardsResponseSchema,
} from "@skilient/contracts/people/v1/people_pb";
import { LeaderboardMeResponseSchema } from "@skilient/contracts/ranking/v1/ranking_pb";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { isPublicPath } from "@/lib/auth/gate";
import { setLogSink } from "@/lib/log";
import { hashIp, sha256Hex } from "@/lib/security/hash";
import {
  buildMobileHealth,
  extractBearerToken,
  extractIdempotencyKey,
  extractRequestId,
  invokeMobileRpc,
  mapGatewayError,
  MAX_MOBILE_RPC_BODY_BYTES,
  MOBILE_RPC_ALLOWLIST,
  MOBILE_SERVICES,
  resolveMobileRpc,
  type MobileServiceName,
  type RpcInvoker,
} from "@/lib/services/mobile-gateway";
import { NO_SESSION_MESSAGE, UNAVAILABLE_MESSAGE } from "@/lib/services/refusals";
import { ServiceError } from "@/lib/services/transport";

const bindMock = vi.fn();
const verifyAccessTokenMock = vi.fn();
const renderCvPdfMock = vi.fn();
const renderRecordPdfMock = vi.fn();
const certificateHtmlMock = vi.fn();
const transcriptHtmlMock = vi.fn();

vi.mock("@/lib/services/transport", async (importOriginal) => {
  const actual = await importOriginal<typeof import("@/lib/services/transport")>();
  return {
    ...actual,
    bind: (...args: unknown[]) => bindMock(...args),
  };
});

vi.mock("@/lib/services/session", async (importOriginal) => {
  const actual = await importOriginal<typeof import("@/lib/services/session")>();
  return {
    ...actual,
    verifyAccessToken: (...args: unknown[]) => verifyAccessTokenMock(...args),
  };
});

vi.mock("@/lib/cv/pdf", () => ({
  renderCvPdf: (...args: unknown[]) => renderCvPdfMock(...args),
}));

vi.mock("@/lib/record/pdf", () => ({
  renderRecordPdf: (...args: unknown[]) => renderRecordPdfMock(...args),
  certificateHtml: (...args: unknown[]) => certificateHtmlMock(...args),
  transcriptHtml: (...args: unknown[]) => transcriptHtmlMock(...args),
}));

setLogSink(() => {});

describe("mobile-gateway allowlist & descriptor integrity", () => {
  it("resolves every single allowlisted method to a real protobuf DescMethod", () => {
    let total = 0;
    for (const [serviceName, methods] of Object.entries(MOBILE_RPC_ALLOWLIST) as [
      MobileServiceName,
      Readonly<Record<string, "public" | "authenticated">>,
    ][]) {
      const desc = MOBILE_SERVICES[serviceName];
      const realNames = new Set(desc.methods.map((m) => m.name));
      for (const [methodName, auth] of Object.entries(methods)) {
        total++;
        expect(realNames.has(methodName), `${serviceName}/${methodName} missing from protobuf descriptor`).toBe(true);
        const resolved = resolveMobileRpc(serviceName, methodName);
        expect(resolved).not.toBeNull();
        expect(resolved?.auth).toBe(auth);
        expect(resolved?.method.name).toBe(methodName);
      }
    }
    expect(total).toBeGreaterThan(200);
  });

  it("never allowlists any Ops* method across any service", () => {
    for (const [serviceName, methods] of Object.entries(MOBILE_RPC_ALLOWLIST)) {
      for (const methodName of Object.keys(methods)) {
        expect(methodName.startsWith("Ops"), `${serviceName}/${methodName} should not be allowlisted`).toBe(false);
      }
    }
  });

  it("categorizes public vs authenticated RPCs accurately", () => {
    const expectedPublic: [string, string][] = [
      ["identity", "SignInPassword"],
      ["identity", "RequestEmailCode"],
      ["identity", "SignInWithCode"],
      ["identity", "SignInWithGoogle"],
      ["identity", "SignUp"],
      ["identity", "VerifyEmail"],
      ["identity", "Refresh"],
      ["identity", "RequestPasswordReset"],
      ["identity", "ResetPassword"],
      ["people", "DomainDirectory"],
      ["people", "ListUniversities"],
      ["content", "PublicPost"],
      ["community", "PublicEvent"],
      ["community", "StartGuestRegistration"],
      ["community", "GuestTicket"],
      ["credentials", "VerifyCv"],
      ["credentials", "VerifyRecordEntry"],
      ["credentials", "VerifyRecordTranscript"],
      ["credentials", "OpenSharedCv"],
      ["credentials", "PublicKeys"],
      ["market", "PortalsState"],
      ["billing", "PublicPlans"],
    ];
    for (const [s, m] of expectedPublic) {
      expect(resolveMobileRpc(s, m)?.auth, `${s}/${m}`).toBe("public");
    }

    const expectedAuth: [string, string][] = [
      ["identity", "GetGateState"],
      ["identity", "EnrollTotp"],
      ["people", "GetShell"],
      ["people", "UpdateProfile"],
      ["content", "FeedPage"],
      ["content", "CreatePost"],
      ["notify", "MyNotifications"],
      ["trust", "SubmitReport"],
      ["media", "CreateUpload"],
      ["messaging", "SendMessage"],
      ["work", "CreateVenture"],
      ["work", "ListIdeas"],
      ["ranking", "Leaderboard"],
      ["community", "MyTickets"],
      ["community", "CheckInScan"],
      ["credentials", "MyCv"],
      ["credentials", "MyRecord"],
      ["market", "Openings"],
      ["billing", "MyEntitlements"],
    ];
    for (const [s, m] of expectedAuth) {
      expect(resolveMobileRpc(s, m)?.auth, `${s}/${m}`).toBe("authenticated");
    }
  });

  it("denies unknown services, staff/ops RPCs, internal service RPCs, webhooks, and billing-admin RPCs with 403", async () => {
    const blocked: [string, string][] = [
      // Unknown / non-mobile services
      ["sample", "Echo"],
      ["realtime", "Publish"],
      ["unknown", "Foo"],
      // Prototype / malformed names
      ["identity", "__proto__"],
      ["identity", "constructor"],
      ["__proto__", "SignInPassword"],
      ["identity", "signInPassword"], // must be exact PascalCase
      // Staff / ops RPCs
      ["identity", "OpsStaff"],
      ["identity", "OpsAccountFacts"],
      ["identity", "OpsResetMfa"],
      ["identity", "GrantStaffRole"],
      ["identity", "RevokeStaffRole"],
      ["people", "OpsSetUniversityLive"],
      ["people", "OpsOpenAllUniversities"],
      ["trust", "OpsQueue"],
      ["trust", "SanctionUser"],
      ["trust", "SanctionOrg"],
      ["trust", "LiftSanction"],
      ["trust", "OpsConfigKeys"],
      ["trust", "OpsSetConfig"],
      ["trust", "FeedbackQueue"],
      ["trust", "OpsAuditExport"],
      ["work", "OpsSkills"],
      ["work", "OpsCredentialQueue"],
      ["work", "OpsReviewFlagQueue"],
      ["ranking", "RankingFlagQueue"],
      ["ranking", "AddExamPeriod"],
      ["community", "OpsSocieties"],
      ["community", "DecideSociety"],
      ["credentials", "OpsCvRecords"],
      ["credentials", "OpsRevokeCv"],
      ["credentials", "OpsRecordEntry"],
      ["market", "OpsOrgs"],
      ["market", "DecideOrg"],
      ["market", "OpsUniQueue"],
      ["billing", "OpsBillingSearch"],
      ["billing", "OpsGrant"],
      ["billing", "OpsRefund"],
      ["billing", "OpsSetPlanPrice"],
      ["billing", "OpsTicketPayouts"],
      // Internal service-to-service, webhooks, and privileged system RPCs
      ["identity", "StaffRolesOf"],
      ["identity", "EmailsOf"],
      ["identity", "ResolveEmails"],
      ["identity", "SendAddressCode"],
      ["identity", "SanctionUser"],
      ["identity", "CompleteGithubLink"],
      ["people", "Relations"],
      ["people", "ResolveUsernames"],
      ["people", "FilterByName"],
      ["people", "ReportTargets"],
      ["content", "VisiblePosts"],
      ["content", "CanListenFeed"],
      ["content", "ReportTargets"],
      ["notify", "SendTransactional"],
      ["notify", "QueueOpsAlert"],
      ["trust", "ConfigValues"],
      ["trust", "RecordServiceSignal"],
      ["media", "PutFile"],
      ["media", "CheckFiles"],
      ["media", "StorageUsage"],
      ["messaging", "CanListen"],
      ["messaging", "OpenContactThread"],
      ["work", "RecordGithubWebhook"],
      ["work", "CvFacts"],
      ["work", "OpeningItems"],
      ["ranking", "TiersOf"],
      ["ranking", "ScoredStudents"],
      ["community", "CanListenEvent"],
      ["community", "GuestContacts"],
      ["credentials", "RecordCvExport"],
      ["credentials", "RecordPdfExport"],
      ["credentials", "CheckRateLimit"],
      ["market", "ApiCandidate"],
      ["market", "NoticeFacts"],
      ["billing", "ConsumeQuota"],
      ["billing", "ReleaseQuota"],
      ["billing", "RecordGatewayEvent"],
    ];

    const invoker = vi.fn<RpcInvoker>();
    for (const [service, method] of blocked) {
      const res = await invokeMobileRpc({
        service,
        method,
        rawBody: "{}",
        headers: new Headers({ authorization: "Bearer valid-token" }),
        invoker,
      });
      expect(res.status, `${service}/${method} should be 403`).toBe(403);
      expect(res.body).toEqual({
        error: {
          code: "forbidden",
          reason: "method_not_allowed",
          message: "This endpoint isn't available.",
        },
      });
    }
    expect(invoker).not.toHaveBeenCalled();
  });

  it("passes cleanly through proxy.ts gate (isPublicPath)", () => {
    expect(isPublicPath("/api/mobile/health")).toBe(true);
    expect(isPublicPath("/api/mobile/rpc/identity/SignInPassword")).toBe(true);
    expect(isPublicPath("/api/mobile/pdf/cv")).toBe(true);
    expect(isPublicPath("/api/mobile/pdf/record")).toBe(true);
  });
});

describe("mobile-gateway auth & header forwarding", () => {
  it("extracts Bearer tokens, request IDs, and idempotency keys safely", () => {
    expect(extractBearerToken(new Headers({ authorization: "Bearer abc.def.ghi" }))).toBe("abc.def.ghi");
    expect(extractBearerToken(new Headers({ authorization: "bearer tok_123" }))).toBe("tok_123");
    expect(extractBearerToken(new Headers({ authorization: "Basic abc" }))).toBeNull();
    expect(extractBearerToken(new Headers({ authorization: "Bearer   " }))).toBeNull();
    expect(extractBearerToken(new Headers())).toBeNull();

    expect(extractRequestId(new Headers({ "x-request-id": "req_12345678" }))).toBe("req_12345678");
    const minted = extractRequestId(new Headers({ "x-request-id": "bad id with spaces!" }));
    expect(minted).toMatch(/^[0-9a-f-]{36}$/);

    expect(extractIdempotencyKey(new Headers({ "idempotency-key": "idem-key-1" }))).toBe("idem-key-1");
    expect(extractIdempotencyKey(new Headers({ "idempotency-key": "   " }))).toBeNull();
  });

  it("rejects authenticated RPCs without Bearer token with 401 and never invokes service", async () => {
    const invoker = vi.fn<RpcInvoker>();
    const res = await invokeMobileRpc({
      service: "people",
      method: "GetShell",
      rawBody: "{}",
      headers: new Headers(),
      invoker,
    });
    expect(res.status).toBe(401);
    expect(res.body).toEqual({
      error: {
        code: "no_session",
        reason: "not_signed_in",
        message: NO_SESSION_MESSAGE,
      },
    });
    expect(invoker).not.toHaveBeenCalled();
  });

  it("does NOT forward Bearer token on public RPCs even if a stale header is attached", async () => {
    const invoker = vi.fn<RpcInvoker>(async () =>
      create(SignInPasswordResponseSchema, {
        session: {
          accessToken: "at-1",
          refreshToken: "rt-1",
          expiresInSeconds: 600,
          sessionId: "sid-1",
          aal: "aal1",
        },
        twoFactorRequired: false,
      }),
    );

    const res = await invokeMobileRpc({
      service: "identity",
      method: "SignInPassword",
      rawBody: JSON.stringify({ email: "student@lums.edu.pk", password: "secret" }),
      headers: new Headers({
        authorization: "Bearer stale-expired-jwt",
        "x-request-id": "mob_req_12345",
        "idempotency-key": "idem_999",
      }),
      invoker,
    });

    expect(res.status).toBe(200);
    expect(res.requestId).toBe("mob_req_12345");
    expect(invoker).toHaveBeenCalledOnce();
    const [, reqMsg, meta] = invoker.mock.calls[0]!;
    expect(reqMsg).toMatchObject({
      ...create(SignInPasswordRequestSchema, { email: "student@lums.edu.pk", password: "secret" }),
      deviceHash: expect.stringMatching(/^[0-9a-f]{64}$/),
    });
    expect(meta).toEqual({
      requestId: "mob_req_12345",
      userToken: null,
      idempotencyKey: "idem_999",
    });
    expect(res.body).toEqual({
      session: {
        accessToken: "at-1",
        refreshToken: "rt-1",
        expiresInSeconds: 600,
        sessionId: "sid-1",
        aal: "aal1",
      },
      twoFactorRequired: false,
    });
  });

  it("forwards Bearer token, x-request-id, and idempotency-key via bind() through the RPC route handler", async () => {
    bindMock.mockReset();
    const createUploadMock = vi.fn<(req: unknown, opts?: CallOptions) => Promise<unknown>>(async () =>
      create(CreateUploadResponseSchema, {
        url: "https://blob.example/upload?sig=1",
        path: "user-1/file.webp",
        headers: { "x-ms-blob-type": "BlockBlob" },
        expiresAt: "2026-12-23T05:00:00Z",
      }),
    );
    bindMock.mockReturnValue({ createUpload: createUploadMock });

    const { POST } = await import("@/app/api/mobile/rpc/[service]/[method]/route");
    const req = new Request("http://localhost:3000/api/mobile/rpc/media/CreateUpload", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        authorization: "Bearer user-jwt-abc",
        "x-request-id": "req_route_001",
        "idempotency-key": "idem_upload_001",
      },
      body: JSON.stringify({ bucket: "post-media", mime: "image/webp", bytes: "204800", folder: "" }),
    });

    const response = await POST(req, { params: Promise.resolve({ service: "media", method: "CreateUpload" }) });
    expect(response.status).toBe(200);
    expect(response.headers.get("x-request-id")).toBe("req_route_001");
    expect(response.headers.get("cache-control")).toBe("no-store");

    expect(bindMock).toHaveBeenCalledWith(MOBILE_SERVICES.media, {
      requestId: "req_route_001",
      userToken: "user-jwt-abc",
    });
    expect(createUploadMock).toHaveBeenCalledOnce();
    const [calledReq, calledOpts] = createUploadMock.mock.calls[0]!;
    expect(calledReq).toMatchObject(
      create(CreateUploadRequestSchema, {
        bucket: "post-media",
        mime: "image/webp",
        bytes: BigInt(204800),
        folder: "",
      }),
    );
    expect(calledOpts).toEqual({ headers: { "idempotency-key": "idem_upload_001" } });

    const json = await response.json();
    expect(json).toEqual({
      url: "https://blob.example/upload?sig=1",
      path: "user-1/file.webp",
      headers: { "x-ms-blob-type": "BlockBlob" },
      expiresAt: "2026-12-23T05:00:00Z",
    });
  });

  it("overwrites client-supplied ipHash server-side on identity auth/agreement RPCs and strips internal ProfileCards metadata", async () => {
    const signInInvoker = vi.fn<RpcInvoker>(async () =>
      create(SignInPasswordResponseSchema, { twoFactorRequired: false }),
    );
    await invokeMobileRpc({
      service: "identity",
      method: "SignInPassword",
      rawBody: JSON.stringify({
        email: "student@lums.edu.pk",
        password: "secret",
        ipHash: "spoofed-client-hash",
      }),
      headers: new Headers({
        "x-forwarded-for": "203.0.113.42, 10.0.0.1",
        "user-agent": "SkilientMobile/1.0 (Android)",
      }),
      invoker: signInInvoker,
    });
    const [, signInMsg] = signInInvoker.mock.calls[0]!;
    const expectedIpHash = hashIp("203.0.113.42") ?? "";
    expect(signInMsg).toMatchObject({
      email: "student@lums.edu.pk",
      ipHash: expectedIpHash,
      userAgent: "SkilientMobile/1.0 (Android)",
      deviceHash: sha256Hex(`skilient-mobile-device:${expectedIpHash}:SkilientMobile/1.0 (Android)`),
    });

    // Preserves a valid client-supplied 64-hex deviceHash untouched
    const validDeviceHash = "a".repeat(64);
    await invokeMobileRpc({
      service: "identity",
      method: "SignInPassword",
      rawBody: JSON.stringify({
        email: "student@lums.edu.pk",
        password: "secret",
        deviceHash: validDeviceHash,
      }),
      headers: new Headers({ "x-forwarded-for": "203.0.113.42" }),
      invoker: signInInvoker,
    });
    const [, secondSignInMsg] = signInInvoker.mock.calls[1]!;
    expect(secondSignInMsg).toMatchObject({ deviceHash: validDeviceHash });

    const agreementInvoker = vi.fn<RpcInvoker>(async () => create(AcceptAgreementResponseSchema, {}));
    await invokeMobileRpc({
      service: "identity",
      method: "AcceptAgreement",
      rawBody: JSON.stringify({ version: 2, ipHash: "spoofed-hash" }),
      headers: new Headers({
        authorization: "Bearer valid-tok",
        "x-real-ip": "198.51.100.7",
      }),
      invoker: agreementInvoker,
    });
    const [, agreementMsg] = agreementInvoker.mock.calls[0]!;
    expect(agreementMsg).toMatchObject(
      create(AcceptAgreementRequestSchema, { version: 2, ipHash: hashIp("198.51.100.7") ?? "" }),
    );

    const cardsRes = await invokeMobileRpc({
      service: "people",
      method: "ProfileCards",
      rawBody: JSON.stringify({ userIds: ["u-1"] }),
      headers: new Headers({ authorization: "Bearer valid-tok" }),
      invoker: async () =>
        create(ProfileCardsResponseSchema, {
          users: [
            {
              userId: "u-1",
              username: "ali",
              fullName: "Ali Khan",
              avatarPath: "u-1/a.webp",
              department: "CS",
              graduationYear: 2027,
              universityId: "uni-1",
              universityName: "LUMS",
              role: "student",
              status: "active",
              visibility: "friends",
              onboardingComplete: true,
              leaderboardOptOut: true,
            },
          ],
        }),
    });
    expect(cardsRes.status).toBe(200);
    expect(cardsRes.body).toEqual({
      users: [
        {
          userId: "u-1",
          username: "ali",
          fullName: "Ali Khan",
          avatarPath: "u-1/a.webp",
          department: "CS",
          graduationYear: 2027,
          universityId: "uni-1",
          universityName: "LUMS",
        },
      ],
    });
  });
});

describe("mobile-gateway protobuf JSON round-trip & body validation", () => {
  it("serializes enums, int64/optional int64, and oneofs faithfully", async () => {
    // Enum round-trip
    const gateRes = await invokeMobileRpc({
      service: "identity",
      method: "GetGateState",
      rawBody: "",
      headers: new Headers({ authorization: "Bearer tok" }),
      invoker: async () =>
        create(GetGateStateResponseSchema, {
          hasProfile: true,
          role: AccountRole.STUDENT,
          universityId: "uni-1",
          onboardingComplete: true,
          onboardingStep: 6,
          agreementVersion: 2,
          agreementAccepted: true,
          emailAllowed: true,
          status: "active",
          portals: { recruiter: false, university: false },
          hasAcceptedBefore: true,
        }),
    });
    expect(gateRes.status).toBe(200);
    expect(gateRes.body).toMatchObject({
      hasProfile: true,
      role: "ACCOUNT_ROLE_STUDENT",
      onboardingComplete: true,
      onboardingStep: 6,
      portals: { recruiter: false, university: false },
    });

    // int64 + optional int64 round-trip
    const rankRes = await invokeMobileRpc({
      service: "ranking",
      method: "LeaderboardMe",
      rawBody: JSON.stringify({ scope: "global", bucket: "all" }),
      headers: new Headers({ authorization: "Bearer tok" }),
      invoker: async () =>
        create(LeaderboardMeResponseSchema, {
          optedOut: false,
          ranked: true,
          scored: true,
          total: 84.5,
          tier: "spark",
          held: false,
          rank: BigInt(12),
          place: BigInt(12),
          weeklyChange: BigInt(3),
          size: BigInt(1500),
        }),
    });
    expect(rankRes.status).toBe(200);
    expect(rankRes.body).toMatchObject({
      optedOut: false,
      ranked: true,
      scored: true,
      total: 84.5,
      tier: "spark",
      held: false,
      rank: "12",
      place: "12",
      weeklyChange: "3",
      size: "1500",
    });

    // oneof round-trip
    const profRes = await invokeMobileRpc({
      service: "people",
      method: "GetProfile",
      rawBody: JSON.stringify({ username: "ali" }),
      headers: new Headers({ authorization: "Bearer tok" }),
      invoker: async () =>
        create(GetProfileResponseSchema, {
          result: {
            case: "full",
            value: create(GetProfileResponse_FullSchema, {
              userId: "u-1",
              username: "ali",
              fullName: "Ali Khan",
              isOwner: false,
            }),
          },
        }),
    });
    expect(profRes.status).toBe(200);
    expect((profRes.body as Record<string, unknown>).full).toMatchObject({
      userId: "u-1",
      username: "ali",
      fullName: "Ali Khan",
      isOwner: false,
    });
  });

  it("rejects malformed JSON, non-object JSON, bad field types, and oversized payloads", async () => {
    const invoker = vi.fn<RpcInvoker>();
    const authHeaders = new Headers({ authorization: "Bearer tok" });

    const badJson = await invokeMobileRpc({
      service: "people",
      method: "GetShell",
      rawBody: "{not valid json",
      headers: authHeaders,
      invoker,
    });
    expect(badJson.status).toBe(400);
    expect(badJson.body).toMatchObject({ error: { code: "invalid_input", reason: "invalid_json" } });

    const arrayJson = await invokeMobileRpc({
      service: "people",
      method: "GetShell",
      rawBody: "[1, 2, 3]",
      headers: authHeaders,
      invoker,
    });
    expect(arrayJson.status).toBe(400);
    expect(arrayJson.body).toMatchObject({ error: { code: "invalid_input", reason: "invalid_json" } });

    const badType = await invokeMobileRpc({
      service: "media",
      method: "CreateUpload",
      rawBody: JSON.stringify({ bucket: "post-media", mime: "image/webp", bytes: "not-a-number" }),
      headers: authHeaders,
      invoker,
    });
    expect(badType.status).toBe(400);
    expect(badType.body).toMatchObject({ error: { code: "invalid_input", reason: "invalid_payload" } });

    const huge = await invokeMobileRpc({
      service: "people",
      method: "GetShell",
      rawBody: " ".repeat(MAX_MOBILE_RPC_BODY_BYTES + 10),
      headers: authHeaders,
      invoker,
    });
    expect(huge.status).toBe(413);
    expect(huge.body).toMatchObject({ error: { code: "invalid_input", reason: "payload_too_large" } });

    expect(invoker).not.toHaveBeenCalled();
  });
});

describe("mobile-gateway refusal & ConnectError mapping", () => {
  it("maps ConnectError with x-refusal and x-refusal-values to proper HTTP status and envelope", () => {
    const err = new ConnectError("refused", Code.ResourceExhausted, {
      "x-refusal": "rate_limited",
      "x-refusal-values": JSON.stringify([30, "minutes"]),
    });
    const mapped = mapGatewayError(err, "identity");
    expect(mapped.status).toBe(429);
    expect(mapped.refused).toBe(true);
    expect(mapped.body.error.code).toBe("rate_limited");
    expect(mapped.body.error.reason).toBe("rate_limited");
    expect(mapped.body.error.values).toEqual([30, "minutes"]);
  });

  it("maps Connect codes cleanly to 400/401/403/404/409/429/500/503", () => {
    expect(mapGatewayError(new ServiceError("people", "bad_handle", Code.InvalidArgument, []), "people").status).toBe(400);
    expect(mapGatewayError(new ServiceError("identity", "user_token_invalid", Code.Unauthenticated, []), "identity")).toMatchObject({
      status: 401,
      body: { error: { code: "no_session", reason: "user_token_invalid", message: NO_SESSION_MESSAGE } },
    });
    expect(mapGatewayError(new ServiceError("work", "not_allowed", Code.PermissionDenied, []), "work").status).toBe(403);
    expect(mapGatewayError(new ServiceError("content", "post_missing", Code.NotFound, []), "content").status).toBe(404);
    expect(mapGatewayError(new ServiceError("people", "username_taken", Code.AlreadyExists, []), "people").status).toBe(409);
    expect(mapGatewayError(new ServiceError("work", "venture_closed", Code.FailedPrecondition, []), "work").status).toBe(409);
    expect(mapGatewayError(new ServiceError("identity", "too_fast", Code.ResourceExhausted, []), "identity").status).toBe(429);

    const unavail = mapGatewayError(new ConnectError("dial tcp refused", Code.Unavailable), "content");
    expect(unavail.status).toBe(503);
    expect(unavail.body).toEqual({
      error: { code: "unavailable", reason: "service_unavailable", message: UNAVAILABLE_MESSAGE },
    });

    const internal = mapGatewayError(new ConnectError("pg secret leak", Code.Internal), "content");
    expect(internal.status).toBe(500);
    expect(internal.body).toEqual({
      error: { code: "unavailable", reason: "internal_error", message: UNAVAILABLE_MESSAGE },
    });
    expect(JSON.stringify(internal.body)).not.toContain("secret");
  });

  it("omits values when empty in error envelopes", () => {
    const mapped = mapGatewayError(new ServiceError("work", "not_found", Code.NotFound, []), "work");
    expect("values" in mapped.body.error).toBe(false);
  });
});

describe("GET /api/mobile/health", () => {
  it("normalizes HTTP realtime URL to ws/wss /realtime, reports mediaConfigured, turnstileSiteKey, and googleClientId", () => {
    expect(
      buildMobileHealth({
        NEXT_PUBLIC_REALTIME_URL: "https://realtime.skilient.com/",
        NEXT_PUBLIC_MEDIA_URL: "https://media.skilient.com/",
        NEXT_PUBLIC_TURNSTILE_SITE_KEY: "0x4AAAAAAFFbJwq6Iyo1_JPY",
        GOOGLE_CLIENT_ID: "79517431048-test.apps.googleusercontent.com",
      }),
    ).toEqual({
      ok: true,
      apiVersion: 1,
      realtimeUrl: "wss://realtime.skilient.com/realtime",
      mediaConfigured: true,
      mediaUrl: "https://media.skilient.com",
      turnstileSiteKey: "0x4AAAAAAFFbJwq6Iyo1_JPY",
      googleClientId: "79517431048-test.apps.googleusercontent.com",
    });

    expect(
      buildMobileHealth({
        REALTIME_URL: "http://10.0.2.2:18111/realtime",
        TURNSTILE_SITE_KEY: "0x4TESTKEY",
        NEXT_PUBLIC_GOOGLE_CLIENT_ID: "pub-google-id",
      }),
    ).toEqual({
      ok: true,
      apiVersion: 1,
      realtimeUrl: "ws://10.0.2.2:18111/realtime",
      mediaConfigured: false,
      mediaUrl: null,
      turnstileSiteKey: "0x4TESTKEY",
      googleClientId: "pub-google-id",
    });

    expect(buildMobileHealth({})).toEqual({
      ok: true,
      apiVersion: 1,
      realtimeUrl: null,
      mediaConfigured: false,
      mediaUrl: null,
      turnstileSiteKey: null,
      googleClientId: null,
    });
  });

  it("returns 200 JSON with Cache-Control: no-store from the route handler", async () => {
    const { GET } = await import("@/app/api/mobile/health/route");
    const res = await GET(new Request("http://localhost:3000/api/mobile/health", { headers: { "x-request-id": "health_req_1" } }));
    expect(res.status).toBe(200);
    expect(res.headers.get("cache-control")).toBe("no-store");
    expect(res.headers.get("x-request-id")).toBe("health_req_1");
    const body = (await res.json()) as Record<string, unknown>;
    expect(body.ok).toBe(true);
    expect(body.apiVersion).toBe(1);
    expect(typeof body.mediaConfigured).toBe("boolean");
    expect("turnstileSiteKey" in body).toBe(true);
    expect("googleClientId" in body).toBe(true);
  });
});

describe("GET /auth/callback mobile Google OAuth bounce", () => {
  it("bounces mob_* OAuth state with code to skilient://auth/google with CSP nonce and fallback link", async () => {
    const { NextRequest } = await import("next/server");
    const { GET } = await import("@/app/auth/callback/route");
    const req = new NextRequest(
      "https://skilient.com/auth/callback?state=mob_teststate1234567890&code=4%2F0AfJohX_code",
      { headers: { "x-nonce": "nonceVal123+==", "x-request-id": "oauth_mob_1" } },
    );
    const res = await GET(req);
    expect(res.status).toBe(200);
    expect(res.headers.get("content-type")).toBe("text/html; charset=utf-8");
    expect(res.headers.get("cache-control")).toBe("no-store");
    expect(res.headers.get("x-request-id")).toBe("oauth_mob_1");
    const html = await res.text();
    expect(html).toContain('nonce="nonceVal123+=="');
    expect(html).toContain("skilient://auth/google?state=mob_teststate1234567890&amp;code=4%2F0AfJohX_code");
    expect(html).toContain("Return to Skilient");
  });

  it("bounces mob_* OAuth error to skilient://auth/google with error param", async () => {
    const { NextRequest } = await import("next/server");
    const { GET } = await import("@/app/auth/callback/route");
    const req = new NextRequest(
      "https://skilient.com/auth/callback?state=mob_teststate1234567890&error=access_denied",
    );
    const res = await GET(req);
    expect(res.status).toBe(200);
    const html = await res.text();
    expect(html).toContain("skilient://auth/google?state=mob_teststate1234567890&amp;error=access_denied");
  });

  it("keeps non-mob web OAuth errors redirecting to /signin untouched", async () => {
    const { NextRequest } = await import("next/server");
    const { GET } = await import("@/app/auth/callback/route");
    const req = new NextRequest("https://skilient.com/auth/callback?state=webstate1234567890&error=access_denied", {
      headers: { host: "skilient.com", "x-forwarded-proto": "https" },
    });
    const res = await GET(req);
    expect(res.status).toBe(303);
    expect(res.headers.get("location")).toBe("https://skilient.com/signin?error=google");
  });
});

describe("GET /api/mobile/turnstile & /.well-known/assetlinks.json", () => {
  const originalSiteKey = process.env.NEXT_PUBLIC_TURNSTILE_SITE_KEY;
  const originalTurnstileKey = process.env.TURNSTILE_SITE_KEY;
  const originalAppLinks = process.env.ANDROID_APP_LINK_SHA256_FINGERPRINTS;

  afterEach(() => {
    if (originalSiteKey === undefined) delete process.env.NEXT_PUBLIC_TURNSTILE_SITE_KEY;
    else process.env.NEXT_PUBLIC_TURNSTILE_SITE_KEY = originalSiteKey;
    if (originalTurnstileKey === undefined) delete process.env.TURNSTILE_SITE_KEY;
    else process.env.TURNSTILE_SITE_KEY = originalTurnstileKey;
    if (originalAppLinks === undefined) delete process.env.ANDROID_APP_LINK_SHA256_FINGERPRINTS;
    else process.env.ANDROID_APP_LINK_SHA256_FINGERPRINTS = originalAppLinks;
  });

  it("renders Turnstile HTML host page with CSP nonce, theme, sanitized action, and JS channel bridge", async () => {
    process.env.NEXT_PUBLIC_TURNSTILE_SITE_KEY = "0x4AAAAAAFFbJwq6Iyo1_JPY";
    const { GET } = await import("@/app/api/mobile/turnstile/route");
    const res = await GET(
      new Request("http://localhost:3000/api/mobile/turnstile?theme=dark&action=email_code", {
        headers: { "x-nonce": "abc123XYZ+==", "x-request-id": "ts_req_01" },
      }),
    );
    expect(res.status).toBe(200);
    expect(res.headers.get("content-type")).toBe("text/html; charset=utf-8");
    expect(res.headers.get("cache-control")).toBe("no-store");
    expect(res.headers.get("x-request-id")).toBe("ts_req_01");
    const html = await res.text();
    expect(html).toContain('nonce="abc123XYZ+=="');
    expect(html).toContain("0x4AAAAAAFFbJwq6Iyo1_JPY");
    expect(html).toContain('"email_code"');
    expect(html).toContain("#09090D");
    expect(html).toContain("SkilientTurnstile.postMessage");
    expect(html).toContain("https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit");
  });

  it("sanitizes invalid theme/action/nonce query inputs on /api/mobile/turnstile", async () => {
    process.env.NEXT_PUBLIC_TURNSTILE_SITE_KEY = "0x4TEST";
    const { GET } = await import("@/app/api/mobile/turnstile/route");
    const res = await GET(
      new Request("http://localhost:3000/api/mobile/turnstile?theme=light&action=<script>alert(1)</script>", {
        headers: { "x-nonce": '"><script>' },
      }),
    );
    const html = await res.text();
    expect(html).toContain("#F3F5FA");
    expect(html).not.toContain("<script>alert(1)</script>");
    expect(html).not.toContain('nonce=""><script>');
    expect(html).toContain('"signin"');
  });

  it("serves valid Android Digital Asset Links JSON with default + env SHA-256 fingerprints", async () => {
    const extraFp = "11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00";
    process.env.ANDROID_APP_LINK_SHA256_FINGERPRINTS = `${extraFp.toLowerCase()}, invalid-fp`;
    const { GET } = await import("@/app/.well-known/assetlinks.json/route");
    const res = await GET();
    expect(res.status).toBe(200);
    expect(res.headers.get("content-type")).toContain("application/json");
    expect(isPublicPath("/.well-known/assetlinks.json")).toBe(true);
    const body = (await res.json()) as {
      relation: string[];
      target: { namespace: string; package_name: string; sha256_cert_fingerprints: string[] };
    }[];
    expect(body).toHaveLength(1);
    expect(body[0]?.relation).toEqual(["delegate_permission/common.handle_all_urls"]);
    expect(body[0]?.target.namespace).toBe("android_app");
    expect(body[0]?.target.package_name).toBe("com.skilient.skilient_mobile");
    expect(body[0]?.target.sha256_cert_fingerprints).toEqual([
      "E8:4E:D6:B2:FD:E4:36:FE:0A:6C:53:55:7F:44:14:57:B7:25:C1:3D:AE:F5:CB:F7:81:11:BE:2C:FE:DD:5D:54",
      extraFp,
    ]);
  });
});

describe("mobile PDF routes (Bearer auth & MAC export)", () => {
  const originalSecret = process.env.CV_EXPORT_SECRET;
  const originalFetch = globalThis.fetch;

  beforeEach(() => {
    bindMock.mockReset();
    verifyAccessTokenMock.mockReset();
    renderCvPdfMock.mockReset();
    renderRecordPdfMock.mockReset();
    certificateHtmlMock.mockReset();
    transcriptHtmlMock.mockReset();
    process.env.CV_EXPORT_SECRET = "test-cv-export-secret";
  });

  afterEach(() => {
    if (originalSecret === undefined) delete process.env.CV_EXPORT_SECRET;
    else process.env.CV_EXPORT_SECRET = originalSecret;
    globalThis.fetch = originalFetch;
  });

  it("POST /api/mobile/pdf/cv rejects missing or invalid Bearer token with 401", async () => {
    verifyAccessTokenMock.mockResolvedValue(null);
    const { POST } = await import("@/app/api/mobile/pdf/cv/route");
    const res = await POST(
      new Request("http://localhost:3000/api/mobile/pdf/cv", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ recordId: "11111111-1111-4111-8111-111111111111", template: "standard", paper: "a4" }),
      }),
    );
    expect(res.status).toBe(401);
    expect(await res.json()).toEqual({
      error: { code: "no_session", reason: "not_signed_in", message: NO_SESSION_MESSAGE },
    });
  });

  it("POST /api/mobile/pdf/cv exports PDF with Bearer auth and records CV_EXPORT_SECRET HMAC", async () => {
    const userId = "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa";
    const recordId = "11111111-1111-4111-8111-111111111111";
    const exportId = "22222222-2222-4222-8222-222222222222";
    const pdfBytes = new Uint8Array([0x25, 0x50, 0x44, 0x46, 0x2d, 0x31, 0x2e, 0x37]);

    verifyAccessTokenMock.mockResolvedValue({ sub: userId, aal: "aal1", sid: "s1", exp: 9999999999, gate: null, rst: null });
    renderCvPdfMock.mockResolvedValue(pdfBytes);

    const recordCvExport = vi.fn(async () => ({}));
    const credClient = {
      cvExportRights: vi.fn(async () => ({ pdfExport: true, templates: true })),
      checkRateLimit: vi.fn(async () => ({ allowed: true })),
      myCv: vi.fn(async () => ({
        json: JSON.stringify({
          records: [
            {
              id: recordId,
              code: "SKL-ABCD-1234",
              issued_at: "2026-12-01T00:00:00Z",
              revoked_at: null,
              snapshot: { holder: { name: "Ali" } },
            },
          ],
        }),
      })),
      recordCvExport,
    };
    const mediaClient = {
      createUpload: vi.fn(async () => ({
        url: "https://blob.example/put",
        path: `${userId}/${exportId}.pdf`,
        headers: { "x-ms-blob-type": "BlockBlob" },
      })),
      downloadLinks: vi.fn(async () => ({
        links: [{ path: `${userId}/${exportId}.pdf`, url: "https://blob.example/get?sig=60s" }],
      })),
    };
    bindMock.mockImplementation((svc: unknown) => {
      if (svc === MOBILE_SERVICES.credentials) return credClient;
      if (svc === MOBILE_SERVICES.media) return mediaClient;
      throw new Error("unexpected service");
    });
    globalThis.fetch = vi.fn(async () => new Response(null, { status: 201 })) as unknown as typeof fetch;

    const { POST } = await import("@/app/api/mobile/pdf/cv/route");
    const res = await POST(
      new Request("http://localhost:3000/api/mobile/pdf/cv", {
        method: "POST",
        headers: {
          "content-type": "application/json",
          authorization: "Bearer valid-mobile-jwt",
          "x-request-id": "pdf_cv_req_1",
        },
        body: JSON.stringify({ recordId, template: "standard", paper: "a4" }),
      }),
    );

    expect(res.status).toBe(200);
    const body = (await res.json()) as { url: string; sha256: string; bytes: number };
    expect(body.url).toBe("https://blob.example/get?sig=60s");
    expect(body.bytes).toBe(pdfBytes.byteLength);

    const expectedMac = createHmac("sha256", "test-cv-export-secret")
      .update(`${exportId}|${recordId}|standard|a4|${body.sha256}|${pdfBytes.byteLength}`)
      .digest("hex");
    expect(recordCvExport).toHaveBeenCalledWith({
      exportId,
      recordId,
      template: "standard",
      paper: "a4",
      pdfHash: body.sha256,
      bytes: pdfBytes.byteLength,
      mac: expectedMac,
    });
  });

  it("POST /api/mobile/pdf/record rejects missing Bearer token with 401", async () => {
    verifyAccessTokenMock.mockResolvedValue(null);
    const { POST } = await import("@/app/api/mobile/pdf/record/route");
    const res = await POST(
      new Request("http://localhost:3000/api/mobile/pdf/record", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ kind: "transcript" }),
      }),
    );
    expect(res.status).toBe(401);
    expect(await res.json()).toEqual({
      error: { code: "no_session", reason: "not_signed_in", message: NO_SESSION_MESSAGE },
    });
  });

  it("POST /api/mobile/pdf/record streams PDF with Bearer auth and records CV_EXPORT_SECRET HMAC", async () => {
    const userId = "bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb";
    const entryId = "33333333-3333-4333-8333-333333333333";
    const pdfBytes = new Uint8Array([0x25, 0x50, 0x44, 0x46, 0x2d, 0x31, 0x2e, 0x37]);

    verifyAccessTokenMock.mockResolvedValue({ sub: userId, aal: "aal1", sid: "s2", exp: 9999999999, gate: null, rst: null });
    certificateHtmlMock.mockResolvedValue("<html>cert</html>");
    renderRecordPdfMock.mockResolvedValue(pdfBytes);

    const recordPdfExport = vi.fn(async () => ({}));
    const credClient = {
      checkRateLimit: vi.fn(async () => ({ allowed: true })),
      myRecord: vi.fn(async () => ({
        json: JSON.stringify({
          entries: [
            {
              id: entryId,
              kind: "event",
              title: "Hackathon Winner",
              issuer_name: "LUMS ACM",
              line: "First place",
              occurred_on: "2026-11-15",
              code: "REC-XYZ1-9999",
              status: "sealed",
              hidden: false,
              academic_year: 2026,
            },
          ],
        }),
      })),
      recordPdfExport,
    };
    const peopleClient = {
      profileCards: vi.fn(async () => ({
        users: [{ userId, fullName: "Sara Ahmed", universityName: "LUMS", department: "Computer Science" }],
      })),
    };
    bindMock.mockImplementation((svc: unknown) => {
      if (svc === MOBILE_SERVICES.credentials) return credClient;
      if (svc === MOBILE_SERVICES.people) return peopleClient;
      throw new Error("unexpected service");
    });

    const { POST } = await import("@/app/api/mobile/pdf/record/route");
    const res = await POST(
      new Request("http://localhost:3000/api/mobile/pdf/record", {
        method: "POST",
        headers: {
          "content-type": "application/json",
          authorization: "Bearer valid-mobile-jwt",
          "x-request-id": "pdf_rec_req_1",
        },
        body: JSON.stringify({ kind: "certificate", entryId }),
      }),
    );

    expect(res.status).toBe(200);
    expect(res.headers.get("content-type")).toBe("application/pdf");
    expect(res.headers.get("content-disposition")).toContain("skilient-certificate-REC-XYZ1-9999.pdf");
    const exportId = res.headers.get("x-record-export");
    const sha256 = res.headers.get("x-record-sha256");
    expect(exportId).toBeTruthy();
    expect(sha256).toHaveLength(64);
    const outBytes = new Uint8Array(await res.arrayBuffer());
    expect(outBytes).toEqual(pdfBytes);

    const expectedMac = createHmac("sha256", "test-cv-export-secret")
      .update(`${exportId}|certificate|${entryId}|REC-XYZ1-9999|${sha256}|${pdfBytes.byteLength}`)
      .digest("hex");
    expect(recordPdfExport).toHaveBeenCalledWith({
      exportId,
      kind: "certificate",
      entryId,
      codes: ["REC-XYZ1-9999"],
      pdfHash: sha256,
      bytes: pdfBytes.byteLength,
      mac: expectedMac,
    });
  });
});
