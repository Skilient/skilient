//
//  Generated code. Do not modify.
//  source: skilient/trust/v1/trust.proto
//

import "package:connectrpc/connect.dart" as connect;
import "trust.pb.dart" as skilienttrustv1trust;
import "trust.connect.spec.dart" as specs;

/// trust: reports and cases, sanctions, appeals, the staff audit log (its own and a copy of every service's
/// audit.recorded), the /ops inbox, view-as, platform config, feedback, ops metrics, alerts and analytics forwarding
/// (docs/azure/prd.md, service catalogue; docs/azure/trust-function-bins.md maps every ported SQL function and the
/// analytics worker's logic to a method, a consumer or a job here).
/// Staff methods need the role and a two-factor session (aal2); every staff write is audited before and after in its
/// transaction. Refusals carry a short snake_case reason in the x-refusal metadata (services/trust/src/refusals.ts
/// lists each with today's wording). Times are RFC 3339 strings; an empty string means none. Documents (`json`) have
/// the shape the stack's function returned, so web reads them as it does today.
/// ---- Reports and cases ----
extension type TrustServiceClient (connect.Transport _transport) {
  /// SubmitReport: one report per reporter and target; opens or joins the target's case. What was reported is read
  /// from its owner (one call); earlier messages of a reported message are copied as context.
  Future<skilienttrustv1trust.SubmitReportResponse> submitReport(
    skilienttrustv1trust.SubmitReportRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.submitReport,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsQueue: open or resolved cases (moderators). One database trip and one call to people for names.
  Future<skilienttrustv1trust.OpsQueueResponse> opsQueue(
    skilienttrustv1trust.OpsQueueRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsQueue,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsCase: one case with its reports and copied messages (moderators).
  Future<skilienttrustv1trust.OpsCaseResponse> opsCase(
    skilienttrustv1trust.OpsCaseRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsCase,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsCaseOwner: the case's owner, for the sanction form (moderators). One database trip.
  Future<skilienttrustv1trust.OpsCaseOwnerResponse> opsCaseOwner(
    skilienttrustv1trust.OpsCaseOwnerRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsCaseOwner,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.ClaimCaseResponse> claimCase(
    skilienttrustv1trust.ClaimCaseRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.claimCase,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ResolveCase: dismiss | remove | clear_profile | unlist | warn, with a severity where it costs points.
  Future<skilienttrustv1trust.ResolveCaseResponse> resolveCase(
    skilienttrustv1trust.ResolveCaseRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.resolveCase,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MyModerationNotice: what was decided about the caller's content (/moderation/[id]). One database trip.
  Future<skilienttrustv1trust.MyModerationNoticeResponse> myModerationNotice(
    skilienttrustv1trust.MyModerationNoticeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.myModerationNotice,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SanctionUser: warn | suspend (moderators, at most 7 days) | ban (super admins); identity applies its half.
  Future<skilienttrustv1trust.SanctionUserResponse> sanctionUser(
    skilienttrustv1trust.SanctionUserRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.sanctionUser,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SanctionOrg: an organisation's suspension or contact throttle (accounts staff); market applies it (W11).
  Future<skilienttrustv1trust.SanctionOrgResponse> sanctionOrg(
    skilienttrustv1trust.SanctionOrgRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.sanctionOrg,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.LiftSanctionResponse> liftSanction(
    skilienttrustv1trust.LiftSanctionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.liftSanction,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.OpsSanctionsResponse> opsSanctions(
    skilienttrustv1trust.OpsSanctionsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsSanctions,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsFindAccount: by address or @username (moderators).
  Future<skilienttrustv1trust.OpsFindAccountResponse> opsFindAccount(
    skilienttrustv1trust.OpsFindAccountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsFindAccount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MyRestriction: the caller's suspension or ban in force, for the banner. One database trip.
  Future<skilienttrustv1trust.MyRestrictionResponse> myRestriction(
    skilienttrustv1trust.MyRestrictionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.myRestriction,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.MyAppealableResponse> myAppealable(
    skilienttrustv1trust.MyAppealableRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.myAppealable,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MyAppeals: the caller's appeals. One database trip.
  Future<skilienttrustv1trust.MyAppealsResponse> myAppeals(
    skilienttrustv1trust.MyAppealsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.myAppeals,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.SubmitAppealResponse> submitAppeal(
    skilienttrustv1trust.SubmitAppealRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.submitAppeal,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.OpsFileAppealResponse> opsFileAppeal(
    skilienttrustv1trust.OpsFileAppealRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsFileAppeal,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.OpsAppealsResponse> opsAppeals(
    skilienttrustv1trust.OpsAppealsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsAppeals,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.OpsAppealCaseResponse> opsAppealCase(
    skilienttrustv1trust.OpsAppealCaseRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsAppealCase,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.ClaimAppealResponse> claimAppeal(
    skilienttrustv1trust.ClaimAppealRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.claimAppeal,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DecideAppeal: upheld | overturned; never by the original decider.
  Future<skilienttrustv1trust.DecideAppealResponse> decideAppeal(
    skilienttrustv1trust.DecideAppealRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.decideAppeal,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.OpsAuditSearchResponse> opsAuditSearch(
    skilienttrustv1trust.OpsAuditSearchRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsAuditSearch,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.OpsAuditFiltersResponse> opsAuditFilters(
    skilienttrustv1trust.OpsAuditFiltersRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsAuditFilters,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsAuditExport: up to 10,000 rows (super admins; audited; the reply is not kept for retries).
  Future<skilienttrustv1trust.OpsAuditExportResponse> opsAuditExport(
    skilienttrustv1trust.OpsAuditExportRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsAuditExport,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsInbox: counts, ages and claims across every queue the caller's roles open, with each owner's queue read once.
  Future<skilienttrustv1trust.OpsInboxResponse> opsInbox(
    skilienttrustv1trust.OpsInboxRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsInbox,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.OpsUserSearchResponse> opsUserSearch(
    skilienttrustv1trust.OpsUserSearchRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsUserSearch,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.OpsUserRecordResponse> opsUserRecord(
    skilienttrustv1trust.OpsUserRecordRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsUserRecord,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsViewAsStart: one hour, with a reason the user reads (account_viewed notice).
  Future<skilienttrustv1trust.OpsViewAsStartResponse> opsViewAsStart(
    skilienttrustv1trust.OpsViewAsStartRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsViewAsStart,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsViewAsPage: records the page in the session (never chats).
  Future<skilienttrustv1trust.OpsViewAsPageResponse> opsViewAsPage(
    skilienttrustv1trust.OpsViewAsPageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsViewAsPage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.OpsConfigKeysResponse> opsConfigKeys(
    skilienttrustv1trust.OpsConfigKeysRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsConfigKeys,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.OpsConfigHistoryResponse> opsConfigHistory(
    skilienttrustv1trust.OpsConfigHistoryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsConfigHistory,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsSetConfig: super admins; the value must match the key's schema; `expected_version` guards against a newer save.
  Future<skilienttrustv1trust.OpsSetConfigResponse> opsSetConfig(
    skilienttrustv1trust.OpsSetConfigRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsSetConfig,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ConfigValues: current values (services and web). One database trip.
  Future<skilienttrustv1trust.ConfigValuesResponse> configValues(
    skilienttrustv1trust.ConfigValuesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.configValues,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.SubmitFeedbackResponse> submitFeedback(
    skilienttrustv1trust.SubmitFeedbackRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.submitFeedback,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MyFeedback: the caller's last 50. One database trip.
  Future<skilienttrustv1trust.MyFeedbackResponse> myFeedback(
    skilienttrustv1trust.MyFeedbackRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.myFeedback,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.FeedbackQueueResponse> feedbackQueue(
    skilienttrustv1trust.FeedbackQueueRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.feedbackQueue,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// FeedbackCase: with a short-lived link to the screenshot (media).
  Future<skilienttrustv1trust.FeedbackCaseResponse> feedbackCase(
    skilienttrustv1trust.FeedbackCaseRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.feedbackCase,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.ClaimFeedbackResponse> claimFeedback(
    skilienttrustv1trust.ClaimFeedbackRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.claimFeedback,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.RespondFeedbackResponse> respondFeedback(
    skilienttrustv1trust.RespondFeedbackRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.respondFeedback,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilienttrustv1trust.OpsMetricsResponse> opsMetrics(
    skilienttrustv1trust.OpsMetricsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.opsMetrics,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RecordServiceSignal: a count or level from a service or web (billing webhooks, GitHub headroom).
  Future<skilienttrustv1trust.RecordServiceSignalResponse> recordServiceSignal(
    skilienttrustv1trust.RecordServiceSignalRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.recordServiceSignal,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RecordWebVitals: LCP, INP and CLS from a page (web, for anyone; capped a day).
  Future<skilienttrustv1trust.RecordWebVitalsResponse> recordWebVitals(
    skilienttrustv1trust.RecordWebVitalsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.recordWebVitals,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RecordEmailSignal: a delivery or bounce from Azure Communication Services (through Event Grid and web), once.
  Future<skilienttrustv1trust.RecordEmailSignalResponse> recordEmailSignal(
    skilienttrustv1trust.RecordEmailSignalRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.recordEmailSignal,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// NoticeFacts: what trust's notices quote (a case's excerpt, a view's reason), for notify. One database trip.
  Future<skilienttrustv1trust.NoticeFactsResponse> noticeFacts(
    skilienttrustv1trust.NoticeFactsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.noticeFacts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpenUniversityCase: a university hid a post or comment; a case opens (or the open one is joined) for moderators.
  Future<skilienttrustv1trust.OpenUniversityCaseResponse> openUniversityCase(
    skilienttrustv1trust.OpenUniversityCaseRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.TrustService.openUniversityCase,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
