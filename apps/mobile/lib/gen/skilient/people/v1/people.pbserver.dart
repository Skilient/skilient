// This is a generated file - do not edit.
//
// Generated from skilient/people/v1/people.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'people.pb.dart' as $0;
import 'people.pbjson.dart';

export 'people.pb.dart';

abstract class PeopleServiceBase extends $pb.GeneratedService {
  $async.Future<$0.GetShellResponse> getShell(
      $pb.ServerContext ctx, $0.GetShellRequest request);
  $async.Future<$0.TodoCountsResponse> todoCounts(
      $pb.ServerContext ctx, $0.TodoCountsRequest request);
  $async.Future<$0.NextBestActionResponse> nextBestAction(
      $pb.ServerContext ctx, $0.NextBestActionRequest request);
  $async.Future<$0.GettingStartedResponse> gettingStarted(
      $pb.ServerContext ctx, $0.GettingStartedRequest request);
  $async.Future<$0.LearnStateResponse> learnState(
      $pb.ServerContext ctx, $0.LearnStateRequest request);
  $async.Future<$0.GetMyProfileResponse> getMyProfile(
      $pb.ServerContext ctx, $0.GetMyProfileRequest request);
  $async.Future<$0.GetProfileResponse> getProfile(
      $pb.ServerContext ctx, $0.GetProfileRequest request);
  $async.Future<$0.ProfileCardsResponse> profileCards(
      $pb.ServerContext ctx, $0.ProfileCardsRequest request);
  $async.Future<$0.ResolveUsernamesResponse> resolveUsernames(
      $pb.ServerContext ctx, $0.ResolveUsernamesRequest request);
  $async.Future<$0.FilterByNameResponse> filterByName(
      $pb.ServerContext ctx, $0.FilterByNameRequest request);
  $async.Future<$0.StudentsByNameResponse> studentsByName(
      $pb.ServerContext ctx, $0.StudentsByNameRequest request);
  $async.Future<$0.RelationsResponse> relations(
      $pb.ServerContext ctx, $0.RelationsRequest request);
  $async.Future<$0.UsernameAvailableResponse> usernameAvailable(
      $pb.ServerContext ctx, $0.UsernameAvailableRequest request);
  $async.Future<$0.UpdateProfileResponse> updateProfile(
      $pb.ServerContext ctx, $0.UpdateProfileRequest request);
  $async.Future<$0.SetProfileImageResponse> setProfileImage(
      $pb.ServerContext ctx, $0.SetProfileImageRequest request);
  $async.Future<$0.SetReadReceiptsResponse> setReadReceipts(
      $pb.ServerContext ctx, $0.SetReadReceiptsRequest request);
  $async.Future<$0.SetChatPrefsResponse> setChatPrefs(
      $pb.ServerContext ctx, $0.SetChatPrefsRequest request);
  $async.Future<$0.SetLeaderboardOptOutResponse> setLeaderboardOptOut(
      $pb.ServerContext ctx, $0.SetLeaderboardOptOutRequest request);
  $async.Future<$0.GetOnboardingResponse> getOnboarding(
      $pb.ServerContext ctx, $0.GetOnboardingRequest request);
  $async.Future<$0.DepartmentOptionsResponse> departmentOptions(
      $pb.ServerContext ctx, $0.DepartmentOptionsRequest request);
  $async.Future<$0.ClassmatesResponse> classmates(
      $pb.ServerContext ctx, $0.ClassmatesRequest request);
  $async.Future<$0.SetMyUniversityResponse> setMyUniversity(
      $pb.ServerContext ctx, $0.SetMyUniversityRequest request);
  $async.Future<$0.SaveUniversityStepResponse> saveUniversityStep(
      $pb.ServerContext ctx, $0.SaveUniversityStepRequest request);
  $async.Future<$0.SaveProfileStepResponse> saveProfileStep(
      $pb.ServerContext ctx, $0.SaveProfileStepRequest request);
  $async.Future<$0.SaveGithubStepResponse> saveGithubStep(
      $pb.ServerContext ctx, $0.SaveGithubStepRequest request);
  $async.Future<$0.SaveSkillsStepResponse> saveSkillsStep(
      $pb.ServerContext ctx, $0.SaveSkillsStepRequest request);
  $async.Future<$0.SaveLookingForStepResponse> saveLookingForStep(
      $pb.ServerContext ctx, $0.SaveLookingForStepRequest request);
  $async.Future<$0.CompleteOnboardingResponse> completeOnboarding(
      $pb.ServerContext ctx, $0.CompleteOnboardingRequest request);
  $async.Future<$0.ListFriendsResponse> listFriends(
      $pb.ServerContext ctx, $0.ListFriendsRequest request);
  $async.Future<$0.ListFriendRequestsResponse> listFriendRequests(
      $pb.ServerContext ctx, $0.ListFriendRequestsRequest request);
  $async.Future<$0.ListBlocksResponse> listBlocks(
      $pb.ServerContext ctx, $0.ListBlocksRequest request);
  $async.Future<$0.ListMutesResponse> listMutes(
      $pb.ServerContext ctx, $0.ListMutesRequest request);
  $async.Future<$0.FriendshipStateResponse> friendshipState(
      $pb.ServerContext ctx, $0.FriendshipStateRequest request);
  $async.Future<$0.PendingFriendRequestCountResponse> pendingFriendRequestCount(
      $pb.ServerContext ctx, $0.PendingFriendRequestCountRequest request);
  $async.Future<$0.SendFriendRequestResponse> sendFriendRequest(
      $pb.ServerContext ctx, $0.SendFriendRequestRequest request);
  $async.Future<$0.RespondFriendRequestResponse> respondFriendRequest(
      $pb.ServerContext ctx, $0.RespondFriendRequestRequest request);
  $async.Future<$0.CancelFriendRequestResponse> cancelFriendRequest(
      $pb.ServerContext ctx, $0.CancelFriendRequestRequest request);
  $async.Future<$0.MarkFriendRequestsSeenResponse> markFriendRequestsSeen(
      $pb.ServerContext ctx, $0.MarkFriendRequestsSeenRequest request);
  $async.Future<$0.UnfriendResponse> unfriend(
      $pb.ServerContext ctx, $0.UnfriendRequest request);
  $async.Future<$0.BlockUserResponse> blockUser(
      $pb.ServerContext ctx, $0.BlockUserRequest request);
  $async.Future<$0.UnblockUserResponse> unblockUser(
      $pb.ServerContext ctx, $0.UnblockUserRequest request);
  $async.Future<$0.MuteUserResponse> muteUser(
      $pb.ServerContext ctx, $0.MuteUserRequest request);
  $async.Future<$0.SearchPeopleResponse> searchPeople(
      $pb.ServerContext ctx, $0.SearchPeopleRequest request);
  $async.Future<$0.PeopleYouMayKnowResponse> peopleYouMayKnow(
      $pb.ServerContext ctx, $0.PeopleYouMayKnowRequest request);
  $async.Future<$0.DismissSuggestionResponse> dismissSuggestion(
      $pb.ServerContext ctx, $0.DismissSuggestionRequest request);
  $async.Future<$0.SetUiStateResponse> setUiState(
      $pb.ServerContext ctx, $0.SetUiStateRequest request);
  $async.Future<$0.SaveTourResponse> saveTour(
      $pb.ServerContext ctx, $0.SaveTourRequest request);
  $async.Future<$0.RestartTourResponse> restartTour(
      $pb.ServerContext ctx, $0.RestartTourRequest request);
  $async.Future<$0.SeeTipResponse> seeTip(
      $pb.ServerContext ctx, $0.SeeTipRequest request);
  $async.Future<$0.ListUniversitiesResponse> listUniversities(
      $pb.ServerContext ctx, $0.ListUniversitiesRequest request);
  $async.Future<$0.DomainDirectoryResponse> domainDirectory(
      $pb.ServerContext ctx, $0.DomainDirectoryRequest request);
  $async.Future<$0.RequestUniversityResponse> requestUniversity(
      $pb.ServerContext ctx, $0.RequestUniversityRequest request);
  $async.Future<$0.ConfirmUniversityRequestResponse> confirmUniversityRequest(
      $pb.ServerContext ctx, $0.ConfirmUniversityRequestRequest request);
  $async.Future<$0.UnsubscribeUniversityRequestResponse>
      unsubscribeUniversityRequest($pb.ServerContext ctx,
          $0.UnsubscribeUniversityRequestRequest request);
  $async.Future<$0.OpsUniversityRequestsResponse> opsUniversityRequests(
      $pb.ServerContext ctx, $0.OpsUniversityRequestsRequest request);
  $async.Future<$0.OpsBatchesResponse> opsBatches(
      $pb.ServerContext ctx, $0.OpsBatchesRequest request);
  $async.Future<$0.OpsSetUniversityLiveResponse> opsSetUniversityLive(
      $pb.ServerContext ctx, $0.OpsSetUniversityLiveRequest request);
  $async.Future<$0.OpsOpenAllUniversitiesResponse> opsOpenAllUniversities(
      $pb.ServerContext ctx, $0.OpsOpenAllUniversitiesRequest request);
  $async.Future<$0.OpsAddUniDomainResponse> opsAddUniDomain(
      $pb.ServerContext ctx, $0.OpsAddUniDomainRequest request);
  $async.Future<$0.OpsSetFinalYearBatchResponse> opsSetFinalYearBatch(
      $pb.ServerContext ctx, $0.OpsSetFinalYearBatchRequest request);
  $async.Future<$0.SaveDepartmentResponse> saveDepartment(
      $pb.ServerContext ctx, $0.SaveDepartmentRequest request);
  $async.Future<$0.DeleteDepartmentResponse> deleteDepartment(
      $pb.ServerContext ctx, $0.DeleteDepartmentRequest request);
  $async.Future<$0.SaveProgrammeResponse> saveProgramme(
      $pb.ServerContext ctx, $0.SaveProgrammeRequest request);
  $async.Future<$0.DeleteProgrammeResponse> deleteProgramme(
      $pb.ServerContext ctx, $0.DeleteProgrammeRequest request);
  $async.Future<$0.ClaimLaunchRecipientsResponse> claimLaunchRecipients(
      $pb.ServerContext ctx, $0.ClaimLaunchRecipientsRequest request);
  $async.Future<$0.ReportTargetsResponse> reportTargets(
      $pb.ServerContext ctx, $0.ReportTargetsRequest request);
  $async.Future<$0.UniversityFactsResponse> universityFacts(
      $pb.ServerContext ctx, $0.UniversityFactsRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetShell':
        return $0.GetShellRequest();
      case 'TodoCounts':
        return $0.TodoCountsRequest();
      case 'NextBestAction':
        return $0.NextBestActionRequest();
      case 'GettingStarted':
        return $0.GettingStartedRequest();
      case 'LearnState':
        return $0.LearnStateRequest();
      case 'GetMyProfile':
        return $0.GetMyProfileRequest();
      case 'GetProfile':
        return $0.GetProfileRequest();
      case 'ProfileCards':
        return $0.ProfileCardsRequest();
      case 'ResolveUsernames':
        return $0.ResolveUsernamesRequest();
      case 'FilterByName':
        return $0.FilterByNameRequest();
      case 'StudentsByName':
        return $0.StudentsByNameRequest();
      case 'Relations':
        return $0.RelationsRequest();
      case 'UsernameAvailable':
        return $0.UsernameAvailableRequest();
      case 'UpdateProfile':
        return $0.UpdateProfileRequest();
      case 'SetProfileImage':
        return $0.SetProfileImageRequest();
      case 'SetReadReceipts':
        return $0.SetReadReceiptsRequest();
      case 'SetChatPrefs':
        return $0.SetChatPrefsRequest();
      case 'SetLeaderboardOptOut':
        return $0.SetLeaderboardOptOutRequest();
      case 'GetOnboarding':
        return $0.GetOnboardingRequest();
      case 'DepartmentOptions':
        return $0.DepartmentOptionsRequest();
      case 'Classmates':
        return $0.ClassmatesRequest();
      case 'SetMyUniversity':
        return $0.SetMyUniversityRequest();
      case 'SaveUniversityStep':
        return $0.SaveUniversityStepRequest();
      case 'SaveProfileStep':
        return $0.SaveProfileStepRequest();
      case 'SaveGithubStep':
        return $0.SaveGithubStepRequest();
      case 'SaveSkillsStep':
        return $0.SaveSkillsStepRequest();
      case 'SaveLookingForStep':
        return $0.SaveLookingForStepRequest();
      case 'CompleteOnboarding':
        return $0.CompleteOnboardingRequest();
      case 'ListFriends':
        return $0.ListFriendsRequest();
      case 'ListFriendRequests':
        return $0.ListFriendRequestsRequest();
      case 'ListBlocks':
        return $0.ListBlocksRequest();
      case 'ListMutes':
        return $0.ListMutesRequest();
      case 'FriendshipState':
        return $0.FriendshipStateRequest();
      case 'PendingFriendRequestCount':
        return $0.PendingFriendRequestCountRequest();
      case 'SendFriendRequest':
        return $0.SendFriendRequestRequest();
      case 'RespondFriendRequest':
        return $0.RespondFriendRequestRequest();
      case 'CancelFriendRequest':
        return $0.CancelFriendRequestRequest();
      case 'MarkFriendRequestsSeen':
        return $0.MarkFriendRequestsSeenRequest();
      case 'Unfriend':
        return $0.UnfriendRequest();
      case 'BlockUser':
        return $0.BlockUserRequest();
      case 'UnblockUser':
        return $0.UnblockUserRequest();
      case 'MuteUser':
        return $0.MuteUserRequest();
      case 'SearchPeople':
        return $0.SearchPeopleRequest();
      case 'PeopleYouMayKnow':
        return $0.PeopleYouMayKnowRequest();
      case 'DismissSuggestion':
        return $0.DismissSuggestionRequest();
      case 'SetUiState':
        return $0.SetUiStateRequest();
      case 'SaveTour':
        return $0.SaveTourRequest();
      case 'RestartTour':
        return $0.RestartTourRequest();
      case 'SeeTip':
        return $0.SeeTipRequest();
      case 'ListUniversities':
        return $0.ListUniversitiesRequest();
      case 'DomainDirectory':
        return $0.DomainDirectoryRequest();
      case 'RequestUniversity':
        return $0.RequestUniversityRequest();
      case 'ConfirmUniversityRequest':
        return $0.ConfirmUniversityRequestRequest();
      case 'UnsubscribeUniversityRequest':
        return $0.UnsubscribeUniversityRequestRequest();
      case 'OpsUniversityRequests':
        return $0.OpsUniversityRequestsRequest();
      case 'OpsBatches':
        return $0.OpsBatchesRequest();
      case 'OpsSetUniversityLive':
        return $0.OpsSetUniversityLiveRequest();
      case 'OpsOpenAllUniversities':
        return $0.OpsOpenAllUniversitiesRequest();
      case 'OpsAddUniDomain':
        return $0.OpsAddUniDomainRequest();
      case 'OpsSetFinalYearBatch':
        return $0.OpsSetFinalYearBatchRequest();
      case 'SaveDepartment':
        return $0.SaveDepartmentRequest();
      case 'DeleteDepartment':
        return $0.DeleteDepartmentRequest();
      case 'SaveProgramme':
        return $0.SaveProgrammeRequest();
      case 'DeleteProgramme':
        return $0.DeleteProgrammeRequest();
      case 'ClaimLaunchRecipients':
        return $0.ClaimLaunchRecipientsRequest();
      case 'ReportTargets':
        return $0.ReportTargetsRequest();
      case 'UniversityFacts':
        return $0.UniversityFactsRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetShell':
        return getShell(ctx, request as $0.GetShellRequest);
      case 'TodoCounts':
        return todoCounts(ctx, request as $0.TodoCountsRequest);
      case 'NextBestAction':
        return nextBestAction(ctx, request as $0.NextBestActionRequest);
      case 'GettingStarted':
        return gettingStarted(ctx, request as $0.GettingStartedRequest);
      case 'LearnState':
        return learnState(ctx, request as $0.LearnStateRequest);
      case 'GetMyProfile':
        return getMyProfile(ctx, request as $0.GetMyProfileRequest);
      case 'GetProfile':
        return getProfile(ctx, request as $0.GetProfileRequest);
      case 'ProfileCards':
        return profileCards(ctx, request as $0.ProfileCardsRequest);
      case 'ResolveUsernames':
        return resolveUsernames(ctx, request as $0.ResolveUsernamesRequest);
      case 'FilterByName':
        return filterByName(ctx, request as $0.FilterByNameRequest);
      case 'StudentsByName':
        return studentsByName(ctx, request as $0.StudentsByNameRequest);
      case 'Relations':
        return relations(ctx, request as $0.RelationsRequest);
      case 'UsernameAvailable':
        return usernameAvailable(ctx, request as $0.UsernameAvailableRequest);
      case 'UpdateProfile':
        return updateProfile(ctx, request as $0.UpdateProfileRequest);
      case 'SetProfileImage':
        return setProfileImage(ctx, request as $0.SetProfileImageRequest);
      case 'SetReadReceipts':
        return setReadReceipts(ctx, request as $0.SetReadReceiptsRequest);
      case 'SetChatPrefs':
        return setChatPrefs(ctx, request as $0.SetChatPrefsRequest);
      case 'SetLeaderboardOptOut':
        return setLeaderboardOptOut(
            ctx, request as $0.SetLeaderboardOptOutRequest);
      case 'GetOnboarding':
        return getOnboarding(ctx, request as $0.GetOnboardingRequest);
      case 'DepartmentOptions':
        return departmentOptions(ctx, request as $0.DepartmentOptionsRequest);
      case 'Classmates':
        return classmates(ctx, request as $0.ClassmatesRequest);
      case 'SetMyUniversity':
        return setMyUniversity(ctx, request as $0.SetMyUniversityRequest);
      case 'SaveUniversityStep':
        return saveUniversityStep(ctx, request as $0.SaveUniversityStepRequest);
      case 'SaveProfileStep':
        return saveProfileStep(ctx, request as $0.SaveProfileStepRequest);
      case 'SaveGithubStep':
        return saveGithubStep(ctx, request as $0.SaveGithubStepRequest);
      case 'SaveSkillsStep':
        return saveSkillsStep(ctx, request as $0.SaveSkillsStepRequest);
      case 'SaveLookingForStep':
        return saveLookingForStep(ctx, request as $0.SaveLookingForStepRequest);
      case 'CompleteOnboarding':
        return completeOnboarding(ctx, request as $0.CompleteOnboardingRequest);
      case 'ListFriends':
        return listFriends(ctx, request as $0.ListFriendsRequest);
      case 'ListFriendRequests':
        return listFriendRequests(ctx, request as $0.ListFriendRequestsRequest);
      case 'ListBlocks':
        return listBlocks(ctx, request as $0.ListBlocksRequest);
      case 'ListMutes':
        return listMutes(ctx, request as $0.ListMutesRequest);
      case 'FriendshipState':
        return friendshipState(ctx, request as $0.FriendshipStateRequest);
      case 'PendingFriendRequestCount':
        return pendingFriendRequestCount(
            ctx, request as $0.PendingFriendRequestCountRequest);
      case 'SendFriendRequest':
        return sendFriendRequest(ctx, request as $0.SendFriendRequestRequest);
      case 'RespondFriendRequest':
        return respondFriendRequest(
            ctx, request as $0.RespondFriendRequestRequest);
      case 'CancelFriendRequest':
        return cancelFriendRequest(
            ctx, request as $0.CancelFriendRequestRequest);
      case 'MarkFriendRequestsSeen':
        return markFriendRequestsSeen(
            ctx, request as $0.MarkFriendRequestsSeenRequest);
      case 'Unfriend':
        return unfriend(ctx, request as $0.UnfriendRequest);
      case 'BlockUser':
        return blockUser(ctx, request as $0.BlockUserRequest);
      case 'UnblockUser':
        return unblockUser(ctx, request as $0.UnblockUserRequest);
      case 'MuteUser':
        return muteUser(ctx, request as $0.MuteUserRequest);
      case 'SearchPeople':
        return searchPeople(ctx, request as $0.SearchPeopleRequest);
      case 'PeopleYouMayKnow':
        return peopleYouMayKnow(ctx, request as $0.PeopleYouMayKnowRequest);
      case 'DismissSuggestion':
        return dismissSuggestion(ctx, request as $0.DismissSuggestionRequest);
      case 'SetUiState':
        return setUiState(ctx, request as $0.SetUiStateRequest);
      case 'SaveTour':
        return saveTour(ctx, request as $0.SaveTourRequest);
      case 'RestartTour':
        return restartTour(ctx, request as $0.RestartTourRequest);
      case 'SeeTip':
        return seeTip(ctx, request as $0.SeeTipRequest);
      case 'ListUniversities':
        return listUniversities(ctx, request as $0.ListUniversitiesRequest);
      case 'DomainDirectory':
        return domainDirectory(ctx, request as $0.DomainDirectoryRequest);
      case 'RequestUniversity':
        return requestUniversity(ctx, request as $0.RequestUniversityRequest);
      case 'ConfirmUniversityRequest':
        return confirmUniversityRequest(
            ctx, request as $0.ConfirmUniversityRequestRequest);
      case 'UnsubscribeUniversityRequest':
        return unsubscribeUniversityRequest(
            ctx, request as $0.UnsubscribeUniversityRequestRequest);
      case 'OpsUniversityRequests':
        return opsUniversityRequests(
            ctx, request as $0.OpsUniversityRequestsRequest);
      case 'OpsBatches':
        return opsBatches(ctx, request as $0.OpsBatchesRequest);
      case 'OpsSetUniversityLive':
        return opsSetUniversityLive(
            ctx, request as $0.OpsSetUniversityLiveRequest);
      case 'OpsOpenAllUniversities':
        return opsOpenAllUniversities(
            ctx, request as $0.OpsOpenAllUniversitiesRequest);
      case 'OpsAddUniDomain':
        return opsAddUniDomain(ctx, request as $0.OpsAddUniDomainRequest);
      case 'OpsSetFinalYearBatch':
        return opsSetFinalYearBatch(
            ctx, request as $0.OpsSetFinalYearBatchRequest);
      case 'SaveDepartment':
        return saveDepartment(ctx, request as $0.SaveDepartmentRequest);
      case 'DeleteDepartment':
        return deleteDepartment(ctx, request as $0.DeleteDepartmentRequest);
      case 'SaveProgramme':
        return saveProgramme(ctx, request as $0.SaveProgrammeRequest);
      case 'DeleteProgramme':
        return deleteProgramme(ctx, request as $0.DeleteProgrammeRequest);
      case 'ClaimLaunchRecipients':
        return claimLaunchRecipients(
            ctx, request as $0.ClaimLaunchRecipientsRequest);
      case 'ReportTargets':
        return reportTargets(ctx, request as $0.ReportTargetsRequest);
      case 'UniversityFacts':
        return universityFacts(ctx, request as $0.UniversityFactsRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => PeopleServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => PeopleServiceBase$messageJson;
}
