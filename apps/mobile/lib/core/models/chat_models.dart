import 'package:flutter/foundation.dart';

import 'feed_models.dart';
import 'json_helpers.dart';

@immutable
class ChatReaction {
  const ChatReaction({
    required this.emoji,
    required this.count,
    required this.mine,
  });

  final String emoji;
  final int count;
  final bool mine;

  factory ChatReaction.fromJson(Map<String, dynamic> json) => ChatReaction(
        emoji: readString(json, 'emoji'),
        count: readInt(json, 'count'),
        mine: readBool(json, 'mine'),
      );

  Map<String, dynamic> toJson() => {
        'emoji': emoji,
        'count': count,
        'mine': mine,
      };
}

@immutable
class ChatThread {
  const ChatThread({
    required this.id,
    required this.type,
    required this.title,
    this.username = '',
    this.avatarPath = '',
    this.ventureId = '',
    this.eventId = '',
    this.societyId = '',
    this.lastMessage = '',
    this.lastMessageAt = '',
    this.lastSenderIsMe = false,
    this.unread = 0,
    this.muted = false,
    this.readOnlyAfter = '',
    this.canModerate = false,
    this.requestState = '',
    this.requestIncoming = false,
    this.pinnedAt = '',
    this.archivedAt = '',
    this.otherDeliveredAt = '',
    this.otherReadAt = '',
    this.otherId = '',
  });

  final String id;

  /// `dm` | `group`
  final String type;
  final String title;
  final String username;
  final String avatarPath;
  final String ventureId;
  final String eventId;
  final String societyId;
  final String lastMessage;
  final String lastMessageAt;
  final bool lastSenderIsMe;
  final int unread;
  final bool muted;
  final String readOnlyAfter;
  final bool canModerate;

  /// `""` | `pending` | `accepted` | `declined`
  final String requestState;
  final bool requestIncoming;
  final String pinnedAt;
  final String archivedAt;
  final String otherDeliveredAt;
  final String otherReadAt;
  final String otherId;

  bool get isPinned => pinnedAt.isNotEmpty;
  bool get isArchived => archivedAt.isNotEmpty;
  bool get isDm => type == 'dm';
  bool get isVentureChat => ventureId.isNotEmpty;
  bool get isEventChat => eventId.isNotEmpty;
  bool get isSocietyChat => societyId.isNotEmpty;

  factory ChatThread.fromJson(Map<String, dynamic> json) => ChatThread(
        id: readString(json, 'id'),
        type: readString(json, 'type', fallback: 'dm'),
        title: readString(json, 'title'),
        username: readString(json, 'username'),
        avatarPath: readString(json, 'avatarPath', snake: 'avatar_path'),
        ventureId: readString(json, 'ventureId', snake: 'venture_id'),
        eventId: readString(json, 'eventId', snake: 'event_id'),
        societyId: readString(json, 'societyId', snake: 'society_id'),
        lastMessage: readString(json, 'lastMessage', snake: 'last_message'),
        lastMessageAt: readString(
          json,
          'lastMessageAt',
          snake: 'last_message_at',
        ),
        lastSenderIsMe: readBool(
          json,
          'lastSenderIsMe',
          snake: 'last_sender_is_me',
        ),
        unread: readInt(json, 'unread'),
        muted: readBool(json, 'muted'),
        readOnlyAfter: readString(
          json,
          'readOnlyAfter',
          snake: 'read_only_after',
        ),
        canModerate: readBool(json, 'canModerate', snake: 'can_moderate'),
        requestState: readString(json, 'requestState', snake: 'request_state'),
        requestIncoming: readBool(
          json,
          'requestIncoming',
          snake: 'request_incoming',
        ),
        pinnedAt: readString(json, 'pinnedAt', snake: 'pinned_at'),
        archivedAt: readString(json, 'archivedAt', snake: 'archived_at'),
        otherDeliveredAt: readString(
          json,
          'otherDeliveredAt',
          snake: 'other_delivered_at',
        ),
        otherReadAt: readString(json, 'otherReadAt', snake: 'other_read_at'),
        otherId: readString(json, 'otherId', snake: 'other_id'),
      );
}

@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.body,
    required this.createdAt,
    this.media,
    this.editedAt = '',
    this.deleted = false,
    this.replyToId = '',
    this.replySenderId = '',
    this.replyExcerpt = '',
    this.reactions = const [],
    this.pinned = false,
    this.link,
    this.sharedPostId = '',
    this.shared = false,
  });

  final String id;
  final String senderId;
  final String body;
  final String createdAt;
  final MediaItem? media;
  final String editedAt;
  final bool deleted;
  final String replyToId;
  final String replySenderId;
  final String replyExcerpt;
  final List<ChatReaction> reactions;
  final bool pinned;
  final PostLinkPreview? link;
  final String sharedPostId;
  final bool shared;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final mediaMap = readMap(json, 'media');
    final linkMap = readMap(json, 'link');
    return ChatMessage(
      id: readString(json, 'id'),
      senderId: readString(json, 'senderId', snake: 'sender_id'),
      body: readString(json, 'body'),
      createdAt: readString(json, 'createdAt', snake: 'created_at'),
      media: mediaMap != null && readString(mediaMap, 'path').isNotEmpty
          ? MediaItem.fromJson(mediaMap)
          : null,
      editedAt: readString(json, 'editedAt', snake: 'edited_at'),
      deleted: readBool(json, 'deleted'),
      replyToId: readString(json, 'replyToId', snake: 'reply_to_id'),
      replySenderId: readString(
        json,
        'replySenderId',
        snake: 'reply_sender_id',
      ),
      replyExcerpt: readString(json, 'replyExcerpt', snake: 'reply_excerpt'),
      reactions:
          readMapList(json, 'reactions').map(ChatReaction.fromJson).toList(),
      pinned: readBool(json, 'pinned'),
      link: linkMap != null && readString(linkMap, 'url').isNotEmpty
          ? PostLinkPreview.fromJson(linkMap)
          : null,
      sharedPostId: readString(json, 'sharedPostId', snake: 'shared_post_id'),
      shared: readBool(json, 'shared'),
    );
  }
}

@immutable
class ChatPerson {
  const ChatPerson({
    required this.userId,
    required this.name,
    this.username = '',
    this.avatarPath = '',
    this.blocked = false,
    this.isMe = false,
  });

  final String userId;
  final String name;
  final String username;
  final String avatarPath;
  final bool blocked;
  final bool isMe;

  factory ChatPerson.fromJson(Map<String, dynamic> json) => ChatPerson(
        userId: readString(json, 'userId', snake: 'user_id'),
        name: readString(json, 'name'),
        username: readString(json, 'username'),
        avatarPath: readString(json, 'avatarPath', snake: 'avatar_path'),
        blocked: readBool(json, 'blocked'),
        isMe: readBool(json, 'isMe', snake: 'is_me'),
      );
}

@immutable
class ChatPin {
  const ChatPin({
    required this.messageId,
    required this.senderId,
    required this.excerpt,
    required this.pinnedAt,
  });

  final String messageId;
  final String senderId;
  final String excerpt;
  final String pinnedAt;

  factory ChatPin.fromJson(Map<String, dynamic> json) => ChatPin(
        messageId: readString(json, 'messageId', snake: 'message_id'),
        senderId: readString(json, 'senderId', snake: 'sender_id'),
        excerpt: readString(json, 'excerpt'),
        pinnedAt: readString(json, 'pinnedAt', snake: 'pinned_at'),
      );
}

@immutable
class ChatSearchHit {
  const ChatSearchHit({
    required this.messageId,
    required this.threadId,
    required this.threadTitle,
    required this.senderName,
    required this.excerpt,
    required this.createdAt,
  });

  final String messageId;
  final String threadId;
  final String threadTitle;
  final String senderName;
  final String excerpt;
  final String createdAt;

  factory ChatSearchHit.fromJson(Map<String, dynamic> json) => ChatSearchHit(
        messageId: readString(json, 'messageId', snake: 'message_id'),
        threadId: readString(json, 'threadId', snake: 'thread_id'),
        threadTitle: readString(json, 'threadTitle', snake: 'thread_title'),
        senderName: readString(json, 'senderName', snake: 'sender_name'),
        excerpt: readString(json, 'excerpt'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
      );
}

@immutable
class ShareTarget {
  const ShareTarget({
    required this.id,
    required this.type,
    required this.title,
    this.username = '',
    this.avatarPath = '',
    this.lastAt = '',
  });

  final String id;
  final String type;
  final String title;
  final String username;
  final String avatarPath;
  final String lastAt;

  factory ShareTarget.fromJson(Map<String, dynamic> json) => ShareTarget(
        id: readString(json, 'id'),
        type: readString(json, 'type'),
        title: readString(json, 'title'),
        username: readString(json, 'username'),
        avatarPath: readString(json, 'avatarPath', snake: 'avatar_path'),
        lastAt: readString(json, 'lastAt', snake: 'last_at'),
      );
}

@immutable
class PresenceStatus {
  const PresenceStatus({
    required this.userId,
    required this.online,
    this.lastActiveAt,
  });

  final String userId;
  final bool online;
  final DateTime? lastActiveAt;
}
