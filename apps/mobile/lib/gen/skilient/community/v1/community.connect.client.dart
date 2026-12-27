//
//  Generated code. Do not modify.
//  source: skilient/community/v1/community.proto
//

import "package:connectrpc/connect.dart" as connect;
import "community.pb.dart" as skilientcommunityv1community;
import "community.connect.spec.dart" as specs;

/// community: societies (requests, members, officers and terms, invites, join requests, follows, induction
/// rounds), society events (sessions, ticket types and the seat lock, the form, co-hosts, teams, staff,
/// registrations and the waitlist, signed tickets, check-in per session, close-out, feedback, messages) and paid
/// tickets (payment details confirmed by a second officer, receipts, holds, refunds, disputes) (docs/azure/prd.md,
/// service catalogue; docs/azure/community-function-bins.md maps every ported SQL function to a method here).
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/community/src/refusals.ts lists
/// each with today's wording for web); wording with a value in it carries the values in x-refusal-values. Times
/// are RFC 3339 strings and dates YYYY-MM-DD; an empty string means none. Page documents are JSON (`*_json`),
/// shaped as the current stack's functions returned them; names, usernames, avatars and university names in them
/// are filled from people's batch reads in the same call. Tiers on member and attendee lists come from ranking's
/// TiersOf (`tiers`: user id → tier). University events and fairs are market's (W11).
/// ---- Societies ----
extension type CommunityServiceClient (connect.Transport _transport) {
  /// SocietyNameCheck: is a society with this name (by its name key) already listed at the reader's university?
  Future<skilientcommunityv1community.SocietyNameCheckResponse> societyNameCheck(
    skilientcommunityv1community.SocietyNameCheckRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.societyNameCheck,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RequestSociety lists a new society as pending, with its proof (a document in media or an official link).
  Future<skilientcommunityv1community.RequestSocietyResponse> requestSociety(
    skilientcommunityv1community.RequestSocietyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.requestSociety,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ResubmitSociety: after "more info", the requester edits and sends it back for review.
  Future<skilientcommunityv1community.ResubmitSocietyResponse> resubmitSociety(
    skilientcommunityv1community.ResubmitSocietyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.resubmitSociety,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.MySocietyRequestsResponse> mySocietyRequests(
    skilientcommunityv1community.MySocietyRequestsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.mySocietyRequests,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.SetSocietyImagesResponse> setSocietyImages(
    skilientcommunityv1community.SetSocietyImagesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.setSocietyImages,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.UpdateSocietyResponse> updateSociety(
    skilientcommunityv1community.UpdateSocietyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.updateSociety,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.SetMembershipModeResponse> setMembershipMode(
    skilientcommunityv1community.SetMembershipModeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.setMembershipMode,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SocietiesDirectory: verified societies (the reader's university first), and the reader's requests.
  Future<skilientcommunityv1community.SocietiesDirectoryResponse> societiesDirectory(
    skilientcommunityv1community.SocietiesDirectoryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.societiesDirectory,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.SocietyPageResponse> societyPage(
    skilientcommunityv1community.SocietyPageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.societyPage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SocietyManage is the officers' view: members, join requests, invites, terms.
  Future<skilientcommunityv1community.SocietyManageResponse> societyManage(
    skilientcommunityv1community.SocietyManageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.societyManage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.FollowSocietyResponse> followSociety(
    skilientcommunityv1community.FollowSocietyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.followSociety,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.JoinSocietyResponse> joinSociety(
    skilientcommunityv1community.JoinSocietyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.joinSociety,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.DecideJoinRequestResponse> decideJoinRequest(
    skilientcommunityv1community.DecideJoinRequestRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.decideJoinRequest,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.LeaveSocietyResponse> leaveSociety(
    skilientcommunityv1community.LeaveSocietyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.leaveSociety,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.InviteOfficerResponse> inviteOfficer(
    skilientcommunityv1community.InviteOfficerRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.inviteOfficer,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.OfferHandoverResponse> offerHandover(
    skilientcommunityv1community.OfferHandoverRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.offerHandover,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.AnswerSocietyInviteResponse> answerSocietyInvite(
    skilientcommunityv1community.AnswerSocietyInviteRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.answerSocietyInvite,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.MySocietyInvitesResponse> mySocietyInvites(
    skilientcommunityv1community.MySocietyInvitesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.mySocietyInvites,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.RemoveOfficerResponse> removeOfficer(
    skilientcommunityv1community.RemoveOfficerRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.removeOfficer,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ConfirmTerm: once a term has ended, the president confirms an officer's (another officer the president's).
  Future<skilientcommunityv1community.ConfirmTermResponse> confirmTerm(
    skilientcommunityv1community.ConfirmTermRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.confirmTerm,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.MyOfficerSocietiesResponse> myOfficerSocieties(
    skilientcommunityv1community.MyOfficerSocietiesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.myOfficerSocieties,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.SaveInductionRoundResponse> saveInductionRound(
    skilientcommunityv1community.SaveInductionRoundRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.saveInductionRound,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.PublishInductionRoundResponse> publishInductionRound(
    skilientcommunityv1community.PublishInductionRoundRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.publishInductionRound,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.InductionRoundPageResponse> inductionRoundPage(
    skilientcommunityv1community.InductionRoundPageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.inductionRoundPage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.ApplyInductionResponse> applyInduction(
    skilientcommunityv1community.ApplyInductionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.applyInduction,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DecideInductionApplication: shortlist | accept | decline. Seats are counted under the role's row lock.
  Future<skilientcommunityv1community.DecideInductionApplicationResponse> decideInductionApplication(
    skilientcommunityv1community.DecideInductionApplicationRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.decideInductionApplication,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.OpsSocietiesResponse> opsSocieties(
    skilientcommunityv1community.OpsSocietiesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.opsSocieties,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.OpsSocietyCaseResponse> opsSocietyCase(
    skilientcommunityv1community.OpsSocietyCaseRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.opsSocietyCase,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.ClaimSocietyResponse> claimSociety(
    skilientcommunityv1community.ClaimSocietyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.claimSociety,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DecideSociety: approve | more_info | reject | suspend | reinstate | pause_paid | resume_paid.
  Future<skilientcommunityv1community.DecideSocietyResponse> decideSociety(
    skilientcommunityv1community.DecideSocietyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.decideSociety,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SaveSocietyEvent creates a draft or edits one (officers of the host society).
  Future<skilientcommunityv1community.SaveSocietyEventResponse> saveSocietyEvent(
    skilientcommunityv1community.SaveSocietyEventRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.saveSocietyEvent,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PublishEvent publishes a draft and makes its event post (content's CreatePost, as the officer).
  Future<skilientcommunityv1community.PublishEventResponse> publishEvent(
    skilientcommunityv1community.PublishEventRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.publishEvent,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.CancelSocietyEventResponse> cancelSocietyEvent(
    skilientcommunityv1community.CancelSocietyEventRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.cancelSocietyEvent,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.EventEditPayloadResponse> eventEditPayload(
    skilientcommunityv1community.EventEditPayloadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.eventEditPayload,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.AnswerCohostResponse> answerCohost(
    skilientcommunityv1community.AnswerCohostRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.answerCohost,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SocietyEvents: upcoming | past | mine, the reader's university first.
  Future<skilientcommunityv1community.SocietyEventsResponse> societyEvents(
    skilientcommunityv1community.SocietyEventsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.societyEvents,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OrgEvents: drafts, upcoming and past events hosted by an outside organisation (December 2026 rework, part 3.4).
  Future<skilientcommunityv1community.OrgEventsResponse> orgEvents(
    skilientcommunityv1community.OrgEventsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.orgEvents,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.EventPageResponse> eventPage(
    skilientcommunityv1community.EventPageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.eventPage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.SocietyEventListResponse> societyEventList(
    skilientcommunityv1community.SocietyEventListRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.societyEventList,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RegisterEvent takes a seat under the ticket type's row lock (confirmed, held for a paid ticket, pending for
  /// manual approval, or the waitlist), so parallel registrations never oversell.
  Future<skilientcommunityv1community.RegisterEventResponse> registerEvent(
    skilientcommunityv1community.RegisterEventRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.registerEvent,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CancelRegistration frees the seat and promotes the waitlist in order, under the same lock.
  Future<skilientcommunityv1community.CancelRegistrationResponse> cancelRegistration(
    skilientcommunityv1community.CancelRegistrationRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.cancelRegistration,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.DecideRegistrationResponse> decideRegistration(
    skilientcommunityv1community.DecideRegistrationRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.decideRegistration,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.MyTicketsResponse> myTickets(
    skilientcommunityv1community.MyTicketsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.myTickets,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// EventTicket is the reader's ticket, with its signed payload once confirmed (never stored in replies).
  Future<skilientcommunityv1community.EventTicketResponse> eventTicket(
    skilientcommunityv1community.EventTicketRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.eventTicket,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ---- Guests: people without an account (December 2026 rework, part 3.2) ----
  /// PublicEvent is what a signed-out visitor sees: the whole page for a public event, a teaser for any other, and
  /// which addresses may register as guests. Not found for drafts and removed events.
  Future<skilientcommunityv1community.PublicEventResponse> publicEvent(
    skilientcommunityv1community.PublicEventRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.publicEvent,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// StartGuestRegistration checks the visitor's form, the bot check and the address's rule, and emails a 6-digit
  /// code (15 minutes, 5 tries). Limits per address and per network.
  Future<skilientcommunityv1community.StartGuestRegistrationResponse> startGuestRegistration(
    skilientcommunityv1community.StartGuestRegistrationRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.startGuestRegistration,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ConfirmGuestRegistration takes the seat under the ticket type's lock once the code matches: confirmed,
  /// pending for approval, or the waitlist. Its token opens the guest's ticket page (never stored in replies).
  Future<skilientcommunityv1community.ConfirmGuestRegistrationResponse> confirmGuestRegistration(
    skilientcommunityv1community.ConfirmGuestRegistrationRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.confirmGuestRegistration,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GuestTicket is the guest's ticket page by its token, with the signed QR once confirmed.
  Future<skilientcommunityv1community.GuestTicketResponse> guestTicket(
    skilientcommunityv1community.GuestTicketRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.guestTicket,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateGuestRegistration cancels the guest's registration (freeing the seat) or turns reminders and the host's
  /// messages off or on.
  Future<skilientcommunityv1community.UpdateGuestRegistrationResponse> updateGuestRegistration(
    skilientcommunityv1community.UpdateGuestRegistrationRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.updateGuestRegistration,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.EventManageResponse> eventManage(
    skilientcommunityv1community.EventManageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.eventManage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.AddEventStaffResponse> addEventStaff(
    skilientcommunityv1community.AddEventStaffRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.addEventStaff,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.RemoveEventStaffResponse> removeEventStaff(
    skilientcommunityv1community.RemoveEventStaffRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.removeEventStaff,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.MessageRegistrantsResponse> messageRegistrants(
    skilientcommunityv1community.MessageRegistrantsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.messageRegistrants,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.SubmitEventFeedbackResponse> submitEventFeedback(
    skilientcommunityv1community.SubmitEventFeedbackRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.submitEventFeedback,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CheckInScan checks a signed ticket in once; a second scan answers with the first time (amber).
  Future<skilientcommunityv1community.CheckInScanResponse> checkInScan(
    skilientcommunityv1community.CheckInScanRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.checkInScan,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.CheckInSearchResponse> checkInSearch(
    skilientcommunityv1community.CheckInSearchRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.checkInSearch,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CheckInPerson checks in a registered person, or registers an eligible walk-in on a free seat.
  Future<skilientcommunityv1community.CheckInPersonResponse> checkInPerson(
    skilientcommunityv1community.CheckInPersonRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.checkInPerson,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CheckInEmail adds a walk-in by university email (an account is checked in; anyone else is kept for the claim).
  Future<skilientcommunityv1community.CheckInEmailResponse> checkInEmail(
    skilientcommunityv1community.CheckInEmailRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.checkInEmail,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.EventHeadcountResponse> eventHeadcount(
    skilientcommunityv1community.EventHeadcountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.eventHeadcount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SocietyEventCode is the rotating self check-in code (30-second windows).
  Future<skilientcommunityv1community.SocietyEventCodeResponse> societyEventCode(
    skilientcommunityv1community.SocietyEventCodeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.societyEventCode,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.SelfCheckInResponse> selfCheckIn(
    skilientcommunityv1community.SelfCheckInRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.selfCheckIn,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.CloseoutPageResponse> closeoutPage(
    skilientcommunityv1community.CloseoutPageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.closeoutPage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.FixAttendanceResponse> fixAttendance(
    skilientcommunityv1community.FixAttendanceRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.fixAttendance,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.SetEventResultResponse> setEventResult(
    skilientcommunityv1community.SetEventResultRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.setEventResult,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.LogVolunteerHoursResponse> logVolunteerHours(
    skilientcommunityv1community.LogVolunteerHoursRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.logVolunteerHours,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// IssueEventEntries stores the close-out and hands it to credentials (event.closed) in one transaction.
  Future<skilientcommunityv1community.IssueEventEntriesResponse> issueEventEntries(
    skilientcommunityv1community.IssueEventEntriesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.issueEventEntries,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.EventAttendeesRowsResponse> eventAttendeesRows(
    skilientcommunityv1community.EventAttendeesRowsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.eventAttendeesRows,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.ProposePaymentMethodResponse> proposePaymentMethod(
    skilientcommunityv1community.ProposePaymentMethodRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.proposePaymentMethod,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ConfirmPaymentMethod: a second officer confirms (or rejects); the proposer can't.
  Future<skilientcommunityv1community.ConfirmPaymentMethodResponse> confirmPaymentMethod(
    skilientcommunityv1community.ConfirmPaymentMethodRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.confirmPaymentMethod,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.PaymentDetailsPageResponse> paymentDetailsPage(
    skilientcommunityv1community.PaymentDetailsPageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.paymentDetailsPage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.TicketPaymentResponse> ticketPayment(
    skilientcommunityv1community.TicketPaymentRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.ticketPayment,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.SubmitReceiptResponse> submitReceipt(
    skilientcommunityv1community.SubmitReceiptRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.submitReceipt,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.PaymentsReviewResponse> paymentsReview(
    skilientcommunityv1community.PaymentsReviewRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.paymentsReview,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.ReviewPaymentResponse> reviewPayment(
    skilientcommunityv1community.ReviewPaymentRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.reviewPayment,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.RaisePaymentIssueResponse> raisePaymentIssue(
    skilientcommunityv1community.RaisePaymentIssueRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.raisePaymentIssue,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.MarkRefundSentResponse> markRefundSent(
    skilientcommunityv1community.MarkRefundSentRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.markRefundSent,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcommunityv1community.ConfirmRefundResponse> confirmRefund(
    skilientcommunityv1community.ConfirmRefundRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.confirmRefund,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SocietyCards is the society block on post cards (content) and the society labels on suggestions (people):
  /// id, name, slug, logo. At most 200. One database trip.
  Future<skilientcommunityv1community.SocietyCardsResponse> societyCards(
    skilientcommunityv1community.SocietyCardsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.societyCards,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CanListenEvent: may this user listen to event:{id} (the live headcount)? Event officers and staff (realtime).
  Future<skilientcommunityv1community.CanListenEventResponse> canListenEvent(
    skilientcommunityv1community.CanListenEventRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.canListenEvent,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RecordFacts is what the Record's entries need that event.closed and society.term_changed don't carry
  /// (credentials): event titles, term titles, result labels, walk-ins' addresses (for the account check and the
  /// claim) and society names and slugs. At most 200 of each.
  Future<skilientcommunityv1community.RecordFactsResponse> recordFacts(
    skilientcommunityv1community.RecordFactsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.recordFacts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// NoticeFacts: what notify's society and event notices snapshot (W9): societies (name, slug, status reason),
  /// events (title, start, cancel reason), rounds (title, deadline), induction applications (team, note), payments
  /// (reference, reason), event messages (body, first 300 characters), invites (title), registrations (paid,
  /// waitlist position) and officers per society. At most 200 of each.
  Future<skilientcommunityv1community.NoticeFactsResponse> noticeFacts(
    skilientcommunityv1community.NoticeFactsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.noticeFacts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GuestContacts is notify's read for guests' emails (December 2026 rework, part 3.2): per registration, the
  /// guest's address and name, the event, the status and the ticket page's token. At most 200. Erased guests are left out.
  Future<skilientcommunityv1community.GuestContactsResponse> guestContacts(
    skilientcommunityv1community.GuestContactsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.guestContacts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  Future<skilientcommunityv1community.ReportTargetsResponse> reportTargets(
    skilientcommunityv1community.ReportTargetsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.reportTargets,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// StartPaidTicketCheckout: holds a paid ticket for 15 minutes and opens a billing checkout session (part 3b).
  Future<skilientcommunityv1community.StartPaidTicketCheckoutResponse> startPaidTicketCheckout(
    skilientcommunityv1community.StartPaidTicketCheckoutRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CommunityService.startPaidTicketCheckout,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
