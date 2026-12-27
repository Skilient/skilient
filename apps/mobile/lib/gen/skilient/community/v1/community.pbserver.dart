// This is a generated file - do not edit.
//
// Generated from skilient/community/v1/community.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'community.pb.dart' as $0;
import 'community.pbjson.dart';

export 'community.pb.dart';

abstract class CommunityServiceBase extends $pb.GeneratedService {
  $async.Future<$0.SocietyNameCheckResponse> societyNameCheck(
      $pb.ServerContext ctx, $0.SocietyNameCheckRequest request);
  $async.Future<$0.RequestSocietyResponse> requestSociety(
      $pb.ServerContext ctx, $0.RequestSocietyRequest request);
  $async.Future<$0.ResubmitSocietyResponse> resubmitSociety(
      $pb.ServerContext ctx, $0.ResubmitSocietyRequest request);
  $async.Future<$0.MySocietyRequestsResponse> mySocietyRequests(
      $pb.ServerContext ctx, $0.MySocietyRequestsRequest request);
  $async.Future<$0.SetSocietyImagesResponse> setSocietyImages(
      $pb.ServerContext ctx, $0.SetSocietyImagesRequest request);
  $async.Future<$0.UpdateSocietyResponse> updateSociety(
      $pb.ServerContext ctx, $0.UpdateSocietyRequest request);
  $async.Future<$0.SetMembershipModeResponse> setMembershipMode(
      $pb.ServerContext ctx, $0.SetMembershipModeRequest request);
  $async.Future<$0.SocietiesDirectoryResponse> societiesDirectory(
      $pb.ServerContext ctx, $0.SocietiesDirectoryRequest request);
  $async.Future<$0.SocietyPageResponse> societyPage(
      $pb.ServerContext ctx, $0.SocietyPageRequest request);
  $async.Future<$0.SocietyManageResponse> societyManage(
      $pb.ServerContext ctx, $0.SocietyManageRequest request);
  $async.Future<$0.FollowSocietyResponse> followSociety(
      $pb.ServerContext ctx, $0.FollowSocietyRequest request);
  $async.Future<$0.JoinSocietyResponse> joinSociety(
      $pb.ServerContext ctx, $0.JoinSocietyRequest request);
  $async.Future<$0.DecideJoinRequestResponse> decideJoinRequest(
      $pb.ServerContext ctx, $0.DecideJoinRequestRequest request);
  $async.Future<$0.LeaveSocietyResponse> leaveSociety(
      $pb.ServerContext ctx, $0.LeaveSocietyRequest request);
  $async.Future<$0.InviteOfficerResponse> inviteOfficer(
      $pb.ServerContext ctx, $0.InviteOfficerRequest request);
  $async.Future<$0.OfferHandoverResponse> offerHandover(
      $pb.ServerContext ctx, $0.OfferHandoverRequest request);
  $async.Future<$0.AnswerSocietyInviteResponse> answerSocietyInvite(
      $pb.ServerContext ctx, $0.AnswerSocietyInviteRequest request);
  $async.Future<$0.MySocietyInvitesResponse> mySocietyInvites(
      $pb.ServerContext ctx, $0.MySocietyInvitesRequest request);
  $async.Future<$0.RemoveOfficerResponse> removeOfficer(
      $pb.ServerContext ctx, $0.RemoveOfficerRequest request);
  $async.Future<$0.ConfirmTermResponse> confirmTerm(
      $pb.ServerContext ctx, $0.ConfirmTermRequest request);
  $async.Future<$0.MyOfficerSocietiesResponse> myOfficerSocieties(
      $pb.ServerContext ctx, $0.MyOfficerSocietiesRequest request);
  $async.Future<$0.SaveInductionRoundResponse> saveInductionRound(
      $pb.ServerContext ctx, $0.SaveInductionRoundRequest request);
  $async.Future<$0.PublishInductionRoundResponse> publishInductionRound(
      $pb.ServerContext ctx, $0.PublishInductionRoundRequest request);
  $async.Future<$0.InductionRoundPageResponse> inductionRoundPage(
      $pb.ServerContext ctx, $0.InductionRoundPageRequest request);
  $async.Future<$0.ApplyInductionResponse> applyInduction(
      $pb.ServerContext ctx, $0.ApplyInductionRequest request);
  $async.Future<$0.DecideInductionApplicationResponse>
      decideInductionApplication(
          $pb.ServerContext ctx, $0.DecideInductionApplicationRequest request);
  $async.Future<$0.OpsSocietiesResponse> opsSocieties(
      $pb.ServerContext ctx, $0.OpsSocietiesRequest request);
  $async.Future<$0.OpsSocietyCaseResponse> opsSocietyCase(
      $pb.ServerContext ctx, $0.OpsSocietyCaseRequest request);
  $async.Future<$0.ClaimSocietyResponse> claimSociety(
      $pb.ServerContext ctx, $0.ClaimSocietyRequest request);
  $async.Future<$0.DecideSocietyResponse> decideSociety(
      $pb.ServerContext ctx, $0.DecideSocietyRequest request);
  $async.Future<$0.SaveSocietyEventResponse> saveSocietyEvent(
      $pb.ServerContext ctx, $0.SaveSocietyEventRequest request);
  $async.Future<$0.PublishEventResponse> publishEvent(
      $pb.ServerContext ctx, $0.PublishEventRequest request);
  $async.Future<$0.CancelSocietyEventResponse> cancelSocietyEvent(
      $pb.ServerContext ctx, $0.CancelSocietyEventRequest request);
  $async.Future<$0.EventEditPayloadResponse> eventEditPayload(
      $pb.ServerContext ctx, $0.EventEditPayloadRequest request);
  $async.Future<$0.AnswerCohostResponse> answerCohost(
      $pb.ServerContext ctx, $0.AnswerCohostRequest request);
  $async.Future<$0.SocietyEventsResponse> societyEvents(
      $pb.ServerContext ctx, $0.SocietyEventsRequest request);
  $async.Future<$0.OrgEventsResponse> orgEvents(
      $pb.ServerContext ctx, $0.OrgEventsRequest request);
  $async.Future<$0.EventPageResponse> eventPage(
      $pb.ServerContext ctx, $0.EventPageRequest request);
  $async.Future<$0.SocietyEventListResponse> societyEventList(
      $pb.ServerContext ctx, $0.SocietyEventListRequest request);
  $async.Future<$0.RegisterEventResponse> registerEvent(
      $pb.ServerContext ctx, $0.RegisterEventRequest request);
  $async.Future<$0.CancelRegistrationResponse> cancelRegistration(
      $pb.ServerContext ctx, $0.CancelRegistrationRequest request);
  $async.Future<$0.DecideRegistrationResponse> decideRegistration(
      $pb.ServerContext ctx, $0.DecideRegistrationRequest request);
  $async.Future<$0.MyTicketsResponse> myTickets(
      $pb.ServerContext ctx, $0.MyTicketsRequest request);
  $async.Future<$0.EventTicketResponse> eventTicket(
      $pb.ServerContext ctx, $0.EventTicketRequest request);
  $async.Future<$0.PublicEventResponse> publicEvent(
      $pb.ServerContext ctx, $0.PublicEventRequest request);
  $async.Future<$0.StartGuestRegistrationResponse> startGuestRegistration(
      $pb.ServerContext ctx, $0.StartGuestRegistrationRequest request);
  $async.Future<$0.ConfirmGuestRegistrationResponse> confirmGuestRegistration(
      $pb.ServerContext ctx, $0.ConfirmGuestRegistrationRequest request);
  $async.Future<$0.GuestTicketResponse> guestTicket(
      $pb.ServerContext ctx, $0.GuestTicketRequest request);
  $async.Future<$0.UpdateGuestRegistrationResponse> updateGuestRegistration(
      $pb.ServerContext ctx, $0.UpdateGuestRegistrationRequest request);
  $async.Future<$0.EventManageResponse> eventManage(
      $pb.ServerContext ctx, $0.EventManageRequest request);
  $async.Future<$0.AddEventStaffResponse> addEventStaff(
      $pb.ServerContext ctx, $0.AddEventStaffRequest request);
  $async.Future<$0.RemoveEventStaffResponse> removeEventStaff(
      $pb.ServerContext ctx, $0.RemoveEventStaffRequest request);
  $async.Future<$0.MessageRegistrantsResponse> messageRegistrants(
      $pb.ServerContext ctx, $0.MessageRegistrantsRequest request);
  $async.Future<$0.SubmitEventFeedbackResponse> submitEventFeedback(
      $pb.ServerContext ctx, $0.SubmitEventFeedbackRequest request);
  $async.Future<$0.CheckInScanResponse> checkInScan(
      $pb.ServerContext ctx, $0.CheckInScanRequest request);
  $async.Future<$0.CheckInSearchResponse> checkInSearch(
      $pb.ServerContext ctx, $0.CheckInSearchRequest request);
  $async.Future<$0.CheckInPersonResponse> checkInPerson(
      $pb.ServerContext ctx, $0.CheckInPersonRequest request);
  $async.Future<$0.CheckInEmailResponse> checkInEmail(
      $pb.ServerContext ctx, $0.CheckInEmailRequest request);
  $async.Future<$0.EventHeadcountResponse> eventHeadcount(
      $pb.ServerContext ctx, $0.EventHeadcountRequest request);
  $async.Future<$0.SocietyEventCodeResponse> societyEventCode(
      $pb.ServerContext ctx, $0.SocietyEventCodeRequest request);
  $async.Future<$0.SelfCheckInResponse> selfCheckIn(
      $pb.ServerContext ctx, $0.SelfCheckInRequest request);
  $async.Future<$0.CloseoutPageResponse> closeoutPage(
      $pb.ServerContext ctx, $0.CloseoutPageRequest request);
  $async.Future<$0.FixAttendanceResponse> fixAttendance(
      $pb.ServerContext ctx, $0.FixAttendanceRequest request);
  $async.Future<$0.SetEventResultResponse> setEventResult(
      $pb.ServerContext ctx, $0.SetEventResultRequest request);
  $async.Future<$0.LogVolunteerHoursResponse> logVolunteerHours(
      $pb.ServerContext ctx, $0.LogVolunteerHoursRequest request);
  $async.Future<$0.IssueEventEntriesResponse> issueEventEntries(
      $pb.ServerContext ctx, $0.IssueEventEntriesRequest request);
  $async.Future<$0.EventAttendeesRowsResponse> eventAttendeesRows(
      $pb.ServerContext ctx, $0.EventAttendeesRowsRequest request);
  $async.Future<$0.ProposePaymentMethodResponse> proposePaymentMethod(
      $pb.ServerContext ctx, $0.ProposePaymentMethodRequest request);
  $async.Future<$0.ConfirmPaymentMethodResponse> confirmPaymentMethod(
      $pb.ServerContext ctx, $0.ConfirmPaymentMethodRequest request);
  $async.Future<$0.PaymentDetailsPageResponse> paymentDetailsPage(
      $pb.ServerContext ctx, $0.PaymentDetailsPageRequest request);
  $async.Future<$0.TicketPaymentResponse> ticketPayment(
      $pb.ServerContext ctx, $0.TicketPaymentRequest request);
  $async.Future<$0.SubmitReceiptResponse> submitReceipt(
      $pb.ServerContext ctx, $0.SubmitReceiptRequest request);
  $async.Future<$0.PaymentsReviewResponse> paymentsReview(
      $pb.ServerContext ctx, $0.PaymentsReviewRequest request);
  $async.Future<$0.ReviewPaymentResponse> reviewPayment(
      $pb.ServerContext ctx, $0.ReviewPaymentRequest request);
  $async.Future<$0.RaisePaymentIssueResponse> raisePaymentIssue(
      $pb.ServerContext ctx, $0.RaisePaymentIssueRequest request);
  $async.Future<$0.MarkRefundSentResponse> markRefundSent(
      $pb.ServerContext ctx, $0.MarkRefundSentRequest request);
  $async.Future<$0.ConfirmRefundResponse> confirmRefund(
      $pb.ServerContext ctx, $0.ConfirmRefundRequest request);
  $async.Future<$0.SocietyCardsResponse> societyCards(
      $pb.ServerContext ctx, $0.SocietyCardsRequest request);
  $async.Future<$0.CanListenEventResponse> canListenEvent(
      $pb.ServerContext ctx, $0.CanListenEventRequest request);
  $async.Future<$0.RecordFactsResponse> recordFacts(
      $pb.ServerContext ctx, $0.RecordFactsRequest request);
  $async.Future<$0.NoticeFactsResponse> noticeFacts(
      $pb.ServerContext ctx, $0.NoticeFactsRequest request);
  $async.Future<$0.GuestContactsResponse> guestContacts(
      $pb.ServerContext ctx, $0.GuestContactsRequest request);
  $async.Future<$0.ReportTargetsResponse> reportTargets(
      $pb.ServerContext ctx, $0.ReportTargetsRequest request);
  $async.Future<$0.StartPaidTicketCheckoutResponse> startPaidTicketCheckout(
      $pb.ServerContext ctx, $0.StartPaidTicketCheckoutRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'SocietyNameCheck':
        return $0.SocietyNameCheckRequest();
      case 'RequestSociety':
        return $0.RequestSocietyRequest();
      case 'ResubmitSociety':
        return $0.ResubmitSocietyRequest();
      case 'MySocietyRequests':
        return $0.MySocietyRequestsRequest();
      case 'SetSocietyImages':
        return $0.SetSocietyImagesRequest();
      case 'UpdateSociety':
        return $0.UpdateSocietyRequest();
      case 'SetMembershipMode':
        return $0.SetMembershipModeRequest();
      case 'SocietiesDirectory':
        return $0.SocietiesDirectoryRequest();
      case 'SocietyPage':
        return $0.SocietyPageRequest();
      case 'SocietyManage':
        return $0.SocietyManageRequest();
      case 'FollowSociety':
        return $0.FollowSocietyRequest();
      case 'JoinSociety':
        return $0.JoinSocietyRequest();
      case 'DecideJoinRequest':
        return $0.DecideJoinRequestRequest();
      case 'LeaveSociety':
        return $0.LeaveSocietyRequest();
      case 'InviteOfficer':
        return $0.InviteOfficerRequest();
      case 'OfferHandover':
        return $0.OfferHandoverRequest();
      case 'AnswerSocietyInvite':
        return $0.AnswerSocietyInviteRequest();
      case 'MySocietyInvites':
        return $0.MySocietyInvitesRequest();
      case 'RemoveOfficer':
        return $0.RemoveOfficerRequest();
      case 'ConfirmTerm':
        return $0.ConfirmTermRequest();
      case 'MyOfficerSocieties':
        return $0.MyOfficerSocietiesRequest();
      case 'SaveInductionRound':
        return $0.SaveInductionRoundRequest();
      case 'PublishInductionRound':
        return $0.PublishInductionRoundRequest();
      case 'InductionRoundPage':
        return $0.InductionRoundPageRequest();
      case 'ApplyInduction':
        return $0.ApplyInductionRequest();
      case 'DecideInductionApplication':
        return $0.DecideInductionApplicationRequest();
      case 'OpsSocieties':
        return $0.OpsSocietiesRequest();
      case 'OpsSocietyCase':
        return $0.OpsSocietyCaseRequest();
      case 'ClaimSociety':
        return $0.ClaimSocietyRequest();
      case 'DecideSociety':
        return $0.DecideSocietyRequest();
      case 'SaveSocietyEvent':
        return $0.SaveSocietyEventRequest();
      case 'PublishEvent':
        return $0.PublishEventRequest();
      case 'CancelSocietyEvent':
        return $0.CancelSocietyEventRequest();
      case 'EventEditPayload':
        return $0.EventEditPayloadRequest();
      case 'AnswerCohost':
        return $0.AnswerCohostRequest();
      case 'SocietyEvents':
        return $0.SocietyEventsRequest();
      case 'OrgEvents':
        return $0.OrgEventsRequest();
      case 'EventPage':
        return $0.EventPageRequest();
      case 'SocietyEventList':
        return $0.SocietyEventListRequest();
      case 'RegisterEvent':
        return $0.RegisterEventRequest();
      case 'CancelRegistration':
        return $0.CancelRegistrationRequest();
      case 'DecideRegistration':
        return $0.DecideRegistrationRequest();
      case 'MyTickets':
        return $0.MyTicketsRequest();
      case 'EventTicket':
        return $0.EventTicketRequest();
      case 'PublicEvent':
        return $0.PublicEventRequest();
      case 'StartGuestRegistration':
        return $0.StartGuestRegistrationRequest();
      case 'ConfirmGuestRegistration':
        return $0.ConfirmGuestRegistrationRequest();
      case 'GuestTicket':
        return $0.GuestTicketRequest();
      case 'UpdateGuestRegistration':
        return $0.UpdateGuestRegistrationRequest();
      case 'EventManage':
        return $0.EventManageRequest();
      case 'AddEventStaff':
        return $0.AddEventStaffRequest();
      case 'RemoveEventStaff':
        return $0.RemoveEventStaffRequest();
      case 'MessageRegistrants':
        return $0.MessageRegistrantsRequest();
      case 'SubmitEventFeedback':
        return $0.SubmitEventFeedbackRequest();
      case 'CheckInScan':
        return $0.CheckInScanRequest();
      case 'CheckInSearch':
        return $0.CheckInSearchRequest();
      case 'CheckInPerson':
        return $0.CheckInPersonRequest();
      case 'CheckInEmail':
        return $0.CheckInEmailRequest();
      case 'EventHeadcount':
        return $0.EventHeadcountRequest();
      case 'SocietyEventCode':
        return $0.SocietyEventCodeRequest();
      case 'SelfCheckIn':
        return $0.SelfCheckInRequest();
      case 'CloseoutPage':
        return $0.CloseoutPageRequest();
      case 'FixAttendance':
        return $0.FixAttendanceRequest();
      case 'SetEventResult':
        return $0.SetEventResultRequest();
      case 'LogVolunteerHours':
        return $0.LogVolunteerHoursRequest();
      case 'IssueEventEntries':
        return $0.IssueEventEntriesRequest();
      case 'EventAttendeesRows':
        return $0.EventAttendeesRowsRequest();
      case 'ProposePaymentMethod':
        return $0.ProposePaymentMethodRequest();
      case 'ConfirmPaymentMethod':
        return $0.ConfirmPaymentMethodRequest();
      case 'PaymentDetailsPage':
        return $0.PaymentDetailsPageRequest();
      case 'TicketPayment':
        return $0.TicketPaymentRequest();
      case 'SubmitReceipt':
        return $0.SubmitReceiptRequest();
      case 'PaymentsReview':
        return $0.PaymentsReviewRequest();
      case 'ReviewPayment':
        return $0.ReviewPaymentRequest();
      case 'RaisePaymentIssue':
        return $0.RaisePaymentIssueRequest();
      case 'MarkRefundSent':
        return $0.MarkRefundSentRequest();
      case 'ConfirmRefund':
        return $0.ConfirmRefundRequest();
      case 'SocietyCards':
        return $0.SocietyCardsRequest();
      case 'CanListenEvent':
        return $0.CanListenEventRequest();
      case 'RecordFacts':
        return $0.RecordFactsRequest();
      case 'NoticeFacts':
        return $0.NoticeFactsRequest();
      case 'GuestContacts':
        return $0.GuestContactsRequest();
      case 'ReportTargets':
        return $0.ReportTargetsRequest();
      case 'StartPaidTicketCheckout':
        return $0.StartPaidTicketCheckoutRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'SocietyNameCheck':
        return societyNameCheck(ctx, request as $0.SocietyNameCheckRequest);
      case 'RequestSociety':
        return requestSociety(ctx, request as $0.RequestSocietyRequest);
      case 'ResubmitSociety':
        return resubmitSociety(ctx, request as $0.ResubmitSocietyRequest);
      case 'MySocietyRequests':
        return mySocietyRequests(ctx, request as $0.MySocietyRequestsRequest);
      case 'SetSocietyImages':
        return setSocietyImages(ctx, request as $0.SetSocietyImagesRequest);
      case 'UpdateSociety':
        return updateSociety(ctx, request as $0.UpdateSocietyRequest);
      case 'SetMembershipMode':
        return setMembershipMode(ctx, request as $0.SetMembershipModeRequest);
      case 'SocietiesDirectory':
        return societiesDirectory(ctx, request as $0.SocietiesDirectoryRequest);
      case 'SocietyPage':
        return societyPage(ctx, request as $0.SocietyPageRequest);
      case 'SocietyManage':
        return societyManage(ctx, request as $0.SocietyManageRequest);
      case 'FollowSociety':
        return followSociety(ctx, request as $0.FollowSocietyRequest);
      case 'JoinSociety':
        return joinSociety(ctx, request as $0.JoinSocietyRequest);
      case 'DecideJoinRequest':
        return decideJoinRequest(ctx, request as $0.DecideJoinRequestRequest);
      case 'LeaveSociety':
        return leaveSociety(ctx, request as $0.LeaveSocietyRequest);
      case 'InviteOfficer':
        return inviteOfficer(ctx, request as $0.InviteOfficerRequest);
      case 'OfferHandover':
        return offerHandover(ctx, request as $0.OfferHandoverRequest);
      case 'AnswerSocietyInvite':
        return answerSocietyInvite(
            ctx, request as $0.AnswerSocietyInviteRequest);
      case 'MySocietyInvites':
        return mySocietyInvites(ctx, request as $0.MySocietyInvitesRequest);
      case 'RemoveOfficer':
        return removeOfficer(ctx, request as $0.RemoveOfficerRequest);
      case 'ConfirmTerm':
        return confirmTerm(ctx, request as $0.ConfirmTermRequest);
      case 'MyOfficerSocieties':
        return myOfficerSocieties(ctx, request as $0.MyOfficerSocietiesRequest);
      case 'SaveInductionRound':
        return saveInductionRound(ctx, request as $0.SaveInductionRoundRequest);
      case 'PublishInductionRound':
        return publishInductionRound(
            ctx, request as $0.PublishInductionRoundRequest);
      case 'InductionRoundPage':
        return inductionRoundPage(ctx, request as $0.InductionRoundPageRequest);
      case 'ApplyInduction':
        return applyInduction(ctx, request as $0.ApplyInductionRequest);
      case 'DecideInductionApplication':
        return decideInductionApplication(
            ctx, request as $0.DecideInductionApplicationRequest);
      case 'OpsSocieties':
        return opsSocieties(ctx, request as $0.OpsSocietiesRequest);
      case 'OpsSocietyCase':
        return opsSocietyCase(ctx, request as $0.OpsSocietyCaseRequest);
      case 'ClaimSociety':
        return claimSociety(ctx, request as $0.ClaimSocietyRequest);
      case 'DecideSociety':
        return decideSociety(ctx, request as $0.DecideSocietyRequest);
      case 'SaveSocietyEvent':
        return saveSocietyEvent(ctx, request as $0.SaveSocietyEventRequest);
      case 'PublishEvent':
        return publishEvent(ctx, request as $0.PublishEventRequest);
      case 'CancelSocietyEvent':
        return cancelSocietyEvent(ctx, request as $0.CancelSocietyEventRequest);
      case 'EventEditPayload':
        return eventEditPayload(ctx, request as $0.EventEditPayloadRequest);
      case 'AnswerCohost':
        return answerCohost(ctx, request as $0.AnswerCohostRequest);
      case 'SocietyEvents':
        return societyEvents(ctx, request as $0.SocietyEventsRequest);
      case 'OrgEvents':
        return orgEvents(ctx, request as $0.OrgEventsRequest);
      case 'EventPage':
        return eventPage(ctx, request as $0.EventPageRequest);
      case 'SocietyEventList':
        return societyEventList(ctx, request as $0.SocietyEventListRequest);
      case 'RegisterEvent':
        return registerEvent(ctx, request as $0.RegisterEventRequest);
      case 'CancelRegistration':
        return cancelRegistration(ctx, request as $0.CancelRegistrationRequest);
      case 'DecideRegistration':
        return decideRegistration(ctx, request as $0.DecideRegistrationRequest);
      case 'MyTickets':
        return myTickets(ctx, request as $0.MyTicketsRequest);
      case 'EventTicket':
        return eventTicket(ctx, request as $0.EventTicketRequest);
      case 'PublicEvent':
        return publicEvent(ctx, request as $0.PublicEventRequest);
      case 'StartGuestRegistration':
        return startGuestRegistration(
            ctx, request as $0.StartGuestRegistrationRequest);
      case 'ConfirmGuestRegistration':
        return confirmGuestRegistration(
            ctx, request as $0.ConfirmGuestRegistrationRequest);
      case 'GuestTicket':
        return guestTicket(ctx, request as $0.GuestTicketRequest);
      case 'UpdateGuestRegistration':
        return updateGuestRegistration(
            ctx, request as $0.UpdateGuestRegistrationRequest);
      case 'EventManage':
        return eventManage(ctx, request as $0.EventManageRequest);
      case 'AddEventStaff':
        return addEventStaff(ctx, request as $0.AddEventStaffRequest);
      case 'RemoveEventStaff':
        return removeEventStaff(ctx, request as $0.RemoveEventStaffRequest);
      case 'MessageRegistrants':
        return messageRegistrants(ctx, request as $0.MessageRegistrantsRequest);
      case 'SubmitEventFeedback':
        return submitEventFeedback(
            ctx, request as $0.SubmitEventFeedbackRequest);
      case 'CheckInScan':
        return checkInScan(ctx, request as $0.CheckInScanRequest);
      case 'CheckInSearch':
        return checkInSearch(ctx, request as $0.CheckInSearchRequest);
      case 'CheckInPerson':
        return checkInPerson(ctx, request as $0.CheckInPersonRequest);
      case 'CheckInEmail':
        return checkInEmail(ctx, request as $0.CheckInEmailRequest);
      case 'EventHeadcount':
        return eventHeadcount(ctx, request as $0.EventHeadcountRequest);
      case 'SocietyEventCode':
        return societyEventCode(ctx, request as $0.SocietyEventCodeRequest);
      case 'SelfCheckIn':
        return selfCheckIn(ctx, request as $0.SelfCheckInRequest);
      case 'CloseoutPage':
        return closeoutPage(ctx, request as $0.CloseoutPageRequest);
      case 'FixAttendance':
        return fixAttendance(ctx, request as $0.FixAttendanceRequest);
      case 'SetEventResult':
        return setEventResult(ctx, request as $0.SetEventResultRequest);
      case 'LogVolunteerHours':
        return logVolunteerHours(ctx, request as $0.LogVolunteerHoursRequest);
      case 'IssueEventEntries':
        return issueEventEntries(ctx, request as $0.IssueEventEntriesRequest);
      case 'EventAttendeesRows':
        return eventAttendeesRows(ctx, request as $0.EventAttendeesRowsRequest);
      case 'ProposePaymentMethod':
        return proposePaymentMethod(
            ctx, request as $0.ProposePaymentMethodRequest);
      case 'ConfirmPaymentMethod':
        return confirmPaymentMethod(
            ctx, request as $0.ConfirmPaymentMethodRequest);
      case 'PaymentDetailsPage':
        return paymentDetailsPage(ctx, request as $0.PaymentDetailsPageRequest);
      case 'TicketPayment':
        return ticketPayment(ctx, request as $0.TicketPaymentRequest);
      case 'SubmitReceipt':
        return submitReceipt(ctx, request as $0.SubmitReceiptRequest);
      case 'PaymentsReview':
        return paymentsReview(ctx, request as $0.PaymentsReviewRequest);
      case 'ReviewPayment':
        return reviewPayment(ctx, request as $0.ReviewPaymentRequest);
      case 'RaisePaymentIssue':
        return raisePaymentIssue(ctx, request as $0.RaisePaymentIssueRequest);
      case 'MarkRefundSent':
        return markRefundSent(ctx, request as $0.MarkRefundSentRequest);
      case 'ConfirmRefund':
        return confirmRefund(ctx, request as $0.ConfirmRefundRequest);
      case 'SocietyCards':
        return societyCards(ctx, request as $0.SocietyCardsRequest);
      case 'CanListenEvent':
        return canListenEvent(ctx, request as $0.CanListenEventRequest);
      case 'RecordFacts':
        return recordFacts(ctx, request as $0.RecordFactsRequest);
      case 'NoticeFacts':
        return noticeFacts(ctx, request as $0.NoticeFactsRequest);
      case 'GuestContacts':
        return guestContacts(ctx, request as $0.GuestContactsRequest);
      case 'ReportTargets':
        return reportTargets(ctx, request as $0.ReportTargetsRequest);
      case 'StartPaidTicketCheckout':
        return startPaidTicketCheckout(
            ctx, request as $0.StartPaidTicketCheckoutRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => CommunityServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => CommunityServiceBase$messageJson;
}
