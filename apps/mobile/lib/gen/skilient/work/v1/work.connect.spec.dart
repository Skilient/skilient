//
//  Generated code. Do not modify.
//  source: skilient/work/v1/work.proto
//

import "package:connectrpc/connect.dart" as connect;
import "work.pb.dart" as skilientworkv1work;

/// work: ventures (roles, questions, members, applications, invites, follows, updates, deliverables,
/// completions), the contribution log, the GitHub connection and its evidence, skills and levels,
/// endorsements and credentials (docs/azure/prd.md, service
/// catalogue; docs/azure/work-function-bins.md maps every ported SQL function to a method here).
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/work/src/refusals.ts lists each
/// with today's wording for web). Times are RFC 3339 strings; an empty string means none. Names, usernames and
/// avatars are people's: methods return user ids, and web asks people's ProfileCards for the faces, except
/// where a method says it returns names.
/// Venture types: project | startup. Statuses: recruiting | in_progress | completed | abandoned.
/// Visibility: public | university | unlisted. Stages: idea | prototype | launched | revenue.
/// Team roles: lead | developer | designer | researcher | other.
/// ---- Ventures ----
abstract final class WorkService {
  /// Fully-qualified name of the WorkService service.
  static const name = 'skilient.work.v1.WorkService';

  /// CreateVenture creates a venture with its roles and questions; the creator is its owner and lead.
  static const createVenture = connect.Spec(
    '/$name/CreateVenture',
    connect.StreamType.unary,
    skilientworkv1work.CreateVentureRequest.new,
    skilientworkv1work.CreateVentureResponse.new,
  );

  /// UpdateVenture changes the owner's venture; only the fields present change.
  static const updateVenture = connect.Spec(
    '/$name/UpdateVenture',
    connect.StreamType.unary,
    skilientworkv1work.UpdateVentureRequest.new,
    skilientworkv1work.UpdateVentureResponse.new,
  );

  /// TransitionVenture moves the owner's venture on: recruiting → in_progress | abandoned, in_progress →
  /// completed | abandoned. Completing needs 2 members, a deliverable and 2 verified contributors.
  static const transitionVenture = connect.Spec(
    '/$name/TransitionVenture',
    connect.StreamType.unary,
    skilientworkv1work.TransitionVentureRequest.new,
    skilientworkv1work.TransitionVentureResponse.new,
  );

  /// GetVenture is the venture page: the venture, its team, roles, questions, counts and the reader's state.
  static const getVenture = connect.Spec(
    '/$name/GetVenture',
    connect.StreamType.unary,
    skilientworkv1work.GetVentureRequest.new,
    skilientworkv1work.GetVentureResponse.new,
  );

  /// BrowseVentures lists ventures the reader can see, newest first.
  static const browseVentures = connect.Spec(
    '/$name/BrowseVentures',
    connect.StreamType.unary,
    skilientworkv1work.BrowseVenturesRequest.new,
    skilientworkv1work.BrowseVenturesResponse.new,
  );

  /// SearchVentures is Explore's Ventures tab (60 searches a minute).
  static const searchVentures = connect.Spec(
    '/$name/SearchVentures',
    connect.StreamType.unary,
    skilientworkv1work.SearchVenturesRequest.new,
    skilientworkv1work.SearchVenturesResponse.new,
  );

  /// ProfileVentures lists a person's ventures as the reader may see them.
  static const profileVentures = connect.Spec(
    '/$name/ProfileVentures',
    connect.StreamType.unary,
    skilientworkv1work.ProfileVenturesRequest.new,
    skilientworkv1work.ProfileVenturesResponse.new,
  );

  /// VentureUpdates lists a venture's updates, newest first, with their images.
  static const ventureUpdates = connect.Spec(
    '/$name/VentureUpdates',
    connect.StreamType.unary,
    skilientworkv1work.VentureUpdatesRequest.new,
    skilientworkv1work.VentureUpdatesResponse.new,
  );

  /// FollowedVentureUpdates is the feed's strip: recent updates from ventures the reader follows.
  static const followedVentureUpdates = connect.Spec(
    '/$name/FollowedVentureUpdates',
    connect.StreamType.unary,
    skilientworkv1work.FollowedVentureUpdatesRequest.new,
    skilientworkv1work.FollowedVentureUpdatesResponse.new,
  );

  /// Deliverables lists a venture's deliverable links (members only).
  static const deliverables = connect.Spec(
    '/$name/Deliverables',
    connect.StreamType.unary,
    skilientworkv1work.DeliverablesRequest.new,
    skilientworkv1work.DeliverablesResponse.new,
  );

  /// OwnerInvites lists the owner's pending invites for a venture.
  static const ownerInvites = connect.Spec(
    '/$name/OwnerInvites',
    connect.StreamType.unary,
    skilientworkv1work.OwnerInvitesRequest.new,
    skilientworkv1work.OwnerInvitesResponse.new,
  );

  /// MyRequests lists the reader's applications (sent and received) with their messages, and invites.
  static const myRequests = connect.Spec(
    '/$name/MyRequests',
    connect.StreamType.unary,
    skilientworkv1work.MyRequestsRequest.new,
    skilientworkv1work.MyRequestsResponse.new,
  );

  static const applyToVenture = connect.Spec(
    '/$name/ApplyToVenture',
    connect.StreamType.unary,
    skilientworkv1work.ApplyToVentureRequest.new,
    skilientworkv1work.ApplyToVentureResponse.new,
  );

  static const decideApplication = connect.Spec(
    '/$name/DecideApplication',
    connect.StreamType.unary,
    skilientworkv1work.DecideApplicationRequest.new,
    skilientworkv1work.DecideApplicationResponse.new,
  );

  static const withdrawApplication = connect.Spec(
    '/$name/WithdrawApplication',
    connect.StreamType.unary,
    skilientworkv1work.WithdrawApplicationRequest.new,
    skilientworkv1work.WithdrawApplicationResponse.new,
  );

  static const addApplicationMessage = connect.Spec(
    '/$name/AddApplicationMessage',
    connect.StreamType.unary,
    skilientworkv1work.AddApplicationMessageRequest.new,
    skilientworkv1work.AddApplicationMessageResponse.new,
  );

  static const inviteToVenture = connect.Spec(
    '/$name/InviteToVenture',
    connect.StreamType.unary,
    skilientworkv1work.InviteToVentureRequest.new,
    skilientworkv1work.InviteToVentureResponse.new,
  );

  static const respondInvite = connect.Spec(
    '/$name/RespondInvite',
    connect.StreamType.unary,
    skilientworkv1work.RespondInviteRequest.new,
    skilientworkv1work.RespondInviteResponse.new,
  );

  static const revokeInvite = connect.Spec(
    '/$name/RevokeInvite',
    connect.StreamType.unary,
    skilientworkv1work.RevokeInviteRequest.new,
    skilientworkv1work.RevokeInviteResponse.new,
  );

  /// MarkRequestsSeen clears the Ventures badge: pending applications and invites stay to answer, and only newer ones count again.
  static const markRequestsSeen = connect.Spec(
    '/$name/MarkRequestsSeen',
    connect.StreamType.unary,
    skilientworkv1work.MarkRequestsSeenRequest.new,
    skilientworkv1work.MarkRequestsSeenResponse.new,
  );

  static const leaveVenture = connect.Spec(
    '/$name/LeaveVenture',
    connect.StreamType.unary,
    skilientworkv1work.LeaveVentureRequest.new,
    skilientworkv1work.LeaveVentureResponse.new,
  );

  static const removeVentureMember = connect.Spec(
    '/$name/RemoveVentureMember',
    connect.StreamType.unary,
    skilientworkv1work.RemoveVentureMemberRequest.new,
    skilientworkv1work.RemoveVentureMemberResponse.new,
  );

  static const setMemberRole = connect.Spec(
    '/$name/SetMemberRole',
    connect.StreamType.unary,
    skilientworkv1work.SetMemberRoleRequest.new,
    skilientworkv1work.SetMemberRoleResponse.new,
  );

  static const transferVentureOwnership = connect.Spec(
    '/$name/TransferVentureOwnership',
    connect.StreamType.unary,
    skilientworkv1work.TransferVentureOwnershipRequest.new,
    skilientworkv1work.TransferVentureOwnershipResponse.new,
  );

  static const saveVentureRole = connect.Spec(
    '/$name/SaveVentureRole',
    connect.StreamType.unary,
    skilientworkv1work.SaveVentureRoleRequest.new,
    skilientworkv1work.SaveVentureRoleResponse.new,
  );

  static const deleteVentureRole = connect.Spec(
    '/$name/DeleteVentureRole',
    connect.StreamType.unary,
    skilientworkv1work.DeleteVentureRoleRequest.new,
    skilientworkv1work.DeleteVentureRoleResponse.new,
  );

  static const setVentureQuestions = connect.Spec(
    '/$name/SetVentureQuestions',
    connect.StreamType.unary,
    skilientworkv1work.SetVentureQuestionsRequest.new,
    skilientworkv1work.SetVentureQuestionsResponse.new,
  );

  static const addVentureDeliverable = connect.Spec(
    '/$name/AddVentureDeliverable',
    connect.StreamType.unary,
    skilientworkv1work.AddVentureDeliverableRequest.new,
    skilientworkv1work.AddVentureDeliverableResponse.new,
  );

  static const removeVentureDeliverable = connect.Spec(
    '/$name/RemoveVentureDeliverable',
    connect.StreamType.unary,
    skilientworkv1work.RemoveVentureDeliverableRequest.new,
    skilientworkv1work.RemoveVentureDeliverableResponse.new,
  );

  static const followVenture = connect.Spec(
    '/$name/FollowVenture',
    connect.StreamType.unary,
    skilientworkv1work.FollowVentureRequest.new,
    skilientworkv1work.FollowVentureResponse.new,
  );

  /// PostVentureUpdate posts a member's update with up to 4 images.
  static const postVentureUpdate = connect.Spec(
    '/$name/PostVentureUpdate',
    connect.StreamType.unary,
    skilientworkv1work.PostVentureUpdateRequest.new,
    skilientworkv1work.PostVentureUpdateResponse.new,
  );

  static const deleteVentureUpdate = connect.Spec(
    '/$name/DeleteVentureUpdate',
    connect.StreamType.unary,
    skilientworkv1work.DeleteVentureUpdateRequest.new,
    skilientworkv1work.DeleteVentureUpdateResponse.new,
  );

  static const logContribution = connect.Spec(
    '/$name/LogContribution',
    connect.StreamType.unary,
    skilientworkv1work.LogContributionRequest.new,
    skilientworkv1work.LogContributionResponse.new,
  );

  /// CorrectContribution adds a correction of the author's own manual entry (within 24 hours).
  static const correctContribution = connect.Spec(
    '/$name/CorrectContribution',
    connect.StreamType.unary,
    skilientworkv1work.CorrectContributionRequest.new,
    skilientworkv1work.CorrectContributionResponse.new,
  );

  /// ConfirmContribution is a teammate's confirmation; it makes the entry peer-verified.
  static const confirmContribution = connect.Spec(
    '/$name/ConfirmContribution',
    connect.StreamType.unary,
    skilientworkv1work.ConfirmContributionRequest.new,
    skilientworkv1work.ConfirmContributionResponse.new,
  );

  /// Contributions lists a venture's log with each entry's current text and status.
  static const contributions = connect.Spec(
    '/$name/Contributions',
    connect.StreamType.unary,
    skilientworkv1work.ContributionsRequest.new,
    skilientworkv1work.ContributionsResponse.new,
  );

  static const verifiedContributors = connect.Spec(
    '/$name/VerifiedContributors',
    connect.StreamType.unary,
    skilientworkv1work.VerifiedContributorsRequest.new,
    skilientworkv1work.VerifiedContributorsResponse.new,
  );

  /// ContributionSummary counts a person's entries and verified entries per venture.
  static const contributionSummary = connect.Spec(
    '/$name/ContributionSummary',
    connect.StreamType.unary,
    skilientworkv1work.ContributionSummaryRequest.new,
    skilientworkv1work.ContributionSummaryResponse.new,
  );

  /// ConnectGithub binds the signed-in student to the GitHub account behind an OAuth code from the App's
  /// install-and-authorise flow (web's callback passes the code and installation id; 10 an hour), then starts
  /// the first sync. Statuses: linked | clash | other_account | failed.
  static const connectGithub = connect.Spec(
    '/$name/ConnectGithub',
    connect.StreamType.unary,
    skilientworkv1work.ConnectGithubRequest.new,
    skilientworkv1work.ConnectGithubResponse.new,
  );

  static const disconnectGithub = connect.Spec(
    '/$name/DisconnectGithub',
    connect.StreamType.unary,
    skilientworkv1work.DisconnectGithubRequest.new,
    skilientworkv1work.DisconnectGithubResponse.new,
  );

  /// RequestGithubResync starts a sync (5 an hour); false when not connected.
  static const requestGithubResync = connect.Spec(
    '/$name/RequestGithubResync',
    connect.StreamType.unary,
    skilientworkv1work.RequestGithubResyncRequest.new,
    skilientworkv1work.RequestGithubResyncResponse.new,
  );

  /// SetRepoExcluded keeps a shared repository out of (or back in) the evidence.
  static const setRepoExcluded = connect.Spec(
    '/$name/SetRepoExcluded',
    connect.StreamType.unary,
    skilientworkv1work.SetRepoExcludedRequest.new,
    skilientworkv1work.SetRepoExcludedResponse.new,
  );

  /// GithubOverview is the GitHub settings card: the account, the latest sync, the shared repositories.
  static const githubOverview = connect.Spec(
    '/$name/GithubOverview',
    connect.StreamType.unary,
    skilientworkv1work.GithubOverviewRequest.new,
    skilientworkv1work.GithubOverviewResponse.new,
  );

  /// OwnerRepos lists the reader's shared repositories a venture can link.
  static const ownerRepos = connect.Spec(
    '/$name/OwnerRepos',
    connect.StreamType.unary,
    skilientworkv1work.OwnerReposRequest.new,
    skilientworkv1work.OwnerReposResponse.new,
  );

  /// LinkVentureRepo links one of the owner's shared repositories to the venture (0 unlinks).
  static const linkVentureRepo = connect.Spec(
    '/$name/LinkVentureRepo',
    connect.StreamType.unary,
    skilientworkv1work.LinkVentureRepoRequest.new,
    skilientworkv1work.LinkVentureRepoResponse.new,
  );

  /// RecordGithubWebhook stores a delivery web verified (signature checked there), once, and queues it.
  static const recordGithubWebhook = connect.Spec(
    '/$name/RecordGithubWebhook',
    connect.StreamType.unary,
    skilientworkv1work.RecordGithubWebhookRequest.new,
    skilientworkv1work.RecordGithubWebhookResponse.new,
  );

  /// MySkills lists the reader's skills at L1 or above, with the held-commit count.
  static const mySkills = connect.Spec(
    '/$name/MySkills',
    connect.StreamType.unary,
    skilientworkv1work.MySkillsRequest.new,
    skilientworkv1work.MySkillsResponse.new,
  );

  /// SkillEvidence is the skill drawer: the reader's newest evidence for one skill and the proofs behind L2-L4.
  static const skillEvidence = connect.Spec(
    '/$name/SkillEvidence',
    connect.StreamType.unary,
    skilientworkv1work.SkillEvidenceRequest.new,
    skilientworkv1work.SkillEvidenceResponse.new,
  );

  /// SkillCatalogue lists the taxonomy (all live skills, or the ids asked).
  static const skillCatalogue = connect.Spec(
    '/$name/SkillCatalogue',
    connect.StreamType.unary,
    skilientworkv1work.SkillCatalogueRequest.new,
    skilientworkv1work.SkillCatalogueResponse.new,
  );

  /// SkillsOf lists other people's skills at L1 or above (profiles; people and market as callers).
  static const skillsOf = connect.Spec(
    '/$name/SkillsOf',
    connect.StreamType.unary,
    skilientworkv1work.SkillsOfRequest.new,
    skilientworkv1work.SkillsOfResponse.new,
  );

  /// Endorse a teammate for up to 5 skills per venture (20 a month), each optionally on one of their entries.
  static const endorse = connect.Spec(
    '/$name/Endorse',
    connect.StreamType.unary,
    skilientworkv1work.EndorseRequest.new,
    skilientworkv1work.EndorseResponse.new,
  );

  static const hideEndorsement = connect.Spec(
    '/$name/HideEndorsement',
    connect.StreamType.unary,
    skilientworkv1work.HideEndorsementRequest.new,
    skilientworkv1work.HideEndorsementResponse.new,
  );

  /// EndorseOptions is the endorse sheet on a venture's Team tab.
  static const endorseOptions = connect.Spec(
    '/$name/EndorseOptions',
    connect.StreamType.unary,
    skilientworkv1work.EndorseOptionsRequest.new,
    skilientworkv1work.EndorseOptionsResponse.new,
  );

  /// EndorsementsFor lists a profile's endorsements as the reader may see them.
  static const endorsementsFor = connect.Spec(
    '/$name/EndorsementsFor',
    connect.StreamType.unary,
    skilientworkv1work.EndorsementsForRequest.new,
    skilientworkv1work.EndorsementsForResponse.new,
  );

  static const submitCredential = connect.Spec(
    '/$name/SubmitCredential',
    connect.StreamType.unary,
    skilientworkv1work.SubmitCredentialRequest.new,
    skilientworkv1work.SubmitCredentialResponse.new,
  );

  static const deleteCredential = connect.Spec(
    '/$name/DeleteCredential',
    connect.StreamType.unary,
    skilientworkv1work.DeleteCredentialRequest.new,
    skilientworkv1work.DeleteCredentialResponse.new,
  );

  static const myCredentials = connect.Spec(
    '/$name/MyCredentials',
    connect.StreamType.unary,
    skilientworkv1work.MyCredentialsRequest.new,
    skilientworkv1work.MyCredentialsResponse.new,
  );

  static const credentialsFor = connect.Spec(
    '/$name/CredentialsFor',
    connect.StreamType.unary,
    skilientworkv1work.CredentialsForRequest.new,
    skilientworkv1work.CredentialsForResponse.new,
  );

  /// GithubLoginOf is the login shown on a profile, where the reader may see the full profile ("" otherwise).
  static const githubLoginOf = connect.Spec(
    '/$name/GithubLoginOf',
    connect.StreamType.unary,
    skilientworkv1work.GithubLoginOfRequest.new,
    skilientworkv1work.GithubLoginOfResponse.new,
  );

  /// ClaimedSkills lists the reader's own L0 skills (named, no points).
  static const claimedSkills = connect.Spec(
    '/$name/ClaimedSkills',
    connect.StreamType.unary,
    skilientworkv1work.ClaimedSkillsRequest.new,
    skilientworkv1work.ClaimedSkillsResponse.new,
  );

  /// SetClaimedSkills replaces the reader's own L0 claimed skills without affecting verified L1+ skills.
  static const setClaimedSkills = connect.Spec(
    '/$name/SetClaimedSkills',
    connect.StreamType.unary,
    skilientworkv1work.SetClaimedSkillsRequest.new,
    skilientworkv1work.SetClaimedSkillsResponse.new,
  );

  /// MyContributions lists the reader's own entries across their ventures, newest 50, with the ventures' titles.
  static const myContributions = connect.Spec(
    '/$name/MyContributions',
    connect.StreamType.unary,
    skilientworkv1work.MyContributionsRequest.new,
    skilientworkv1work.MyContributionsResponse.new,
  );

  /// EndorsementsGiven lists the endorsements the reader gave, newest 50.
  static const endorsementsGiven = connect.Spec(
    '/$name/EndorsementsGiven',
    connect.StreamType.unary,
    skilientworkv1work.EndorsementsGivenRequest.new,
    skilientworkv1work.EndorsementsGivenResponse.new,
  );

  /// OpsSkills lists the skill taxonomy with each skill's holders (/ops/config/skills; staff).
  static const opsSkills = connect.Spec(
    '/$name/OpsSkills',
    connect.StreamType.unary,
    skilientworkv1work.OpsSkillsRequest.new,
    skilientworkv1work.OpsSkillsResponse.new,
  );

  /// OpsEditSkill adds, renames, retires or restores a skill (trust reviewers, audited).
  static const opsEditSkill = connect.Spec(
    '/$name/OpsEditSkill',
    connect.StreamType.unary,
    skilientworkv1work.OpsEditSkillRequest.new,
    skilientworkv1work.OpsEditSkillResponse.new,
  );

  /// OpsRecomputeSkills recomputes one account's skill levels (trust reviewers, audited).
  static const opsRecomputeSkills = connect.Spec(
    '/$name/OpsRecomputeSkills',
    connect.StreamType.unary,
    skilientworkv1work.OpsRecomputeSkillsRequest.new,
    skilientworkv1work.OpsRecomputeSkillsResponse.new,
  );

  /// OpsGithubResync starts a GitHub sync for one account (trust reviewers, audited); the job id.
  static const opsGithubResync = connect.Spec(
    '/$name/OpsGithubResync',
    connect.StreamType.unary,
    skilientworkv1work.OpsGithubResyncRequest.new,
    skilientworkv1work.OpsGithubResyncResponse.new,
  );

  static const opsCredentialQueue = connect.Spec(
    '/$name/OpsCredentialQueue',
    connect.StreamType.unary,
    skilientworkv1work.OpsCredentialQueueRequest.new,
    skilientworkv1work.OpsCredentialQueueResponse.new,
  );

  static const opsCredentialCase = connect.Spec(
    '/$name/OpsCredentialCase',
    connect.StreamType.unary,
    skilientworkv1work.OpsCredentialCaseRequest.new,
    skilientworkv1work.OpsCredentialCaseResponse.new,
  );

  static const opsClaimCredential = connect.Spec(
    '/$name/OpsClaimCredential',
    connect.StreamType.unary,
    skilientworkv1work.OpsClaimCredentialRequest.new,
    skilientworkv1work.OpsClaimCredentialResponse.new,
  );

  static const opsReviewCredential = connect.Spec(
    '/$name/OpsReviewCredential',
    connect.StreamType.unary,
    skilientworkv1work.OpsReviewCredentialRequest.new,
    skilientworkv1work.OpsReviewCredentialResponse.new,
  );

  static const opsReviewFlagQueue = connect.Spec(
    '/$name/OpsReviewFlagQueue',
    connect.StreamType.unary,
    skilientworkv1work.OpsReviewFlagQueueRequest.new,
    skilientworkv1work.OpsReviewFlagQueueResponse.new,
  );

  static const opsReviewFlagCase = connect.Spec(
    '/$name/OpsReviewFlagCase',
    connect.StreamType.unary,
    skilientworkv1work.OpsReviewFlagCaseRequest.new,
    skilientworkv1work.OpsReviewFlagCaseResponse.new,
  );

  static const opsClaimReviewFlag = connect.Spec(
    '/$name/OpsClaimReviewFlag',
    connect.StreamType.unary,
    skilientworkv1work.OpsClaimReviewFlagRequest.new,
    skilientworkv1work.OpsClaimReviewFlagResponse.new,
  );

  static const opsResolveReviewFlag = connect.Spec(
    '/$name/OpsResolveReviewFlag',
    connect.StreamType.unary,
    skilientworkv1work.OpsResolveReviewFlagRequest.new,
    skilientworkv1work.OpsResolveReviewFlagResponse.new,
  );

  /// VentureCards is the venture block on content's invite and Shipped cards, as viewer_id sees it (content).
  static const ventureCards = connect.Spec(
    '/$name/VentureCards',
    connect.StreamType.unary,
    skilientworkv1work.VentureCardsRequest.new,
    skilientworkv1work.VentureCardsResponse.new,
  );

  /// VentureTitles names team chats (messaging) and venture Record entries (credentials).
  static const ventureTitles = connect.Spec(
    '/$name/VentureTitles',
    connect.StreamType.unary,
    skilientworkv1work.VentureTitlesRequest.new,
    skilientworkv1work.VentureTitlesResponse.new,
  );

  /// CvFacts is a student's verified work as the CV shows it (credentials): skills (L2 and above), projects,
  /// open-source pull requests, endorsements tied to evidence (endorsers as `$name:<id>` placeholders) and approved
  /// credentials, with the counts the CV's summary uses. One database trip.
  static const cvFacts = connect.Spec(
    '/$name/CvFacts',
    connect.StreamType.unary,
    skilientworkv1work.CvFactsRequest.new,
    skilientworkv1work.CvFactsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// NoticeFacts: the titles and catalogue names notify's notices snapshot (W9): ventures, skills and credentials
  /// (title, review reason). At most 200 of each.
  static const noticeFacts = connect.Spec(
    '/$name/NoticeFacts',
    connect.StreamType.unary,
    skilientworkv1work.NoticeFactsRequest.new,
    skilientworkv1work.NoticeFactsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  static const reportTargets = connect.Spec(
    '/$name/ReportTargets',
    connect.StreamType.unary,
    skilientworkv1work.ReportTargetsRequest.new,
    skilientworkv1work.ReportTargetsResponse.new,
  );

  /// AppealSubjects: decisions a user may appeal, with who decided and when (trust's appeals). One database trip.
  static const appealSubjects = connect.Spec(
    '/$name/AppealSubjects',
    connect.StreamType.unary,
    skilientworkv1work.AppealSubjectsRequest.new,
    skilientworkv1work.AppealSubjectsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// OpeningItems: a student's Openings items work owns (venture_roles, new_ventures, ideas). Market only.
  static const openingItems = connect.Spec(
    '/$name/OpeningItems',
    connect.StreamType.unary,
    skilientworkv1work.OpeningItemsRequest.new,
    skilientworkv1work.OpeningItemsResponse.new,
  );

  /// CreateIdea: any onboarded student posts a global project idea (up to 3/week).
  static const createIdea = connect.Spec(
    '/$name/CreateIdea',
    connect.StreamType.unary,
    skilientworkv1work.CreateIdeaRequest.new,
    skilientworkv1work.CreateIdeaResponse.new,
  );

  /// UpdateIdeaStatus: the author switches an idea between open and closed.
  static const updateIdeaStatus = connect.Spec(
    '/$name/UpdateIdeaStatus',
    connect.StreamType.unary,
    skilientworkv1work.UpdateIdeaStatusRequest.new,
    skilientworkv1work.UpdateIdeaStatusResponse.new,
  );

  /// ListIdeas: global list of project ideas across every university (top_week | top_all | new).
  static const listIdeas = connect.Spec(
    '/$name/ListIdeas',
    connect.StreamType.unary,
    skilientworkv1work.ListIdeasRequest.new,
    skilientworkv1work.ListIdeasResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// GetIdea: one idea with its comments (one level of replies) and ventures started from it.
  static const getIdea = connect.Spec(
    '/$name/GetIdea',
    connect.StreamType.unary,
    skilientworkv1work.GetIdeaRequest.new,
    skilientworkv1work.GetIdeaResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// VoteIdea: Reddit-style up (+1), down (-1), or clear (0) vote; never on own idea; never feeds rank or feed.
  static const voteIdea = connect.Spec(
    '/$name/VoteIdea',
    connect.StreamType.unary,
    skilientworkv1work.VoteIdeaRequest.new,
    skilientworkv1work.VoteIdeaResponse.new,
  );

  /// AddIdeaComment: post a question or 1-level reply on an idea.
  static const addIdeaComment = connect.Spec(
    '/$name/AddIdeaComment',
    connect.StreamType.unary,
    skilientworkv1work.AddIdeaCommentRequest.new,
    skilientworkv1work.AddIdeaCommentResponse.new,
  );

  /// DeleteIdeaComment: comment author or idea author deletes a comment.
  static const deleteIdeaComment = connect.Spec(
    '/$name/DeleteIdeaComment',
    connect.StreamType.unary,
    skilientworkv1work.DeleteIdeaCommentRequest.new,
    skilientworkv1work.DeleteIdeaCommentResponse.new,
  );
}
