//
//  Generated code. Do not modify.
//  source: skilient/trust/v1/trust.proto
//

import "package:connectrpc/connect.dart" as connect;
import "trust.pb.dart" as skilienttrustv1trust;

/// trust: reports and cases, sanctions, appeals, the staff audit log (its own and a copy of every service's
/// audit.recorded), the /ops inbox, view-as, platform config, feedback, ops metrics, alerts and analytics forwarding
/// (docs/azure/prd.md, service catalogue; docs/azure/trust-function-bins.md maps every ported SQL function and the
/// analytics worker's logic to a method, a consumer or a job here).
/// Staff methods need the role and a two-factor session (aal2); every staff write is audited before and after in its
/// transaction. Refusals carry a short snake_case reason in the x-refusal metadata (services/trust/src/refusals.ts
/// lists each with today's wording). Times are RFC 3339 strings; an empty string means none. Documents (`json`) have
/// the shape the stack's function returned, so web reads them as it does today.
/// ---- Reports and cases ----
abstract final class TrustService {
  /// Fully-qualified name of the TrustService service.
  static const name = 'skilient.trust.v1.TrustService';

  /// SubmitReport: one report per reporter and target; opens or joins the target's case. What was reported is read
  /// from its owner (one call); earlier messages of a reported message are copied as context.
  static const submitReport = connect.Spec(
    '/$name/SubmitReport',
    connect.StreamType.unary,
    skilienttrustv1trust.SubmitReportRequest.new,
    skilienttrustv1trust.SubmitReportResponse.new,
  );

  /// OpsQueue: open or resolved cases (moderators). One database trip and one call to people for names.
  static const opsQueue = connect.Spec(
    '/$name/OpsQueue',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsQueueRequest.new,
    skilienttrustv1trust.OpsQueueResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// OpsCase: one case with its reports and copied messages (moderators).
  static const opsCase = connect.Spec(
    '/$name/OpsCase',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsCaseRequest.new,
    skilienttrustv1trust.OpsCaseResponse.new,
  );

  /// OpsCaseOwner: the case's owner, for the sanction form (moderators). One database trip.
  static const opsCaseOwner = connect.Spec(
    '/$name/OpsCaseOwner',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsCaseOwnerRequest.new,
    skilienttrustv1trust.OpsCaseOwnerResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const claimCase = connect.Spec(
    '/$name/ClaimCase',
    connect.StreamType.unary,
    skilienttrustv1trust.ClaimCaseRequest.new,
    skilienttrustv1trust.ClaimCaseResponse.new,
  );

  /// ResolveCase: dismiss | remove | clear_profile | unlist | warn, with a severity where it costs points.
  static const resolveCase = connect.Spec(
    '/$name/ResolveCase',
    connect.StreamType.unary,
    skilienttrustv1trust.ResolveCaseRequest.new,
    skilienttrustv1trust.ResolveCaseResponse.new,
  );

  /// MyModerationNotice: what was decided about the caller's content (/moderation/[id]). One database trip.
  static const myModerationNotice = connect.Spec(
    '/$name/MyModerationNotice',
    connect.StreamType.unary,
    skilienttrustv1trust.MyModerationNoticeRequest.new,
    skilienttrustv1trust.MyModerationNoticeResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SanctionUser: warn | suspend (moderators, at most 7 days) | ban (super admins); identity applies its half.
  static const sanctionUser = connect.Spec(
    '/$name/SanctionUser',
    connect.StreamType.unary,
    skilienttrustv1trust.SanctionUserRequest.new,
    skilienttrustv1trust.SanctionUserResponse.new,
  );

  /// SanctionOrg: an organisation's suspension or contact throttle (accounts staff); market applies it (W11).
  static const sanctionOrg = connect.Spec(
    '/$name/SanctionOrg',
    connect.StreamType.unary,
    skilienttrustv1trust.SanctionOrgRequest.new,
    skilienttrustv1trust.SanctionOrgResponse.new,
  );

  static const liftSanction = connect.Spec(
    '/$name/LiftSanction',
    connect.StreamType.unary,
    skilienttrustv1trust.LiftSanctionRequest.new,
    skilienttrustv1trust.LiftSanctionResponse.new,
  );

  static const opsSanctions = connect.Spec(
    '/$name/OpsSanctions',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsSanctionsRequest.new,
    skilienttrustv1trust.OpsSanctionsResponse.new,
  );

  /// OpsFindAccount: by address or @username (moderators).
  static const opsFindAccount = connect.Spec(
    '/$name/OpsFindAccount',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsFindAccountRequest.new,
    skilienttrustv1trust.OpsFindAccountResponse.new,
  );

  /// MyRestriction: the caller's suspension or ban in force, for the banner. One database trip.
  static const myRestriction = connect.Spec(
    '/$name/MyRestriction',
    connect.StreamType.unary,
    skilienttrustv1trust.MyRestrictionRequest.new,
    skilienttrustv1trust.MyRestrictionResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const myAppealable = connect.Spec(
    '/$name/MyAppealable',
    connect.StreamType.unary,
    skilienttrustv1trust.MyAppealableRequest.new,
    skilienttrustv1trust.MyAppealableResponse.new,
  );

  /// MyAppeals: the caller's appeals. One database trip.
  static const myAppeals = connect.Spec(
    '/$name/MyAppeals',
    connect.StreamType.unary,
    skilienttrustv1trust.MyAppealsRequest.new,
    skilienttrustv1trust.MyAppealsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const submitAppeal = connect.Spec(
    '/$name/SubmitAppeal',
    connect.StreamType.unary,
    skilienttrustv1trust.SubmitAppealRequest.new,
    skilienttrustv1trust.SubmitAppealResponse.new,
  );

  static const opsFileAppeal = connect.Spec(
    '/$name/OpsFileAppeal',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsFileAppealRequest.new,
    skilienttrustv1trust.OpsFileAppealResponse.new,
  );

  static const opsAppeals = connect.Spec(
    '/$name/OpsAppeals',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsAppealsRequest.new,
    skilienttrustv1trust.OpsAppealsResponse.new,
  );

  static const opsAppealCase = connect.Spec(
    '/$name/OpsAppealCase',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsAppealCaseRequest.new,
    skilienttrustv1trust.OpsAppealCaseResponse.new,
  );

  static const claimAppeal = connect.Spec(
    '/$name/ClaimAppeal',
    connect.StreamType.unary,
    skilienttrustv1trust.ClaimAppealRequest.new,
    skilienttrustv1trust.ClaimAppealResponse.new,
  );

  /// DecideAppeal: upheld | overturned; never by the original decider.
  static const decideAppeal = connect.Spec(
    '/$name/DecideAppeal',
    connect.StreamType.unary,
    skilienttrustv1trust.DecideAppealRequest.new,
    skilienttrustv1trust.DecideAppealResponse.new,
  );

  static const opsAuditSearch = connect.Spec(
    '/$name/OpsAuditSearch',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsAuditSearchRequest.new,
    skilienttrustv1trust.OpsAuditSearchResponse.new,
  );

  static const opsAuditFilters = connect.Spec(
    '/$name/OpsAuditFilters',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsAuditFiltersRequest.new,
    skilienttrustv1trust.OpsAuditFiltersResponse.new,
  );

  /// OpsAuditExport: up to 10,000 rows (super admins; audited; the reply is not kept for retries).
  static const opsAuditExport = connect.Spec(
    '/$name/OpsAuditExport',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsAuditExportRequest.new,
    skilienttrustv1trust.OpsAuditExportResponse.new,
  );

  /// OpsInbox: counts, ages and claims across every queue the caller's roles open, with each owner's queue read once.
  static const opsInbox = connect.Spec(
    '/$name/OpsInbox',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsInboxRequest.new,
    skilienttrustv1trust.OpsInboxResponse.new,
  );

  static const opsUserSearch = connect.Spec(
    '/$name/OpsUserSearch',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsUserSearchRequest.new,
    skilienttrustv1trust.OpsUserSearchResponse.new,
  );

  static const opsUserRecord = connect.Spec(
    '/$name/OpsUserRecord',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsUserRecordRequest.new,
    skilienttrustv1trust.OpsUserRecordResponse.new,
  );

  /// OpsViewAsStart: one hour, with a reason the user reads (account_viewed notice).
  static const opsViewAsStart = connect.Spec(
    '/$name/OpsViewAsStart',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsViewAsStartRequest.new,
    skilienttrustv1trust.OpsViewAsStartResponse.new,
  );

  /// OpsViewAsPage: records the page in the session (never chats).
  static const opsViewAsPage = connect.Spec(
    '/$name/OpsViewAsPage',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsViewAsPageRequest.new,
    skilienttrustv1trust.OpsViewAsPageResponse.new,
  );

  static const opsConfigKeys = connect.Spec(
    '/$name/OpsConfigKeys',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsConfigKeysRequest.new,
    skilienttrustv1trust.OpsConfigKeysResponse.new,
  );

  static const opsConfigHistory = connect.Spec(
    '/$name/OpsConfigHistory',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsConfigHistoryRequest.new,
    skilienttrustv1trust.OpsConfigHistoryResponse.new,
  );

  /// OpsSetConfig: super admins; the value must match the key's schema; `expected_version` guards against a newer save.
  static const opsSetConfig = connect.Spec(
    '/$name/OpsSetConfig',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsSetConfigRequest.new,
    skilienttrustv1trust.OpsSetConfigResponse.new,
  );

  /// ConfigValues: current values (services and web). One database trip.
  static const configValues = connect.Spec(
    '/$name/ConfigValues',
    connect.StreamType.unary,
    skilienttrustv1trust.ConfigValuesRequest.new,
    skilienttrustv1trust.ConfigValuesResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const submitFeedback = connect.Spec(
    '/$name/SubmitFeedback',
    connect.StreamType.unary,
    skilienttrustv1trust.SubmitFeedbackRequest.new,
    skilienttrustv1trust.SubmitFeedbackResponse.new,
  );

  /// MyFeedback: the caller's last 50. One database trip.
  static const myFeedback = connect.Spec(
    '/$name/MyFeedback',
    connect.StreamType.unary,
    skilienttrustv1trust.MyFeedbackRequest.new,
    skilienttrustv1trust.MyFeedbackResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const feedbackQueue = connect.Spec(
    '/$name/FeedbackQueue',
    connect.StreamType.unary,
    skilienttrustv1trust.FeedbackQueueRequest.new,
    skilienttrustv1trust.FeedbackQueueResponse.new,
  );

  /// FeedbackCase: with a short-lived link to the screenshot (media).
  static const feedbackCase = connect.Spec(
    '/$name/FeedbackCase',
    connect.StreamType.unary,
    skilienttrustv1trust.FeedbackCaseRequest.new,
    skilienttrustv1trust.FeedbackCaseResponse.new,
  );

  static const claimFeedback = connect.Spec(
    '/$name/ClaimFeedback',
    connect.StreamType.unary,
    skilienttrustv1trust.ClaimFeedbackRequest.new,
    skilienttrustv1trust.ClaimFeedbackResponse.new,
  );

  static const respondFeedback = connect.Spec(
    '/$name/RespondFeedback',
    connect.StreamType.unary,
    skilienttrustv1trust.RespondFeedbackRequest.new,
    skilienttrustv1trust.RespondFeedbackResponse.new,
  );

  static const opsMetrics = connect.Spec(
    '/$name/OpsMetrics',
    connect.StreamType.unary,
    skilienttrustv1trust.OpsMetricsRequest.new,
    skilienttrustv1trust.OpsMetricsResponse.new,
  );

  /// RecordServiceSignal: a count or level from a service or web (billing webhooks, GitHub headroom).
  static const recordServiceSignal = connect.Spec(
    '/$name/RecordServiceSignal',
    connect.StreamType.unary,
    skilienttrustv1trust.RecordServiceSignalRequest.new,
    skilienttrustv1trust.RecordServiceSignalResponse.new,
  );

  /// RecordWebVitals: LCP, INP and CLS from a page (web, for anyone; capped a day).
  static const recordWebVitals = connect.Spec(
    '/$name/RecordWebVitals',
    connect.StreamType.unary,
    skilienttrustv1trust.RecordWebVitalsRequest.new,
    skilienttrustv1trust.RecordWebVitalsResponse.new,
  );

  /// RecordEmailSignal: a delivery or bounce from Azure Communication Services (through Event Grid and web), once.
  static const recordEmailSignal = connect.Spec(
    '/$name/RecordEmailSignal',
    connect.StreamType.unary,
    skilienttrustv1trust.RecordEmailSignalRequest.new,
    skilienttrustv1trust.RecordEmailSignalResponse.new,
  );

  /// NoticeFacts: what trust's notices quote (a case's excerpt, a view's reason), for notify. One database trip.
  static const noticeFacts = connect.Spec(
    '/$name/NoticeFacts',
    connect.StreamType.unary,
    skilienttrustv1trust.NoticeFactsRequest.new,
    skilienttrustv1trust.NoticeFactsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// OpenUniversityCase: a university hid a post or comment; a case opens (or the open one is joined) for moderators.
  static const openUniversityCase = connect.Spec(
    '/$name/OpenUniversityCase',
    connect.StreamType.unary,
    skilienttrustv1trust.OpenUniversityCaseRequest.new,
    skilienttrustv1trust.OpenUniversityCaseResponse.new,
  );
}
