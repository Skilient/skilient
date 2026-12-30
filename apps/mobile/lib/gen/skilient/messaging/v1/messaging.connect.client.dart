//
//  Generated code. Do not modify.
//  source: skilient/messaging/v1/messaging.proto
//

import "package:connectrpc/connect.dart" as connect;
import "messaging.pb.dart" as skilientmessagingv1messaging;
import "messaging.connect.spec.dart" as specs;

/// messaging: chat threads (DMs and venture team chats), members, messages, reactions, pins, read receipts,
/// chat search, and the chat half of sharing a post (docs/azure/prd.md, service catalogue;
/// docs/azure/messaging-function-bins.md maps every ported SQL function to a method here). Live delivery is the
/// `realtime` service's: messaging sends each new message to the topic thread:{id} with Postgres NOTIFY in the
/// same transaction, and a badge update to user:{id}.
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/messaging/src/refusals.ts lists
/// each with today's wording for web). Times are RFC 3339 strings; an empty string means none.
/// Thread types: dm | group.
/// ---- Threads ----
extension type MessagingServiceClient (connect.Transport _transport) {
  /// GetOrCreateDm opens the DM with someone (friends, or people an accepted application or skill swap joins).
  Future<skilientmessagingv1messaging.GetOrCreateDmResponse> getOrCreateDm(
    skilientmessagingv1messaging.GetOrCreateDmRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.getOrCreateDm,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MyThreads is the viewer's chat list, newest first, with unread counts.
  Future<skilientmessagingv1messaging.MyThreadsResponse> myThreads(
    skilientmessagingv1messaging.MyThreadsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.myThreads,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UnreadChatCount is the chat badge: unread messages in threads that are not muted.
  Future<skilientmessagingv1messaging.UnreadChatCountResponse> unreadChatCount(
    skilientmessagingv1messaging.UnreadChatCountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.unreadChatCount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetThread is one thread the viewer is in, even before its first message (a new DM), with whether the viewer
  /// may pin in it (the venture owner, in the team chat). Refuses with not_in_chat for anyone else.
  Future<skilientmessagingv1messaging.GetThreadResponse> getThread(
    skilientmessagingv1messaging.GetThreadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.getThread,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ImageLinks signs short-lived links for the images of a thread's messages, for the thread's members only
  /// (chat-media is private; media signs for messaging, which checks membership and that each path is a
  /// message image of that thread).
  Future<skilientmessagingv1messaging.ImageLinksResponse> imageLinks(
    skilientmessagingv1messaging.ImageLinksRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.imageLinks,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ReactionSummary is each message's reactions for the viewer (members only; blocked people's left out).
  Future<skilientmessagingv1messaging.ReactionSummaryResponse> reactionSummary(
    skilientmessagingv1messaging.ReactionSummaryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.reactionSummary,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VentureChat is a venture's team chat, if the viewer is in it.
  Future<skilientmessagingv1messaging.VentureChatResponse> ventureChat(
    skilientmessagingv1messaging.VentureChatRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.ventureChat,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// EventChat is an event's group chat, if the viewer is in it (December 2026 rework, part 3.5).
  Future<skilientmessagingv1messaging.EventChatResponse> eventChat(
    skilientmessagingv1messaging.EventChatRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.eventChat,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SocietyChat is a society's member chat, if the viewer is in it (December 2026 rework, part 3.5).
  Future<skilientmessagingv1messaging.SocietyChatResponse> societyChat(
    skilientmessagingv1messaging.SocietyChatRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.societyChat,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// LeaveThread lets a member leave an event chat (part 3.5, Ahmed Q38).
  Future<skilientmessagingv1messaging.LeaveThreadResponse> leaveThread(
    skilientmessagingv1messaging.LeaveThreadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.leaveThread,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ModerateThread lets an event host/co-host or society officer remove a message or mute a member in the chat (part 3.5).
  Future<skilientmessagingv1messaging.ModerateThreadResponse> moderateThread(
    skilientmessagingv1messaging.ModerateThreadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.moderateThread,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RespondDmRequest accepts or declines an incoming message request (part 5).
  Future<skilientmessagingv1messaging.RespondDmRequestResponse> respondDmRequest(
    skilientmessagingv1messaging.RespondDmRequestRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.respondDmRequest,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MarkThreadDelivered marks messages in a thread delivered for the caller (part 5).
  Future<skilientmessagingv1messaging.MarkThreadDeliveredResponse> markThreadDelivered(
    skilientmessagingv1messaging.MarkThreadDeliveredRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.markThreadDelivered,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PinThread pins (up to 3) or unpins a thread in the caller's inbox (part 5).
  Future<skilientmessagingv1messaging.PinThreadResponse> pinThread(
    skilientmessagingv1messaging.PinThreadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.pinThread,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ArchiveThread archives or unarchives a thread in the caller's inbox (part 5).
  Future<skilientmessagingv1messaging.ArchiveThreadResponse> archiveThread(
    skilientmessagingv1messaging.ArchiveThreadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.archiveThread,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ThreadPeople is who is in a thread (names from people; blocked members shown as such).
  Future<skilientmessagingv1messaging.ThreadPeopleResponse> threadPeople(
    skilientmessagingv1messaging.ThreadPeopleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.threadPeople,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MuteThread mutes a thread for some hours (0 unmutes; a year or more is "until I unmute").
  Future<skilientmessagingv1messaging.MuteThreadResponse> muteThread(
    skilientmessagingv1messaging.MuteThreadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.muteThread,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MarkThreadRead moves the viewer's read mark to now and says what is still unread in their other chats (the nav badge).
  Future<skilientmessagingv1messaging.MarkThreadReadResponse> markThreadRead(
    skilientmessagingv1messaging.MarkThreadReadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.markThreadRead,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DmReceipt is when the other person last read the DM, when both have read receipts on.
  Future<skilientmessagingv1messaging.DmReceiptResponse> dmReceipt(
    skilientmessagingv1messaging.DmReceiptRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.dmReceipt,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SendMessage sends text, an image, or both, optionally as a reply. Returns the new id.
  Future<skilientmessagingv1messaging.SendMessageResponse> sendMessage(
    skilientmessagingv1messaging.SendMessageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.sendMessage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// EditMessage changes the viewer's own message.
  Future<skilientmessagingv1messaging.EditMessageResponse> editMessage(
    skilientmessagingv1messaging.EditMessageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.editMessage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DeleteMessage blanks the viewer's own message; returns its image path for the browser's cache.
  Future<skilientmessagingv1messaging.DeleteMessageResponse> deleteMessage(
    skilientmessagingv1messaging.DeleteMessageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.deleteMessage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ThreadMessages is a page of a thread, newest first.
  Future<skilientmessagingv1messaging.ThreadMessagesResponse> threadMessages(
    skilientmessagingv1messaging.ThreadMessagesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.threadMessages,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ToggleReaction adds, changes or removes the viewer's one reaction on a message. Returns whether it is on.
  Future<skilientmessagingv1messaging.ToggleReactionResponse> toggleReaction(
    skilientmessagingv1messaging.ToggleReactionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.toggleReaction,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PinMessage pins or unpins a message in a venture's team chat (the venture's owner; at most 3).
  Future<skilientmessagingv1messaging.PinMessageResponse> pinMessage(
    skilientmessagingv1messaging.PinMessageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.pinMessage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ThreadPins is a thread's pinned messages.
  Future<skilientmessagingv1messaging.ThreadPinsResponse> threadPins(
    skilientmessagingv1messaging.ThreadPinsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.threadPins,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SearchChats searches the viewer's messages (at least 2 characters), optionally in one thread.
  Future<skilientmessagingv1messaging.SearchChatsResponse> searchChats(
    skilientmessagingv1messaging.SearchChatsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.searchChats,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ShareTargets is the DMs and venture chats a post can be shared into.
  Future<skilientmessagingv1messaging.ShareTargetsResponse> shareTargets(
    skilientmessagingv1messaging.ShareTargetsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.shareTargets,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SharePost sends a post (with an optional note) into up to 5 chats. Returns the new message ids.
  Future<skilientmessagingv1messaging.SharePostResponse> sharePost(
    skilientmessagingv1messaging.SharePostRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.sharePost,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UndoShare removes the shared messages within 15 seconds. Returns how many were removed.
  Future<skilientmessagingv1messaging.UndoShareResponse> undoShare(
    skilientmessagingv1messaging.UndoShareRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.undoShare,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CanListen says whether a user may listen to a thread's live topic (realtime asks; cached 60 s there).
  Future<skilientmessagingv1messaging.CanListenResponse> canListen(
    skilientmessagingv1messaging.CanListenRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.canListen,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpenContactThread opens (or returns) the DM a recruiter's accepted contact request starts, labelled with
  /// the organisation (market, W11).
  Future<skilientmessagingv1messaging.OpenContactThreadResponse> openContactThread(
    skilientmessagingv1messaging.OpenContactThreadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.openContactThread,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CloseThread closes a contact DM: it stays readable, and no one can send (market, W11).
  Future<skilientmessagingv1messaging.CloseThreadResponse> closeThread(
    skilientmessagingv1messaging.CloseThreadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.closeThread,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MessageExcerpts: what a chat notice says about messages (the first 120 characters, "Shared a post" or "Sent
  /// an image") and the venture of a team chat (notify, W9). At most 200.
  Future<skilientmessagingv1messaging.MessageExcerptsResponse> messageExcerpts(
    skilientmessagingv1messaging.MessageExcerptsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.messageExcerpts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  Future<skilientmessagingv1messaging.ReportTargetsResponse> reportTargets(
    skilientmessagingv1messaging.ReportTargetsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MessagingService.reportTargets,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
