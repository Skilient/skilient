//
//  Generated code. Do not modify.
//  source: skilient/credentials/v1/credentials.proto
//

import "package:connectrpc/connect.dart" as connect;
import "credentials.pb.dart" as skilientcredentialsv1credentials;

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
abstract final class CredentialsService {
  /// Fully-qualified name of the CredentialsService service.
  static const name = 'skilient.credentials.v1.CredentialsService';

  /// MyCv is the student's CV page: settings, versions, share links, view counts, exports, rights, tier.
  static const myCv = connect.Spec(
    '/$name/MyCv',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.MyCvRequest.new,
    skilientcredentialsv1credentials.MyCvResponse.new,
  );

  /// CvExportRights: what the student may export now (the upgrade sheet reads it; exports enforce it).
  static const cvExportRights = connect.Spec(
    '/$name/CvExportRights',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.CvExportRightsRequest.new,
    skilientcredentialsv1credentials.CvExportRightsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const saveCvSettings = connect.Spec(
    '/$name/SaveCvSettings',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.SaveCvSettingsRequest.new,
    skilientcredentialsv1credentials.SaveCvSettingsResponse.new,
  );

  /// IssueCv: ensure (the first CV), reissue (the revoked newest version's content under a new code) or refresh
  /// (Student Pro, on demand). Returns the newest unrevoked code.
  static const issueCv = connect.Spec(
    '/$name/IssueCv',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.IssueCvRequest.new,
    skilientcredentialsv1credentials.IssueCvResponse.new,
  );

  static const revokeCv = connect.Spec(
    '/$name/RevokeCv',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.RevokeCvRequest.new,
    skilientcredentialsv1credentials.RevokeCvResponse.new,
  );

  /// CreateCvShareLink makes the token (shown once, never stored: the reply is not kept for retries).
  static const createCvShareLink = connect.Spec(
    '/$name/CreateCvShareLink',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.CreateCvShareLinkRequest.new,
    skilientcredentialsv1credentials.CreateCvShareLinkResponse.new,
  );

  static const revokeCvShareLink = connect.Spec(
    '/$name/RevokeCvShareLink',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.RevokeCvShareLinkRequest.new,
    skilientcredentialsv1credentials.RevokeCvShareLinkResponse.new,
  );

  /// OpenSharedCv: anyone with the link; always the newest version; one view per viewer key a day.
  static const openSharedCv = connect.Spec(
    '/$name/OpenSharedCv',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.OpenSharedCvRequest.new,
    skilientcredentialsv1credentials.OpenSharedCvResponse.new,
  );

  /// VerifyCv: anyone. A revoked version gives its code and dates only. One database trip.
  static const verifyCv = connect.Spec(
    '/$name/VerifyCv',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.VerifyCvRequest.new,
    skilientcredentialsv1credentials.VerifyCvResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// RecordCvExport records a PDF web made, with the MAC over its fields (the export secret).
  static const recordCvExport = connect.Spec(
    '/$name/RecordCvExport',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.RecordCvExportRequest.new,
    skilientcredentialsv1credentials.RecordCvExportResponse.new,
  );

  /// PublicKeys is the document at /.well-known/skilient-cv-keys.json, byte for byte. One database trip.
  static const publicKeys = connect.Spec(
    '/$name/PublicKeys',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.PublicKeysRequest.new,
    skilientcredentialsv1credentials.PublicKeysResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// RequestPdf queues the render job (docs/azure/prd.md, "Jobs") for a CV version, a certificate or a transcript.
  static const requestPdf = connect.Spec(
    '/$name/RequestPdf',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.RequestPdfRequest.new,
    skilientcredentialsv1credentials.RequestPdfResponse.new,
  );

  /// PdfStatus: the job's state, and once done the file and its hash. One database trip.
  static const pdfStatus = connect.Spec(
    '/$name/PdfStatus',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.PdfStatusRequest.new,
    skilientcredentialsv1credentials.PdfStatusResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const opsCvRecords = connect.Spec(
    '/$name/OpsCvRecords',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.OpsCvRecordsRequest.new,
    skilientcredentialsv1credentials.OpsCvRecordsResponse.new,
  );

  static const opsRevokeCv = connect.Spec(
    '/$name/OpsRevokeCv',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.OpsRevokeCvRequest.new,
    skilientcredentialsv1credentials.OpsRevokeCvResponse.new,
  );

  static const myRecord = connect.Spec(
    '/$name/MyRecord',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.MyRecordRequest.new,
    skilientcredentialsv1credentials.MyRecordResponse.new,
  );

  static const setRecordDisplay = connect.Spec(
    '/$name/SetRecordDisplay',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.SetRecordDisplayRequest.new,
    skilientcredentialsv1credentials.SetRecordDisplayResponse.new,
  );

  static const reportRecordMistake = connect.Spec(
    '/$name/ReportRecordMistake',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.ReportRecordMistakeRequest.new,
    skilientcredentialsv1credentials.ReportRecordMistakeResponse.new,
  );

  static const createRecordShareLink = connect.Spec(
    '/$name/CreateRecordShareLink',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.CreateRecordShareLinkRequest.new,
    skilientcredentialsv1credentials.CreateRecordShareLinkResponse.new,
  );

  static const revokeRecordShareLink = connect.Spec(
    '/$name/RevokeRecordShareLink',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.RevokeRecordShareLinkRequest.new,
    skilientcredentialsv1credentials.RevokeRecordShareLinkResponse.new,
  );

  /// OpenRecordShare: anyone with the link; sealed entries the student shows; one view per viewer key a day.
  static const openRecordShare = connect.Spec(
    '/$name/OpenRecordShare',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.OpenRecordShareRequest.new,
    skilientcredentialsv1credentials.OpenRecordShareResponse.new,
  );

  /// RecordHighlights: pinned entries on a profile, for a signed-in reader with no block either way.
  static const recordHighlights = connect.Spec(
    '/$name/RecordHighlights',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.RecordHighlightsRequest.new,
    skilientcredentialsv1credentials.RecordHighlightsResponse.new,
  );

  /// ProfileCertificates: sealed, shown event certificates for a profile's Credentials section (December 2026 rework, part 3.3).
  static const profileCertificates = connect.Spec(
    '/$name/ProfileCertificates',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.ProfileCertificatesRequest.new,
    skilientcredentialsv1credentials.ProfileCertificatesResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// RecordWaiting counts held entries waiting for this account's verified address.
  static const recordWaiting = connect.Spec(
    '/$name/RecordWaiting',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.RecordWaitingRequest.new,
    skilientcredentialsv1credentials.RecordWaitingResponse.new,
  );

  static const claimRecordEntries = connect.Spec(
    '/$name/ClaimRecordEntries',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.ClaimRecordEntriesRequest.new,
    skilientcredentialsv1credentials.ClaimRecordEntriesResponse.new,
  );

  /// StartClaimEmail: sends a 6-digit code to another email so a student who registered as a guest with e.g. Gmail can claim held certificates.
  static const startClaimEmail = connect.Spec(
    '/$name/StartClaimEmail',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.StartClaimEmailRequest.new,
    skilientcredentialsv1credentials.StartClaimEmailResponse.new,
  );

  /// ConfirmClaimEmail: verifies the 6-digit code, claims held entries for that email's hash, and publishes record.email_claimed for community.
  static const confirmClaimEmail = connect.Spec(
    '/$name/ConfirmClaimEmail',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.ConfirmClaimEmailRequest.new,
    skilientcredentialsv1credentials.ConfirmClaimEmailResponse.new,
  );

  static const saveCvActivities = connect.Spec(
    '/$name/SaveCvActivities',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.SaveCvActivitiesRequest.new,
    skilientcredentialsv1credentials.SaveCvActivitiesResponse.new,
  );

  /// CvActivityOptions: the student's sealed entries and the ones chosen for the CV. One database trip.
  static const cvActivityOptions = connect.Spec(
    '/$name/CvActivityOptions',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.CvActivityOptionsRequest.new,
    skilientcredentialsv1credentials.CvActivityOptionsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// MyEntries: the reader's own entries by id or by source (a proof task, a swap): code, title, line. For the
  /// score page and the task and swap pages. One database trip.
  static const myEntries = connect.Spec(
    '/$name/MyEntries',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.MyEntriesRequest.new,
    skilientcredentialsv1credentials.MyEntriesResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const recordPdfExport = connect.Spec(
    '/$name/RecordPdfExport',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.RecordPdfExportRequest.new,
    skilientcredentialsv1credentials.RecordPdfExportResponse.new,
  );

  /// VerifyRecordEntry: anyone. A revoked entry gives its code, dates and the reason's category. One database trip.
  static const verifyRecordEntry = connect.Spec(
    '/$name/VerifyRecordEntry',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.VerifyRecordEntryRequest.new,
    skilientcredentialsv1credentials.VerifyRecordEntryResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// VerifyRecordTranscript: anyone; every entry on a transcript with its status today. One database trip.
  static const verifyRecordTranscript = connect.Spec(
    '/$name/VerifyRecordTranscript',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.VerifyRecordTranscriptRequest.new,
    skilientcredentialsv1credentials.VerifyRecordTranscriptResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const societyRecordPage = connect.Spec(
    '/$name/SocietyRecordPage',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.SocietyRecordPageRequest.new,
    skilientcredentialsv1credentials.SocietyRecordPageResponse.new,
  );

  static const confirmRecordEntry = connect.Spec(
    '/$name/ConfirmRecordEntry',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.ConfirmRecordEntryRequest.new,
    skilientcredentialsv1credentials.ConfirmRecordEntryResponse.new,
  );

  static const correctRecordEntry = connect.Spec(
    '/$name/CorrectRecordEntry',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.CorrectRecordEntryRequest.new,
    skilientcredentialsv1credentials.CorrectRecordEntryResponse.new,
  );

  static const declineRecordMistake = connect.Spec(
    '/$name/DeclineRecordMistake',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.DeclineRecordMistakeRequest.new,
    skilientcredentialsv1credentials.DeclineRecordMistakeResponse.new,
  );

  /// RevokeRecordEntry: officers of the issuing society, or staff (trust reviewers and moderators, two-factor;
  /// audited before and after).
  static const revokeRecordEntry = connect.Spec(
    '/$name/RevokeRecordEntry',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.RevokeRecordEntryRequest.new,
    skilientcredentialsv1credentials.RevokeRecordEntryResponse.new,
  );

  static const opsRecordEntry = connect.Spec(
    '/$name/OpsRecordEntry',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.OpsRecordEntryRequest.new,
    skilientcredentialsv1credentials.OpsRecordEntryResponse.new,
  );

  /// NoticeFacts: what notify's Record and CV notices snapshot (W9): entries (kind, title, issuer, code, date,
  /// corrected, revoke reason), corrections (the decision note) and CV versions (code, version). At most 200 each.
  static const noticeFacts = connect.Spec(
    '/$name/NoticeFacts',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.NoticeFactsRequest.new,
    skilientcredentialsv1credentials.NoticeFactsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  static const reportTargets = connect.Spec(
    '/$name/ReportTargets',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.ReportTargetsRequest.new,
    skilientcredentialsv1credentials.ReportTargetsResponse.new,
  );

  /// AppealSubjects: decisions a user may appeal, with who decided and when (trust's appeals). One database trip.
  static const appealSubjects = connect.Spec(
    '/$name/AppealSubjects',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.AppealSubjectsRequest.new,
    skilientcredentialsv1credentials.AppealSubjectsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// RecruiterCv: what a recruiter or the API sees of a student's CV (market checked the organisation's access):
  /// the live snapshot, the latest valid code, whether it is shared with recruiters, and the signed record. By user
  /// or by code. Market only.
  static const recruiterCv = connect.Spec(
    '/$name/RecruiterCv',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.RecruiterCvRequest.new,
    skilientcredentialsv1credentials.RecruiterCvResponse.new,
  );

  /// CheckRateLimit: shared database-backed sliding-window limit for public verify lookups (30/min per IP hash)
  /// and PDF exports (5/min per signed-in user) across all web replicas (W13 Q6).
  static const checkRateLimit = connect.Spec(
    '/$name/CheckRateLimit',
    connect.StreamType.unary,
    skilientcredentialsv1credentials.CheckRateLimitRequest.new,
    skilientcredentialsv1credentials.CheckRateLimitResponse.new,
  );
}
