// This is a generated file - do not edit.
//
// Generated from skilient/messaging/v1/messaging.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'messaging.pb.dart' as $0;
import 'messaging.pbjson.dart';

export 'messaging.pb.dart';

abstract class MessagingServiceBase extends $pb.GeneratedService {
  $async.Future<$0.GetOrCreateDmResponse> getOrCreateDm(
      $pb.ServerContext ctx, $0.GetOrCreateDmRequest request);
  $async.Future<$0.MyThreadsResponse> myThreads(
      $pb.ServerContext ctx, $0.MyThreadsRequest request);
  $async.Future<$0.UnreadChatCountResponse> unreadChatCount(
      $pb.ServerContext ctx, $0.UnreadChatCountRequest request);
  $async.Future<$0.GetThreadResponse> getThread(
      $pb.ServerContext ctx, $0.GetThreadRequest request);
  $async.Future<$0.ImageLinksResponse> imageLinks(
      $pb.ServerContext ctx, $0.ImageLinksRequest request);
  $async.Future<$0.ReactionSummaryResponse> reactionSummary(
      $pb.ServerContext ctx, $0.ReactionSummaryRequest request);
  $async.Future<$0.VentureChatResponse> ventureChat(
      $pb.ServerContext ctx, $0.VentureChatRequest request);
  $async.Future<$0.EventChatResponse> eventChat(
      $pb.ServerContext ctx, $0.EventChatRequest request);
  $async.Future<$0.SocietyChatResponse> societyChat(
      $pb.ServerContext ctx, $0.SocietyChatRequest request);
  $async.Future<$0.LeaveThreadResponse> leaveThread(
      $pb.ServerContext ctx, $0.LeaveThreadRequest request);
  $async.Future<$0.ModerateThreadResponse> moderateThread(
      $pb.ServerContext ctx, $0.ModerateThreadRequest request);
  $async.Future<$0.RespondDmRequestResponse> respondDmRequest(
      $pb.ServerContext ctx, $0.RespondDmRequestRequest request);
  $async.Future<$0.MarkThreadDeliveredResponse> markThreadDelivered(
      $pb.ServerContext ctx, $0.MarkThreadDeliveredRequest request);
  $async.Future<$0.PinThreadResponse> pinThread(
      $pb.ServerContext ctx, $0.PinThreadRequest request);
  $async.Future<$0.ArchiveThreadResponse> archiveThread(
      $pb.ServerContext ctx, $0.ArchiveThreadRequest request);
  $async.Future<$0.ThreadPeopleResponse> threadPeople(
      $pb.ServerContext ctx, $0.ThreadPeopleRequest request);
  $async.Future<$0.MuteThreadResponse> muteThread(
      $pb.ServerContext ctx, $0.MuteThreadRequest request);
  $async.Future<$0.MarkThreadReadResponse> markThreadRead(
      $pb.ServerContext ctx, $0.MarkThreadReadRequest request);
  $async.Future<$0.DmReceiptResponse> dmReceipt(
      $pb.ServerContext ctx, $0.DmReceiptRequest request);
  $async.Future<$0.SendMessageResponse> sendMessage(
      $pb.ServerContext ctx, $0.SendMessageRequest request);
  $async.Future<$0.EditMessageResponse> editMessage(
      $pb.ServerContext ctx, $0.EditMessageRequest request);
  $async.Future<$0.DeleteMessageResponse> deleteMessage(
      $pb.ServerContext ctx, $0.DeleteMessageRequest request);
  $async.Future<$0.ThreadMessagesResponse> threadMessages(
      $pb.ServerContext ctx, $0.ThreadMessagesRequest request);
  $async.Future<$0.ToggleReactionResponse> toggleReaction(
      $pb.ServerContext ctx, $0.ToggleReactionRequest request);
  $async.Future<$0.PinMessageResponse> pinMessage(
      $pb.ServerContext ctx, $0.PinMessageRequest request);
  $async.Future<$0.ThreadPinsResponse> threadPins(
      $pb.ServerContext ctx, $0.ThreadPinsRequest request);
  $async.Future<$0.SearchChatsResponse> searchChats(
      $pb.ServerContext ctx, $0.SearchChatsRequest request);
  $async.Future<$0.ShareTargetsResponse> shareTargets(
      $pb.ServerContext ctx, $0.ShareTargetsRequest request);
  $async.Future<$0.SharePostResponse> sharePost(
      $pb.ServerContext ctx, $0.SharePostRequest request);
  $async.Future<$0.UndoShareResponse> undoShare(
      $pb.ServerContext ctx, $0.UndoShareRequest request);
  $async.Future<$0.CanListenResponse> canListen(
      $pb.ServerContext ctx, $0.CanListenRequest request);
  $async.Future<$0.OpenContactThreadResponse> openContactThread(
      $pb.ServerContext ctx, $0.OpenContactThreadRequest request);
  $async.Future<$0.CloseThreadResponse> closeThread(
      $pb.ServerContext ctx, $0.CloseThreadRequest request);
  $async.Future<$0.MessageExcerptsResponse> messageExcerpts(
      $pb.ServerContext ctx, $0.MessageExcerptsRequest request);
  $async.Future<$0.ReportTargetsResponse> reportTargets(
      $pb.ServerContext ctx, $0.ReportTargetsRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetOrCreateDm':
        return $0.GetOrCreateDmRequest();
      case 'MyThreads':
        return $0.MyThreadsRequest();
      case 'UnreadChatCount':
        return $0.UnreadChatCountRequest();
      case 'GetThread':
        return $0.GetThreadRequest();
      case 'ImageLinks':
        return $0.ImageLinksRequest();
      case 'ReactionSummary':
        return $0.ReactionSummaryRequest();
      case 'VentureChat':
        return $0.VentureChatRequest();
      case 'EventChat':
        return $0.EventChatRequest();
      case 'SocietyChat':
        return $0.SocietyChatRequest();
      case 'LeaveThread':
        return $0.LeaveThreadRequest();
      case 'ModerateThread':
        return $0.ModerateThreadRequest();
      case 'RespondDmRequest':
        return $0.RespondDmRequestRequest();
      case 'MarkThreadDelivered':
        return $0.MarkThreadDeliveredRequest();
      case 'PinThread':
        return $0.PinThreadRequest();
      case 'ArchiveThread':
        return $0.ArchiveThreadRequest();
      case 'ThreadPeople':
        return $0.ThreadPeopleRequest();
      case 'MuteThread':
        return $0.MuteThreadRequest();
      case 'MarkThreadRead':
        return $0.MarkThreadReadRequest();
      case 'DmReceipt':
        return $0.DmReceiptRequest();
      case 'SendMessage':
        return $0.SendMessageRequest();
      case 'EditMessage':
        return $0.EditMessageRequest();
      case 'DeleteMessage':
        return $0.DeleteMessageRequest();
      case 'ThreadMessages':
        return $0.ThreadMessagesRequest();
      case 'ToggleReaction':
        return $0.ToggleReactionRequest();
      case 'PinMessage':
        return $0.PinMessageRequest();
      case 'ThreadPins':
        return $0.ThreadPinsRequest();
      case 'SearchChats':
        return $0.SearchChatsRequest();
      case 'ShareTargets':
        return $0.ShareTargetsRequest();
      case 'SharePost':
        return $0.SharePostRequest();
      case 'UndoShare':
        return $0.UndoShareRequest();
      case 'CanListen':
        return $0.CanListenRequest();
      case 'OpenContactThread':
        return $0.OpenContactThreadRequest();
      case 'CloseThread':
        return $0.CloseThreadRequest();
      case 'MessageExcerpts':
        return $0.MessageExcerptsRequest();
      case 'ReportTargets':
        return $0.ReportTargetsRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetOrCreateDm':
        return getOrCreateDm(ctx, request as $0.GetOrCreateDmRequest);
      case 'MyThreads':
        return myThreads(ctx, request as $0.MyThreadsRequest);
      case 'UnreadChatCount':
        return unreadChatCount(ctx, request as $0.UnreadChatCountRequest);
      case 'GetThread':
        return getThread(ctx, request as $0.GetThreadRequest);
      case 'ImageLinks':
        return imageLinks(ctx, request as $0.ImageLinksRequest);
      case 'ReactionSummary':
        return reactionSummary(ctx, request as $0.ReactionSummaryRequest);
      case 'VentureChat':
        return ventureChat(ctx, request as $0.VentureChatRequest);
      case 'EventChat':
        return eventChat(ctx, request as $0.EventChatRequest);
      case 'SocietyChat':
        return societyChat(ctx, request as $0.SocietyChatRequest);
      case 'LeaveThread':
        return leaveThread(ctx, request as $0.LeaveThreadRequest);
      case 'ModerateThread':
        return moderateThread(ctx, request as $0.ModerateThreadRequest);
      case 'RespondDmRequest':
        return respondDmRequest(ctx, request as $0.RespondDmRequestRequest);
      case 'MarkThreadDelivered':
        return markThreadDelivered(
            ctx, request as $0.MarkThreadDeliveredRequest);
      case 'PinThread':
        return pinThread(ctx, request as $0.PinThreadRequest);
      case 'ArchiveThread':
        return archiveThread(ctx, request as $0.ArchiveThreadRequest);
      case 'ThreadPeople':
        return threadPeople(ctx, request as $0.ThreadPeopleRequest);
      case 'MuteThread':
        return muteThread(ctx, request as $0.MuteThreadRequest);
      case 'MarkThreadRead':
        return markThreadRead(ctx, request as $0.MarkThreadReadRequest);
      case 'DmReceipt':
        return dmReceipt(ctx, request as $0.DmReceiptRequest);
      case 'SendMessage':
        return sendMessage(ctx, request as $0.SendMessageRequest);
      case 'EditMessage':
        return editMessage(ctx, request as $0.EditMessageRequest);
      case 'DeleteMessage':
        return deleteMessage(ctx, request as $0.DeleteMessageRequest);
      case 'ThreadMessages':
        return threadMessages(ctx, request as $0.ThreadMessagesRequest);
      case 'ToggleReaction':
        return toggleReaction(ctx, request as $0.ToggleReactionRequest);
      case 'PinMessage':
        return pinMessage(ctx, request as $0.PinMessageRequest);
      case 'ThreadPins':
        return threadPins(ctx, request as $0.ThreadPinsRequest);
      case 'SearchChats':
        return searchChats(ctx, request as $0.SearchChatsRequest);
      case 'ShareTargets':
        return shareTargets(ctx, request as $0.ShareTargetsRequest);
      case 'SharePost':
        return sharePost(ctx, request as $0.SharePostRequest);
      case 'UndoShare':
        return undoShare(ctx, request as $0.UndoShareRequest);
      case 'CanListen':
        return canListen(ctx, request as $0.CanListenRequest);
      case 'OpenContactThread':
        return openContactThread(ctx, request as $0.OpenContactThreadRequest);
      case 'CloseThread':
        return closeThread(ctx, request as $0.CloseThreadRequest);
      case 'MessageExcerpts':
        return messageExcerpts(ctx, request as $0.MessageExcerptsRequest);
      case 'ReportTargets':
        return reportTargets(ctx, request as $0.ReportTargetsRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => MessagingServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => MessagingServiceBase$messageJson;
}
