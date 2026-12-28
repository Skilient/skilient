import 'package:flutter/foundation.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' as pb;
import 'package:skilient/shared/time.dart';

enum ThreadKind {
  dm,

  /// A venture's team chat (`group` on the wire).
  venture,
  event,
  society;

  static ThreadKind of(String type) => switch (type) {
    'group' => venture,
    'event' => event,
    'society' => society,
    _ => dm,
  };
}

/// One row of the chat list, and what a conversation knows about its chat.
@immutable
class ChatThread {
  const ChatThread({
    required this.id,
    required this.kind,
    required this.title,
    this.username = '',
    this.avatarUrl,
    this.ventureId = '',
    this.eventId = '',
    this.lastMessage = '',
    this.lastMessageAt,
    this.lastSenderIsMe = false,
    this.unread = 0,
    this.muted = false,
    this.readOnlyAfter,
    this.requestState = '',
    this.requestIncoming = false,
    this.pinnedAt,
    this.archivedAt,
    this.otherDeliveredAt,
    this.otherReadAt,
    this.otherId = '',
  });

  factory ChatThread.fromProto(pb.Thread t, {required String? Function(String path) avatar}) => ChatThread(
    id: t.id,
    kind: ThreadKind.of(t.type),
    title: t.title.isEmpty ? 'Deleted account' : t.title,
    username: t.username,
    avatarUrl: avatar(t.avatarPath),
    ventureId: t.ventureId,
    eventId: t.eventId,
    lastMessage: t.lastMessage,
    lastMessageAt: parseTime(t.lastMessageAt),
    lastSenderIsMe: t.lastSenderIsMe,
    unread: t.unread,
    muted: t.muted,
    readOnlyAfter: parseTime(t.readOnlyAfter),
    requestState: t.requestState,
    requestIncoming: t.requestIncoming,
    pinnedAt: parseTime(t.pinnedAt),
    archivedAt: parseTime(t.archivedAt),
    otherDeliveredAt: parseTime(t.otherDeliveredAt),
    otherReadAt: parseTime(t.otherReadAt),
    otherId: t.otherId,
  );

  final String id;
  final ThreadKind kind;
  final String title;

  /// Empty when the other person's profile can't be opened.
  final String username;
  final String? avatarUrl;
  final String ventureId, eventId;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final bool lastSenderIsMe;
  final int unread;
  final bool muted;

  /// When an event chat stops taking messages.
  final DateTime? readOnlyAfter;

  /// Of a DM: empty, `pending`, `accepted` or `declined`.
  final String requestState;

  /// This person was asked, and may accept or decline.
  final bool requestIncoming;
  final DateTime? pinnedAt, archivedAt, otherDeliveredAt, otherReadAt;

  /// The other person in a DM; empty when their account is gone.
  final String otherId;

  bool get isDm => kind == ThreadKind.dm;
  bool get pinned => pinnedAt != null;
  bool get archived => archivedAt != null;

  /// This person asked, and hasn't been accepted. A request that was declined looks the same: nobody is told that.
  bool get requestOutgoing => isDm && !requestIncoming && (requestState == 'pending' || requestState == 'declined');

  bool readOnlyAt(DateTime now) => kind == ThreadKind.event && readOnlyAfter != null && !readOnlyAfter!.isAfter(now);

  ChatThread copyWith({
    String? lastMessage,
    DateTime? lastMessageAt,
    bool? lastSenderIsMe,
    int? unread,
    bool? muted,
    String? requestState,
    bool? requestIncoming,
    DateTime? Function()? pinnedAt,
    DateTime? Function()? archivedAt,
    DateTime? otherDeliveredAt,
    DateTime? otherReadAt,
  }) => ChatThread(
    id: id,
    kind: kind,
    title: title,
    username: username,
    avatarUrl: avatarUrl,
    ventureId: ventureId,
    eventId: eventId,
    lastMessage: lastMessage ?? this.lastMessage,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    lastSenderIsMe: lastSenderIsMe ?? this.lastSenderIsMe,
    unread: unread ?? this.unread,
    muted: muted ?? this.muted,
    readOnlyAfter: readOnlyAfter,
    requestState: requestState ?? this.requestState,
    requestIncoming: requestIncoming ?? this.requestIncoming,
    pinnedAt: pinnedAt == null ? this.pinnedAt : pinnedAt(),
    archivedAt: archivedAt == null ? this.archivedAt : archivedAt(),
    otherDeliveredAt: otherDeliveredAt ?? this.otherDeliveredAt,
    otherReadAt: otherReadAt ?? this.otherReadAt,
    otherId: otherId,
  );
}

@immutable
class ChatPerson {
  const ChatPerson({required this.userId, required this.name, this.username = '', this.avatarUrl, this.blocked = false, this.isMe = false});

  final String userId, name, username;
  final String? avatarUrl;
  final bool blocked, isMe;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;
}

@immutable
class ChatReaction {
  const ChatReaction(this.emoji, this.count, {this.mine = false});

  final String emoji;
  final int count;
  final bool mine;

  @override
  bool operator ==(Object other) => other is ChatReaction && other.emoji == emoji && other.count == count && other.mine == mine;
  @override
  int get hashCode => Object.hash(emoji, count, mine);
}

/// The message a reply quotes.
@immutable
class ReplyTo {
  const ReplyTo({required this.id, required this.excerpt, this.senderId = ''});

  final String id, excerpt, senderId;
}

@immutable
class ChatLink {
  const ChatLink({required this.url, this.title = '', this.description = '', this.siteName = ''});

  final String url, title, description, siteName;
}

@immutable
class ChatImage {
  const ChatImage({this.path = '', this.width = 0, this.height = 0, this.file});

  /// Where media keeps it; empty until it is uploaded.
  final String path;
  final int width, height;

  /// This phone's own copy, while it has one: shown instead of downloading what was just sent.
  final String? file;

  double get aspectRatio => width > 0 && height > 0 ? width / height : 4 / 3;
}

/// A message the server has.
@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.createdAt,
    this.body = '',
    this.image,
    this.edited = false,
    this.deleted = false,
    this.replyTo,
    this.reactions = const [],
    this.pinned = false,
    this.link,
    this.shared = false,
    this.sharedPostId = '',
    this.localId,
  });

  factory ChatMessage.fromProto(pb.Message m) => ChatMessage(
    id: m.id,
    senderId: m.senderId,
    createdAt: parseTime(m.createdAt) ?? timeOfId(m.id) ?? DateTime.now(),
    body: m.body,
    image: m.hasMedia() ? ChatImage(path: m.media.path, width: m.media.width, height: m.media.height) : null,
    edited: m.editedAt.isNotEmpty,
    deleted: m.deleted,
    replyTo: m.replyToId.isEmpty ? null : ReplyTo(id: m.replyToId, senderId: m.replySenderId, excerpt: m.replyExcerpt.isEmpty ? earlierMessage : m.replyExcerpt),
    reactions: reactionsFrom(m.reactions),
    pinned: m.pinned,
    link: m.link.url.isEmpty ? null : ChatLink(url: m.link.url, title: m.link.title, description: m.link.description, siteName: m.link.siteName),
    shared: m.shared,
    sharedPostId: m.sharedPostId,
  );

  /// The message inside a live `message.sent`, or null when it was too long to send live: then it has to be read.
  /// [quoted] finds the message it replies to.
  static ChatMessage? fromLive(Map<String, Object?> payload, ChatMessage? Function(String id) quoted) {
    if (payload case {'id': final String id, 'sender_id': final String sender, 'body': final String body, 'created_at': final String created}) {
      final at = parseTime(created);
      if (at == null) return null;
      final reply = payload['reply_to_id'];
      final original = reply is String ? quoted(reply) : null;
      return ChatMessage(
        id: id,
        senderId: sender,
        createdAt: at,
        body: body,
        image: switch (payload['media_path']) {
          final String path when path.isNotEmpty => ChatImage(path: path, width: _int(payload['media_width']), height: _int(payload['media_height'])),
          _ => null,
        },
        replyTo: reply is String ? ReplyTo(id: reply, senderId: original?.senderId ?? '', excerpt: original?.excerpt ?? earlierMessage) : null,
        shared: payload['shared'] == true,
        sharedPostId: switch (payload['shared_post_id']) {
          final String post => post,
          _ => '',
        },
      );
    }
    return null;
  }

  static int _int(Object? value) => value is num ? value.toInt() : 0;
  static const earlierMessage = 'Earlier message';

  static List<ChatReaction> reactionsFrom(Iterable<pb.Reaction> reactions) => [for (final r in reactions) ChatReaction(r.emoji, r.count, mine: r.mine)];

  /// When a message with this id was sent, when the id says so (UUIDv7; messages from before the move to Azure have
  /// others). Within a moment of [createdAt], never before it.
  static DateTime? timeOfId(String id) {
    if (id.length != 36 || id[14] != '7') return null;
    final ms = int.tryParse('${id.substring(0, 8)}${id.substring(9, 13)}', radix: 16);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  final String id, senderId, body;
  final DateTime createdAt;
  final ChatImage? image;
  final bool edited, deleted, pinned;
  final ReplyTo? replyTo;
  final List<ChatReaction> reactions;
  final ChatLink? link;

  /// A shared post; [sharedPostId] is empty when the post is gone.
  final bool shared;
  final String sharedPostId;

  /// The id this phone gave it before the server did. The bubble on screen keeps it.
  final String? localId;

  String get key => localId ?? id;

  /// One line for a quote, a report or the list (messaging's `excerpt`).
  String get excerpt {
    if (deleted) return deletedExcerpt;
    if (body.isEmpty) return shared ? 'Shared a post' : 'Image';
    return body.length > 140 ? body.substring(0, 140) : body;
  }

  ChatMessage copyWith({
    String? body,
    ChatImage? Function()? image,
    bool? edited,
    ReplyTo? replyTo,
    List<ChatReaction>? reactions,
    bool? pinned,
    ChatLink? Function()? link,
    String? localId,
  }) => ChatMessage(
    id: id,
    senderId: senderId,
    createdAt: createdAt,
    body: body ?? this.body,
    image: image == null ? this.image : image(),
    edited: edited ?? this.edited,
    deleted: deleted,
    replyTo: replyTo ?? this.replyTo,
    reactions: reactions ?? this.reactions,
    pinned: pinned ?? this.pinned,
    link: link == null ? this.link : link(),
    shared: shared,
    sharedPostId: sharedPostId,
    localId: localId ?? this.localId,
  );

  static const deletedExcerpt = 'Message deleted';

  /// As the server leaves a deleted message: nothing of it but its place.
  ChatMessage blanked() => ChatMessage(id: id, senderId: senderId, createdAt: createdAt, deleted: true, replyTo: replyTo, reactions: reactions, localId: localId);
}

enum SendStatus { sending, failed }

/// A message on its way: written here, not yet known to the server.
@immutable
class Outgoing {
  const Outgoing({
    required this.id,
    required this.threadId,
    required this.writtenAt,
    this.body = '',
    this.image,
    this.replyTo,
    this.status = SendStatus.sending,
    this.progress,
    this.problem,
    this.inFlight = false,
    this.after,
    this.arrivedAs,
  });

  /// Also the idempotency key: however often it is sent, the server keeps one.
  final String id;
  final String threadId, body;
  final DateTime writtenAt;
  final ChatImage? image;
  final ReplyTo? replyTo;
  final SendStatus status;

  /// Of its image's upload, 0 to 1.
  final double? progress;

  /// Why it wasn't sent, as a sentence.
  final String? problem;

  /// The request is out, so the live copy may come before its reply.
  final bool inFlight;

  /// The newest message the server had when this was written, by the server's clock.
  final DateTime? after;

  /// The id of the live message taken to be this one, until the reply confirms it.
  final String? arrivedAs;

  Outgoing copyWith({ChatImage? image, SendStatus? status, double? Function()? progress, String? Function()? problem, bool? inFlight, String? Function()? arrivedAs}) => Outgoing(
    id: id,
    threadId: threadId,
    writtenAt: writtenAt,
    body: body,
    image: image ?? this.image,
    replyTo: replyTo,
    status: status ?? this.status,
    progress: progress == null ? this.progress : progress(),
    problem: problem == null ? this.problem : problem(),
    inFlight: inFlight ?? this.inFlight,
    after: after,
    arrivedAs: arrivedAs == null ? this.arrivedAs : arrivedAs(),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'thread': threadId,
    'body': body,
    'at': writtenAt.millisecondsSinceEpoch,
    'failed': status == SendStatus.failed,
    if (after != null) 'after': after!.microsecondsSinceEpoch,
    if (replyTo case final reply?) 'reply': {'id': reply.id, 'sender': reply.senderId, 'excerpt': reply.excerpt},
    if (image case final image?) 'image': {'path': image.path, 'width': image.width, 'height': image.height, 'file': image.file},
  };

  static Outgoing? fromJson(Object? json) {
    if (json case {'id': final String id, 'thread': final String thread, 'body': final String body, 'at': final int at}) {
      return Outgoing(
        id: id,
        threadId: thread,
        body: body,
        writtenAt: DateTime.fromMillisecondsSinceEpoch(at),
        status: json['failed'] == true ? SendStatus.failed : SendStatus.sending,
        after: switch (json['after']) {
          final int us => DateTime.fromMicrosecondsSinceEpoch(us, isUtc: true),
          _ => null,
        },
        replyTo: switch (json['reply']) {
          {'id': final String id, 'sender': final String sender, 'excerpt': final String excerpt} => ReplyTo(id: id, senderId: sender, excerpt: excerpt),
          _ => null,
        },
        image: switch (json['image']) {
          {'path': final String path, 'width': final int width, 'height': final int height, 'file': final String? file} => ChatImage(path: path, width: width, height: height, file: file),
          _ => null,
        },
      );
    }
    return null;
  }
}

@immutable
class ChatPin {
  const ChatPin({required this.messageId, required this.senderId, required this.excerpt});

  final String messageId, senderId, excerpt;
}

/// A message found by search.
@immutable
class ChatHit {
  const ChatHit({required this.messageId, required this.threadId, required this.threadTitle, required this.senderName, required this.excerpt, required this.createdAt});

  final String messageId, threadId, threadTitle, senderName, excerpt;
  final DateTime? createdAt;
}
