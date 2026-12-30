//
//  Generated code. Do not modify.
//  source: skilient/community/v1/community.proto
//

import "package:connectrpc/connect.dart" as connect;
import "community.pb.dart" as skilientcommunityv1community;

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
abstract final class CommunityService {
  /// Fully-qualified name of the CommunityService service.
  static const name = 'skilient.community.v1.CommunityService';

  /// SocietyNameCheck: is a society with this name (by its name key) already listed at the reader's university?
  static const societyNameCheck = connect.Spec(
    '/$name/SocietyNameCheck',
    connect.StreamType.unary,
    skilientcommunityv1community.SocietyNameCheckRequest.new,
    skilientcommunityv1community.SocietyNameCheckResponse.new,
  );

  /// RequestSociety lists a new society as pending, with its proof (a document in media or an official link).
  static const requestSociety = connect.Spec(
    '/$name/RequestSociety',
    connect.StreamType.unary,
    skilientcommunityv1community.RequestSocietyRequest.new,
    skilientcommunityv1community.RequestSocietyResponse.new,
  );

  /// ResubmitSociety: after "more info", the requester edits and sends it back for review.
  static const resubmitSociety = connect.Spec(
    '/$name/ResubmitSociety',
    connect.StreamType.unary,
    skilientcommunityv1community.ResubmitSocietyRequest.new,
    skilientcommunityv1community.ResubmitSocietyResponse.new,
  );

  static const mySocietyRequests = connect.Spec(
    '/$name/MySocietyRequests',
    connect.StreamType.unary,
    skilientcommunityv1community.MySocietyRequestsRequest.new,
    skilientcommunityv1community.MySocietyRequestsResponse.new,
  );

  static const setSocietyImages = connect.Spec(
    '/$name/SetSocietyImages',
    connect.StreamType.unary,
    skilientcommunityv1community.SetSocietyImagesRequest.new,
    skilientcommunityv1community.SetSocietyImagesResponse.new,
  );

  static const updateSociety = connect.Spec(
    '/$name/UpdateSociety',
    connect.StreamType.unary,
    skilientcommunityv1community.UpdateSocietyRequest.new,
    skilientcommunityv1community.UpdateSocietyResponse.new,
  );

  static const setMembershipMode = connect.Spec(
    '/$name/SetMembershipMode',
    connect.StreamType.unary,
    skilientcommunityv1community.SetMembershipModeRequest.new,
    skilientcommunityv1community.SetMembershipModeResponse.new,
  );

  /// SocietiesDirectory: verified societies (the reader's university first), and the reader's requests.
  static const societiesDirectory = connect.Spec(
    '/$name/SocietiesDirectory',
    connect.StreamType.unary,
    skilientcommunityv1community.SocietiesDirectoryRequest.new,
    skilientcommunityv1community.SocietiesDirectoryResponse.new,
  );

  static const societyPage = connect.Spec(
    '/$name/SocietyPage',
    connect.StreamType.unary,
    skilientcommunityv1community.SocietyPageRequest.new,
    skilientcommunityv1community.SocietyPageResponse.new,
  );

  /// SocietyManage is the officers' view: members, join requests, invites, terms.
  static const societyManage = connect.Spec(
    '/$name/SocietyManage',
    connect.StreamType.unary,
    skilientcommunityv1community.SocietyManageRequest.new,
    skilientcommunityv1community.SocietyManageResponse.new,
  );

  static const followSociety = connect.Spec(
    '/$name/FollowSociety',
    connect.StreamType.unary,
    skilientcommunityv1community.FollowSocietyRequest.new,
    skilientcommunityv1community.FollowSocietyResponse.new,
  );

  static const joinSociety = connect.Spec(
    '/$name/JoinSociety',
    connect.StreamType.unary,
    skilientcommunityv1community.JoinSocietyRequest.new,
    skilientcommunityv1community.JoinSocietyResponse.new,
  );

  static const decideJoinRequest = connect.Spec(
    '/$name/DecideJoinRequest',
    connect.StreamType.unary,
    skilientcommunityv1community.DecideJoinRequestRequest.new,
    skilientcommunityv1community.DecideJoinRequestResponse.new,
  );

  static const leaveSociety = connect.Spec(
    '/$name/LeaveSociety',
    connect.StreamType.unary,
    skilientcommunityv1community.LeaveSocietyRequest.new,
    skilientcommunityv1community.LeaveSocietyResponse.new,
  );

  static const inviteOfficer = connect.Spec(
    '/$name/InviteOfficer',
    connect.StreamType.unary,
    skilientcommunityv1community.InviteOfficerRequest.new,
    skilientcommunityv1community.InviteOfficerResponse.new,
  );

  static const offerHandover = connect.Spec(
    '/$name/OfferHandover',
    connect.StreamType.unary,
    skilientcommunityv1community.OfferHandoverRequest.new,
    skilientcommunityv1community.OfferHandoverResponse.new,
  );

  static const answerSocietyInvite = connect.Spec(
    '/$name/AnswerSocietyInvite',
    connect.StreamType.unary,
    skilientcommunityv1community.AnswerSocietyInviteRequest.new,
    skilientcommunityv1community.AnswerSocietyInviteResponse.new,
  );

  static const mySocietyInvites = connect.Spec(
    '/$name/MySocietyInvites',
    connect.StreamType.unary,
    skilientcommunityv1community.MySocietyInvitesRequest.new,
    skilientcommunityv1community.MySocietyInvitesResponse.new,
  );

  static const removeOfficer = connect.Spec(
    '/$name/RemoveOfficer',
    connect.StreamType.unary,
    skilientcommunityv1community.RemoveOfficerRequest.new,
    skilientcommunityv1community.RemoveOfficerResponse.new,
  );

  /// ConfirmTerm: once a term has ended, the president confirms an officer's (another officer the president's).
  static const confirmTerm = connect.Spec(
    '/$name/ConfirmTerm',
    connect.StreamType.unary,
    skilientcommunityv1community.ConfirmTermRequest.new,
    skilientcommunityv1community.ConfirmTermResponse.new,
  );

  static const myOfficerSocieties = connect.Spec(
    '/$name/MyOfficerSocieties',
    connect.StreamType.unary,
    skilientcommunityv1community.MyOfficerSocietiesRequest.new,
    skilientcommunityv1community.MyOfficerSocietiesResponse.new,
  );

  static const saveInductionRound = connect.Spec(
    '/$name/SaveInductionRound',
    connect.StreamType.unary,
    skilientcommunityv1community.SaveInductionRoundRequest.new,
    skilientcommunityv1community.SaveInductionRoundResponse.new,
  );

  static const publishInductionRound = connect.Spec(
    '/$name/PublishInductionRound',
    connect.StreamType.unary,
    skilientcommunityv1community.PublishInductionRoundRequest.new,
    skilientcommunityv1community.PublishInductionRoundResponse.new,
  );

  static const inductionRoundPage = connect.Spec(
    '/$name/InductionRoundPage',
    connect.StreamType.unary,
    skilientcommunityv1community.InductionRoundPageRequest.new,
    skilientcommunityv1community.InductionRoundPageResponse.new,
  );

  static const applyInduction = connect.Spec(
    '/$name/ApplyInduction',
    connect.StreamType.unary,
    skilientcommunityv1community.ApplyInductionRequest.new,
    skilientcommunityv1community.ApplyInductionResponse.new,
  );

  /// DecideInductionApplication: shortlist | accept | decline. Seats are counted under the role's row lock.
  static const decideInductionApplication = connect.Spec(
    '/$name/DecideInductionApplication',
    connect.StreamType.unary,
    skilientcommunityv1community.DecideInductionApplicationRequest.new,
    skilientcommunityv1community.DecideInductionApplicationResponse.new,
  );

  static const opsSocieties = connect.Spec(
    '/$name/OpsSocieties',
    connect.StreamType.unary,
    skilientcommunityv1community.OpsSocietiesRequest.new,
    skilientcommunityv1community.OpsSocietiesResponse.new,
  );

  static const opsSocietyCase = connect.Spec(
    '/$name/OpsSocietyCase',
    connect.StreamType.unary,
    skilientcommunityv1community.OpsSocietyCaseRequest.new,
    skilientcommunityv1community.OpsSocietyCaseResponse.new,
  );

  static const claimSociety = connect.Spec(
    '/$name/ClaimSociety',
    connect.StreamType.unary,
    skilientcommunityv1community.ClaimSocietyRequest.new,
    skilientcommunityv1community.ClaimSocietyResponse.new,
  );

  /// DecideSociety: approve | more_info | reject | suspend | reinstate | pause_paid | resume_paid.
  static const decideSociety = connect.Spec(
    '/$name/DecideSociety',
    connect.StreamType.unary,
    skilientcommunityv1community.DecideSocietyRequest.new,
    skilientcommunityv1community.DecideSocietyResponse.new,
  );

  /// SaveSocietyEvent creates a draft or edits one (officers of the host society).
  static const saveSocietyEvent = connect.Spec(
    '/$name/SaveSocietyEvent',
    connect.StreamType.unary,
    skilientcommunityv1community.SaveSocietyEventRequest.new,
    skilientcommunityv1community.SaveSocietyEventResponse.new,
  );

  /// PublishEvent publishes a draft and makes its event post (content's CreatePost, as the officer).
  static const publishEvent = connect.Spec(
    '/$name/PublishEvent',
    connect.StreamType.unary,
    skilientcommunityv1community.PublishEventRequest.new,
    skilientcommunityv1community.PublishEventResponse.new,
  );

  static const cancelSocietyEvent = connect.Spec(
    '/$name/CancelSocietyEvent',
    connect.StreamType.unary,
    skilientcommunityv1community.CancelSocietyEventRequest.new,
    skilientcommunityv1community.CancelSocietyEventResponse.new,
  );

  static const eventEditPayload = connect.Spec(
    '/$name/EventEditPayload',
    connect.StreamType.unary,
    skilientcommunityv1community.EventEditPayloadRequest.new,
    skilientcommunityv1community.EventEditPayloadResponse.new,
  );

  static const answerCohost = connect.Spec(
    '/$name/AnswerCohost',
    connect.StreamType.unary,
    skilientcommunityv1community.AnswerCohostRequest.new,
    skilientcommunityv1community.AnswerCohostResponse.new,
  );

  /// SocietyEvents: upcoming | past | mine, the reader's university first.
  static const societyEvents = connect.Spec(
    '/$name/SocietyEvents',
    connect.StreamType.unary,
    skilientcommunityv1community.SocietyEventsRequest.new,
    skilientcommunityv1community.SocietyEventsResponse.new,
  );

  /// OrgEvents: drafts, upcoming and past events hosted by an outside organisation (December 2026 rework, part 3.4).
  static const orgEvents = connect.Spec(
    '/$name/OrgEvents',
    connect.StreamType.unary,
    skilientcommunityv1community.OrgEventsRequest.new,
    skilientcommunityv1community.OrgEventsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const eventPage = connect.Spec(
    '/$name/EventPage',
    connect.StreamType.unary,
    skilientcommunityv1community.EventPageRequest.new,
    skilientcommunityv1community.EventPageResponse.new,
  );

  static const societyEventList = connect.Spec(
    '/$name/SocietyEventList',
    connect.StreamType.unary,
    skilientcommunityv1community.SocietyEventListRequest.new,
    skilientcommunityv1community.SocietyEventListResponse.new,
  );

  /// RegisterEvent takes a seat under the ticket type's row lock (confirmed, held for a paid ticket, pending for
  /// manual approval, or the waitlist), so parallel registrations never oversell.
  static const registerEvent = connect.Spec(
    '/$name/RegisterEvent',
    connect.StreamType.unary,
    skilientcommunityv1community.RegisterEventRequest.new,
    skilientcommunityv1community.RegisterEventResponse.new,
  );

  /// CancelRegistration frees the seat and promotes the waitlist in order, under the same lock.
  static const cancelRegistration = connect.Spec(
    '/$name/CancelRegistration',
    connect.StreamType.unary,
    skilientcommunityv1community.CancelRegistrationRequest.new,
    skilientcommunityv1community.CancelRegistrationResponse.new,
  );

  static const decideRegistration = connect.Spec(
    '/$name/DecideRegistration',
    connect.StreamType.unary,
    skilientcommunityv1community.DecideRegistrationRequest.new,
    skilientcommunityv1community.DecideRegistrationResponse.new,
  );

  static const myTickets = connect.Spec(
    '/$name/MyTickets',
    connect.StreamType.unary,
    skilientcommunityv1community.MyTicketsRequest.new,
    skilientcommunityv1community.MyTicketsResponse.new,
  );

  /// EventTicket is the reader's ticket, with its signed payload once confirmed (never stored in replies).
  static const eventTicket = connect.Spec(
    '/$name/EventTicket',
    connect.StreamType.unary,
    skilientcommunityv1community.EventTicketRequest.new,
    skilientcommunityv1community.EventTicketResponse.new,
  );

  /// ---- Guests: people without an account (December 2026 rework, part 3.2) ----
  /// PublicEvent is what a signed-out visitor sees: the whole page for a public event, a teaser for any other, and
  /// which addresses may register as guests. Not found for drafts and removed events.
  static const publicEvent = connect.Spec(
    '/$name/PublicEvent',
    connect.StreamType.unary,
    skilientcommunityv1community.PublicEventRequest.new,
    skilientcommunityv1community.PublicEventResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// StartGuestRegistration checks the visitor's form, the bot check and the address's rule, and emails a 6-digit
  /// code (15 minutes, 5 tries). Limits per address and per network.
  static const startGuestRegistration = connect.Spec(
    '/$name/StartGuestRegistration',
    connect.StreamType.unary,
    skilientcommunityv1community.StartGuestRegistrationRequest.new,
    skilientcommunityv1community.StartGuestRegistrationResponse.new,
  );

  /// ConfirmGuestRegistration takes the seat under the ticket type's lock once the code matches: confirmed,
  /// pending for approval, or the waitlist. Its token opens the guest's ticket page (never stored in replies).
  static const confirmGuestRegistration = connect.Spec(
    '/$name/ConfirmGuestRegistration',
    connect.StreamType.unary,
    skilientcommunityv1community.ConfirmGuestRegistrationRequest.new,
    skilientcommunityv1community.ConfirmGuestRegistrationResponse.new,
  );

  /// GuestTicket is the guest's ticket page by its token, with the signed QR once confirmed.
  static const guestTicket = connect.Spec(
    '/$name/GuestTicket',
    connect.StreamType.unary,
    skilientcommunityv1community.GuestTicketRequest.new,
    skilientcommunityv1community.GuestTicketResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// UpdateGuestRegistration cancels the guest's registration (freeing the seat) or turns reminders and the host's
  /// messages off or on.
  static const updateGuestRegistration = connect.Spec(
    '/$name/UpdateGuestRegistration',
    connect.StreamType.unary,
    skilientcommunityv1community.UpdateGuestRegistrationRequest.new,
    skilientcommunityv1community.UpdateGuestRegistrationResponse.new,
  );

  static const eventManage = connect.Spec(
    '/$name/EventManage',
    connect.StreamType.unary,
    skilientcommunityv1community.EventManageRequest.new,
    skilientcommunityv1community.EventManageResponse.new,
  );

  static const addEventStaff = connect.Spec(
    '/$name/AddEventStaff',
    connect.StreamType.unary,
    skilientcommunityv1community.AddEventStaffRequest.new,
    skilientcommunityv1community.AddEventStaffResponse.new,
  );

  static const removeEventStaff = connect.Spec(
    '/$name/RemoveEventStaff',
    connect.StreamType.unary,
    skilientcommunityv1community.RemoveEventStaffRequest.new,
    skilientcommunityv1community.RemoveEventStaffResponse.new,
  );

  static const messageRegistrants = connect.Spec(
    '/$name/MessageRegistrants',
    connect.StreamType.unary,
    skilientcommunityv1community.MessageRegistrantsRequest.new,
    skilientcommunityv1community.MessageRegistrantsResponse.new,
  );

  static const submitEventFeedback = connect.Spec(
    '/$name/SubmitEventFeedback',
    connect.StreamType.unary,
    skilientcommunityv1community.SubmitEventFeedbackRequest.new,
    skilientcommunityv1community.SubmitEventFeedbackResponse.new,
  );

  /// CheckInScan checks a signed ticket in once; a second scan answers with the first time (amber).
  static const checkInScan = connect.Spec(
    '/$name/CheckInScan',
    connect.StreamType.unary,
    skilientcommunityv1community.CheckInScanRequest.new,
    skilientcommunityv1community.CheckInScanResponse.new,
  );

  static const checkInSearch = connect.Spec(
    '/$name/CheckInSearch',
    connect.StreamType.unary,
    skilientcommunityv1community.CheckInSearchRequest.new,
    skilientcommunityv1community.CheckInSearchResponse.new,
  );

  /// CheckInPerson checks in a registered person, or registers an eligible walk-in on a free seat.
  static const checkInPerson = connect.Spec(
    '/$name/CheckInPerson',
    connect.StreamType.unary,
    skilientcommunityv1community.CheckInPersonRequest.new,
    skilientcommunityv1community.CheckInPersonResponse.new,
  );

  /// CheckInEmail adds a walk-in by university email (an account is checked in; anyone else is kept for the claim).
  static const checkInEmail = connect.Spec(
    '/$name/CheckInEmail',
    connect.StreamType.unary,
    skilientcommunityv1community.CheckInEmailRequest.new,
    skilientcommunityv1community.CheckInEmailResponse.new,
  );

  static const eventHeadcount = connect.Spec(
    '/$name/EventHeadcount',
    connect.StreamType.unary,
    skilientcommunityv1community.EventHeadcountRequest.new,
    skilientcommunityv1community.EventHeadcountResponse.new,
  );

  /// SocietyEventCode is the rotating self check-in code (30-second windows).
  static const societyEventCode = connect.Spec(
    '/$name/SocietyEventCode',
    connect.StreamType.unary,
    skilientcommunityv1community.SocietyEventCodeRequest.new,
    skilientcommunityv1community.SocietyEventCodeResponse.new,
  );

  static const selfCheckIn = connect.Spec(
    '/$name/SelfCheckIn',
    connect.StreamType.unary,
    skilientcommunityv1community.SelfCheckInRequest.new,
    skilientcommunityv1community.SelfCheckInResponse.new,
  );

  static const closeoutPage = connect.Spec(
    '/$name/CloseoutPage',
    connect.StreamType.unary,
    skilientcommunityv1community.CloseoutPageRequest.new,
    skilientcommunityv1community.CloseoutPageResponse.new,
  );

  static const fixAttendance = connect.Spec(
    '/$name/FixAttendance',
    connect.StreamType.unary,
    skilientcommunityv1community.FixAttendanceRequest.new,
    skilientcommunityv1community.FixAttendanceResponse.new,
  );

  static const setEventResult = connect.Spec(
    '/$name/SetEventResult',
    connect.StreamType.unary,
    skilientcommunityv1community.SetEventResultRequest.new,
    skilientcommunityv1community.SetEventResultResponse.new,
  );

  static const logVolunteerHours = connect.Spec(
    '/$name/LogVolunteerHours',
    connect.StreamType.unary,
    skilientcommunityv1community.LogVolunteerHoursRequest.new,
    skilientcommunityv1community.LogVolunteerHoursResponse.new,
  );

  /// IssueEventEntries stores the close-out and hands it to credentials (event.closed) in one transaction.
  static const issueEventEntries = connect.Spec(
    '/$name/IssueEventEntries',
    connect.StreamType.unary,
    skilientcommunityv1community.IssueEventEntriesRequest.new,
    skilientcommunityv1community.IssueEventEntriesResponse.new,
  );

  static const eventAttendeesRows = connect.Spec(
    '/$name/EventAttendeesRows',
    connect.StreamType.unary,
    skilientcommunityv1community.EventAttendeesRowsRequest.new,
    skilientcommunityv1community.EventAttendeesRowsResponse.new,
  );

  static const proposePaymentMethod = connect.Spec(
    '/$name/ProposePaymentMethod',
    connect.StreamType.unary,
    skilientcommunityv1community.ProposePaymentMethodRequest.new,
    skilientcommunityv1community.ProposePaymentMethodResponse.new,
  );

  /// ConfirmPaymentMethod: a second officer confirms (or rejects); the proposer can't.
  static const confirmPaymentMethod = connect.Spec(
    '/$name/ConfirmPaymentMethod',
    connect.StreamType.unary,
    skilientcommunityv1community.ConfirmPaymentMethodRequest.new,
    skilientcommunityv1community.ConfirmPaymentMethodResponse.new,
  );

  static const paymentDetailsPage = connect.Spec(
    '/$name/PaymentDetailsPage',
    connect.StreamType.unary,
    skilientcommunityv1community.PaymentDetailsPageRequest.new,
    skilientcommunityv1community.PaymentDetailsPageResponse.new,
  );

  static const ticketPayment = connect.Spec(
    '/$name/TicketPayment',
    connect.StreamType.unary,
    skilientcommunityv1community.TicketPaymentRequest.new,
    skilientcommunityv1community.TicketPaymentResponse.new,
  );

  static const submitReceipt = connect.Spec(
    '/$name/SubmitReceipt',
    connect.StreamType.unary,
    skilientcommunityv1community.SubmitReceiptRequest.new,
    skilientcommunityv1community.SubmitReceiptResponse.new,
  );

  static const paymentsReview = connect.Spec(
    '/$name/PaymentsReview',
    connect.StreamType.unary,
    skilientcommunityv1community.PaymentsReviewRequest.new,
    skilientcommunityv1community.PaymentsReviewResponse.new,
  );

  static const reviewPayment = connect.Spec(
    '/$name/ReviewPayment',
    connect.StreamType.unary,
    skilientcommunityv1community.ReviewPaymentRequest.new,
    skilientcommunityv1community.ReviewPaymentResponse.new,
  );

  static const raisePaymentIssue = connect.Spec(
    '/$name/RaisePaymentIssue',
    connect.StreamType.unary,
    skilientcommunityv1community.RaisePaymentIssueRequest.new,
    skilientcommunityv1community.RaisePaymentIssueResponse.new,
  );

  static const markRefundSent = connect.Spec(
    '/$name/MarkRefundSent',
    connect.StreamType.unary,
    skilientcommunityv1community.MarkRefundSentRequest.new,
    skilientcommunityv1community.MarkRefundSentResponse.new,
  );

  static const confirmRefund = connect.Spec(
    '/$name/ConfirmRefund',
    connect.StreamType.unary,
    skilientcommunityv1community.ConfirmRefundRequest.new,
    skilientcommunityv1community.ConfirmRefundResponse.new,
  );

  /// SocietyCards is the society block on post cards (content) and the society labels on suggestions (people):
  /// id, name, slug, logo. At most 200. One database trip.
  static const societyCards = connect.Spec(
    '/$name/SocietyCards',
    connect.StreamType.unary,
    skilientcommunityv1community.SocietyCardsRequest.new,
    skilientcommunityv1community.SocietyCardsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// CanListenEvent: may this user listen to event:{id} (the live headcount)? Event officers and staff (realtime).
  static const canListenEvent = connect.Spec(
    '/$name/CanListenEvent',
    connect.StreamType.unary,
    skilientcommunityv1community.CanListenEventRequest.new,
    skilientcommunityv1community.CanListenEventResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// RecordFacts is what the Record's entries need that event.closed and society.term_changed don't carry
  /// (credentials): event titles, term titles, result labels, walk-ins' addresses (for the account check and the
  /// claim) and society names and slugs. At most 200 of each.
  static const recordFacts = connect.Spec(
    '/$name/RecordFacts',
    connect.StreamType.unary,
    skilientcommunityv1community.RecordFactsRequest.new,
    skilientcommunityv1community.RecordFactsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// NoticeFacts: what notify's society and event notices snapshot (W9): societies (name, slug, status reason),
  /// events (title, start, cancel reason), rounds (title, deadline), induction applications (team, note), payments
  /// (reference, reason), event messages (body, first 300 characters), invites (title), registrations (paid,
  /// waitlist position) and officers per society. At most 200 of each.
  static const noticeFacts = connect.Spec(
    '/$name/NoticeFacts',
    connect.StreamType.unary,
    skilientcommunityv1community.NoticeFactsRequest.new,
    skilientcommunityv1community.NoticeFactsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// GuestContacts is notify's read for guests' emails (December 2026 rework, part 3.2): per registration, the
  /// guest's address and name, the event, the status and the ticket page's token. At most 200. Erased guests are left out.
  static const guestContacts = connect.Spec(
    '/$name/GuestContacts',
    connect.StreamType.unary,
    skilientcommunityv1community.GuestContactsRequest.new,
    skilientcommunityv1community.GuestContactsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  static const reportTargets = connect.Spec(
    '/$name/ReportTargets',
    connect.StreamType.unary,
    skilientcommunityv1community.ReportTargetsRequest.new,
    skilientcommunityv1community.ReportTargetsResponse.new,
  );

  /// StartPaidTicketCheckout: holds a paid ticket for 15 minutes and opens a billing checkout session (part 3b).
  static const startPaidTicketCheckout = connect.Spec(
    '/$name/StartPaidTicketCheckout',
    connect.StreamType.unary,
    skilientcommunityv1community.StartPaidTicketCheckoutRequest.new,
    skilientcommunityv1community.StartPaidTicketCheckoutResponse.new,
  );
}
