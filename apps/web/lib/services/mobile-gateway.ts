import "server-only";

import { fromJson, toJson, type DescMethod, type DescService, type JsonValue, type Message } from "@bufbuild/protobuf";
import { Code, type CallOptions } from "@connectrpc/connect";
import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { MediaService } from "@skilient/contracts/media/v1/media_pb";
import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { RankingService } from "@skilient/contracts/ranking/v1/ranking_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { logger } from "@/lib/log";
import { newRequestId, REQUEST_ID_HEADER } from "@/lib/request-id";
import { hashIp, sha256Hex } from "@/lib/security/hash";
import { clientIp, userAgent } from "@/lib/security/request-meta";
import { NO_SESSION_MESSAGE, translate, UNAVAILABLE_MESSAGE } from "./refusals";
import { bind, ServiceError, toServiceError } from "./transport";

/**
 * Stateless, zero-business-logic Mobile API Gateway (docs/azure/prd.md):
 * Translates Bearer-authenticated JSON requests from mobile clients into signed ConnectRPC calls
 * to internal core-a/core-b services using server-side SERVICE_TOKEN_KEY via bind().
 *
 * Security invariants:
 * - Explicit allowlist only: every internal, staff, ops, webhook, and billing-admin RPC is denied (403).
 * - Public RPCs never forward a user Bearer token (prevents expired tokens from failing Refresh/SignIn).
 * - Authenticated RPCs require `Authorization: Bearer <token>` (401 when absent).
 */

export const MOBILE_API_VERSION = 1;
export const MAX_MOBILE_RPC_BODY_BYTES = 1_048_576;

export type MobileAuthMode = "public" | "authenticated";

export const MOBILE_SERVICES = {
  identity: IdentityService,
  people: PeopleService,
  content: ContentService,
  notify: NotifyService,
  trust: TrustService,
  media: MediaService,
  messaging: MessagingService,
  work: WorkService,
  ranking: RankingService,
  community: CommunityService,
  credentials: CredentialsService,
  market: MarketService,
  billing: BillingService,
} as const satisfies Record<string, DescService>;

export type MobileServiceName = keyof typeof MOBILE_SERVICES;

/**
 * Explicit allowlist of mobile-accessible RPCs per service, keyed by exact Protobuf PascalCase method name.
 * Every method not listed here (all Ops*, staff, internal service-to-service, webhook, and billing-admin RPCs)
 * is explicitly rejected with HTTP 403.
 */
export const MOBILE_RPC_ALLOWLIST: Readonly<Record<MobileServiceName, Readonly<Record<string, MobileAuthMode>>>> = {
  identity: {
    // Public auth & pre-session flows
    SignInPassword: "public",
    RequestEmailCode: "public",
    SignInWithCode: "public",
    SignInWithGoogle: "public",
    SignUp: "public",
    VerifyEmail: "public",
    Refresh: "public",
    SigninStatus: "public",
    CurrentAgreementVersion: "public",
    PersonalEmailDomains: "public",
    RequestPasswordReset: "public",
    ResetPassword: "public",
    SecurityNotMe: "public",
    // Authenticated account, MFA, session & lifecycle flows
    GetGateState: "authenticated",
    MyAccount: "authenticated",
    BackupCodesRemaining: "authenticated",
    ListSecurityEvents: "authenticated",
    ListAuthenticators: "authenticated",
    ListSessions: "authenticated",
    SignOut: "authenticated",
    LogSecurityEvent: "authenticated",
    ChangePassword: "authenticated",
    EnrollTotp: "authenticated",
    VerifyTotp: "authenticated",
    RemoveTotp: "authenticated",
    CreateBackupCodes: "authenticated",
    UseBackupCode: "authenticated",
    DeleteBackupCodes: "authenticated",
    AcceptAgreement: "authenticated",
    RequestAccountDeletion: "authenticated",
    CancelAccountDeletion: "authenticated",
  },
  people: {
    // Public university & domain discovery
    DomainDirectory: "public",
    ListUniversities: "public",
    RequestUniversity: "public",
    ConfirmUniversityRequest: "public",
    UnsubscribeUniversityRequest: "public",
    // Authenticated shell, profile, onboarding, friends & social graph
    GetShell: "authenticated",
    TodoCounts: "authenticated",
    NextBestAction: "authenticated",
    GettingStarted: "authenticated",
    LearnState: "authenticated",
    GetMyProfile: "authenticated",
    GetProfile: "authenticated",
    ProfileCards: "authenticated",
    UsernameAvailable: "authenticated",
    UpdateProfile: "authenticated",
    SetProfileImage: "authenticated",
    SetReadReceipts: "authenticated",
    SetChatPrefs: "authenticated",
    SetLeaderboardOptOut: "authenticated",
    GetOnboarding: "authenticated",
    DepartmentOptions: "authenticated",
    Classmates: "authenticated",
    SetMyUniversity: "authenticated",
    SaveUniversityStep: "authenticated",
    SaveProfileStep: "authenticated",
    SaveGithubStep: "authenticated",
    SaveSkillsStep: "authenticated",
    SaveLookingForStep: "authenticated",
    CompleteOnboarding: "authenticated",
    ListFriends: "authenticated",
    ListFriendRequests: "authenticated",
    ListBlocks: "authenticated",
    ListMutes: "authenticated",
    FriendshipState: "authenticated",
    PendingFriendRequestCount: "authenticated",
    SendFriendRequest: "authenticated",
    RespondFriendRequest: "authenticated",
    CancelFriendRequest: "authenticated",
    Unfriend: "authenticated",
    BlockUser: "authenticated",
    UnblockUser: "authenticated",
    MuteUser: "authenticated",
    SearchPeople: "authenticated",
    PeopleYouMayKnow: "authenticated",
    DismissSuggestion: "authenticated",
    SetUiState: "authenticated",
    SaveTour: "authenticated",
    RestartTour: "authenticated",
    SeeTip: "authenticated",
  },
  content: {
    // Public post preview
    PublicPost: "public",
    // Authenticated feed, posts, polls, comments & micro-surveys
    CreatePost: "authenticated",
    EditPost: "authenticated",
    DeletePost: "authenticated",
    VotePoll: "authenticated",
    RsvpEvent: "authenticated",
    PostCards: "authenticated",
    ListPosts: "authenticated",
    PinnedAnnouncement: "authenticated",
    PinnedUniversityAnnouncement: "authenticated",
    AddComment: "authenticated",
    DeleteComment: "authenticated",
    PinComment: "authenticated",
    HidePost: "authenticated",
    PostComments: "authenticated",
    SurveyForPosts: "authenticated",
    AnswerSurvey: "authenticated",
    RecordViews: "authenticated",
    PostInsights: "authenticated",
    FeedPage: "authenticated",
  },
  notify: {
    MyNotifications: "authenticated",
    UnreadCount: "authenticated",
    MarkRead: "authenticated",
    MarkAllRead: "authenticated",
    TouchActivity: "authenticated",
    MySettings: "authenticated",
    SetPref: "authenticated",
    PushPublicKey: "authenticated",
    MyPushSettings: "authenticated",
    SetPushPref: "authenticated",
    SavePushSubscription: "authenticated",
    DeletePushSubscription: "authenticated",
  },
  trust: {
    // Student/user safety, appeals & feedback only (zero ops/mod/sanction/config RPCs)
    SubmitReport: "authenticated",
    MyModerationNotice: "authenticated",
    MyRestriction: "authenticated",
    MyAppealable: "authenticated",
    MyAppeals: "authenticated",
    SubmitAppeal: "authenticated",
    SubmitFeedback: "authenticated",
    MyFeedback: "authenticated",
  },
  media: {
    CreateUpload: "authenticated",
    DownloadLinks: "authenticated",
  },
  messaging: {
    GetOrCreateDm: "authenticated",
    MyThreads: "authenticated",
    UnreadChatCount: "authenticated",
    VentureChat: "authenticated",
    EventChat: "authenticated",
    SocietyChat: "authenticated",
    LeaveThread: "authenticated",
    ModerateThread: "authenticated",
    RespondDmRequest: "authenticated",
    MarkThreadDelivered: "authenticated",
    PinThread: "authenticated",
    ArchiveThread: "authenticated",
    ThreadPeople: "authenticated",
    GetThread: "authenticated",
    ImageLinks: "authenticated",
    ReactionSummary: "authenticated",
    MuteThread: "authenticated",
    MarkThreadRead: "authenticated",
    DmReceipt: "authenticated",
    SendMessage: "authenticated",
    EditMessage: "authenticated",
    DeleteMessage: "authenticated",
    ThreadMessages: "authenticated",
    ToggleReaction: "authenticated",
    PinMessage: "authenticated",
    ThreadPins: "authenticated",
    SearchChats: "authenticated",
    ShareTargets: "authenticated",
    SharePost: "authenticated",
    UndoShare: "authenticated",
  },
  work: {
    // Ventures, roles, applications, invites, deliverables & updates
    CreateVenture: "authenticated",
    UpdateVenture: "authenticated",
    TransitionVenture: "authenticated",
    GetVenture: "authenticated",
    BrowseVentures: "authenticated",
    SearchVentures: "authenticated",
    ProfileVentures: "authenticated",
    VentureUpdates: "authenticated",
    FollowedVentureUpdates: "authenticated",
    Deliverables: "authenticated",
    OwnerInvites: "authenticated",
    MyRequests: "authenticated",
    ApplyToVenture: "authenticated",
    DecideApplication: "authenticated",
    WithdrawApplication: "authenticated",
    AddApplicationMessage: "authenticated",
    InviteToVenture: "authenticated",
    RespondInvite: "authenticated",
    RevokeInvite: "authenticated",
    LeaveVenture: "authenticated",
    RemoveVentureMember: "authenticated",
    SetMemberRole: "authenticated",
    TransferVentureOwnership: "authenticated",
    SaveVentureRole: "authenticated",
    DeleteVentureRole: "authenticated",
    SetVentureQuestions: "authenticated",
    AddVentureDeliverable: "authenticated",
    RemoveVentureDeliverable: "authenticated",
    FollowVenture: "authenticated",
    PostVentureUpdate: "authenticated",
    DeleteVentureUpdate: "authenticated",
    // Contributions
    LogContribution: "authenticated",
    CorrectContribution: "authenticated",
    ConfirmContribution: "authenticated",
    Contributions: "authenticated",
    VerifiedContributors: "authenticated",
    ContributionSummary: "authenticated",
    MyContributions: "authenticated",
    // GitHub
    ConnectGithub: "authenticated",
    DisconnectGithub: "authenticated",
    RequestGithubResync: "authenticated",
    SetRepoExcluded: "authenticated",
    GithubOverview: "authenticated",
    OwnerRepos: "authenticated",
    LinkVentureRepo: "authenticated",
    GithubLoginOf: "authenticated",
    // Skills & endorsements
    MySkills: "authenticated",
    SkillEvidence: "authenticated",
    SkillCatalogue: "authenticated",
    SkillsOf: "authenticated",
    ClaimedSkills: "authenticated",
    SetClaimedSkills: "authenticated",
    Endorse: "authenticated",
    HideEndorsement: "authenticated",
    EndorseOptions: "authenticated",
    EndorsementsFor: "authenticated",
    EndorsementsGiven: "authenticated",
    // Credentials
    SubmitCredential: "authenticated",
    DeleteCredential: "authenticated",
    MyCredentials: "authenticated",
    CredentialsFor: "authenticated",
    // Viewer-scoped venture cards/titles
    VentureCards: "authenticated",
    VentureTitles: "authenticated",
    // Project ideas
    CreateIdea: "authenticated",
    UpdateIdeaStatus: "authenticated",
    ListIdeas: "authenticated",
    GetIdea: "authenticated",
    VoteIdea: "authenticated",
    AddIdeaComment: "authenticated",
    DeleteIdeaComment: "authenticated",
  },
  ranking: {
    Leaderboard: "authenticated",
    LeaderboardMe: "authenticated",
    LeaderboardFilters: "authenticated",
    MyScore: "authenticated",
    TiersFor: "authenticated",
  },
  community: {
    // Public event discovery & guest tickets
    PublicEvent: "public",
    StartGuestRegistration: "public",
    ConfirmGuestRegistration: "public",
    GuestTicket: "public",
    UpdateGuestRegistration: "public",
    // Societies & inductions
    SocietyNameCheck: "authenticated",
    RequestSociety: "authenticated",
    ResubmitSociety: "authenticated",
    MySocietyRequests: "authenticated",
    SetSocietyImages: "authenticated",
    UpdateSociety: "authenticated",
    SetMembershipMode: "authenticated",
    SocietiesDirectory: "authenticated",
    SocietyPage: "authenticated",
    SocietyManage: "authenticated",
    FollowSociety: "authenticated",
    JoinSociety: "authenticated",
    DecideJoinRequest: "authenticated",
    LeaveSociety: "authenticated",
    InviteOfficer: "authenticated",
    OfferHandover: "authenticated",
    AnswerSocietyInvite: "authenticated",
    MySocietyInvites: "authenticated",
    RemoveOfficer: "authenticated",
    ConfirmTerm: "authenticated",
    MyOfficerSocieties: "authenticated",
    SaveInductionRound: "authenticated",
    PublishInductionRound: "authenticated",
    InductionRoundPage: "authenticated",
    ApplyInduction: "authenticated",
    DecideInductionApplication: "authenticated",
    // Events, tickets, host management, QR check-in, closeout & ticket payments
    SaveSocietyEvent: "authenticated",
    PublishEvent: "authenticated",
    CancelSocietyEvent: "authenticated",
    EventEditPayload: "authenticated",
    AnswerCohost: "authenticated",
    SocietyEvents: "authenticated",
    OrgEvents: "authenticated",
    EventPage: "authenticated",
    SocietyEventList: "authenticated",
    RegisterEvent: "authenticated",
    CancelRegistration: "authenticated",
    DecideRegistration: "authenticated",
    MyTickets: "authenticated",
    EventTicket: "authenticated",
    EventManage: "authenticated",
    AddEventStaff: "authenticated",
    RemoveEventStaff: "authenticated",
    MessageRegistrants: "authenticated",
    SubmitEventFeedback: "authenticated",
    CheckInScan: "authenticated",
    CheckInSearch: "authenticated",
    CheckInPerson: "authenticated",
    CheckInEmail: "authenticated",
    EventHeadcount: "authenticated",
    SocietyEventCode: "authenticated",
    SelfCheckIn: "authenticated",
    CloseoutPage: "authenticated",
    FixAttendance: "authenticated",
    SetEventResult: "authenticated",
    LogVolunteerHours: "authenticated",
    IssueEventEntries: "authenticated",
    EventAttendeesRows: "authenticated",
    ProposePaymentMethod: "authenticated",
    ConfirmPaymentMethod: "authenticated",
    PaymentDetailsPage: "authenticated",
    TicketPayment: "authenticated",
    SubmitReceipt: "authenticated",
    PaymentsReview: "authenticated",
    ReviewPayment: "authenticated",
    RaisePaymentIssue: "authenticated",
    MarkRefundSent: "authenticated",
    ConfirmRefund: "authenticated",
    StartPaidTicketCheckout: "authenticated",
  },
  credentials: {
    // Public verification & shared links
    OpenSharedCv: "public",
    VerifyCv: "public",
    PublicKeys: "public",
    OpenRecordShare: "public",
    VerifyRecordEntry: "public",
    VerifyRecordTranscript: "public",
    // Authenticated Verified CV & The Record (RecordCvExport/RecordPdfExport stay server-route only)
    MyCv: "authenticated",
    CvExportRights: "authenticated",
    SaveCvSettings: "authenticated",
    IssueCv: "authenticated",
    RevokeCv: "authenticated",
    CreateCvShareLink: "authenticated",
    RevokeCvShareLink: "authenticated",
    RequestPdf: "authenticated",
    PdfStatus: "authenticated",
    MyRecord: "authenticated",
    SetRecordDisplay: "authenticated",
    ReportRecordMistake: "authenticated",
    CreateRecordShareLink: "authenticated",
    RevokeRecordShareLink: "authenticated",
    RecordHighlights: "authenticated",
    ProfileCertificates: "authenticated",
    RecordWaiting: "authenticated",
    ClaimRecordEntries: "authenticated",
    StartClaimEmail: "authenticated",
    ConfirmClaimEmail: "authenticated",
    SaveCvActivities: "authenticated",
    CvActivityOptions: "authenticated",
    MyEntries: "authenticated",
    SocietyRecordPage: "authenticated",
    ConfirmRecordEntry: "authenticated",
    CorrectRecordEntry: "authenticated",
    DeclineRecordMistake: "authenticated",
    RevokeRecordEntry: "authenticated",
  },
  market: {
    // Public portal/discovery info
    PortalsState: "public",
    LandingStats: "public",
    JobPublic: "public",
    CompetitionPublic: "public",
    OrgInvitePreview: "public",
    // Authenticated Openings & Campus
    OpeningsOverview: "authenticated",
    Openings: "authenticated",
    MarkOpeningsSeen: "authenticated",
    OpeningsThisWeek: "authenticated",
    MyUniAnnouncements: "authenticated",
    EcosphereHome: "authenticated",
    EcospherePage: "authenticated",
    MyEcosphere: "authenticated",
    AwardsFor: "authenticated",
    UniQuestions: "authenticated",
    MyUniQuestions: "authenticated",
    AnswerUniQuestion: "authenticated",
    // Student events, competitions, fairs & career preferences
    EventsList: "authenticated",
    EventDetail: "authenticated",
    RsvpEvent: "authenticated",
    CancelRsvp: "authenticated",
    CheckInEvent: "authenticated",
    CreateTeam: "authenticated",
    InviteTeamMember: "authenticated",
    RespondTeamInvite: "authenticated",
    SubmitRepo: "authenticated",
    FairView: "authenticated",
    JoinFairQueue: "authenticated",
    AnswerFairCall: "authenticated",
    BookFairSlot: "authenticated",
    MyRecordViewers: "authenticated",
    MyContactRequests: "authenticated",
    RespondContactRequest: "authenticated",
    CloseContactChat: "authenticated",
    MyRecruiterPrefs: "authenticated",
    SaveRecruiterPrefs: "authenticated",
    BlockCompany: "authenticated",
    UnblockCompany: "authenticated",
    MyBlockedCompanies: "authenticated",
    MyProfileViewers: "authenticated",
    ApplyToJob: "authenticated",
    WithdrawJobApplication: "authenticated",
    CompanyPage: "authenticated",
    // Organiser / Event Host workspace
    CreateOrganization: "authenticated",
    MyOrg: "authenticated",
    InviteOrgMember: "authenticated",
    AcceptOrgInvite: "authenticated",
    MyOrgInvites: "authenticated",
    OrgMembersList: "authenticated",
    RemoveOrgMember: "authenticated",
    RevokeOrgInvite: "authenticated",
    SetOrgMemberRole: "authenticated",
    OrgActivity: "authenticated",
    SubmitOrgDocument: "authenticated",
    MyOrgDocument: "authenticated",
    UpdateCompanyPage: "authenticated",
  },
  billing: {
    // Public pricing reads
    PublicPlans: "public",
    PublicPricingExtras: "public",
    // Student entitlements, trial & paid event ticket host/buyer flows (zero billing-admin/Ops/webhook RPCs)
    MyEntitlements: "authenticated",
    BillingOverview: "authenticated",
    StartTrial: "authenticated",
    CheckoutSession: "authenticated",
    CancelCheckout: "authenticated",
    TicketCheckoutSession: "authenticated",
    CompleteSimulatedTicketCheckout: "authenticated",
    SaveHostPayoutAccount: "authenticated",
    ConfirmHostPayoutAccount: "authenticated",
    HostPayoutAccount: "authenticated",
    EventPayoutStatement: "authenticated",
  },
};

export interface ResolvedMobileRpc {
  serviceName: MobileServiceName;
  service: DescService;
  method: DescMethod;
  auth: MobileAuthMode;
}

const SERVICE_METHODS_CACHE = new Map<MobileServiceName, ReadonlyMap<string, DescMethod>>();

function methodsForService(serviceName: MobileServiceName): ReadonlyMap<string, DescMethod> {
  let map = SERVICE_METHODS_CACHE.get(serviceName);
  if (!map) {
    const desc = MOBILE_SERVICES[serviceName];
    map = new Map(desc.methods.map((m) => [m.name, m]));
    SERVICE_METHODS_CACHE.set(serviceName, map);
  }
  return map;
}

/**
 * Resolves a `(service, method)` pair against the explicit allowlist and Protobuf service descriptor.
 * Returns null if the service or method is not allowlisted (caller responds with 403).
 */
export function resolveMobileRpc(serviceName: string, methodName: string): ResolvedMobileRpc | null {
  if (!Object.hasOwn(MOBILE_SERVICES, serviceName)) return null;
  const name = serviceName as MobileServiceName;
  const allow = MOBILE_RPC_ALLOWLIST[name];
  if (!Object.hasOwn(allow, methodName)) return null;
  const auth = allow[methodName];
  if (!auth) return null;
  const method = methodsForService(name).get(methodName);
  if (!method) return null;
  return { serviceName: name, service: MOBILE_SERVICES[name], method, auth };
}

const REQUEST_ID_RE = /^[A-Za-z0-9_-]{8,64}$/;
const IDEMPOTENCY_KEY_RE = /^[\x21-\x7e]{1,128}$/;

export function extractRequestId(headers: Headers): string {
  const raw = headers.get(REQUEST_ID_HEADER)?.trim();
  return raw && REQUEST_ID_RE.test(raw) ? raw : newRequestId();
}

export function extractBearerToken(headers: Headers): string | null {
  const raw = headers.get("authorization");
  if (!raw) return null;
  const match = /^Bearer\s+(\S+)$/i.exec(raw.trim());
  return match?.[1] ?? null;
}

export function extractIdempotencyKey(headers: Headers): string | null {
  const raw = headers.get("idempotency-key")?.trim();
  return raw && IDEMPOTENCY_KEY_RE.test(raw) ? raw : null;
}

export interface MobileErrorEnvelope {
  error: {
    code: string;
    reason: string;
    message: string;
    values?: readonly (string | number)[];
  };
}

export function mobileErrorEnvelope(
  code: string,
  reason: string,
  message: string,
  values?: readonly (string | number)[],
): MobileErrorEnvelope {
  return {
    error: {
      code,
      reason,
      message,
      ...(values && values.length > 0 ? { values } : {}),
    },
  };
}

export function mobileJsonResponse(body: unknown, status: number, requestId: string): Response {
  return Response.json(body, {
    status,
    headers: {
      "Cache-Control": "no-store",
      [REQUEST_ID_HEADER]: requestId,
    },
  });
}

const CODE_TO_HTTP_STATUS: Record<string, number> = {
  invalid_input: 400,
  no_session: 401,
  payment_required: 402,
  forbidden: 403,
  not_found: 404,
  duplicate: 409,
  not_now: 409,
  limit: 409,
  rate_limited: 429,
};

export interface MappedGatewayError {
  status: number;
  body: MobileErrorEnvelope;
  refused: boolean;
}

/**
 * Translates a ConnectError / ServiceError into a consistent HTTP status and JSON error envelope
 * using web's canonical refusal wording table.
 */
export function mapGatewayError(error: unknown, service: string): MappedGatewayError {
  const se = error instanceof ServiceError ? error : toServiceError(service, error);
  const t = translate(se, service);
  if (!t.refused) {
    const status = se.code === Code.Unavailable || se.code === Code.DeadlineExceeded ? 503 : 500;
    const reason = se.reason || (status === 503 ? "service_unavailable" : "internal_error");
    return {
      status,
      body: mobileErrorEnvelope("unavailable", reason, UNAVAILABLE_MESSAGE),
      refused: false,
    };
  }
  const status = CODE_TO_HTTP_STATUS[t.code] ?? 400;
  const reason = se.reason || (t.code === "no_session" ? "not_signed_in" : t.code);
  return {
    status,
    body: mobileErrorEnvelope(t.code, reason, t.message, se.values),
    refused: true,
  };
}

export function parseRpcRequestMessage(method: DescMethod, rawBody: string): Message {
  const trimmed = rawBody.trim();
  let parsed: JsonValue = {};
  if (trimmed.length > 0) {
    try {
      parsed = JSON.parse(trimmed) as JsonValue;
    } catch {
      throw new InvalidRpcBodyError("invalid_json", "Request body must be valid JSON.");
    }
    if (parsed === null || typeof parsed !== "object" || Array.isArray(parsed)) {
      throw new InvalidRpcBodyError("invalid_json", "Request body must be a JSON object.");
    }
  }
  try {
    return fromJson(method.input, parsed, { ignoreUnknownFields: true });
  } catch (err) {
    const detail = err instanceof Error ? err.message : "Invalid request payload.";
    throw new InvalidRpcBodyError("invalid_payload", detail);
  }
}

export function serializeRpcResponseMessage(method: DescMethod, response: Message): JsonValue {
  return toJson(method.output, response, {
    alwaysEmitImplicit: true,
    enumAsInteger: false,
  });
}

const IDENTITY_IP_HASH_METHODS = new Set([
  "SignInPassword",
  "SignInWithCode",
  "SignInWithGoogle",
  "SigninStatus",
  "AcceptAgreement",
  "LogSecurityEvent",
]);

const IDENTITY_USER_AGENT_METHODS = new Set([
  "SignInPassword",
  "SignInWithCode",
  "SignInWithGoogle",
  "LogSecurityEvent",
]);

const IDENTITY_DEVICE_HASH_METHODS = new Set([
  "SignInPassword",
  "SignInWithCode",
  "SignInWithGoogle",
]);

const DEVICE_HASH_RE = /^[0-9a-f]{64}$/;

/**
 * Overwrites server-derived security metadata on identity requests so clients cannot spoof IP throttling,
 * and fills a deterministic 64-hex deviceHash fallback when older clients omit it.
 */
function applyServerRequestMetadata(resolved: ResolvedMobileRpc, message: Message, headers: Headers): void {
  if (resolved.serviceName !== "identity") return;
  const record = message as unknown as Record<string, unknown>;
  const resolvedIpHash = hashIp(clientIp(headers)) ?? "";
  if (IDENTITY_IP_HASH_METHODS.has(resolved.method.name)) {
    record.ipHash = resolvedIpHash;
  }
  const resolvedUserAgent = userAgent(headers);
  if (IDENTITY_USER_AGENT_METHODS.has(resolved.method.name) && !record.userAgent) {
    record.userAgent = resolvedUserAgent;
  }
  if (IDENTITY_DEVICE_HASH_METHODS.has(resolved.method.name)) {
    const existing = typeof record.deviceHash === "string" ? record.deviceHash : "";
    if (!DEVICE_HASH_RE.test(existing)) {
      const ua = typeof record.userAgent === "string" ? record.userAgent : resolvedUserAgent;
      record.deviceHash = sha256Hex(`skilient-mobile-device:${resolvedIpHash}:${ua}`);
    }
  }
}

/**
 * Strips internal-only metadata from hydration responses (e.g. people/ProfileCards returns only public card fields).
 */
function sanitizeResponseJson(resolved: ResolvedMobileRpc, json: JsonValue): JsonValue {
  if (resolved.serviceName === "people" && resolved.method.name === "ProfileCards" && json && typeof json === "object" && !Array.isArray(json)) {
    const obj = json as Record<string, JsonValue>;
    if (Array.isArray(obj.users)) {
      return {
        ...obj,
        users: obj.users.map((entry) => {
          if (!entry || typeof entry !== "object" || Array.isArray(entry)) return entry;
          const u = entry as Record<string, JsonValue>;
          return {
            userId: u.userId ?? "",
            username: u.username ?? "",
            fullName: u.fullName ?? "",
            avatarPath: u.avatarPath ?? "",
            department: u.department ?? "",
            graduationYear: u.graduationYear ?? 0,
            universityId: u.universityId ?? "",
            universityName: u.universityName ?? "",
          };
        }),
      };
    }
  }
  return json;
}

export class InvalidRpcBodyError extends Error {
  constructor(
    readonly reason: string,
    message: string,
  ) {
    super(message);
    this.name = "InvalidRpcBodyError";
  }
}

export type RpcInvoker = (
  resolved: ResolvedMobileRpc,
  requestMessage: Message,
  meta: { requestId: string; userToken: string | null; idempotencyKey: string | null },
) => Promise<Message>;

const defaultRpcInvoker: RpcInvoker = async (resolved, requestMessage, meta) => {
  const client = bind(resolved.service, {
    requestId: meta.requestId,
    userToken: meta.userToken,
  }) as unknown as Record<string, (req: Message, options?: CallOptions) => Promise<Message>>;
  const fn = client[resolved.method.localName];
  if (typeof fn !== "function") {
    throw new ServiceError(resolved.serviceName, "method_unavailable", Code.Internal, []);
  }
  const options: CallOptions = meta.idempotencyKey ? { headers: { "idempotency-key": meta.idempotencyKey } } : {};
  return fn(requestMessage, options);
};

export interface InvokeMobileRpcInput {
  service: string;
  method: string;
  rawBody: string;
  headers: Headers;
  invoker?: RpcInvoker;
}

export interface MobileRpcResult {
  status: number;
  body: unknown;
  requestId: string;
}

/**
 * Pure, testable execution pipeline for `POST /api/mobile/rpc/[service]/[method]`.
 */
export async function invokeMobileRpc(input: InvokeMobileRpcInput): Promise<MobileRpcResult> {
  const requestId = extractRequestId(input.headers);
  const started = performance.now();
  const action = `POST /api/mobile/rpc/${input.service}/${input.method}`;

  const resolved = resolveMobileRpc(input.service, input.method);
  if (!resolved) {
    logger.warn("mobile.rpc", {
      request_id: requestId,
      action,
      duration_ms: Math.round(performance.now() - started),
      outcome: "refused",
      error_code: "method_not_allowed",
    });
    return {
      status: 403,
      body: mobileErrorEnvelope("forbidden", "method_not_allowed", "This endpoint isn't available."),
      requestId,
    };
  }

  let userToken: string | null = null;
  if (resolved.auth === "authenticated") {
    userToken = extractBearerToken(input.headers);
    if (!userToken) {
      logger.warn("mobile.rpc", {
        request_id: requestId,
        action,
        duration_ms: Math.round(performance.now() - started),
        outcome: "refused",
        error_code: "no_session",
      });
      return {
        status: 401,
        body: mobileErrorEnvelope("no_session", "not_signed_in", NO_SESSION_MESSAGE),
        requestId,
      };
    }
  }

  if (Buffer.byteLength(input.rawBody, "utf8") > MAX_MOBILE_RPC_BODY_BYTES) {
    logger.warn("mobile.rpc", {
      request_id: requestId,
      action,
      duration_ms: Math.round(performance.now() - started),
      outcome: "refused",
      error_code: "payload_too_large",
    });
    return {
      status: 413,
      body: mobileErrorEnvelope("invalid_input", "payload_too_large", "Request body is too large."),
      requestId,
    };
  }

  let requestMessage: Message;
  try {
    requestMessage = parseRpcRequestMessage(resolved.method, input.rawBody);
  } catch (err) {
    const reason = err instanceof InvalidRpcBodyError ? err.reason : "invalid_input";
    const message = err instanceof InvalidRpcBodyError ? err.message : "Invalid request payload.";
    logger.warn("mobile.rpc", {
      request_id: requestId,
      action,
      duration_ms: Math.round(performance.now() - started),
      outcome: "refused",
      error_code: reason,
    });
    return {
      status: 400,
      body: mobileErrorEnvelope("invalid_input", reason, message),
      requestId,
    };
  }

  const idempotencyKey = extractIdempotencyKey(input.headers);
  applyServerRequestMetadata(resolved, requestMessage, input.headers);
  const invoke = input.invoker ?? defaultRpcInvoker;

  try {
    const responseMessage = await invoke(resolved, requestMessage, {
      requestId,
      userToken,
      idempotencyKey,
    });
    const json = sanitizeResponseJson(resolved, serializeRpcResponseMessage(resolved.method, responseMessage));
    logger.info("mobile.rpc", {
      request_id: requestId,
      action,
      duration_ms: Math.round(performance.now() - started),
      outcome: "ok",
    });
    return { status: 200, body: json, requestId };
  } catch (error) {
    const mapped = mapGatewayError(error, resolved.serviceName);
    logger[mapped.refused ? "warn" : "error"]("mobile.rpc", {
      request_id: requestId,
      action,
      duration_ms: Math.round(performance.now() - started),
      outcome: mapped.refused ? "refused" : "error",
      error_code: mapped.body.error.reason,
    });
    return { status: mapped.status, body: mapped.body, requestId };
  }
}

export interface MobileHealthPayload {
  ok: true;
  apiVersion: number;
  realtimeUrl: string | null;
  mediaConfigured: boolean;
  mediaUrl: string | null;
  turnstileSiteKey: string | null;
  googleClientId: string | null;
}

/**
 * Builds the `GET /api/mobile/health` payload from environment configuration.
 * Reads literal `process.env.NEXT_PUBLIC_*` when `env` is omitted so Next.js/Turbopack
 * statically inlines Docker build-args into the standalone server bundle.
 */
export function buildMobileHealth(env?: Record<string, string | undefined>): MobileHealthPayload {
  const rawRealtime = (
    env
      ? (env.NEXT_PUBLIC_REALTIME_URL ?? env.REALTIME_URL ?? "")
      : (process.env.NEXT_PUBLIC_REALTIME_URL ?? process.env.REALTIME_URL ?? "")
  ).trim();
  let realtimeUrl: string | null = null;
  if (rawRealtime) {
    const base = rawRealtime.replace(/\/+$/, "").replace(/^http/i, "ws");
    realtimeUrl = base.endsWith("/realtime") ? base : `${base}/realtime`;
  }
  const rawMedia = (env ? (env.NEXT_PUBLIC_MEDIA_URL ?? "") : (process.env.NEXT_PUBLIC_MEDIA_URL ?? ""))
    .trim()
    .replace(/\/+$/, "");
  const rawTurnstile = (
    env
      ? (env.TURNSTILE_SITE_KEY ?? env.NEXT_PUBLIC_TURNSTILE_SITE_KEY ?? "")
      : (process.env.TURNSTILE_SITE_KEY ?? process.env.NEXT_PUBLIC_TURNSTILE_SITE_KEY ?? "")
  ).trim();
  const rawGoogleClientId = (
    env
      ? (env.GOOGLE_CLIENT_ID ?? env.NEXT_PUBLIC_GOOGLE_CLIENT_ID ?? "")
      : (process.env.GOOGLE_CLIENT_ID ?? process.env.NEXT_PUBLIC_GOOGLE_CLIENT_ID ?? "")
  ).trim();
  return {
    ok: true,
    apiVersion: MOBILE_API_VERSION,
    realtimeUrl,
    mediaConfigured: rawMedia.length > 0,
    mediaUrl: rawMedia.length > 0 ? rawMedia : null,
    turnstileSiteKey: rawTurnstile.length > 0 ? rawTurnstile : null,
    googleClientId: rawGoogleClientId.length > 0 ? rawGoogleClientId : null,
  };
}
