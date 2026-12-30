// This is a generated file - do not edit.
//
// Generated from skilient/credentials/v1/credentials.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'credentials.pb.dart' as $0;
import 'credentials.pbjson.dart';

export 'credentials.pb.dart';

abstract class CredentialsServiceBase extends $pb.GeneratedService {
  $async.Future<$0.MyCvResponse> myCv(
      $pb.ServerContext ctx, $0.MyCvRequest request);
  $async.Future<$0.CvExportRightsResponse> cvExportRights(
      $pb.ServerContext ctx, $0.CvExportRightsRequest request);
  $async.Future<$0.SaveCvSettingsResponse> saveCvSettings(
      $pb.ServerContext ctx, $0.SaveCvSettingsRequest request);
  $async.Future<$0.IssueCvResponse> issueCv(
      $pb.ServerContext ctx, $0.IssueCvRequest request);
  $async.Future<$0.RevokeCvResponse> revokeCv(
      $pb.ServerContext ctx, $0.RevokeCvRequest request);
  $async.Future<$0.CreateCvShareLinkResponse> createCvShareLink(
      $pb.ServerContext ctx, $0.CreateCvShareLinkRequest request);
  $async.Future<$0.RevokeCvShareLinkResponse> revokeCvShareLink(
      $pb.ServerContext ctx, $0.RevokeCvShareLinkRequest request);
  $async.Future<$0.OpenSharedCvResponse> openSharedCv(
      $pb.ServerContext ctx, $0.OpenSharedCvRequest request);
  $async.Future<$0.VerifyCvResponse> verifyCv(
      $pb.ServerContext ctx, $0.VerifyCvRequest request);
  $async.Future<$0.RecordCvExportResponse> recordCvExport(
      $pb.ServerContext ctx, $0.RecordCvExportRequest request);
  $async.Future<$0.PublicKeysResponse> publicKeys(
      $pb.ServerContext ctx, $0.PublicKeysRequest request);
  $async.Future<$0.RequestPdfResponse> requestPdf(
      $pb.ServerContext ctx, $0.RequestPdfRequest request);
  $async.Future<$0.PdfStatusResponse> pdfStatus(
      $pb.ServerContext ctx, $0.PdfStatusRequest request);
  $async.Future<$0.OpsCvRecordsResponse> opsCvRecords(
      $pb.ServerContext ctx, $0.OpsCvRecordsRequest request);
  $async.Future<$0.OpsRevokeCvResponse> opsRevokeCv(
      $pb.ServerContext ctx, $0.OpsRevokeCvRequest request);
  $async.Future<$0.MyRecordResponse> myRecord(
      $pb.ServerContext ctx, $0.MyRecordRequest request);
  $async.Future<$0.SetRecordDisplayResponse> setRecordDisplay(
      $pb.ServerContext ctx, $0.SetRecordDisplayRequest request);
  $async.Future<$0.ReportRecordMistakeResponse> reportRecordMistake(
      $pb.ServerContext ctx, $0.ReportRecordMistakeRequest request);
  $async.Future<$0.CreateRecordShareLinkResponse> createRecordShareLink(
      $pb.ServerContext ctx, $0.CreateRecordShareLinkRequest request);
  $async.Future<$0.RevokeRecordShareLinkResponse> revokeRecordShareLink(
      $pb.ServerContext ctx, $0.RevokeRecordShareLinkRequest request);
  $async.Future<$0.OpenRecordShareResponse> openRecordShare(
      $pb.ServerContext ctx, $0.OpenRecordShareRequest request);
  $async.Future<$0.RecordHighlightsResponse> recordHighlights(
      $pb.ServerContext ctx, $0.RecordHighlightsRequest request);
  $async.Future<$0.ProfileCertificatesResponse> profileCertificates(
      $pb.ServerContext ctx, $0.ProfileCertificatesRequest request);
  $async.Future<$0.RecordWaitingResponse> recordWaiting(
      $pb.ServerContext ctx, $0.RecordWaitingRequest request);
  $async.Future<$0.ClaimRecordEntriesResponse> claimRecordEntries(
      $pb.ServerContext ctx, $0.ClaimRecordEntriesRequest request);
  $async.Future<$0.StartClaimEmailResponse> startClaimEmail(
      $pb.ServerContext ctx, $0.StartClaimEmailRequest request);
  $async.Future<$0.ConfirmClaimEmailResponse> confirmClaimEmail(
      $pb.ServerContext ctx, $0.ConfirmClaimEmailRequest request);
  $async.Future<$0.SaveCvActivitiesResponse> saveCvActivities(
      $pb.ServerContext ctx, $0.SaveCvActivitiesRequest request);
  $async.Future<$0.CvActivityOptionsResponse> cvActivityOptions(
      $pb.ServerContext ctx, $0.CvActivityOptionsRequest request);
  $async.Future<$0.MyEntriesResponse> myEntries(
      $pb.ServerContext ctx, $0.MyEntriesRequest request);
  $async.Future<$0.RecordPdfExportResponse> recordPdfExport(
      $pb.ServerContext ctx, $0.RecordPdfExportRequest request);
  $async.Future<$0.VerifyRecordEntryResponse> verifyRecordEntry(
      $pb.ServerContext ctx, $0.VerifyRecordEntryRequest request);
  $async.Future<$0.VerifyRecordTranscriptResponse> verifyRecordTranscript(
      $pb.ServerContext ctx, $0.VerifyRecordTranscriptRequest request);
  $async.Future<$0.SocietyRecordPageResponse> societyRecordPage(
      $pb.ServerContext ctx, $0.SocietyRecordPageRequest request);
  $async.Future<$0.ConfirmRecordEntryResponse> confirmRecordEntry(
      $pb.ServerContext ctx, $0.ConfirmRecordEntryRequest request);
  $async.Future<$0.CorrectRecordEntryResponse> correctRecordEntry(
      $pb.ServerContext ctx, $0.CorrectRecordEntryRequest request);
  $async.Future<$0.DeclineRecordMistakeResponse> declineRecordMistake(
      $pb.ServerContext ctx, $0.DeclineRecordMistakeRequest request);
  $async.Future<$0.RevokeRecordEntryResponse> revokeRecordEntry(
      $pb.ServerContext ctx, $0.RevokeRecordEntryRequest request);
  $async.Future<$0.OpsRecordEntryResponse> opsRecordEntry(
      $pb.ServerContext ctx, $0.OpsRecordEntryRequest request);
  $async.Future<$0.NoticeFactsResponse> noticeFacts(
      $pb.ServerContext ctx, $0.NoticeFactsRequest request);
  $async.Future<$0.ReportTargetsResponse> reportTargets(
      $pb.ServerContext ctx, $0.ReportTargetsRequest request);
  $async.Future<$0.AppealSubjectsResponse> appealSubjects(
      $pb.ServerContext ctx, $0.AppealSubjectsRequest request);
  $async.Future<$0.RecruiterCvResponse> recruiterCv(
      $pb.ServerContext ctx, $0.RecruiterCvRequest request);
  $async.Future<$0.CheckRateLimitResponse> checkRateLimit(
      $pb.ServerContext ctx, $0.CheckRateLimitRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'MyCv':
        return $0.MyCvRequest();
      case 'CvExportRights':
        return $0.CvExportRightsRequest();
      case 'SaveCvSettings':
        return $0.SaveCvSettingsRequest();
      case 'IssueCv':
        return $0.IssueCvRequest();
      case 'RevokeCv':
        return $0.RevokeCvRequest();
      case 'CreateCvShareLink':
        return $0.CreateCvShareLinkRequest();
      case 'RevokeCvShareLink':
        return $0.RevokeCvShareLinkRequest();
      case 'OpenSharedCv':
        return $0.OpenSharedCvRequest();
      case 'VerifyCv':
        return $0.VerifyCvRequest();
      case 'RecordCvExport':
        return $0.RecordCvExportRequest();
      case 'PublicKeys':
        return $0.PublicKeysRequest();
      case 'RequestPdf':
        return $0.RequestPdfRequest();
      case 'PdfStatus':
        return $0.PdfStatusRequest();
      case 'OpsCvRecords':
        return $0.OpsCvRecordsRequest();
      case 'OpsRevokeCv':
        return $0.OpsRevokeCvRequest();
      case 'MyRecord':
        return $0.MyRecordRequest();
      case 'SetRecordDisplay':
        return $0.SetRecordDisplayRequest();
      case 'ReportRecordMistake':
        return $0.ReportRecordMistakeRequest();
      case 'CreateRecordShareLink':
        return $0.CreateRecordShareLinkRequest();
      case 'RevokeRecordShareLink':
        return $0.RevokeRecordShareLinkRequest();
      case 'OpenRecordShare':
        return $0.OpenRecordShareRequest();
      case 'RecordHighlights':
        return $0.RecordHighlightsRequest();
      case 'ProfileCertificates':
        return $0.ProfileCertificatesRequest();
      case 'RecordWaiting':
        return $0.RecordWaitingRequest();
      case 'ClaimRecordEntries':
        return $0.ClaimRecordEntriesRequest();
      case 'StartClaimEmail':
        return $0.StartClaimEmailRequest();
      case 'ConfirmClaimEmail':
        return $0.ConfirmClaimEmailRequest();
      case 'SaveCvActivities':
        return $0.SaveCvActivitiesRequest();
      case 'CvActivityOptions':
        return $0.CvActivityOptionsRequest();
      case 'MyEntries':
        return $0.MyEntriesRequest();
      case 'RecordPdfExport':
        return $0.RecordPdfExportRequest();
      case 'VerifyRecordEntry':
        return $0.VerifyRecordEntryRequest();
      case 'VerifyRecordTranscript':
        return $0.VerifyRecordTranscriptRequest();
      case 'SocietyRecordPage':
        return $0.SocietyRecordPageRequest();
      case 'ConfirmRecordEntry':
        return $0.ConfirmRecordEntryRequest();
      case 'CorrectRecordEntry':
        return $0.CorrectRecordEntryRequest();
      case 'DeclineRecordMistake':
        return $0.DeclineRecordMistakeRequest();
      case 'RevokeRecordEntry':
        return $0.RevokeRecordEntryRequest();
      case 'OpsRecordEntry':
        return $0.OpsRecordEntryRequest();
      case 'NoticeFacts':
        return $0.NoticeFactsRequest();
      case 'ReportTargets':
        return $0.ReportTargetsRequest();
      case 'AppealSubjects':
        return $0.AppealSubjectsRequest();
      case 'RecruiterCv':
        return $0.RecruiterCvRequest();
      case 'CheckRateLimit':
        return $0.CheckRateLimitRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'MyCv':
        return myCv(ctx, request as $0.MyCvRequest);
      case 'CvExportRights':
        return cvExportRights(ctx, request as $0.CvExportRightsRequest);
      case 'SaveCvSettings':
        return saveCvSettings(ctx, request as $0.SaveCvSettingsRequest);
      case 'IssueCv':
        return issueCv(ctx, request as $0.IssueCvRequest);
      case 'RevokeCv':
        return revokeCv(ctx, request as $0.RevokeCvRequest);
      case 'CreateCvShareLink':
        return createCvShareLink(ctx, request as $0.CreateCvShareLinkRequest);
      case 'RevokeCvShareLink':
        return revokeCvShareLink(ctx, request as $0.RevokeCvShareLinkRequest);
      case 'OpenSharedCv':
        return openSharedCv(ctx, request as $0.OpenSharedCvRequest);
      case 'VerifyCv':
        return verifyCv(ctx, request as $0.VerifyCvRequest);
      case 'RecordCvExport':
        return recordCvExport(ctx, request as $0.RecordCvExportRequest);
      case 'PublicKeys':
        return publicKeys(ctx, request as $0.PublicKeysRequest);
      case 'RequestPdf':
        return requestPdf(ctx, request as $0.RequestPdfRequest);
      case 'PdfStatus':
        return pdfStatus(ctx, request as $0.PdfStatusRequest);
      case 'OpsCvRecords':
        return opsCvRecords(ctx, request as $0.OpsCvRecordsRequest);
      case 'OpsRevokeCv':
        return opsRevokeCv(ctx, request as $0.OpsRevokeCvRequest);
      case 'MyRecord':
        return myRecord(ctx, request as $0.MyRecordRequest);
      case 'SetRecordDisplay':
        return setRecordDisplay(ctx, request as $0.SetRecordDisplayRequest);
      case 'ReportRecordMistake':
        return reportRecordMistake(
            ctx, request as $0.ReportRecordMistakeRequest);
      case 'CreateRecordShareLink':
        return createRecordShareLink(
            ctx, request as $0.CreateRecordShareLinkRequest);
      case 'RevokeRecordShareLink':
        return revokeRecordShareLink(
            ctx, request as $0.RevokeRecordShareLinkRequest);
      case 'OpenRecordShare':
        return openRecordShare(ctx, request as $0.OpenRecordShareRequest);
      case 'RecordHighlights':
        return recordHighlights(ctx, request as $0.RecordHighlightsRequest);
      case 'ProfileCertificates':
        return profileCertificates(
            ctx, request as $0.ProfileCertificatesRequest);
      case 'RecordWaiting':
        return recordWaiting(ctx, request as $0.RecordWaitingRequest);
      case 'ClaimRecordEntries':
        return claimRecordEntries(ctx, request as $0.ClaimRecordEntriesRequest);
      case 'StartClaimEmail':
        return startClaimEmail(ctx, request as $0.StartClaimEmailRequest);
      case 'ConfirmClaimEmail':
        return confirmClaimEmail(ctx, request as $0.ConfirmClaimEmailRequest);
      case 'SaveCvActivities':
        return saveCvActivities(ctx, request as $0.SaveCvActivitiesRequest);
      case 'CvActivityOptions':
        return cvActivityOptions(ctx, request as $0.CvActivityOptionsRequest);
      case 'MyEntries':
        return myEntries(ctx, request as $0.MyEntriesRequest);
      case 'RecordPdfExport':
        return recordPdfExport(ctx, request as $0.RecordPdfExportRequest);
      case 'VerifyRecordEntry':
        return verifyRecordEntry(ctx, request as $0.VerifyRecordEntryRequest);
      case 'VerifyRecordTranscript':
        return verifyRecordTranscript(
            ctx, request as $0.VerifyRecordTranscriptRequest);
      case 'SocietyRecordPage':
        return societyRecordPage(ctx, request as $0.SocietyRecordPageRequest);
      case 'ConfirmRecordEntry':
        return confirmRecordEntry(ctx, request as $0.ConfirmRecordEntryRequest);
      case 'CorrectRecordEntry':
        return correctRecordEntry(ctx, request as $0.CorrectRecordEntryRequest);
      case 'DeclineRecordMistake':
        return declineRecordMistake(
            ctx, request as $0.DeclineRecordMistakeRequest);
      case 'RevokeRecordEntry':
        return revokeRecordEntry(ctx, request as $0.RevokeRecordEntryRequest);
      case 'OpsRecordEntry':
        return opsRecordEntry(ctx, request as $0.OpsRecordEntryRequest);
      case 'NoticeFacts':
        return noticeFacts(ctx, request as $0.NoticeFactsRequest);
      case 'ReportTargets':
        return reportTargets(ctx, request as $0.ReportTargetsRequest);
      case 'AppealSubjects':
        return appealSubjects(ctx, request as $0.AppealSubjectsRequest);
      case 'RecruiterCv':
        return recruiterCv(ctx, request as $0.RecruiterCvRequest);
      case 'CheckRateLimit':
        return checkRateLimit(ctx, request as $0.CheckRateLimitRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      CredentialsServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => CredentialsServiceBase$messageJson;
}
