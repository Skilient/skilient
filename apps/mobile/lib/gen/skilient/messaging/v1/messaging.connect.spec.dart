//
//  Generated code. Do not modify.
//  source: skilient/messaging/v1/messaging.proto
//

import "package:connectrpc/connect.dart" as connect;
import "messaging.pb.dart" as skilientmessagingv1messaging;

/// messaging: chat threads (DMs and venture team chats), members, messages, reactions, pins, read receipts,
/// chat search, and the chat half of sharing a post (docs/azure/prd.md, service catalogue;
/// docs/azure/messaging-function-bins.md maps every ported SQL function to a method here). Live delivery is the
/// `realtime` service's: messaging sends each new message to the topic thread:{id} with Postgres NOTIFY in the
/// same transaction, and a badge update to user:{id}.
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/messaging/src/refusals.ts lists
/// each with today's wording for web). Times are RFC 3339 strings; an empty string means none.
/// Thread types: dm | group.
/// ---- Threads ----
abstract final class MessagingService {
  /// Fully-qualified name of the MessagingService service.
  static const name = 'skilient.messaging.v1.MessagingService';

  /// GetOrCreateDm opens the DM with someone (friends, or people an accepted application or skill swap joins).
  static const getOrCreateDm = connect.Spec(
    '/$name/GetOrCreateDm',
    connect.StreamType.unary,
    skilientmessagingv1messaging.GetOrCreateDmRequest.new,
    skilientmessagingv1messaging.GetOrCreateDmResponse.new,
  );

  /// MyThreads is the viewer's chat list, newest first, with unread counts.
  static const myThreads = connect.Spec(
    '/$name/MyThreads',
    connect.StreamType.unary,
    skilientmessagingv1messaging.MyThreadsRequest.new,
    skilientmessagingv1messaging.MyThreadsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// UnreadChatCount is the chat badge: unread messages in threads that are not muted.
  static const unreadChatCount = connect.Spec(
    '/$name/UnreadChatCount',
    connect.StreamType.unary,
    skilientmessagingv1messaging.UnreadChatCountRequest.new,
    skilientmessagingv1messaging.UnreadChatCountResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// GetThread is one thread the viewer is in, even before its first message (a new DM), with whether the viewer
  /// may pin in it (the venture owner, in the team chat). Refuses with not_in_chat for anyone else.
  static const getThread = connect.Spec(
    '/$name/GetThread',
    connect.StreamType.unary,
    skilientmessagingv1messaging.GetThreadRequest.new,
    skilientmessagingv1messaging.GetThreadResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ImageLinks signs short-lived links for the images of a thread's messages, for the thread's members only
  /// (chat-media is private; media signs for messaging, which checks membership and that each path is a
  /// message image of that thread).
  static const imageLinks = connect.Spec(
    '/$name/ImageLinks',
    connect.StreamType.unary,
    skilientmessagingv1messaging.ImageLinksRequest.new,
    skilientmessagingv1messaging.ImageLinksResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ReactionSummary is each message's reactions for the viewer (members only; blocked people's left out).
  static const reactionSummary = connect.Spec(
    '/$name/ReactionSummary',
    connect.StreamType.unary,
    skilientmessagingv1messaging.ReactionSummaryRequest.new,
    skilientmessagingv1messaging.ReactionSummaryResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// VentureChat is a venture's team chat, if the viewer is in it.
  static const ventureChat = connect.Spec(
    '/$name/VentureChat',
    connect.StreamType.unary,
    skilientmessagingv1messaging.VentureChatRequest.new,
    skilientmessagingv1messaging.VentureChatResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// EventChat is an event's group chat, if the viewer is in it (December 2026 rework, part 3.5).
  static const eventChat = connect.Spec(
    '/$name/EventChat',
    connect.StreamType.unary,
    skilientmessagingv1messaging.EventChatRequest.new,
    skilientmessagingv1messaging.EventChatResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SocietyChat is a society's member chat, if the viewer is in it (December 2026 rework, part 3.5).
  static const societyChat = connect.Spec(
    '/$name/SocietyChat',
    connect.StreamType.unary,
    skilientmessagingv1messaging.SocietyChatRequest.new,
    skilientmessagingv1messaging.SocietyChatResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// LeaveThread lets a member leave an event chat (part 3.5, Ahmed Q38).
  static const leaveThread = connect.Spec(
    '/$name/LeaveThread',
    connect.StreamType.unary,
    skilientmessagingv1messaging.LeaveThreadRequest.new,
    skilientmessagingv1messaging.LeaveThreadResponse.new,
  );

  /// ModerateThread lets an event host/co-host or society officer remove a message or mute a member in the chat (part 3.5).
  static const moderateThread = connect.Spec(
    '/$name/ModerateThread',
    connect.StreamType.unary,
    skilientmessagingv1messaging.ModerateThreadRequest.new,
    skilientmessagingv1messaging.ModerateThreadResponse.new,
  );

  /// RespondDmRequest accepts or declines an incoming message request (part 5).
  static const respondDmRequest = connect.Spec(
    '/$name/RespondDmRequest',
    connect.StreamType.unary,
    skilientmessagingv1messaging.RespondDmRequestRequest.new,
    skilientmessagingv1messaging.RespondDmRequestResponse.new,
  );

  /// MarkThreadDelivered marks messages in a thread delivered for the caller (part 5).
  static const markThreadDelivered = connect.Spec(
    '/$name/MarkThreadDelivered',
    connect.StreamType.unary,
    skilientmessagingv1messaging.MarkThreadDeliveredRequest.new,
    skilientmessagingv1messaging.MarkThreadDeliveredResponse.new,
  );

  /// PinThread pins (up to 3) or unpins a thread in the caller's inbox (part 5).
  static const pinThread = connect.Spec(
    '/$name/PinThread',
    connect.StreamType.unary,
    skilientmessagingv1messaging.PinThreadRequest.new,
    skilientmessagingv1messaging.PinThreadResponse.new,
  );

  /// ArchiveThread archives or unarchives a thread in the caller's inbox (part 5).
  static const archiveThread = connect.Spec(
    '/$name/ArchiveThread',
    connect.StreamType.unary,
    skilientmessagingv1messaging.ArchiveThreadRequest.new,
    skilientmessagingv1messaging.ArchiveThreadResponse.new,
  );

  /// ThreadPeople is who is in a thread (names from people; blocked members shown as such).
  static const threadPeople = connect.Spec(
    '/$name/ThreadPeople',
    connect.StreamType.unary,
    skilientmessagingv1messaging.ThreadPeopleRequest.new,
    skilientmessagingv1messaging.ThreadPeopleResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// MuteThread mutes a thread for some hours (0 unmutes; a year or more is "until I unmute").
  static const muteThread = connect.Spec(
    '/$name/MuteThread',
    connect.StreamType.unary,
    skilientmessagingv1messaging.MuteThreadRequest.new,
    skilientmessagingv1messaging.MuteThreadResponse.new,
  );

  /// MarkThreadRead moves the viewer's read mark to now and says what is still unread in their other chats (the nav badge).
  static const markThreadRead = connect.Spec(
    '/$name/MarkThreadRead',
    connect.StreamType.unary,
    skilientmessagingv1messaging.MarkThreadReadRequest.new,
    skilientmessagingv1messaging.MarkThreadReadResponse.new,
  );

  /// DmReceipt is when the other person last read the DM, when both have read receipts on.
  static const dmReceipt = connect.Spec(
    '/$name/DmReceipt',
    connect.StreamType.unary,
    skilientmessagingv1messaging.DmReceiptRequest.new,
    skilientmessagingv1messaging.DmReceiptResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SendMessage sends text, an image, or both, optionally as a reply. Returns the new id.
  static const sendMessage = connect.Spec(
    '/$name/SendMessage',
    connect.StreamType.unary,
    skilientmessagingv1messaging.SendMessageRequest.new,
    skilientmessagingv1messaging.SendMessageResponse.new,
  );

  /// EditMessage changes the viewer's own message.
  static const editMessage = connect.Spec(
    '/$name/EditMessage',
    connect.StreamType.unary,
    skilientmessagingv1messaging.EditMessageRequest.new,
    skilientmessagingv1messaging.EditMessageResponse.new,
  );

  /// DeleteMessage blanks the viewer's own message; returns its image path for the browser's cache.
  static const deleteMessage = connect.Spec(
    '/$name/DeleteMessage',
    connect.StreamType.unary,
    skilientmessagingv1messaging.DeleteMessageRequest.new,
    skilientmessagingv1messaging.DeleteMessageResponse.new,
  );

  /// ThreadMessages is a page of a thread, newest first.
  static const threadMessages = connect.Spec(
    '/$name/ThreadMessages',
    connect.StreamType.unary,
    skilientmessagingv1messaging.ThreadMessagesRequest.new,
    skilientmessagingv1messaging.ThreadMessagesResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ToggleReaction adds, changes or removes the viewer's one reaction on a message. Returns whether it is on.
  static const toggleReaction = connect.Spec(
    '/$name/ToggleReaction',
    connect.StreamType.unary,
    skilientmessagingv1messaging.ToggleReactionRequest.new,
    skilientmessagingv1messaging.ToggleReactionResponse.new,
  );

  /// PinMessage pins or unpins a message in a venture's team chat (the venture's owner; at most 3).
  static const pinMessage = connect.Spec(
    '/$name/PinMessage',
    connect.StreamType.unary,
    skilientmessagingv1messaging.PinMessageRequest.new,
    skilientmessagingv1messaging.PinMessageResponse.new,
  );

  /// ThreadPins is a thread's pinned messages.
  static const threadPins = connect.Spec(
    '/$name/ThreadPins',
    connect.StreamType.unary,
    skilientmessagingv1messaging.ThreadPinsRequest.new,
    skilientmessagingv1messaging.ThreadPinsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SearchChats searches the viewer's messages (at least 2 characters), optionally in one thread.
  static const searchChats = connect.Spec(
    '/$name/SearchChats',
    connect.StreamType.unary,
    skilientmessagingv1messaging.SearchChatsRequest.new,
    skilientmessagingv1messaging.SearchChatsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ShareTargets is the DMs and venture chats a post can be shared into.
  static const shareTargets = connect.Spec(
    '/$name/ShareTargets',
    connect.StreamType.unary,
    skilientmessagingv1messaging.ShareTargetsRequest.new,
    skilientmessagingv1messaging.ShareTargetsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SharePost sends a post (with an optional note) into up to 5 chats. Returns the new message ids.
  static const sharePost = connect.Spec(
    '/$name/SharePost',
    connect.StreamType.unary,
    skilientmessagingv1messaging.SharePostRequest.new,
    skilientmessagingv1messaging.SharePostResponse.new,
  );

  /// UndoShare removes the shared messages within 15 seconds. Returns how many were removed.
  static const undoShare = connect.Spec(
    '/$name/UndoShare',
    connect.StreamType.unary,
    skilientmessagingv1messaging.UndoShareRequest.new,
    skilientmessagingv1messaging.UndoShareResponse.new,
  );

  /// CanListen says whether a user may listen to a thread's live topic (realtime asks; cached 60 s there).
  static const canListen = connect.Spec(
    '/$name/CanListen',
    connect.StreamType.unary,
    skilientmessagingv1messaging.CanListenRequest.new,
    skilientmessagingv1messaging.CanListenResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// OpenContactThread opens (or returns) the DM a recruiter's accepted contact request starts, labelled with
  /// the organisation (market, W11).
  static const openContactThread = connect.Spec(
    '/$name/OpenContactThread',
    connect.StreamType.unary,
    skilientmessagingv1messaging.OpenContactThreadRequest.new,
    skilientmessagingv1messaging.OpenContactThreadResponse.new,
  );

  /// CloseThread closes a contact DM: it stays readable, and no one can send (market, W11).
  static const closeThread = connect.Spec(
    '/$name/CloseThread',
    connect.StreamType.unary,
    skilientmessagingv1messaging.CloseThreadRequest.new,
    skilientmessagingv1messaging.CloseThreadResponse.new,
  );

  /// MessageExcerpts: what a chat notice says about messages (the first 120 characters, "Shared a post" or "Sent
  /// an image") and the venture of a team chat (notify, W9). At most 200.
  static const messageExcerpts = connect.Spec(
    '/$name/MessageExcerpts',
    connect.StreamType.unary,
    skilientmessagingv1messaging.MessageExcerptsRequest.new,
    skilientmessagingv1messaging.MessageExcerptsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  static const reportTargets = connect.Spec(
    '/$name/ReportTargets',
    connect.StreamType.unary,
    skilientmessagingv1messaging.ReportTargetsRequest.new,
    skilientmessagingv1messaging.ReportTargetsResponse.new,
  );
}
