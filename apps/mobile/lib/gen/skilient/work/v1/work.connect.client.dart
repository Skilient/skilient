//
//  Generated code. Do not modify.
//  source: skilient/work/v1/work.proto
//

import "package:connectrpc/connect.dart" as connect;
import "work.pb.dart" as skilientworkv1work;
import "work.connect.spec.dart" as specs;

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
extension type WorkServiceClient (connect.Transport _transport) {
  /// CreateVenture creates a venture with its roles and questions; the creator is its owner and lead.
  Future<skilientworkv1work.CreateVentureResponse> createVenture(
    skilientworkv1work.CreateVentureRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.createVenture,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateVenture changes the owner's venture; only the fields present change.
  Future<skilientworkv1work.UpdateVentureResponse> updateVenture(
    skilientworkv1work.UpdateVentureRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.updateVenture,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// TransitionVenture moves the owner's venture on: recruiting → in_progress | abandoned, in_progress →
  /// completed | abandoned. Completing needs 2 members, a deliverable and 2 verified contributors.
  Future<skilientworkv1work.TransitionVentureResponse> transitionVenture(
    skilientworkv1work.TransitionVentureRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.transitionVenture,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetVenture is the venture page: the venture, its team, roles, questions, counts and the reader's state.
  Future<skilientworkv1work.GetVentureResponse> getVenture(
    skilientworkv1work.GetVentureRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.getVenture,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// BrowseVentures lists ventures the reader can see, newest first.
  Future<skilientworkv1work.BrowseVenturesResponse> browseVentures(
    skilientworkv1work.BrowseVenturesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.browseVentures,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SearchVentures is Explore's Ventures tab (60 searches a minute).
  Future<skilientworkv1work.SearchVenturesResponse> searchVentures(
    skilientworkv1work.SearchVenturesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.searchVentures,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ProfileVentures lists a person's ventures as the reader may see them.
  Future<skilientworkv1work.ProfileVenturesResponse> profileVentures(
    skilientworkv1work.ProfileVenturesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.profileVentures,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VentureUpdates lists a venture's updates, newest first, with their images.
  Future<skilientworkv1work.VentureUpdatesResponse> ventureUpdates(
    skilientworkv1work.VentureUpdatesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.ventureUpdates,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// FollowedVentureUpdates is the feed's strip: recent updates from ventures the reader follows.
  Future<skilientworkv1work.FollowedVentureUpdatesResponse> followedVentureUpdates(
    skilientworkv1work.FollowedVentureUpdatesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.followedVentureUpdates,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// Deliverables lists a venture's deliverable links (members only).
  Future<skilientworkv1work.DeliverablesResponse> deliverables(
    skilientworkv1work.DeliverablesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.deliverables,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OwnerInvites lists the owner's pending invites for a venture.
  Future<skilientworkv1work.OwnerInvitesResponse> ownerInvites(
    skilientworkv1work.OwnerInvitesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.ownerInvites,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MyRequests lists the reader's applications (sent and received) with their messages, and invites.
  Future<skilientworkv1work.MyRequestsResponse> myRequests(
    skilientworkv1work.MyRequestsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.myRequests,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.ApplyToVentureResponse> applyToVenture(
    skilientworkv1work.ApplyToVentureRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.applyToVenture,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.DecideApplicationResponse> decideApplication(
    skilientworkv1work.DecideApplicationRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.decideApplication,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.WithdrawApplicationResponse> withdrawApplication(
    skilientworkv1work.WithdrawApplicationRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.withdrawApplication,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.AddApplicationMessageResponse> addApplicationMessage(
    skilientworkv1work.AddApplicationMessageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.addApplicationMessage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.InviteToVentureResponse> inviteToVenture(
    skilientworkv1work.InviteToVentureRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.inviteToVenture,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.RespondInviteResponse> respondInvite(
    skilientworkv1work.RespondInviteRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.respondInvite,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.RevokeInviteResponse> revokeInvite(
    skilientworkv1work.RevokeInviteRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.revokeInvite,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MarkRequestsSeen clears the Ventures badge: pending applications and invites stay to answer, and only newer ones count again.
  Future<skilientworkv1work.MarkRequestsSeenResponse> markRequestsSeen(
    skilientworkv1work.MarkRequestsSeenRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.markRequestsSeen,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.LeaveVentureResponse> leaveVenture(
    skilientworkv1work.LeaveVentureRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.leaveVenture,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.RemoveVentureMemberResponse> removeVentureMember(
    skilientworkv1work.RemoveVentureMemberRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.removeVentureMember,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.SetMemberRoleResponse> setMemberRole(
    skilientworkv1work.SetMemberRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.setMemberRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.TransferVentureOwnershipResponse> transferVentureOwnership(
    skilientworkv1work.TransferVentureOwnershipRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.transferVentureOwnership,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.SaveVentureRoleResponse> saveVentureRole(
    skilientworkv1work.SaveVentureRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.saveVentureRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.DeleteVentureRoleResponse> deleteVentureRole(
    skilientworkv1work.DeleteVentureRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.deleteVentureRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.SetVentureQuestionsResponse> setVentureQuestions(
    skilientworkv1work.SetVentureQuestionsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.setVentureQuestions,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.AddVentureDeliverableResponse> addVentureDeliverable(
    skilientworkv1work.AddVentureDeliverableRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.addVentureDeliverable,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.RemoveVentureDeliverableResponse> removeVentureDeliverable(
    skilientworkv1work.RemoveVentureDeliverableRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.removeVentureDeliverable,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.FollowVentureResponse> followVenture(
    skilientworkv1work.FollowVentureRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.followVenture,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PostVentureUpdate posts a member's update with up to 4 images.
  Future<skilientworkv1work.PostVentureUpdateResponse> postVentureUpdate(
    skilientworkv1work.PostVentureUpdateRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.postVentureUpdate,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.DeleteVentureUpdateResponse> deleteVentureUpdate(
    skilientworkv1work.DeleteVentureUpdateRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.deleteVentureUpdate,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.LogContributionResponse> logContribution(
    skilientworkv1work.LogContributionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.logContribution,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CorrectContribution adds a correction of the author's own manual entry (within 24 hours).
  Future<skilientworkv1work.CorrectContributionResponse> correctContribution(
    skilientworkv1work.CorrectContributionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.correctContribution,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ConfirmContribution is a teammate's confirmation; it makes the entry peer-verified.
  Future<skilientworkv1work.ConfirmContributionResponse> confirmContribution(
    skilientworkv1work.ConfirmContributionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.confirmContribution,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// Contributions lists a venture's log with each entry's current text and status.
  Future<skilientworkv1work.ContributionsResponse> contributions(
    skilientworkv1work.ContributionsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.contributions,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.VerifiedContributorsResponse> verifiedContributors(
    skilientworkv1work.VerifiedContributorsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.verifiedContributors,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ContributionSummary counts a person's entries and verified entries per venture.
  Future<skilientworkv1work.ContributionSummaryResponse> contributionSummary(
    skilientworkv1work.ContributionSummaryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.contributionSummary,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ConnectGithub binds the signed-in student to the GitHub account behind an OAuth code from the App's
  /// install-and-authorise flow (web's callback passes the code and installation id; 10 an hour), then starts
  /// the first sync. Statuses: linked | clash | other_account | failed.
  Future<skilientworkv1work.ConnectGithubResponse> connectGithub(
    skilientworkv1work.ConnectGithubRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.connectGithub,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.DisconnectGithubResponse> disconnectGithub(
    skilientworkv1work.DisconnectGithubRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.disconnectGithub,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RequestGithubResync starts a sync (5 an hour); false when not connected.
  Future<skilientworkv1work.RequestGithubResyncResponse> requestGithubResync(
    skilientworkv1work.RequestGithubResyncRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.requestGithubResync,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SetRepoExcluded keeps a shared repository out of (or back in) the evidence.
  Future<skilientworkv1work.SetRepoExcludedResponse> setRepoExcluded(
    skilientworkv1work.SetRepoExcludedRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.setRepoExcluded,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GithubOverview is the GitHub settings card: the account, the latest sync, the shared repositories.
  Future<skilientworkv1work.GithubOverviewResponse> githubOverview(
    skilientworkv1work.GithubOverviewRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.githubOverview,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OwnerRepos lists the reader's shared repositories a venture can link.
  Future<skilientworkv1work.OwnerReposResponse> ownerRepos(
    skilientworkv1work.OwnerReposRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.ownerRepos,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// LinkVentureRepo links one of the owner's shared repositories to the venture (0 unlinks).
  Future<skilientworkv1work.LinkVentureRepoResponse> linkVentureRepo(
    skilientworkv1work.LinkVentureRepoRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.linkVentureRepo,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RecordGithubWebhook stores a delivery web verified (signature checked there), once, and queues it.
  Future<skilientworkv1work.RecordGithubWebhookResponse> recordGithubWebhook(
    skilientworkv1work.RecordGithubWebhookRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.recordGithubWebhook,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MySkills lists the reader's skills at L1 or above, with the held-commit count.
  Future<skilientworkv1work.MySkillsResponse> mySkills(
    skilientworkv1work.MySkillsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.mySkills,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SkillEvidence is the skill drawer: the reader's newest evidence for one skill and the proofs behind L2-L4.
  Future<skilientworkv1work.SkillEvidenceResponse> skillEvidence(
    skilientworkv1work.SkillEvidenceRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.skillEvidence,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SkillCatalogue lists the taxonomy (all live skills, or the ids asked).
  Future<skilientworkv1work.SkillCatalogueResponse> skillCatalogue(
    skilientworkv1work.SkillCatalogueRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.skillCatalogue,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SkillsOf lists other people's skills at L1 or above (profiles; people and market as callers).
  Future<skilientworkv1work.SkillsOfResponse> skillsOf(
    skilientworkv1work.SkillsOfRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.skillsOf,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// Endorse a teammate for up to 5 skills per venture (20 a month), each optionally on one of their entries.
  Future<skilientworkv1work.EndorseResponse> endorse(
    skilientworkv1work.EndorseRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.endorse,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.HideEndorsementResponse> hideEndorsement(
    skilientworkv1work.HideEndorsementRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.hideEndorsement,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// EndorseOptions is the endorse sheet on a venture's Team tab.
  Future<skilientworkv1work.EndorseOptionsResponse> endorseOptions(
    skilientworkv1work.EndorseOptionsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.endorseOptions,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// EndorsementsFor lists a profile's endorsements as the reader may see them.
  Future<skilientworkv1work.EndorsementsForResponse> endorsementsFor(
    skilientworkv1work.EndorsementsForRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.endorsementsFor,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.SubmitCredentialResponse> submitCredential(
    skilientworkv1work.SubmitCredentialRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.submitCredential,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.DeleteCredentialResponse> deleteCredential(
    skilientworkv1work.DeleteCredentialRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.deleteCredential,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.MyCredentialsResponse> myCredentials(
    skilientworkv1work.MyCredentialsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.myCredentials,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.CredentialsForResponse> credentialsFor(
    skilientworkv1work.CredentialsForRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.credentialsFor,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GithubLoginOf is the login shown on a profile, where the reader may see the full profile ("" otherwise).
  Future<skilientworkv1work.GithubLoginOfResponse> githubLoginOf(
    skilientworkv1work.GithubLoginOfRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.githubLoginOf,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ClaimedSkills lists the reader's own L0 skills (named, no points).
  Future<skilientworkv1work.ClaimedSkillsResponse> claimedSkills(
    skilientworkv1work.ClaimedSkillsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.claimedSkills,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SetClaimedSkills replaces the reader's own L0 claimed skills without affecting verified L1+ skills.
  Future<skilientworkv1work.SetClaimedSkillsResponse> setClaimedSkills(
    skilientworkv1work.SetClaimedSkillsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.setClaimedSkills,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MyContributions lists the reader's own entries across their ventures, newest 50, with the ventures' titles.
  Future<skilientworkv1work.MyContributionsResponse> myContributions(
    skilientworkv1work.MyContributionsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.myContributions,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// EndorsementsGiven lists the endorsements the reader gave, newest 50.
  Future<skilientworkv1work.EndorsementsGivenResponse> endorsementsGiven(
    skilientworkv1work.EndorsementsGivenRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.endorsementsGiven,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsSkills lists the skill taxonomy with each skill's holders (/ops/config/skills; staff).
  Future<skilientworkv1work.OpsSkillsResponse> opsSkills(
    skilientworkv1work.OpsSkillsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsSkills,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsEditSkill adds, renames, retires or restores a skill (trust reviewers, audited).
  Future<skilientworkv1work.OpsEditSkillResponse> opsEditSkill(
    skilientworkv1work.OpsEditSkillRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsEditSkill,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsRecomputeSkills recomputes one account's skill levels (trust reviewers, audited).
  Future<skilientworkv1work.OpsRecomputeSkillsResponse> opsRecomputeSkills(
    skilientworkv1work.OpsRecomputeSkillsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsRecomputeSkills,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsGithubResync starts a GitHub sync for one account (trust reviewers, audited); the job id.
  Future<skilientworkv1work.OpsGithubResyncResponse> opsGithubResync(
    skilientworkv1work.OpsGithubResyncRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsGithubResync,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.OpsCredentialQueueResponse> opsCredentialQueue(
    skilientworkv1work.OpsCredentialQueueRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsCredentialQueue,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.OpsCredentialCaseResponse> opsCredentialCase(
    skilientworkv1work.OpsCredentialCaseRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsCredentialCase,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.OpsClaimCredentialResponse> opsClaimCredential(
    skilientworkv1work.OpsClaimCredentialRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsClaimCredential,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.OpsReviewCredentialResponse> opsReviewCredential(
    skilientworkv1work.OpsReviewCredentialRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsReviewCredential,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.OpsReviewFlagQueueResponse> opsReviewFlagQueue(
    skilientworkv1work.OpsReviewFlagQueueRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsReviewFlagQueue,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.OpsReviewFlagCaseResponse> opsReviewFlagCase(
    skilientworkv1work.OpsReviewFlagCaseRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsReviewFlagCase,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.OpsClaimReviewFlagResponse> opsClaimReviewFlag(
    skilientworkv1work.OpsClaimReviewFlagRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsClaimReviewFlag,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientworkv1work.OpsResolveReviewFlagResponse> opsResolveReviewFlag(
    skilientworkv1work.OpsResolveReviewFlagRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.opsResolveReviewFlag,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VentureCards is the venture block on content's invite and Shipped cards, as viewer_id sees it (content).
  Future<skilientworkv1work.VentureCardsResponse> ventureCards(
    skilientworkv1work.VentureCardsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.ventureCards,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VentureTitles names team chats (messaging) and venture Record entries (credentials).
  Future<skilientworkv1work.VentureTitlesResponse> ventureTitles(
    skilientworkv1work.VentureTitlesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.ventureTitles,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CvFacts is a student's verified work as the CV shows it (credentials): skills (L2 and above), projects,
  /// open-source pull requests, endorsements tied to evidence (endorsers as `$name:<id>` placeholders) and approved
  /// credentials, with the counts the CV's summary uses. One database trip.
  Future<skilientworkv1work.CvFactsResponse> cvFacts(
    skilientworkv1work.CvFactsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.cvFacts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// NoticeFacts: the titles and catalogue names notify's notices snapshot (W9): ventures, skills and credentials
  /// (title, review reason). At most 200 of each.
  Future<skilientworkv1work.NoticeFactsResponse> noticeFacts(
    skilientworkv1work.NoticeFactsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.noticeFacts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  Future<skilientworkv1work.ReportTargetsResponse> reportTargets(
    skilientworkv1work.ReportTargetsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.reportTargets,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// AppealSubjects: decisions a user may appeal, with who decided and when (trust's appeals). One database trip.
  Future<skilientworkv1work.AppealSubjectsResponse> appealSubjects(
    skilientworkv1work.AppealSubjectsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.appealSubjects,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpeningItems: a student's Openings items work owns (venture_roles, new_ventures, ideas). Market only.
  Future<skilientworkv1work.OpeningItemsResponse> openingItems(
    skilientworkv1work.OpeningItemsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.openingItems,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CreateIdea: any onboarded student posts a global project idea (up to 3/week).
  Future<skilientworkv1work.CreateIdeaResponse> createIdea(
    skilientworkv1work.CreateIdeaRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.createIdea,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateIdeaStatus: the author switches an idea between open and closed.
  Future<skilientworkv1work.UpdateIdeaStatusResponse> updateIdeaStatus(
    skilientworkv1work.UpdateIdeaStatusRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.updateIdeaStatus,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListIdeas: global list of project ideas across every university (top_week | top_all | new).
  Future<skilientworkv1work.ListIdeasResponse> listIdeas(
    skilientworkv1work.ListIdeasRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.listIdeas,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetIdea: one idea with its comments (one level of replies) and ventures started from it.
  Future<skilientworkv1work.GetIdeaResponse> getIdea(
    skilientworkv1work.GetIdeaRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.getIdea,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VoteIdea: Reddit-style up (+1), down (-1), or clear (0) vote; never on own idea; never feeds rank or feed.
  Future<skilientworkv1work.VoteIdeaResponse> voteIdea(
    skilientworkv1work.VoteIdeaRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.voteIdea,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// AddIdeaComment: post a question or 1-level reply on an idea.
  Future<skilientworkv1work.AddIdeaCommentResponse> addIdeaComment(
    skilientworkv1work.AddIdeaCommentRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.addIdeaComment,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DeleteIdeaComment: comment author or idea author deletes a comment.
  Future<skilientworkv1work.DeleteIdeaCommentResponse> deleteIdeaComment(
    skilientworkv1work.DeleteIdeaCommentRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.WorkService.deleteIdeaComment,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
