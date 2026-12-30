// This is a generated file - do not edit.
//
// Generated from skilient/trust/v1/trust.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'trust.pb.dart' as $0;
import 'trust.pbjson.dart';

export 'trust.pb.dart';

abstract class TrustServiceBase extends $pb.GeneratedService {
  $async.Future<$0.SubmitReportResponse> submitReport(
      $pb.ServerContext ctx, $0.SubmitReportRequest request);
  $async.Future<$0.OpsQueueResponse> opsQueue(
      $pb.ServerContext ctx, $0.OpsQueueRequest request);
  $async.Future<$0.OpsCaseResponse> opsCase(
      $pb.ServerContext ctx, $0.OpsCaseRequest request);
  $async.Future<$0.OpsCaseOwnerResponse> opsCaseOwner(
      $pb.ServerContext ctx, $0.OpsCaseOwnerRequest request);
  $async.Future<$0.ClaimCaseResponse> claimCase(
      $pb.ServerContext ctx, $0.ClaimCaseRequest request);
  $async.Future<$0.ResolveCaseResponse> resolveCase(
      $pb.ServerContext ctx, $0.ResolveCaseRequest request);
  $async.Future<$0.MyModerationNoticeResponse> myModerationNotice(
      $pb.ServerContext ctx, $0.MyModerationNoticeRequest request);
  $async.Future<$0.SanctionUserResponse> sanctionUser(
      $pb.ServerContext ctx, $0.SanctionUserRequest request);
  $async.Future<$0.SanctionOrgResponse> sanctionOrg(
      $pb.ServerContext ctx, $0.SanctionOrgRequest request);
  $async.Future<$0.LiftSanctionResponse> liftSanction(
      $pb.ServerContext ctx, $0.LiftSanctionRequest request);
  $async.Future<$0.OpsSanctionsResponse> opsSanctions(
      $pb.ServerContext ctx, $0.OpsSanctionsRequest request);
  $async.Future<$0.OpsFindAccountResponse> opsFindAccount(
      $pb.ServerContext ctx, $0.OpsFindAccountRequest request);
  $async.Future<$0.MyRestrictionResponse> myRestriction(
      $pb.ServerContext ctx, $0.MyRestrictionRequest request);
  $async.Future<$0.MyAppealableResponse> myAppealable(
      $pb.ServerContext ctx, $0.MyAppealableRequest request);
  $async.Future<$0.MyAppealsResponse> myAppeals(
      $pb.ServerContext ctx, $0.MyAppealsRequest request);
  $async.Future<$0.SubmitAppealResponse> submitAppeal(
      $pb.ServerContext ctx, $0.SubmitAppealRequest request);
  $async.Future<$0.OpsFileAppealResponse> opsFileAppeal(
      $pb.ServerContext ctx, $0.OpsFileAppealRequest request);
  $async.Future<$0.OpsAppealsResponse> opsAppeals(
      $pb.ServerContext ctx, $0.OpsAppealsRequest request);
  $async.Future<$0.OpsAppealCaseResponse> opsAppealCase(
      $pb.ServerContext ctx, $0.OpsAppealCaseRequest request);
  $async.Future<$0.ClaimAppealResponse> claimAppeal(
      $pb.ServerContext ctx, $0.ClaimAppealRequest request);
  $async.Future<$0.DecideAppealResponse> decideAppeal(
      $pb.ServerContext ctx, $0.DecideAppealRequest request);
  $async.Future<$0.OpsAuditSearchResponse> opsAuditSearch(
      $pb.ServerContext ctx, $0.OpsAuditSearchRequest request);
  $async.Future<$0.OpsAuditFiltersResponse> opsAuditFilters(
      $pb.ServerContext ctx, $0.OpsAuditFiltersRequest request);
  $async.Future<$0.OpsAuditExportResponse> opsAuditExport(
      $pb.ServerContext ctx, $0.OpsAuditExportRequest request);
  $async.Future<$0.OpsInboxResponse> opsInbox(
      $pb.ServerContext ctx, $0.OpsInboxRequest request);
  $async.Future<$0.OpsUserSearchResponse> opsUserSearch(
      $pb.ServerContext ctx, $0.OpsUserSearchRequest request);
  $async.Future<$0.OpsUserRecordResponse> opsUserRecord(
      $pb.ServerContext ctx, $0.OpsUserRecordRequest request);
  $async.Future<$0.OpsViewAsStartResponse> opsViewAsStart(
      $pb.ServerContext ctx, $0.OpsViewAsStartRequest request);
  $async.Future<$0.OpsViewAsPageResponse> opsViewAsPage(
      $pb.ServerContext ctx, $0.OpsViewAsPageRequest request);
  $async.Future<$0.OpsConfigKeysResponse> opsConfigKeys(
      $pb.ServerContext ctx, $0.OpsConfigKeysRequest request);
  $async.Future<$0.OpsConfigHistoryResponse> opsConfigHistory(
      $pb.ServerContext ctx, $0.OpsConfigHistoryRequest request);
  $async.Future<$0.OpsSetConfigResponse> opsSetConfig(
      $pb.ServerContext ctx, $0.OpsSetConfigRequest request);
  $async.Future<$0.ConfigValuesResponse> configValues(
      $pb.ServerContext ctx, $0.ConfigValuesRequest request);
  $async.Future<$0.SubmitFeedbackResponse> submitFeedback(
      $pb.ServerContext ctx, $0.SubmitFeedbackRequest request);
  $async.Future<$0.MyFeedbackResponse> myFeedback(
      $pb.ServerContext ctx, $0.MyFeedbackRequest request);
  $async.Future<$0.FeedbackQueueResponse> feedbackQueue(
      $pb.ServerContext ctx, $0.FeedbackQueueRequest request);
  $async.Future<$0.FeedbackCaseResponse> feedbackCase(
      $pb.ServerContext ctx, $0.FeedbackCaseRequest request);
  $async.Future<$0.ClaimFeedbackResponse> claimFeedback(
      $pb.ServerContext ctx, $0.ClaimFeedbackRequest request);
  $async.Future<$0.RespondFeedbackResponse> respondFeedback(
      $pb.ServerContext ctx, $0.RespondFeedbackRequest request);
  $async.Future<$0.OpsMetricsResponse> opsMetrics(
      $pb.ServerContext ctx, $0.OpsMetricsRequest request);
  $async.Future<$0.RecordServiceSignalResponse> recordServiceSignal(
      $pb.ServerContext ctx, $0.RecordServiceSignalRequest request);
  $async.Future<$0.RecordWebVitalsResponse> recordWebVitals(
      $pb.ServerContext ctx, $0.RecordWebVitalsRequest request);
  $async.Future<$0.RecordEmailSignalResponse> recordEmailSignal(
      $pb.ServerContext ctx, $0.RecordEmailSignalRequest request);
  $async.Future<$0.NoticeFactsResponse> noticeFacts(
      $pb.ServerContext ctx, $0.NoticeFactsRequest request);
  $async.Future<$0.OpenUniversityCaseResponse> openUniversityCase(
      $pb.ServerContext ctx, $0.OpenUniversityCaseRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'SubmitReport':
        return $0.SubmitReportRequest();
      case 'OpsQueue':
        return $0.OpsQueueRequest();
      case 'OpsCase':
        return $0.OpsCaseRequest();
      case 'OpsCaseOwner':
        return $0.OpsCaseOwnerRequest();
      case 'ClaimCase':
        return $0.ClaimCaseRequest();
      case 'ResolveCase':
        return $0.ResolveCaseRequest();
      case 'MyModerationNotice':
        return $0.MyModerationNoticeRequest();
      case 'SanctionUser':
        return $0.SanctionUserRequest();
      case 'SanctionOrg':
        return $0.SanctionOrgRequest();
      case 'LiftSanction':
        return $0.LiftSanctionRequest();
      case 'OpsSanctions':
        return $0.OpsSanctionsRequest();
      case 'OpsFindAccount':
        return $0.OpsFindAccountRequest();
      case 'MyRestriction':
        return $0.MyRestrictionRequest();
      case 'MyAppealable':
        return $0.MyAppealableRequest();
      case 'MyAppeals':
        return $0.MyAppealsRequest();
      case 'SubmitAppeal':
        return $0.SubmitAppealRequest();
      case 'OpsFileAppeal':
        return $0.OpsFileAppealRequest();
      case 'OpsAppeals':
        return $0.OpsAppealsRequest();
      case 'OpsAppealCase':
        return $0.OpsAppealCaseRequest();
      case 'ClaimAppeal':
        return $0.ClaimAppealRequest();
      case 'DecideAppeal':
        return $0.DecideAppealRequest();
      case 'OpsAuditSearch':
        return $0.OpsAuditSearchRequest();
      case 'OpsAuditFilters':
        return $0.OpsAuditFiltersRequest();
      case 'OpsAuditExport':
        return $0.OpsAuditExportRequest();
      case 'OpsInbox':
        return $0.OpsInboxRequest();
      case 'OpsUserSearch':
        return $0.OpsUserSearchRequest();
      case 'OpsUserRecord':
        return $0.OpsUserRecordRequest();
      case 'OpsViewAsStart':
        return $0.OpsViewAsStartRequest();
      case 'OpsViewAsPage':
        return $0.OpsViewAsPageRequest();
      case 'OpsConfigKeys':
        return $0.OpsConfigKeysRequest();
      case 'OpsConfigHistory':
        return $0.OpsConfigHistoryRequest();
      case 'OpsSetConfig':
        return $0.OpsSetConfigRequest();
      case 'ConfigValues':
        return $0.ConfigValuesRequest();
      case 'SubmitFeedback':
        return $0.SubmitFeedbackRequest();
      case 'MyFeedback':
        return $0.MyFeedbackRequest();
      case 'FeedbackQueue':
        return $0.FeedbackQueueRequest();
      case 'FeedbackCase':
        return $0.FeedbackCaseRequest();
      case 'ClaimFeedback':
        return $0.ClaimFeedbackRequest();
      case 'RespondFeedback':
        return $0.RespondFeedbackRequest();
      case 'OpsMetrics':
        return $0.OpsMetricsRequest();
      case 'RecordServiceSignal':
        return $0.RecordServiceSignalRequest();
      case 'RecordWebVitals':
        return $0.RecordWebVitalsRequest();
      case 'RecordEmailSignal':
        return $0.RecordEmailSignalRequest();
      case 'NoticeFacts':
        return $0.NoticeFactsRequest();
      case 'OpenUniversityCase':
        return $0.OpenUniversityCaseRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'SubmitReport':
        return submitReport(ctx, request as $0.SubmitReportRequest);
      case 'OpsQueue':
        return opsQueue(ctx, request as $0.OpsQueueRequest);
      case 'OpsCase':
        return opsCase(ctx, request as $0.OpsCaseRequest);
      case 'OpsCaseOwner':
        return opsCaseOwner(ctx, request as $0.OpsCaseOwnerRequest);
      case 'ClaimCase':
        return claimCase(ctx, request as $0.ClaimCaseRequest);
      case 'ResolveCase':
        return resolveCase(ctx, request as $0.ResolveCaseRequest);
      case 'MyModerationNotice':
        return myModerationNotice(ctx, request as $0.MyModerationNoticeRequest);
      case 'SanctionUser':
        return sanctionUser(ctx, request as $0.SanctionUserRequest);
      case 'SanctionOrg':
        return sanctionOrg(ctx, request as $0.SanctionOrgRequest);
      case 'LiftSanction':
        return liftSanction(ctx, request as $0.LiftSanctionRequest);
      case 'OpsSanctions':
        return opsSanctions(ctx, request as $0.OpsSanctionsRequest);
      case 'OpsFindAccount':
        return opsFindAccount(ctx, request as $0.OpsFindAccountRequest);
      case 'MyRestriction':
        return myRestriction(ctx, request as $0.MyRestrictionRequest);
      case 'MyAppealable':
        return myAppealable(ctx, request as $0.MyAppealableRequest);
      case 'MyAppeals':
        return myAppeals(ctx, request as $0.MyAppealsRequest);
      case 'SubmitAppeal':
        return submitAppeal(ctx, request as $0.SubmitAppealRequest);
      case 'OpsFileAppeal':
        return opsFileAppeal(ctx, request as $0.OpsFileAppealRequest);
      case 'OpsAppeals':
        return opsAppeals(ctx, request as $0.OpsAppealsRequest);
      case 'OpsAppealCase':
        return opsAppealCase(ctx, request as $0.OpsAppealCaseRequest);
      case 'ClaimAppeal':
        return claimAppeal(ctx, request as $0.ClaimAppealRequest);
      case 'DecideAppeal':
        return decideAppeal(ctx, request as $0.DecideAppealRequest);
      case 'OpsAuditSearch':
        return opsAuditSearch(ctx, request as $0.OpsAuditSearchRequest);
      case 'OpsAuditFilters':
        return opsAuditFilters(ctx, request as $0.OpsAuditFiltersRequest);
      case 'OpsAuditExport':
        return opsAuditExport(ctx, request as $0.OpsAuditExportRequest);
      case 'OpsInbox':
        return opsInbox(ctx, request as $0.OpsInboxRequest);
      case 'OpsUserSearch':
        return opsUserSearch(ctx, request as $0.OpsUserSearchRequest);
      case 'OpsUserRecord':
        return opsUserRecord(ctx, request as $0.OpsUserRecordRequest);
      case 'OpsViewAsStart':
        return opsViewAsStart(ctx, request as $0.OpsViewAsStartRequest);
      case 'OpsViewAsPage':
        return opsViewAsPage(ctx, request as $0.OpsViewAsPageRequest);
      case 'OpsConfigKeys':
        return opsConfigKeys(ctx, request as $0.OpsConfigKeysRequest);
      case 'OpsConfigHistory':
        return opsConfigHistory(ctx, request as $0.OpsConfigHistoryRequest);
      case 'OpsSetConfig':
        return opsSetConfig(ctx, request as $0.OpsSetConfigRequest);
      case 'ConfigValues':
        return configValues(ctx, request as $0.ConfigValuesRequest);
      case 'SubmitFeedback':
        return submitFeedback(ctx, request as $0.SubmitFeedbackRequest);
      case 'MyFeedback':
        return myFeedback(ctx, request as $0.MyFeedbackRequest);
      case 'FeedbackQueue':
        return feedbackQueue(ctx, request as $0.FeedbackQueueRequest);
      case 'FeedbackCase':
        return feedbackCase(ctx, request as $0.FeedbackCaseRequest);
      case 'ClaimFeedback':
        return claimFeedback(ctx, request as $0.ClaimFeedbackRequest);
      case 'RespondFeedback':
        return respondFeedback(ctx, request as $0.RespondFeedbackRequest);
      case 'OpsMetrics':
        return opsMetrics(ctx, request as $0.OpsMetricsRequest);
      case 'RecordServiceSignal':
        return recordServiceSignal(
            ctx, request as $0.RecordServiceSignalRequest);
      case 'RecordWebVitals':
        return recordWebVitals(ctx, request as $0.RecordWebVitalsRequest);
      case 'RecordEmailSignal':
        return recordEmailSignal(ctx, request as $0.RecordEmailSignalRequest);
      case 'NoticeFacts':
        return noticeFacts(ctx, request as $0.NoticeFactsRequest);
      case 'OpenUniversityCase':
        return openUniversityCase(ctx, request as $0.OpenUniversityCaseRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => TrustServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => TrustServiceBase$messageJson;
}
