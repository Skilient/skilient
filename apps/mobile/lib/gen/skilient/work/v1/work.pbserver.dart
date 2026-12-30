// This is a generated file - do not edit.
//
// Generated from skilient/work/v1/work.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'work.pb.dart' as $0;
import 'work.pbjson.dart';

export 'work.pb.dart';

abstract class WorkServiceBase extends $pb.GeneratedService {
  $async.Future<$0.CreateVentureResponse> createVenture(
      $pb.ServerContext ctx, $0.CreateVentureRequest request);
  $async.Future<$0.UpdateVentureResponse> updateVenture(
      $pb.ServerContext ctx, $0.UpdateVentureRequest request);
  $async.Future<$0.TransitionVentureResponse> transitionVenture(
      $pb.ServerContext ctx, $0.TransitionVentureRequest request);
  $async.Future<$0.GetVentureResponse> getVenture(
      $pb.ServerContext ctx, $0.GetVentureRequest request);
  $async.Future<$0.BrowseVenturesResponse> browseVentures(
      $pb.ServerContext ctx, $0.BrowseVenturesRequest request);
  $async.Future<$0.SearchVenturesResponse> searchVentures(
      $pb.ServerContext ctx, $0.SearchVenturesRequest request);
  $async.Future<$0.ProfileVenturesResponse> profileVentures(
      $pb.ServerContext ctx, $0.ProfileVenturesRequest request);
  $async.Future<$0.VentureUpdatesResponse> ventureUpdates(
      $pb.ServerContext ctx, $0.VentureUpdatesRequest request);
  $async.Future<$0.FollowedVentureUpdatesResponse> followedVentureUpdates(
      $pb.ServerContext ctx, $0.FollowedVentureUpdatesRequest request);
  $async.Future<$0.DeliverablesResponse> deliverables(
      $pb.ServerContext ctx, $0.DeliverablesRequest request);
  $async.Future<$0.OwnerInvitesResponse> ownerInvites(
      $pb.ServerContext ctx, $0.OwnerInvitesRequest request);
  $async.Future<$0.MyRequestsResponse> myRequests(
      $pb.ServerContext ctx, $0.MyRequestsRequest request);
  $async.Future<$0.ApplyToVentureResponse> applyToVenture(
      $pb.ServerContext ctx, $0.ApplyToVentureRequest request);
  $async.Future<$0.DecideApplicationResponse> decideApplication(
      $pb.ServerContext ctx, $0.DecideApplicationRequest request);
  $async.Future<$0.WithdrawApplicationResponse> withdrawApplication(
      $pb.ServerContext ctx, $0.WithdrawApplicationRequest request);
  $async.Future<$0.AddApplicationMessageResponse> addApplicationMessage(
      $pb.ServerContext ctx, $0.AddApplicationMessageRequest request);
  $async.Future<$0.InviteToVentureResponse> inviteToVenture(
      $pb.ServerContext ctx, $0.InviteToVentureRequest request);
  $async.Future<$0.RespondInviteResponse> respondInvite(
      $pb.ServerContext ctx, $0.RespondInviteRequest request);
  $async.Future<$0.RevokeInviteResponse> revokeInvite(
      $pb.ServerContext ctx, $0.RevokeInviteRequest request);
  $async.Future<$0.MarkRequestsSeenResponse> markRequestsSeen(
      $pb.ServerContext ctx, $0.MarkRequestsSeenRequest request);
  $async.Future<$0.LeaveVentureResponse> leaveVenture(
      $pb.ServerContext ctx, $0.LeaveVentureRequest request);
  $async.Future<$0.RemoveVentureMemberResponse> removeVentureMember(
      $pb.ServerContext ctx, $0.RemoveVentureMemberRequest request);
  $async.Future<$0.SetMemberRoleResponse> setMemberRole(
      $pb.ServerContext ctx, $0.SetMemberRoleRequest request);
  $async.Future<$0.TransferVentureOwnershipResponse> transferVentureOwnership(
      $pb.ServerContext ctx, $0.TransferVentureOwnershipRequest request);
  $async.Future<$0.SaveVentureRoleResponse> saveVentureRole(
      $pb.ServerContext ctx, $0.SaveVentureRoleRequest request);
  $async.Future<$0.DeleteVentureRoleResponse> deleteVentureRole(
      $pb.ServerContext ctx, $0.DeleteVentureRoleRequest request);
  $async.Future<$0.SetVentureQuestionsResponse> setVentureQuestions(
      $pb.ServerContext ctx, $0.SetVentureQuestionsRequest request);
  $async.Future<$0.AddVentureDeliverableResponse> addVentureDeliverable(
      $pb.ServerContext ctx, $0.AddVentureDeliverableRequest request);
  $async.Future<$0.RemoveVentureDeliverableResponse> removeVentureDeliverable(
      $pb.ServerContext ctx, $0.RemoveVentureDeliverableRequest request);
  $async.Future<$0.FollowVentureResponse> followVenture(
      $pb.ServerContext ctx, $0.FollowVentureRequest request);
  $async.Future<$0.PostVentureUpdateResponse> postVentureUpdate(
      $pb.ServerContext ctx, $0.PostVentureUpdateRequest request);
  $async.Future<$0.DeleteVentureUpdateResponse> deleteVentureUpdate(
      $pb.ServerContext ctx, $0.DeleteVentureUpdateRequest request);
  $async.Future<$0.LogContributionResponse> logContribution(
      $pb.ServerContext ctx, $0.LogContributionRequest request);
  $async.Future<$0.CorrectContributionResponse> correctContribution(
      $pb.ServerContext ctx, $0.CorrectContributionRequest request);
  $async.Future<$0.ConfirmContributionResponse> confirmContribution(
      $pb.ServerContext ctx, $0.ConfirmContributionRequest request);
  $async.Future<$0.ContributionsResponse> contributions(
      $pb.ServerContext ctx, $0.ContributionsRequest request);
  $async.Future<$0.VerifiedContributorsResponse> verifiedContributors(
      $pb.ServerContext ctx, $0.VerifiedContributorsRequest request);
  $async.Future<$0.ContributionSummaryResponse> contributionSummary(
      $pb.ServerContext ctx, $0.ContributionSummaryRequest request);
  $async.Future<$0.ConnectGithubResponse> connectGithub(
      $pb.ServerContext ctx, $0.ConnectGithubRequest request);
  $async.Future<$0.DisconnectGithubResponse> disconnectGithub(
      $pb.ServerContext ctx, $0.DisconnectGithubRequest request);
  $async.Future<$0.RequestGithubResyncResponse> requestGithubResync(
      $pb.ServerContext ctx, $0.RequestGithubResyncRequest request);
  $async.Future<$0.SetRepoExcludedResponse> setRepoExcluded(
      $pb.ServerContext ctx, $0.SetRepoExcludedRequest request);
  $async.Future<$0.GithubOverviewResponse> githubOverview(
      $pb.ServerContext ctx, $0.GithubOverviewRequest request);
  $async.Future<$0.OwnerReposResponse> ownerRepos(
      $pb.ServerContext ctx, $0.OwnerReposRequest request);
  $async.Future<$0.LinkVentureRepoResponse> linkVentureRepo(
      $pb.ServerContext ctx, $0.LinkVentureRepoRequest request);
  $async.Future<$0.RecordGithubWebhookResponse> recordGithubWebhook(
      $pb.ServerContext ctx, $0.RecordGithubWebhookRequest request);
  $async.Future<$0.MySkillsResponse> mySkills(
      $pb.ServerContext ctx, $0.MySkillsRequest request);
  $async.Future<$0.SkillEvidenceResponse> skillEvidence(
      $pb.ServerContext ctx, $0.SkillEvidenceRequest request);
  $async.Future<$0.SkillCatalogueResponse> skillCatalogue(
      $pb.ServerContext ctx, $0.SkillCatalogueRequest request);
  $async.Future<$0.SkillsOfResponse> skillsOf(
      $pb.ServerContext ctx, $0.SkillsOfRequest request);
  $async.Future<$0.EndorseResponse> endorse(
      $pb.ServerContext ctx, $0.EndorseRequest request);
  $async.Future<$0.HideEndorsementResponse> hideEndorsement(
      $pb.ServerContext ctx, $0.HideEndorsementRequest request);
  $async.Future<$0.EndorseOptionsResponse> endorseOptions(
      $pb.ServerContext ctx, $0.EndorseOptionsRequest request);
  $async.Future<$0.EndorsementsForResponse> endorsementsFor(
      $pb.ServerContext ctx, $0.EndorsementsForRequest request);
  $async.Future<$0.SubmitCredentialResponse> submitCredential(
      $pb.ServerContext ctx, $0.SubmitCredentialRequest request);
  $async.Future<$0.DeleteCredentialResponse> deleteCredential(
      $pb.ServerContext ctx, $0.DeleteCredentialRequest request);
  $async.Future<$0.MyCredentialsResponse> myCredentials(
      $pb.ServerContext ctx, $0.MyCredentialsRequest request);
  $async.Future<$0.CredentialsForResponse> credentialsFor(
      $pb.ServerContext ctx, $0.CredentialsForRequest request);
  $async.Future<$0.GithubLoginOfResponse> githubLoginOf(
      $pb.ServerContext ctx, $0.GithubLoginOfRequest request);
  $async.Future<$0.ClaimedSkillsResponse> claimedSkills(
      $pb.ServerContext ctx, $0.ClaimedSkillsRequest request);
  $async.Future<$0.SetClaimedSkillsResponse> setClaimedSkills(
      $pb.ServerContext ctx, $0.SetClaimedSkillsRequest request);
  $async.Future<$0.MyContributionsResponse> myContributions(
      $pb.ServerContext ctx, $0.MyContributionsRequest request);
  $async.Future<$0.EndorsementsGivenResponse> endorsementsGiven(
      $pb.ServerContext ctx, $0.EndorsementsGivenRequest request);
  $async.Future<$0.OpsSkillsResponse> opsSkills(
      $pb.ServerContext ctx, $0.OpsSkillsRequest request);
  $async.Future<$0.OpsEditSkillResponse> opsEditSkill(
      $pb.ServerContext ctx, $0.OpsEditSkillRequest request);
  $async.Future<$0.OpsRecomputeSkillsResponse> opsRecomputeSkills(
      $pb.ServerContext ctx, $0.OpsRecomputeSkillsRequest request);
  $async.Future<$0.OpsGithubResyncResponse> opsGithubResync(
      $pb.ServerContext ctx, $0.OpsGithubResyncRequest request);
  $async.Future<$0.OpsCredentialQueueResponse> opsCredentialQueue(
      $pb.ServerContext ctx, $0.OpsCredentialQueueRequest request);
  $async.Future<$0.OpsCredentialCaseResponse> opsCredentialCase(
      $pb.ServerContext ctx, $0.OpsCredentialCaseRequest request);
  $async.Future<$0.OpsClaimCredentialResponse> opsClaimCredential(
      $pb.ServerContext ctx, $0.OpsClaimCredentialRequest request);
  $async.Future<$0.OpsReviewCredentialResponse> opsReviewCredential(
      $pb.ServerContext ctx, $0.OpsReviewCredentialRequest request);
  $async.Future<$0.OpsReviewFlagQueueResponse> opsReviewFlagQueue(
      $pb.ServerContext ctx, $0.OpsReviewFlagQueueRequest request);
  $async.Future<$0.OpsReviewFlagCaseResponse> opsReviewFlagCase(
      $pb.ServerContext ctx, $0.OpsReviewFlagCaseRequest request);
  $async.Future<$0.OpsClaimReviewFlagResponse> opsClaimReviewFlag(
      $pb.ServerContext ctx, $0.OpsClaimReviewFlagRequest request);
  $async.Future<$0.OpsResolveReviewFlagResponse> opsResolveReviewFlag(
      $pb.ServerContext ctx, $0.OpsResolveReviewFlagRequest request);
  $async.Future<$0.VentureCardsResponse> ventureCards(
      $pb.ServerContext ctx, $0.VentureCardsRequest request);
  $async.Future<$0.VentureTitlesResponse> ventureTitles(
      $pb.ServerContext ctx, $0.VentureTitlesRequest request);
  $async.Future<$0.CvFactsResponse> cvFacts(
      $pb.ServerContext ctx, $0.CvFactsRequest request);
  $async.Future<$0.NoticeFactsResponse> noticeFacts(
      $pb.ServerContext ctx, $0.NoticeFactsRequest request);
  $async.Future<$0.ReportTargetsResponse> reportTargets(
      $pb.ServerContext ctx, $0.ReportTargetsRequest request);
  $async.Future<$0.AppealSubjectsResponse> appealSubjects(
      $pb.ServerContext ctx, $0.AppealSubjectsRequest request);
  $async.Future<$0.OpeningItemsResponse> openingItems(
      $pb.ServerContext ctx, $0.OpeningItemsRequest request);
  $async.Future<$0.CreateIdeaResponse> createIdea(
      $pb.ServerContext ctx, $0.CreateIdeaRequest request);
  $async.Future<$0.UpdateIdeaStatusResponse> updateIdeaStatus(
      $pb.ServerContext ctx, $0.UpdateIdeaStatusRequest request);
  $async.Future<$0.ListIdeasResponse> listIdeas(
      $pb.ServerContext ctx, $0.ListIdeasRequest request);
  $async.Future<$0.GetIdeaResponse> getIdea(
      $pb.ServerContext ctx, $0.GetIdeaRequest request);
  $async.Future<$0.VoteIdeaResponse> voteIdea(
      $pb.ServerContext ctx, $0.VoteIdeaRequest request);
  $async.Future<$0.AddIdeaCommentResponse> addIdeaComment(
      $pb.ServerContext ctx, $0.AddIdeaCommentRequest request);
  $async.Future<$0.DeleteIdeaCommentResponse> deleteIdeaComment(
      $pb.ServerContext ctx, $0.DeleteIdeaCommentRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'CreateVenture':
        return $0.CreateVentureRequest();
      case 'UpdateVenture':
        return $0.UpdateVentureRequest();
      case 'TransitionVenture':
        return $0.TransitionVentureRequest();
      case 'GetVenture':
        return $0.GetVentureRequest();
      case 'BrowseVentures':
        return $0.BrowseVenturesRequest();
      case 'SearchVentures':
        return $0.SearchVenturesRequest();
      case 'ProfileVentures':
        return $0.ProfileVenturesRequest();
      case 'VentureUpdates':
        return $0.VentureUpdatesRequest();
      case 'FollowedVentureUpdates':
        return $0.FollowedVentureUpdatesRequest();
      case 'Deliverables':
        return $0.DeliverablesRequest();
      case 'OwnerInvites':
        return $0.OwnerInvitesRequest();
      case 'MyRequests':
        return $0.MyRequestsRequest();
      case 'ApplyToVenture':
        return $0.ApplyToVentureRequest();
      case 'DecideApplication':
        return $0.DecideApplicationRequest();
      case 'WithdrawApplication':
        return $0.WithdrawApplicationRequest();
      case 'AddApplicationMessage':
        return $0.AddApplicationMessageRequest();
      case 'InviteToVenture':
        return $0.InviteToVentureRequest();
      case 'RespondInvite':
        return $0.RespondInviteRequest();
      case 'RevokeInvite':
        return $0.RevokeInviteRequest();
      case 'MarkRequestsSeen':
        return $0.MarkRequestsSeenRequest();
      case 'LeaveVenture':
        return $0.LeaveVentureRequest();
      case 'RemoveVentureMember':
        return $0.RemoveVentureMemberRequest();
      case 'SetMemberRole':
        return $0.SetMemberRoleRequest();
      case 'TransferVentureOwnership':
        return $0.TransferVentureOwnershipRequest();
      case 'SaveVentureRole':
        return $0.SaveVentureRoleRequest();
      case 'DeleteVentureRole':
        return $0.DeleteVentureRoleRequest();
      case 'SetVentureQuestions':
        return $0.SetVentureQuestionsRequest();
      case 'AddVentureDeliverable':
        return $0.AddVentureDeliverableRequest();
      case 'RemoveVentureDeliverable':
        return $0.RemoveVentureDeliverableRequest();
      case 'FollowVenture':
        return $0.FollowVentureRequest();
      case 'PostVentureUpdate':
        return $0.PostVentureUpdateRequest();
      case 'DeleteVentureUpdate':
        return $0.DeleteVentureUpdateRequest();
      case 'LogContribution':
        return $0.LogContributionRequest();
      case 'CorrectContribution':
        return $0.CorrectContributionRequest();
      case 'ConfirmContribution':
        return $0.ConfirmContributionRequest();
      case 'Contributions':
        return $0.ContributionsRequest();
      case 'VerifiedContributors':
        return $0.VerifiedContributorsRequest();
      case 'ContributionSummary':
        return $0.ContributionSummaryRequest();
      case 'ConnectGithub':
        return $0.ConnectGithubRequest();
      case 'DisconnectGithub':
        return $0.DisconnectGithubRequest();
      case 'RequestGithubResync':
        return $0.RequestGithubResyncRequest();
      case 'SetRepoExcluded':
        return $0.SetRepoExcludedRequest();
      case 'GithubOverview':
        return $0.GithubOverviewRequest();
      case 'OwnerRepos':
        return $0.OwnerReposRequest();
      case 'LinkVentureRepo':
        return $0.LinkVentureRepoRequest();
      case 'RecordGithubWebhook':
        return $0.RecordGithubWebhookRequest();
      case 'MySkills':
        return $0.MySkillsRequest();
      case 'SkillEvidence':
        return $0.SkillEvidenceRequest();
      case 'SkillCatalogue':
        return $0.SkillCatalogueRequest();
      case 'SkillsOf':
        return $0.SkillsOfRequest();
      case 'Endorse':
        return $0.EndorseRequest();
      case 'HideEndorsement':
        return $0.HideEndorsementRequest();
      case 'EndorseOptions':
        return $0.EndorseOptionsRequest();
      case 'EndorsementsFor':
        return $0.EndorsementsForRequest();
      case 'SubmitCredential':
        return $0.SubmitCredentialRequest();
      case 'DeleteCredential':
        return $0.DeleteCredentialRequest();
      case 'MyCredentials':
        return $0.MyCredentialsRequest();
      case 'CredentialsFor':
        return $0.CredentialsForRequest();
      case 'GithubLoginOf':
        return $0.GithubLoginOfRequest();
      case 'ClaimedSkills':
        return $0.ClaimedSkillsRequest();
      case 'SetClaimedSkills':
        return $0.SetClaimedSkillsRequest();
      case 'MyContributions':
        return $0.MyContributionsRequest();
      case 'EndorsementsGiven':
        return $0.EndorsementsGivenRequest();
      case 'OpsSkills':
        return $0.OpsSkillsRequest();
      case 'OpsEditSkill':
        return $0.OpsEditSkillRequest();
      case 'OpsRecomputeSkills':
        return $0.OpsRecomputeSkillsRequest();
      case 'OpsGithubResync':
        return $0.OpsGithubResyncRequest();
      case 'OpsCredentialQueue':
        return $0.OpsCredentialQueueRequest();
      case 'OpsCredentialCase':
        return $0.OpsCredentialCaseRequest();
      case 'OpsClaimCredential':
        return $0.OpsClaimCredentialRequest();
      case 'OpsReviewCredential':
        return $0.OpsReviewCredentialRequest();
      case 'OpsReviewFlagQueue':
        return $0.OpsReviewFlagQueueRequest();
      case 'OpsReviewFlagCase':
        return $0.OpsReviewFlagCaseRequest();
      case 'OpsClaimReviewFlag':
        return $0.OpsClaimReviewFlagRequest();
      case 'OpsResolveReviewFlag':
        return $0.OpsResolveReviewFlagRequest();
      case 'VentureCards':
        return $0.VentureCardsRequest();
      case 'VentureTitles':
        return $0.VentureTitlesRequest();
      case 'CvFacts':
        return $0.CvFactsRequest();
      case 'NoticeFacts':
        return $0.NoticeFactsRequest();
      case 'ReportTargets':
        return $0.ReportTargetsRequest();
      case 'AppealSubjects':
        return $0.AppealSubjectsRequest();
      case 'OpeningItems':
        return $0.OpeningItemsRequest();
      case 'CreateIdea':
        return $0.CreateIdeaRequest();
      case 'UpdateIdeaStatus':
        return $0.UpdateIdeaStatusRequest();
      case 'ListIdeas':
        return $0.ListIdeasRequest();
      case 'GetIdea':
        return $0.GetIdeaRequest();
      case 'VoteIdea':
        return $0.VoteIdeaRequest();
      case 'AddIdeaComment':
        return $0.AddIdeaCommentRequest();
      case 'DeleteIdeaComment':
        return $0.DeleteIdeaCommentRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'CreateVenture':
        return createVenture(ctx, request as $0.CreateVentureRequest);
      case 'UpdateVenture':
        return updateVenture(ctx, request as $0.UpdateVentureRequest);
      case 'TransitionVenture':
        return transitionVenture(ctx, request as $0.TransitionVentureRequest);
      case 'GetVenture':
        return getVenture(ctx, request as $0.GetVentureRequest);
      case 'BrowseVentures':
        return browseVentures(ctx, request as $0.BrowseVenturesRequest);
      case 'SearchVentures':
        return searchVentures(ctx, request as $0.SearchVenturesRequest);
      case 'ProfileVentures':
        return profileVentures(ctx, request as $0.ProfileVenturesRequest);
      case 'VentureUpdates':
        return ventureUpdates(ctx, request as $0.VentureUpdatesRequest);
      case 'FollowedVentureUpdates':
        return followedVentureUpdates(
            ctx, request as $0.FollowedVentureUpdatesRequest);
      case 'Deliverables':
        return deliverables(ctx, request as $0.DeliverablesRequest);
      case 'OwnerInvites':
        return ownerInvites(ctx, request as $0.OwnerInvitesRequest);
      case 'MyRequests':
        return myRequests(ctx, request as $0.MyRequestsRequest);
      case 'ApplyToVenture':
        return applyToVenture(ctx, request as $0.ApplyToVentureRequest);
      case 'DecideApplication':
        return decideApplication(ctx, request as $0.DecideApplicationRequest);
      case 'WithdrawApplication':
        return withdrawApplication(
            ctx, request as $0.WithdrawApplicationRequest);
      case 'AddApplicationMessage':
        return addApplicationMessage(
            ctx, request as $0.AddApplicationMessageRequest);
      case 'InviteToVenture':
        return inviteToVenture(ctx, request as $0.InviteToVentureRequest);
      case 'RespondInvite':
        return respondInvite(ctx, request as $0.RespondInviteRequest);
      case 'RevokeInvite':
        return revokeInvite(ctx, request as $0.RevokeInviteRequest);
      case 'MarkRequestsSeen':
        return markRequestsSeen(ctx, request as $0.MarkRequestsSeenRequest);
      case 'LeaveVenture':
        return leaveVenture(ctx, request as $0.LeaveVentureRequest);
      case 'RemoveVentureMember':
        return removeVentureMember(
            ctx, request as $0.RemoveVentureMemberRequest);
      case 'SetMemberRole':
        return setMemberRole(ctx, request as $0.SetMemberRoleRequest);
      case 'TransferVentureOwnership':
        return transferVentureOwnership(
            ctx, request as $0.TransferVentureOwnershipRequest);
      case 'SaveVentureRole':
        return saveVentureRole(ctx, request as $0.SaveVentureRoleRequest);
      case 'DeleteVentureRole':
        return deleteVentureRole(ctx, request as $0.DeleteVentureRoleRequest);
      case 'SetVentureQuestions':
        return setVentureQuestions(
            ctx, request as $0.SetVentureQuestionsRequest);
      case 'AddVentureDeliverable':
        return addVentureDeliverable(
            ctx, request as $0.AddVentureDeliverableRequest);
      case 'RemoveVentureDeliverable':
        return removeVentureDeliverable(
            ctx, request as $0.RemoveVentureDeliverableRequest);
      case 'FollowVenture':
        return followVenture(ctx, request as $0.FollowVentureRequest);
      case 'PostVentureUpdate':
        return postVentureUpdate(ctx, request as $0.PostVentureUpdateRequest);
      case 'DeleteVentureUpdate':
        return deleteVentureUpdate(
            ctx, request as $0.DeleteVentureUpdateRequest);
      case 'LogContribution':
        return logContribution(ctx, request as $0.LogContributionRequest);
      case 'CorrectContribution':
        return correctContribution(
            ctx, request as $0.CorrectContributionRequest);
      case 'ConfirmContribution':
        return confirmContribution(
            ctx, request as $0.ConfirmContributionRequest);
      case 'Contributions':
        return contributions(ctx, request as $0.ContributionsRequest);
      case 'VerifiedContributors':
        return verifiedContributors(
            ctx, request as $0.VerifiedContributorsRequest);
      case 'ContributionSummary':
        return contributionSummary(
            ctx, request as $0.ContributionSummaryRequest);
      case 'ConnectGithub':
        return connectGithub(ctx, request as $0.ConnectGithubRequest);
      case 'DisconnectGithub':
        return disconnectGithub(ctx, request as $0.DisconnectGithubRequest);
      case 'RequestGithubResync':
        return requestGithubResync(
            ctx, request as $0.RequestGithubResyncRequest);
      case 'SetRepoExcluded':
        return setRepoExcluded(ctx, request as $0.SetRepoExcludedRequest);
      case 'GithubOverview':
        return githubOverview(ctx, request as $0.GithubOverviewRequest);
      case 'OwnerRepos':
        return ownerRepos(ctx, request as $0.OwnerReposRequest);
      case 'LinkVentureRepo':
        return linkVentureRepo(ctx, request as $0.LinkVentureRepoRequest);
      case 'RecordGithubWebhook':
        return recordGithubWebhook(
            ctx, request as $0.RecordGithubWebhookRequest);
      case 'MySkills':
        return mySkills(ctx, request as $0.MySkillsRequest);
      case 'SkillEvidence':
        return skillEvidence(ctx, request as $0.SkillEvidenceRequest);
      case 'SkillCatalogue':
        return skillCatalogue(ctx, request as $0.SkillCatalogueRequest);
      case 'SkillsOf':
        return skillsOf(ctx, request as $0.SkillsOfRequest);
      case 'Endorse':
        return endorse(ctx, request as $0.EndorseRequest);
      case 'HideEndorsement':
        return hideEndorsement(ctx, request as $0.HideEndorsementRequest);
      case 'EndorseOptions':
        return endorseOptions(ctx, request as $0.EndorseOptionsRequest);
      case 'EndorsementsFor':
        return endorsementsFor(ctx, request as $0.EndorsementsForRequest);
      case 'SubmitCredential':
        return submitCredential(ctx, request as $0.SubmitCredentialRequest);
      case 'DeleteCredential':
        return deleteCredential(ctx, request as $0.DeleteCredentialRequest);
      case 'MyCredentials':
        return myCredentials(ctx, request as $0.MyCredentialsRequest);
      case 'CredentialsFor':
        return credentialsFor(ctx, request as $0.CredentialsForRequest);
      case 'GithubLoginOf':
        return githubLoginOf(ctx, request as $0.GithubLoginOfRequest);
      case 'ClaimedSkills':
        return claimedSkills(ctx, request as $0.ClaimedSkillsRequest);
      case 'SetClaimedSkills':
        return setClaimedSkills(ctx, request as $0.SetClaimedSkillsRequest);
      case 'MyContributions':
        return myContributions(ctx, request as $0.MyContributionsRequest);
      case 'EndorsementsGiven':
        return endorsementsGiven(ctx, request as $0.EndorsementsGivenRequest);
      case 'OpsSkills':
        return opsSkills(ctx, request as $0.OpsSkillsRequest);
      case 'OpsEditSkill':
        return opsEditSkill(ctx, request as $0.OpsEditSkillRequest);
      case 'OpsRecomputeSkills':
        return opsRecomputeSkills(ctx, request as $0.OpsRecomputeSkillsRequest);
      case 'OpsGithubResync':
        return opsGithubResync(ctx, request as $0.OpsGithubResyncRequest);
      case 'OpsCredentialQueue':
        return opsCredentialQueue(ctx, request as $0.OpsCredentialQueueRequest);
      case 'OpsCredentialCase':
        return opsCredentialCase(ctx, request as $0.OpsCredentialCaseRequest);
      case 'OpsClaimCredential':
        return opsClaimCredential(ctx, request as $0.OpsClaimCredentialRequest);
      case 'OpsReviewCredential':
        return opsReviewCredential(
            ctx, request as $0.OpsReviewCredentialRequest);
      case 'OpsReviewFlagQueue':
        return opsReviewFlagQueue(ctx, request as $0.OpsReviewFlagQueueRequest);
      case 'OpsReviewFlagCase':
        return opsReviewFlagCase(ctx, request as $0.OpsReviewFlagCaseRequest);
      case 'OpsClaimReviewFlag':
        return opsClaimReviewFlag(ctx, request as $0.OpsClaimReviewFlagRequest);
      case 'OpsResolveReviewFlag':
        return opsResolveReviewFlag(
            ctx, request as $0.OpsResolveReviewFlagRequest);
      case 'VentureCards':
        return ventureCards(ctx, request as $0.VentureCardsRequest);
      case 'VentureTitles':
        return ventureTitles(ctx, request as $0.VentureTitlesRequest);
      case 'CvFacts':
        return cvFacts(ctx, request as $0.CvFactsRequest);
      case 'NoticeFacts':
        return noticeFacts(ctx, request as $0.NoticeFactsRequest);
      case 'ReportTargets':
        return reportTargets(ctx, request as $0.ReportTargetsRequest);
      case 'AppealSubjects':
        return appealSubjects(ctx, request as $0.AppealSubjectsRequest);
      case 'OpeningItems':
        return openingItems(ctx, request as $0.OpeningItemsRequest);
      case 'CreateIdea':
        return createIdea(ctx, request as $0.CreateIdeaRequest);
      case 'UpdateIdeaStatus':
        return updateIdeaStatus(ctx, request as $0.UpdateIdeaStatusRequest);
      case 'ListIdeas':
        return listIdeas(ctx, request as $0.ListIdeasRequest);
      case 'GetIdea':
        return getIdea(ctx, request as $0.GetIdeaRequest);
      case 'VoteIdea':
        return voteIdea(ctx, request as $0.VoteIdeaRequest);
      case 'AddIdeaComment':
        return addIdeaComment(ctx, request as $0.AddIdeaCommentRequest);
      case 'DeleteIdeaComment':
        return deleteIdeaComment(ctx, request as $0.DeleteIdeaCommentRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => WorkServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => WorkServiceBase$messageJson;
}
