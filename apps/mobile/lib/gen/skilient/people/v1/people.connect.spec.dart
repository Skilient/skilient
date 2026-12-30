//
//  Generated code. Do not modify.
//  source: skilient/people/v1/people.proto
//

import "package:connectrpc/connect.dart" as connect;
import "people.pb.dart" as skilientpeoplev1people;

/// people: profiles, universities and departments, friends, blocks, mutes, privacy settings, onboarding,
/// tours and tips, the page shell, people search and suggestions (docs/azure/prd.md, service catalogue;
/// docs/azure/people-function-bins.md maps every ported SQL function to a method here).
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/people/src/refusals.ts lists
/// each with today's wording for web). Times are RFC 3339 strings; an empty string means none.
/// Roles: student | faculty | recruiter | university_admin. Visibility: friends | university | global.
/// Status: active | graduate | deleting.
/// ---- The page shell (one call per page; one database trip) ----
abstract final class PeopleService {
  /// Fully-qualified name of the PeopleService service.
  static const name = 'skilient.people.v1.PeopleService';

  /// GetShell is what every signed-in page needs: the viewer's card, the student tour and the nav badges.
  static const getShell = connect.Spec(
    '/$name/GetShell',
    connect.StreamType.unary,
    skilientpeoplev1people.GetShellRequest.new,
    skilientpeoplev1people.GetShellResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// TodoCounts is the to-do total and its parts (Home's progress card).
  static const todoCounts = connect.Spec(
    '/$name/TodoCounts',
    connect.StreamType.unary,
    skilientpeoplev1people.TodoCountsRequest.new,
    skilientpeoplev1people.TodoCountsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// NextBestAction is the one next step the progress card suggests.
  static const nextBestAction = connect.Spec(
    '/$name/NextBestAction',
    connect.StreamType.unary,
    skilientpeoplev1people.NextBestActionRequest.new,
    skilientpeoplev1people.NextBestActionResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// GettingStarted is the first-weeks checklist.
  static const gettingStarted = connect.Spec(
    '/$name/GettingStarted',
    connect.StreamType.unary,
    skilientpeoplev1people.GettingStartedRequest.new,
    skilientpeoplev1people.GettingStartedResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// LearnState is the viewer's small UI flags, tips seen and one tour's progress.
  static const learnState = connect.Spec(
    '/$name/LearnState',
    connect.StreamType.unary,
    skilientpeoplev1people.LearnStateRequest.new,
    skilientpeoplev1people.LearnStateResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// GetMyProfile is the viewer's own profile with every privacy setting (Settings → Profile and Privacy).
  static const getMyProfile = connect.Spec(
    '/$name/GetMyProfile',
    connect.StreamType.unary,
    skilientpeoplev1people.GetMyProfileRequest.new,
    skilientpeoplev1people.GetMyProfileResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// GetProfile opens a profile by username: the full profile, the restricted card, or not found. Counts
  /// toward the viewer's 300 profile views a day, so it is not side-effect free.
  static const getProfile = connect.Spec(
    '/$name/GetProfile',
    connect.StreamType.unary,
    skilientpeoplev1people.GetProfileRequest.new,
    skilientpeoplev1people.GetProfileResponse.new,
  );

  /// ProfileCards is the batch read other services use for names, usernames, avatars and universities.
  static const profileCards = connect.Spec(
    '/$name/ProfileCards',
    connect.StreamType.unary,
    skilientpeoplev1people.ProfileCardsRequest.new,
    skilientpeoplev1people.ProfileCardsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ResolveUsernames turns usernames into user ids, in one call.
  static const resolveUsernames = connect.Spec(
    '/$name/ResolveUsernames',
    connect.StreamType.unary,
    skilientpeoplev1people.ResolveUsernamesRequest.new,
    skilientpeoplev1people.ResolveUsernamesResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// FilterByName keeps, of the given people, those whose name contains the query or whose username starts with
  /// it, by name (at most `limit`), for community's check-in search over an event's registrants. Community only;
  /// at most 20,000 ids; one database trip.
  static const filterByName = connect.Spec(
    '/$name/FilterByName',
    connect.StreamType.unary,
    skilientpeoplev1people.FilterByNameRequest.new,
    skilientpeoplev1people.FilterByNameResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// StudentsByName: students whose name contains the query or whose username starts with it, or whose id it is, by
  /// name (at most `limit`, up to 40), for billing's staff search (ops_billing_search). Billing only; one trip.
  static const studentsByName = connect.Spec(
    '/$name/StudentsByName',
    connect.StreamType.unary,
    skilientpeoplev1people.StudentsByNameRequest.new,
    skilientpeoplev1people.StudentsByNameResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// Relations says, for one user and many others, who are friends, blocked either way, or muted.
  static const relations = connect.Spec(
    '/$name/Relations',
    connect.StreamType.unary,
    skilientpeoplev1people.RelationsRequest.new,
    skilientpeoplev1people.RelationsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// UsernameAvailable checks a username (120 checks an hour per user).
  static const usernameAvailable = connect.Spec(
    '/$name/UsernameAvailable',
    connect.StreamType.unary,
    skilientpeoplev1people.UsernameAvailableRequest.new,
    skilientpeoplev1people.UsernameAvailableResponse.new,
  );

  /// UpdateProfile changes the fields a user may edit on their own profile.
  static const updateProfile = connect.Spec(
    '/$name/UpdateProfile',
    connect.StreamType.unary,
    skilientpeoplev1people.UpdateProfileRequest.new,
    skilientpeoplev1people.UpdateProfileResponse.new,
  );

  /// SetProfileImage records (or clears) the avatar or cover image the media service stored for the user.
  static const setProfileImage = connect.Spec(
    '/$name/SetProfileImage',
    connect.StreamType.unary,
    skilientpeoplev1people.SetProfileImageRequest.new,
    skilientpeoplev1people.SetProfileImageResponse.new,
  );

  /// SetReadReceipts turns chat read receipts on or off.
  static const setReadReceipts = connect.Spec(
    '/$name/SetReadReceipts',
    connect.StreamType.unary,
    skilientpeoplev1people.SetReadReceiptsRequest.new,
    skilientpeoplev1people.SetReadReceiptsResponse.new,
  );

  /// SetChatPrefs updates DM policy (everyone | university | friends), show_active presence switch, and read_receipts (part 5).
  static const setChatPrefs = connect.Spec(
    '/$name/SetChatPrefs',
    connect.StreamType.unary,
    skilientpeoplev1people.SetChatPrefsRequest.new,
    skilientpeoplev1people.SetChatPrefsResponse.new,
  );

  /// SetLeaderboardOptOut hides or shows the user on leaderboards.
  static const setLeaderboardOptOut = connect.Spec(
    '/$name/SetLeaderboardOptOut',
    connect.StreamType.unary,
    skilientpeoplev1people.SetLeaderboardOptOutRequest.new,
    skilientpeoplev1people.SetLeaderboardOptOutResponse.new,
  );

  /// GetOnboarding is the wizard's state, the profile so far, the universities that own the email domain and
  /// the departments to choose from.
  static const getOnboarding = connect.Spec(
    '/$name/GetOnboarding',
    connect.StreamType.unary,
    skilientpeoplev1people.GetOnboardingRequest.new,
    skilientpeoplev1people.GetOnboardingResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// DepartmentOptions lists the departments and programmes of the viewer's university.
  static const departmentOptions = connect.Spec(
    '/$name/DepartmentOptions',
    connect.StreamType.unary,
    skilientpeoplev1people.DepartmentOptionsRequest.new,
    skilientpeoplev1people.DepartmentOptionsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// Classmates lists onboarded people in the viewer's department and batch (onboarding step 6).
  static const classmates = connect.Spec(
    '/$name/Classmates',
    connect.StreamType.unary,
    skilientpeoplev1people.ClassmatesRequest.new,
    skilientpeoplev1people.ClassmatesResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SetMyUniversity picks one of the universities that own the student's email domain, before onboarding ends.
  static const setMyUniversity = connect.Spec(
    '/$name/SetMyUniversity',
    connect.StreamType.unary,
    skilientpeoplev1people.SetMyUniversityRequest.new,
    skilientpeoplev1people.SetMyUniversityResponse.new,
  );

  /// SaveUniversityStep saves step 1 (university, department, programme, batch, campus).
  static const saveUniversityStep = connect.Spec(
    '/$name/SaveUniversityStep',
    connect.StreamType.unary,
    skilientpeoplev1people.SaveUniversityStepRequest.new,
    skilientpeoplev1people.SaveUniversityStepResponse.new,
  );

  /// SaveProfileStep saves step 2 (username and intro).
  static const saveProfileStep = connect.Spec(
    '/$name/SaveProfileStep',
    connect.StreamType.unary,
    skilientpeoplev1people.SaveProfileStepRequest.new,
    skilientpeoplev1people.SaveProfileStepResponse.new,
  );

  /// SaveGithubStep records step 3's choice (the link itself is work's).
  static const saveGithubStep = connect.Spec(
    '/$name/SaveGithubStep',
    connect.StreamType.unary,
    skilientpeoplev1people.SaveGithubStepRequest.new,
    skilientpeoplev1people.SaveGithubStepResponse.new,
  );

  /// SaveSkillsStep records that step 4 was seen.
  static const saveSkillsStep = connect.Spec(
    '/$name/SaveSkillsStep',
    connect.StreamType.unary,
    skilientpeoplev1people.SaveSkillsStepRequest.new,
    skilientpeoplev1people.SaveSkillsStepResponse.new,
  );

  /// SaveLookingForStep saves step 5 (what the student is looking for, recruiter visibility).
  static const saveLookingForStep = connect.Spec(
    '/$name/SaveLookingForStep',
    connect.StreamType.unary,
    skilientpeoplev1people.SaveLookingForStepRequest.new,
    skilientpeoplev1people.SaveLookingForStepResponse.new,
  );

  /// CompleteOnboarding finishes the wizard when username, university, department and batch are set.
  static const completeOnboarding = connect.Spec(
    '/$name/CompleteOnboarding',
    connect.StreamType.unary,
    skilientpeoplev1people.CompleteOnboardingRequest.new,
    skilientpeoplev1people.CompleteOnboardingResponse.new,
  );

  static const listFriends = connect.Spec(
    '/$name/ListFriends',
    connect.StreamType.unary,
    skilientpeoplev1people.ListFriendsRequest.new,
    skilientpeoplev1people.ListFriendsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const listFriendRequests = connect.Spec(
    '/$name/ListFriendRequests',
    connect.StreamType.unary,
    skilientpeoplev1people.ListFriendRequestsRequest.new,
    skilientpeoplev1people.ListFriendRequestsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const listBlocks = connect.Spec(
    '/$name/ListBlocks',
    connect.StreamType.unary,
    skilientpeoplev1people.ListBlocksRequest.new,
    skilientpeoplev1people.ListBlocksResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const listMutes = connect.Spec(
    '/$name/ListMutes',
    connect.StreamType.unary,
    skilientpeoplev1people.ListMutesRequest.new,
    skilientpeoplev1people.ListMutesResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// FriendshipState is the viewer's relation to one username (self, friends, sent, received, blocked, none).
  static const friendshipState = connect.Spec(
    '/$name/FriendshipState',
    connect.StreamType.unary,
    skilientpeoplev1people.FriendshipStateRequest.new,
    skilientpeoplev1people.FriendshipStateResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const pendingFriendRequestCount = connect.Spec(
    '/$name/PendingFriendRequestCount',
    connect.StreamType.unary,
    skilientpeoplev1people.PendingFriendRequestCountRequest.new,
    skilientpeoplev1people.PendingFriendRequestCountResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SendFriendRequest sends a request, or accepts theirs when they already asked.
  static const sendFriendRequest = connect.Spec(
    '/$name/SendFriendRequest',
    connect.StreamType.unary,
    skilientpeoplev1people.SendFriendRequestRequest.new,
    skilientpeoplev1people.SendFriendRequestResponse.new,
  );

  static const respondFriendRequest = connect.Spec(
    '/$name/RespondFriendRequest',
    connect.StreamType.unary,
    skilientpeoplev1people.RespondFriendRequestRequest.new,
    skilientpeoplev1people.RespondFriendRequestResponse.new,
  );

  static const cancelFriendRequest = connect.Spec(
    '/$name/CancelFriendRequest',
    connect.StreamType.unary,
    skilientpeoplev1people.CancelFriendRequestRequest.new,
    skilientpeoplev1people.CancelFriendRequestResponse.new,
  );

  /// MarkFriendRequestsSeen clears the Friends badge: the pending requests stay to answer, and only newer ones count again.
  static const markFriendRequestsSeen = connect.Spec(
    '/$name/MarkFriendRequestsSeen',
    connect.StreamType.unary,
    skilientpeoplev1people.MarkFriendRequestsSeenRequest.new,
    skilientpeoplev1people.MarkFriendRequestsSeenResponse.new,
  );

  static const unfriend = connect.Spec(
    '/$name/Unfriend',
    connect.StreamType.unary,
    skilientpeoplev1people.UnfriendRequest.new,
    skilientpeoplev1people.UnfriendResponse.new,
  );

  /// BlockUser ends any friendship and request between the two; the other person isn't told.
  static const blockUser = connect.Spec(
    '/$name/BlockUser',
    connect.StreamType.unary,
    skilientpeoplev1people.BlockUserRequest.new,
    skilientpeoplev1people.BlockUserResponse.new,
  );

  static const unblockUser = connect.Spec(
    '/$name/UnblockUser',
    connect.StreamType.unary,
    skilientpeoplev1people.UnblockUserRequest.new,
    skilientpeoplev1people.UnblockUserResponse.new,
  );

  static const muteUser = connect.Spec(
    '/$name/MuteUser',
    connect.StreamType.unary,
    skilientpeoplev1people.MuteUserRequest.new,
    skilientpeoplev1people.MuteUserResponse.new,
  );

  /// SearchPeople finds people by name, username or department (60 searches a minute per user).
  static const searchPeople = connect.Spec(
    '/$name/SearchPeople',
    connect.StreamType.unary,
    skilientpeoplev1people.SearchPeopleRequest.new,
    skilientpeoplev1people.SearchPeopleResponse.new,
  );

  static const peopleYouMayKnow = connect.Spec(
    '/$name/PeopleYouMayKnow',
    connect.StreamType.unary,
    skilientpeoplev1people.PeopleYouMayKnowRequest.new,
    skilientpeoplev1people.PeopleYouMayKnowResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const dismissSuggestion = connect.Spec(
    '/$name/DismissSuggestion',
    connect.StreamType.unary,
    skilientpeoplev1people.DismissSuggestionRequest.new,
    skilientpeoplev1people.DismissSuggestionResponse.new,
  );

  static const setUiState = connect.Spec(
    '/$name/SetUiState',
    connect.StreamType.unary,
    skilientpeoplev1people.SetUiStateRequest.new,
    skilientpeoplev1people.SetUiStateResponse.new,
  );

  static const saveTour = connect.Spec(
    '/$name/SaveTour',
    connect.StreamType.unary,
    skilientpeoplev1people.SaveTourRequest.new,
    skilientpeoplev1people.SaveTourResponse.new,
  );

  static const restartTour = connect.Spec(
    '/$name/RestartTour',
    connect.StreamType.unary,
    skilientpeoplev1people.RestartTourRequest.new,
    skilientpeoplev1people.RestartTourResponse.new,
  );

  static const seeTip = connect.Spec(
    '/$name/SeeTip',
    connect.StreamType.unary,
    skilientpeoplev1people.SeeTipRequest.new,
    skilientpeoplev1people.SeeTipResponse.new,
  );

  /// ListUniversities lists universities (with whether signups are open), optionally those owning a domain.
  static const listUniversities = connect.Spec(
    '/$name/ListUniversities',
    connect.StreamType.unary,
    skilientpeoplev1people.ListUniversitiesRequest.new,
    skilientpeoplev1people.ListUniversitiesResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// DomainDirectory lists every email domain that admits students with its universities (the signup page's fast
  /// feedback; signed-out web).
  static const domainDirectory = connect.Spec(
    '/$name/DomainDirectory',
    connect.StreamType.unary,
    skilientpeoplev1people.DomainDirectoryRequest.new,
    skilientpeoplev1people.DomainDirectoryResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// RequestUniversity asks to be emailed when a university joins (signed out; the email stays in people).
  static const requestUniversity = connect.Spec(
    '/$name/RequestUniversity',
    connect.StreamType.unary,
    skilientpeoplev1people.RequestUniversityRequest.new,
    skilientpeoplev1people.RequestUniversityResponse.new,
  );

  static const confirmUniversityRequest = connect.Spec(
    '/$name/ConfirmUniversityRequest',
    connect.StreamType.unary,
    skilientpeoplev1people.ConfirmUniversityRequestRequest.new,
    skilientpeoplev1people.ConfirmUniversityRequestResponse.new,
  );

  static const unsubscribeUniversityRequest = connect.Spec(
    '/$name/UnsubscribeUniversityRequest',
    connect.StreamType.unary,
    skilientpeoplev1people.UnsubscribeUniversityRequestRequest.new,
    skilientpeoplev1people.UnsubscribeUniversityRequestResponse.new,
  );

  static const opsUniversityRequests = connect.Spec(
    '/$name/OpsUniversityRequests',
    connect.StreamType.unary,
    skilientpeoplev1people.OpsUniversityRequestsRequest.new,
    skilientpeoplev1people.OpsUniversityRequestsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const opsBatches = connect.Spec(
    '/$name/OpsBatches',
    connect.StreamType.unary,
    skilientpeoplev1people.OpsBatchesRequest.new,
    skilientpeoplev1people.OpsBatchesResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const opsSetUniversityLive = connect.Spec(
    '/$name/OpsSetUniversityLive',
    connect.StreamType.unary,
    skilientpeoplev1people.OpsSetUniversityLiveRequest.new,
    skilientpeoplev1people.OpsSetUniversityLiveResponse.new,
  );

  static const opsOpenAllUniversities = connect.Spec(
    '/$name/OpsOpenAllUniversities',
    connect.StreamType.unary,
    skilientpeoplev1people.OpsOpenAllUniversitiesRequest.new,
    skilientpeoplev1people.OpsOpenAllUniversitiesResponse.new,
  );

  static const opsAddUniDomain = connect.Spec(
    '/$name/OpsAddUniDomain',
    connect.StreamType.unary,
    skilientpeoplev1people.OpsAddUniDomainRequest.new,
    skilientpeoplev1people.OpsAddUniDomainResponse.new,
  );

  static const opsSetFinalYearBatch = connect.Spec(
    '/$name/OpsSetFinalYearBatch',
    connect.StreamType.unary,
    skilientpeoplev1people.OpsSetFinalYearBatchRequest.new,
    skilientpeoplev1people.OpsSetFinalYearBatchResponse.new,
  );

  static const saveDepartment = connect.Spec(
    '/$name/SaveDepartment',
    connect.StreamType.unary,
    skilientpeoplev1people.SaveDepartmentRequest.new,
    skilientpeoplev1people.SaveDepartmentResponse.new,
  );

  static const deleteDepartment = connect.Spec(
    '/$name/DeleteDepartment',
    connect.StreamType.unary,
    skilientpeoplev1people.DeleteDepartmentRequest.new,
    skilientpeoplev1people.DeleteDepartmentResponse.new,
  );

  static const saveProgramme = connect.Spec(
    '/$name/SaveProgramme',
    connect.StreamType.unary,
    skilientpeoplev1people.SaveProgrammeRequest.new,
    skilientpeoplev1people.SaveProgrammeResponse.new,
  );

  static const deleteProgramme = connect.Spec(
    '/$name/DeleteProgramme',
    connect.StreamType.unary,
    skilientpeoplev1people.DeleteProgrammeRequest.new,
    skilientpeoplev1people.DeleteProgrammeResponse.new,
  );

  /// ClaimLaunchRecipients: the requesters a newly live university's launch email goes to (consented, confirmed,
  /// not unsubscribed, not yet emailed), marked notified in the same transaction (notify, W9). At most 500 a call.
  static const claimLaunchRecipients = connect.Spec(
    '/$name/ClaimLaunchRecipients',
    connect.StreamType.unary,
    skilientpeoplev1people.ClaimLaunchRecipientsRequest.new,
    skilientpeoplev1people.ClaimLaunchRecipientsResponse.new,
  );

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  static const reportTargets = connect.Spec(
    '/$name/ReportTargets',
    connect.StreamType.unary,
    skilientpeoplev1people.ReportTargetsRequest.new,
    skilientpeoplev1people.ReportTargetsResponse.new,
  );

  /// UniversityFacts: what the university portal shows about universities people owns (names, slugs, cities,
  /// domains, the final-year batch, departments with programmes and student counts). Market only, after its seat check.
  static const universityFacts = connect.Spec(
    '/$name/UniversityFacts',
    connect.StreamType.unary,
    skilientpeoplev1people.UniversityFactsRequest.new,
    skilientpeoplev1people.UniversityFactsResponse.new,
  );
}
