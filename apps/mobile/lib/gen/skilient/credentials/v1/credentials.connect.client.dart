//
//  Generated code. Do not modify.
//  source: skilient/credentials/v1/credentials.proto
//

import "package:connectrpc/connect.dart" as connect;
import "credentials.pb.dart" as skilientcredentialsv1credentials;
import "credentials.connect.spec.dart" as specs;

/// credentials: the Record (signed co-curricular entries, claims, share links, corrections, officers' confirm,
/// correct, decline and revoke, transcripts and certificates) and verified CVs (CvSnapshotV1, settings, signed
/// versions, re-issue and the monthly refresh, signing keys and the public key file, share links, views, verify,
/// revoke, PDF exports) (docs/azure/prd.md, service catalogue; docs/azure/credentials-function-bins.md maps every
/// ported SQL function to a method here).
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/credentials/src/refusals.ts lists
/// each with today's wording for web); wording with a value in it carries the values in x-refusal-values. Times
/// are RFC 3339 strings and dates YYYY-MM-DD; an empty string means none. Page documents are JSON (`json`),
/// shaped as the current stack's functions returned them; names and university names in them are filled from
/// people's batch reads in the same call. Signatures are Ed25519 over the SHA-256 of the RFC 8785 canonical JSON
/// of the envelope, as before the move; codes share one namespace for CVs and Record entries.
/// ---- CVs ----
extension type CredentialsServiceClient (connect.Transport _transport) {
  /// MyCv is the student's CV page: settings, versions, share links, view counts, exports, rights, tier.
  Future<skilientcredentialsv1credentials.MyCvResponse> myCv(
    skilientcredentialsv1credentials.MyCvRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.myCv,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CvExportRights: what the student may export now (the upgrade sheet reads it; exports enforce it).
  Future<skilientcredentialsv1credentials.CvExportRightsResponse> cvExportRights(
    skilientcredentialsv1credentials.CvExportRightsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.cvExportRights,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.SaveCvSettingsResponse> saveCvSettings(
    skilientcredentialsv1credentials.SaveCvSettingsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.saveCvSettings,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// IssueCv: ensure (the first CV), reissue (the revoked newest version's content under a new code) or refresh
  /// (Student Pro, on demand). Returns the newest unrevoked code.
  Future<skilientcredentialsv1credentials.IssueCvResponse> issueCv(
    skilientcredentialsv1credentials.IssueCvRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.issueCv,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.RevokeCvResponse> revokeCv(
    skilientcredentialsv1credentials.RevokeCvRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.revokeCv,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CreateCvShareLink makes the token (shown once, never stored: the reply is not kept for retries).
  Future<skilientcredentialsv1credentials.CreateCvShareLinkResponse> createCvShareLink(
    skilientcredentialsv1credentials.CreateCvShareLinkRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.createCvShareLink,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.RevokeCvShareLinkResponse> revokeCvShareLink(
    skilientcredentialsv1credentials.RevokeCvShareLinkRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.revokeCvShareLink,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpenSharedCv: anyone with the link; always the newest version; one view per viewer key a day.
  Future<skilientcredentialsv1credentials.OpenSharedCvResponse> openSharedCv(
    skilientcredentialsv1credentials.OpenSharedCvRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.openSharedCv,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VerifyCv: anyone. A revoked version gives its code and dates only. One database trip.
  Future<skilientcredentialsv1credentials.VerifyCvResponse> verifyCv(
    skilientcredentialsv1credentials.VerifyCvRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.verifyCv,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RecordCvExport records a PDF web made, with the MAC over its fields (the export secret).
  Future<skilientcredentialsv1credentials.RecordCvExportResponse> recordCvExport(
    skilientcredentialsv1credentials.RecordCvExportRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.recordCvExport,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PublicKeys is the document at /.well-known/skilient-cv-keys.json, byte for byte. One database trip.
  Future<skilientcredentialsv1credentials.PublicKeysResponse> publicKeys(
    skilientcredentialsv1credentials.PublicKeysRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.publicKeys,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RequestPdf queues the render job (docs/azure/prd.md, "Jobs") for a CV version, a certificate or a transcript.
  Future<skilientcredentialsv1credentials.RequestPdfResponse> requestPdf(
    skilientcredentialsv1credentials.RequestPdfRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.requestPdf,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PdfStatus: the job's state, and once done the file and its hash. One database trip.
  Future<skilientcredentialsv1credentials.PdfStatusResponse> pdfStatus(
    skilientcredentialsv1credentials.PdfStatusRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.pdfStatus,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.OpsCvRecordsResponse> opsCvRecords(
    skilientcredentialsv1credentials.OpsCvRecordsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.opsCvRecords,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.OpsRevokeCvResponse> opsRevokeCv(
    skilientcredentialsv1credentials.OpsRevokeCvRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.opsRevokeCv,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.MyRecordResponse> myRecord(
    skilientcredentialsv1credentials.MyRecordRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.myRecord,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.SetRecordDisplayResponse> setRecordDisplay(
    skilientcredentialsv1credentials.SetRecordDisplayRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.setRecordDisplay,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.ReportRecordMistakeResponse> reportRecordMistake(
    skilientcredentialsv1credentials.ReportRecordMistakeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.reportRecordMistake,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.CreateRecordShareLinkResponse> createRecordShareLink(
    skilientcredentialsv1credentials.CreateRecordShareLinkRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.createRecordShareLink,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.RevokeRecordShareLinkResponse> revokeRecordShareLink(
    skilientcredentialsv1credentials.RevokeRecordShareLinkRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.revokeRecordShareLink,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpenRecordShare: anyone with the link; sealed entries the student shows; one view per viewer key a day.
  Future<skilientcredentialsv1credentials.OpenRecordShareResponse> openRecordShare(
    skilientcredentialsv1credentials.OpenRecordShareRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.openRecordShare,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RecordHighlights: pinned entries on a profile, for a signed-in reader with no block either way.
  Future<skilientcredentialsv1credentials.RecordHighlightsResponse> recordHighlights(
    skilientcredentialsv1credentials.RecordHighlightsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.recordHighlights,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ProfileCertificates: sealed, shown event certificates for a profile's Credentials section (December 2026 rework, part 3.3).
  Future<skilientcredentialsv1credentials.ProfileCertificatesResponse> profileCertificates(
    skilientcredentialsv1credentials.ProfileCertificatesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.profileCertificates,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RecordWaiting counts held entries waiting for this account's verified address.
  Future<skilientcredentialsv1credentials.RecordWaitingResponse> recordWaiting(
    skilientcredentialsv1credentials.RecordWaitingRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.recordWaiting,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.ClaimRecordEntriesResponse> claimRecordEntries(
    skilientcredentialsv1credentials.ClaimRecordEntriesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.claimRecordEntries,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// StartClaimEmail: sends a 6-digit code to another email so a student who registered as a guest with e.g. Gmail can claim held certificates.
  Future<skilientcredentialsv1credentials.StartClaimEmailResponse> startClaimEmail(
    skilientcredentialsv1credentials.StartClaimEmailRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.startClaimEmail,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ConfirmClaimEmail: verifies the 6-digit code, claims held entries for that email's hash, and publishes record.email_claimed for community.
  Future<skilientcredentialsv1credentials.ConfirmClaimEmailResponse> confirmClaimEmail(
    skilientcredentialsv1credentials.ConfirmClaimEmailRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.confirmClaimEmail,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.SaveCvActivitiesResponse> saveCvActivities(
    skilientcredentialsv1credentials.SaveCvActivitiesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.saveCvActivities,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CvActivityOptions: the student's sealed entries and the ones chosen for the CV. One database trip.
  Future<skilientcredentialsv1credentials.CvActivityOptionsResponse> cvActivityOptions(
    skilientcredentialsv1credentials.CvActivityOptionsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.cvActivityOptions,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MyEntries: the reader's own entries by id or by source (a proof task, a swap): code, title, line. For the
  /// score page and the task and swap pages. One database trip.
  Future<skilientcredentialsv1credentials.MyEntriesResponse> myEntries(
    skilientcredentialsv1credentials.MyEntriesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.myEntries,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.RecordPdfExportResponse> recordPdfExport(
    skilientcredentialsv1credentials.RecordPdfExportRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.recordPdfExport,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VerifyRecordEntry: anyone. A revoked entry gives its code, dates and the reason's category. One database trip.
  Future<skilientcredentialsv1credentials.VerifyRecordEntryResponse> verifyRecordEntry(
    skilientcredentialsv1credentials.VerifyRecordEntryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.verifyRecordEntry,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VerifyRecordTranscript: anyone; every entry on a transcript with its status today. One database trip.
  Future<skilientcredentialsv1credentials.VerifyRecordTranscriptResponse> verifyRecordTranscript(
    skilientcredentialsv1credentials.VerifyRecordTranscriptRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.verifyRecordTranscript,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.SocietyRecordPageResponse> societyRecordPage(
    skilientcredentialsv1credentials.SocietyRecordPageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.societyRecordPage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.ConfirmRecordEntryResponse> confirmRecordEntry(
    skilientcredentialsv1credentials.ConfirmRecordEntryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.confirmRecordEntry,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.CorrectRecordEntryResponse> correctRecordEntry(
    skilientcredentialsv1credentials.CorrectRecordEntryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.correctRecordEntry,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.DeclineRecordMistakeResponse> declineRecordMistake(
    skilientcredentialsv1credentials.DeclineRecordMistakeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.declineRecordMistake,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RevokeRecordEntry: officers of the issuing society, or staff (trust reviewers and moderators, two-factor;
  /// audited before and after).
  Future<skilientcredentialsv1credentials.RevokeRecordEntryResponse> revokeRecordEntry(
    skilientcredentialsv1credentials.RevokeRecordEntryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.revokeRecordEntry,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcredentialsv1credentials.OpsRecordEntryResponse> opsRecordEntry(
    skilientcredentialsv1credentials.OpsRecordEntryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.opsRecordEntry,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// NoticeFacts: what notify's Record and CV notices snapshot (W9): entries (kind, title, issuer, code, date,
  /// corrected, revoke reason), corrections (the decision note) and CV versions (code, version). At most 200 each.
  Future<skilientcredentialsv1credentials.NoticeFactsResponse> noticeFacts(
    skilientcredentialsv1credentials.NoticeFactsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.noticeFacts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  Future<skilientcredentialsv1credentials.ReportTargetsResponse> reportTargets(
    skilientcredentialsv1credentials.ReportTargetsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.reportTargets,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// AppealSubjects: decisions a user may appeal, with who decided and when (trust's appeals). One database trip.
  Future<skilientcredentialsv1credentials.AppealSubjectsResponse> appealSubjects(
    skilientcredentialsv1credentials.AppealSubjectsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.appealSubjects,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RecruiterCv: what a recruiter or the API sees of a student's CV (market checked the organisation's access):
  /// the live snapshot, the latest valid code, whether it is shared with recruiters, and the signed record. By user
  /// or by code. Market only.
  Future<skilientcredentialsv1credentials.RecruiterCvResponse> recruiterCv(
    skilientcredentialsv1credentials.RecruiterCvRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.recruiterCv,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CheckRateLimit: shared database-backed sliding-window limit for public verify lookups (30/min per IP hash)
  /// and PDF exports (5/min per signed-in user) across all web replicas (W13 Q6).
  Future<skilientcredentialsv1credentials.CheckRateLimitResponse> checkRateLimit(
    skilientcredentialsv1credentials.CheckRateLimitRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CredentialsService.checkRateLimit,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
