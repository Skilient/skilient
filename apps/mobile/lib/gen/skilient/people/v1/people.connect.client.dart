//
//  Generated code. Do not modify.
//  source: skilient/people/v1/people.proto
//

import "package:connectrpc/connect.dart" as connect;
import "people.pb.dart" as skilientpeoplev1people;
import "people.connect.spec.dart" as specs;

/// people: profiles, universities and departments, friends, blocks, mutes, privacy settings, onboarding,
/// tours and tips, the page shell, people search and suggestions (docs/azure/prd.md, service catalogue;
/// docs/azure/people-function-bins.md maps every ported SQL function to a method here).
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/people/src/refusals.ts lists
/// each with today's wording for web). Times are RFC 3339 strings; an empty string means none.
/// Roles: student | faculty | recruiter | university_admin. Visibility: friends | university | global.
/// Status: active | graduate | deleting.
/// ---- The page shell (one call per page; one database trip) ----
extension type PeopleServiceClient (connect.Transport _transport) {
  /// GetShell is what every signed-in page needs: the viewer's card, the student tour and the nav badges.
  Future<skilientpeoplev1people.GetShellResponse> getShell(
    skilientpeoplev1people.GetShellRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.getShell,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// TodoCounts is the to-do total and its parts (Home's progress card).
  Future<skilientpeoplev1people.TodoCountsResponse> todoCounts(
    skilientpeoplev1people.TodoCountsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.todoCounts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// NextBestAction is the one next step the progress card suggests.
  Future<skilientpeoplev1people.NextBestActionResponse> nextBestAction(
    skilientpeoplev1people.NextBestActionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.nextBestAction,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GettingStarted is the first-weeks checklist.
  Future<skilientpeoplev1people.GettingStartedResponse> gettingStarted(
    skilientpeoplev1people.GettingStartedRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.gettingStarted,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// LearnState is the viewer's small UI flags, tips seen and one tour's progress.
  Future<skilientpeoplev1people.LearnStateResponse> learnState(
    skilientpeoplev1people.LearnStateRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.learnState,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetMyProfile is the viewer's own profile with every privacy setting (Settings → Profile and Privacy).
  Future<skilientpeoplev1people.GetMyProfileResponse> getMyProfile(
    skilientpeoplev1people.GetMyProfileRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.getMyProfile,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetProfile opens a profile by username: the full profile, the restricted card, or not found. Counts
  /// toward the viewer's 300 profile views a day, so it is not side-effect free.
  Future<skilientpeoplev1people.GetProfileResponse> getProfile(
    skilientpeoplev1people.GetProfileRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.getProfile,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ProfileCards is the batch read other services use for names, usernames, avatars and universities.
  Future<skilientpeoplev1people.ProfileCardsResponse> profileCards(
    skilientpeoplev1people.ProfileCardsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.profileCards,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ResolveUsernames turns usernames into user ids, in one call.
  Future<skilientpeoplev1people.ResolveUsernamesResponse> resolveUsernames(
    skilientpeoplev1people.ResolveUsernamesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.resolveUsernames,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// FilterByName keeps, of the given people, those whose name contains the query or whose username starts with
  /// it, by name (at most `limit`), for community's check-in search over an event's registrants. Community only;
  /// at most 20,000 ids; one database trip.
  Future<skilientpeoplev1people.FilterByNameResponse> filterByName(
    skilientpeoplev1people.FilterByNameRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.filterByName,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// StudentsByName: students whose name contains the query or whose username starts with it, or whose id it is, by
  /// name (at most `limit`, up to 40), for billing's staff search (ops_billing_search). Billing only; one trip.
  Future<skilientpeoplev1people.StudentsByNameResponse> studentsByName(
    skilientpeoplev1people.StudentsByNameRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.studentsByName,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// Relations says, for one user and many others, who are friends, blocked either way, or muted.
  Future<skilientpeoplev1people.RelationsResponse> relations(
    skilientpeoplev1people.RelationsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.relations,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UsernameAvailable checks a username (120 checks an hour per user).
  Future<skilientpeoplev1people.UsernameAvailableResponse> usernameAvailable(
    skilientpeoplev1people.UsernameAvailableRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.usernameAvailable,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateProfile changes the fields a user may edit on their own profile.
  Future<skilientpeoplev1people.UpdateProfileResponse> updateProfile(
    skilientpeoplev1people.UpdateProfileRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.updateProfile,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SetProfileImage records (or clears) the avatar or cover image the media service stored for the user.
  Future<skilientpeoplev1people.SetProfileImageResponse> setProfileImage(
    skilientpeoplev1people.SetProfileImageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.setProfileImage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SetReadReceipts turns chat read receipts on or off.
  Future<skilientpeoplev1people.SetReadReceiptsResponse> setReadReceipts(
    skilientpeoplev1people.SetReadReceiptsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.setReadReceipts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SetChatPrefs updates DM policy (everyone | university | friends), show_active presence switch, and read_receipts (part 5).
  Future<skilientpeoplev1people.SetChatPrefsResponse> setChatPrefs(
    skilientpeoplev1people.SetChatPrefsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.setChatPrefs,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SetLeaderboardOptOut hides or shows the user on leaderboards.
  Future<skilientpeoplev1people.SetLeaderboardOptOutResponse> setLeaderboardOptOut(
    skilientpeoplev1people.SetLeaderboardOptOutRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.setLeaderboardOptOut,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetOnboarding is the wizard's state, the profile so far, the universities that own the email domain and
  /// the departments to choose from.
  Future<skilientpeoplev1people.GetOnboardingResponse> getOnboarding(
    skilientpeoplev1people.GetOnboardingRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.getOnboarding,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DepartmentOptions lists the departments and programmes of the viewer's university.
  Future<skilientpeoplev1people.DepartmentOptionsResponse> departmentOptions(
    skilientpeoplev1people.DepartmentOptionsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.departmentOptions,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// Classmates lists onboarded people in the viewer's department and batch (onboarding step 6).
  Future<skilientpeoplev1people.ClassmatesResponse> classmates(
    skilientpeoplev1people.ClassmatesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.classmates,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SetMyUniversity picks one of the universities that own the student's email domain, before onboarding ends.
  Future<skilientpeoplev1people.SetMyUniversityResponse> setMyUniversity(
    skilientpeoplev1people.SetMyUniversityRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.setMyUniversity,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SaveUniversityStep saves step 1 (university, department, programme, batch, campus).
  Future<skilientpeoplev1people.SaveUniversityStepResponse> saveUniversityStep(
    skilientpeoplev1people.SaveUniversityStepRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.saveUniversityStep,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SaveProfileStep saves step 2 (username and intro).
  Future<skilientpeoplev1people.SaveProfileStepResponse> saveProfileStep(
    skilientpeoplev1people.SaveProfileStepRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.saveProfileStep,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SaveGithubStep records step 3's choice (the link itself is work's).
  Future<skilientpeoplev1people.SaveGithubStepResponse> saveGithubStep(
    skilientpeoplev1people.SaveGithubStepRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.saveGithubStep,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SaveSkillsStep records that step 4 was seen.
  Future<skilientpeoplev1people.SaveSkillsStepResponse> saveSkillsStep(
    skilientpeoplev1people.SaveSkillsStepRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.saveSkillsStep,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SaveLookingForStep saves step 5 (what the student is looking for, recruiter visibility).
  Future<skilientpeoplev1people.SaveLookingForStepResponse> saveLookingForStep(
    skilientpeoplev1people.SaveLookingForStepRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.saveLookingForStep,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CompleteOnboarding finishes the wizard when username, university, department and batch are set.
  Future<skilientpeoplev1people.CompleteOnboardingResponse> completeOnboarding(
    skilientpeoplev1people.CompleteOnboardingRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.completeOnboarding,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.ListFriendsResponse> listFriends(
    skilientpeoplev1people.ListFriendsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.listFriends,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.ListFriendRequestsResponse> listFriendRequests(
    skilientpeoplev1people.ListFriendRequestsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.listFriendRequests,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.ListBlocksResponse> listBlocks(
    skilientpeoplev1people.ListBlocksRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.listBlocks,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.ListMutesResponse> listMutes(
    skilientpeoplev1people.ListMutesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.listMutes,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// FriendshipState is the viewer's relation to one username (self, friends, sent, received, blocked, none).
  Future<skilientpeoplev1people.FriendshipStateResponse> friendshipState(
    skilientpeoplev1people.FriendshipStateRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.friendshipState,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.PendingFriendRequestCountResponse> pendingFriendRequestCount(
    skilientpeoplev1people.PendingFriendRequestCountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.pendingFriendRequestCount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SendFriendRequest sends a request, or accepts theirs when they already asked.
  Future<skilientpeoplev1people.SendFriendRequestResponse> sendFriendRequest(
    skilientpeoplev1people.SendFriendRequestRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.sendFriendRequest,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.RespondFriendRequestResponse> respondFriendRequest(
    skilientpeoplev1people.RespondFriendRequestRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.respondFriendRequest,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.CancelFriendRequestResponse> cancelFriendRequest(
    skilientpeoplev1people.CancelFriendRequestRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.cancelFriendRequest,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MarkFriendRequestsSeen clears the Friends badge: the pending requests stay to answer, and only newer ones count again.
  Future<skilientpeoplev1people.MarkFriendRequestsSeenResponse> markFriendRequestsSeen(
    skilientpeoplev1people.MarkFriendRequestsSeenRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.markFriendRequestsSeen,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.UnfriendResponse> unfriend(
    skilientpeoplev1people.UnfriendRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.unfriend,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// BlockUser ends any friendship and request between the two; the other person isn't told.
  Future<skilientpeoplev1people.BlockUserResponse> blockUser(
    skilientpeoplev1people.BlockUserRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.blockUser,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.UnblockUserResponse> unblockUser(
    skilientpeoplev1people.UnblockUserRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.unblockUser,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.MuteUserResponse> muteUser(
    skilientpeoplev1people.MuteUserRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.muteUser,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SearchPeople finds people by name, username or department (60 searches a minute per user).
  Future<skilientpeoplev1people.SearchPeopleResponse> searchPeople(
    skilientpeoplev1people.SearchPeopleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.searchPeople,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.PeopleYouMayKnowResponse> peopleYouMayKnow(
    skilientpeoplev1people.PeopleYouMayKnowRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.peopleYouMayKnow,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.DismissSuggestionResponse> dismissSuggestion(
    skilientpeoplev1people.DismissSuggestionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.dismissSuggestion,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.SetUiStateResponse> setUiState(
    skilientpeoplev1people.SetUiStateRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.setUiState,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.SaveTourResponse> saveTour(
    skilientpeoplev1people.SaveTourRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.saveTour,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.RestartTourResponse> restartTour(
    skilientpeoplev1people.RestartTourRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.restartTour,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.SeeTipResponse> seeTip(
    skilientpeoplev1people.SeeTipRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.seeTip,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListUniversities lists universities (with whether signups are open), optionally those owning a domain.
  Future<skilientpeoplev1people.ListUniversitiesResponse> listUniversities(
    skilientpeoplev1people.ListUniversitiesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.listUniversities,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DomainDirectory lists every email domain that admits students with its universities (the signup page's fast
  /// feedback; signed-out web).
  Future<skilientpeoplev1people.DomainDirectoryResponse> domainDirectory(
    skilientpeoplev1people.DomainDirectoryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.domainDirectory,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RequestUniversity asks to be emailed when a university joins (signed out; the email stays in people).
  Future<skilientpeoplev1people.RequestUniversityResponse> requestUniversity(
    skilientpeoplev1people.RequestUniversityRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.requestUniversity,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.ConfirmUniversityRequestResponse> confirmUniversityRequest(
    skilientpeoplev1people.ConfirmUniversityRequestRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.confirmUniversityRequest,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.UnsubscribeUniversityRequestResponse> unsubscribeUniversityRequest(
    skilientpeoplev1people.UnsubscribeUniversityRequestRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.unsubscribeUniversityRequest,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.OpsUniversityRequestsResponse> opsUniversityRequests(
    skilientpeoplev1people.OpsUniversityRequestsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.opsUniversityRequests,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.OpsBatchesResponse> opsBatches(
    skilientpeoplev1people.OpsBatchesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.opsBatches,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.OpsSetUniversityLiveResponse> opsSetUniversityLive(
    skilientpeoplev1people.OpsSetUniversityLiveRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.opsSetUniversityLive,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.OpsOpenAllUniversitiesResponse> opsOpenAllUniversities(
    skilientpeoplev1people.OpsOpenAllUniversitiesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.opsOpenAllUniversities,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.OpsAddUniDomainResponse> opsAddUniDomain(
    skilientpeoplev1people.OpsAddUniDomainRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.opsAddUniDomain,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.OpsSetFinalYearBatchResponse> opsSetFinalYearBatch(
    skilientpeoplev1people.OpsSetFinalYearBatchRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.opsSetFinalYearBatch,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.SaveDepartmentResponse> saveDepartment(
    skilientpeoplev1people.SaveDepartmentRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.saveDepartment,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.DeleteDepartmentResponse> deleteDepartment(
    skilientpeoplev1people.DeleteDepartmentRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.deleteDepartment,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.SaveProgrammeResponse> saveProgramme(
    skilientpeoplev1people.SaveProgrammeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.saveProgramme,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientpeoplev1people.DeleteProgrammeResponse> deleteProgramme(
    skilientpeoplev1people.DeleteProgrammeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.deleteProgramme,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ClaimLaunchRecipients: the requesters a newly live university's launch email goes to (consented, confirmed,
  /// not unsubscribed, not yet emailed), marked notified in the same transaction (notify, W9). At most 500 a call.
  Future<skilientpeoplev1people.ClaimLaunchRecipientsResponse> claimLaunchRecipients(
    skilientpeoplev1people.ClaimLaunchRecipientsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.claimLaunchRecipients,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  Future<skilientpeoplev1people.ReportTargetsResponse> reportTargets(
    skilientpeoplev1people.ReportTargetsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.reportTargets,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UniversityFacts: what the university portal shows about universities people owns (names, slugs, cities,
  /// domains, the final-year batch, departments with programmes and student counts). Market only, after its seat check.
  Future<skilientpeoplev1people.UniversityFactsResponse> universityFacts(
    skilientpeoplev1people.UniversityFactsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PeopleService.universityFacts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
