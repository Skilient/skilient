import 'package:intl/intl.dart';

import '../../core/models/chat_models.dart';
import '../../core/models/feed_models.dart';

/// Maximum number of pinned threads allowed in the inbox.
const int kMaxPinnedThreads = 3;

/// Maximum number of pinned messages allowed in a room chat.
const int kMaxPinnedMessages = 3;

/// Quick reaction bar shown first in the message reaction picker (any emoji is allowed on chat messages).
const List<String> kQuickReactions = [
  '\u{1F44D}',
  '\u{2764}\u{FE0F}',
  '\u{1F602}',
  '\u{1F389}',
  '\u{1F62E}',
  '\u{1F64F}',
];

/// Extended emoji palette for chat message reactions.
const List<String> kExtendedReactions = [
  '\u{1F44D}',
  '\u{2764}\u{FE0F}',
  '\u{1F602}',
  '\u{1F389}',
  '\u{1F62E}',
  '\u{1F64F}',
  '\u{1F525}',
  '\u{1F680}',
  '\u{1F44F}',
  '\u{1F4AF}',
  '\u{1F64C}',
  '\u{1F929}',
  '\u{1F62D}',
  '\u{1F914}',
  '\u{1F440}',
  '\u{1FAE1}',
  '\u{1F91D}',
  '\u{26A1}',
  '\u{2705}',
  '\u{1F4A1}',
  '\u{1F3AF}',
  '\u{1F1F5}\u{1F1F0}',
  '\u{1F4AA}',
  '\u{2728}',
];

/// Validates that a custom reaction input is a non-whitespace emoji string
/// within the backend's 16-char limit.
bool isValidReactionEmoji(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed.length > 16) return false;
  if (RegExp(r'\s').hasMatch(trimmed)) return false;
  // Reject plain ASCII letters/digits/punctuation.
  if (RegExp(r'^[\x00-\x7F]+$').hasMatch(trimmed)) return false;
  return true;
}

/// Inbox filter tabs matching Skilient web and mobile specs.
enum ChatInboxFilter {
  all('All'),
  unread('Unread'),
  requests('Requests'),
  ventures('Ventures'),
  events('Events'),
  societies('Societies'),
  archived('Archived');

  const ChatInboxFilter(this.label);

  final String label;
}

/// Local delivery status for messages in a conversation.
enum ChatSendStatus {
  sending,
  sent,
  failed,
}

extension ChatThreadHelpers on ChatThread {
  bool get isVenture => type == 'group' || ventureId.isNotEmpty;
  bool get isEvent => type == 'event' || eventId.isNotEmpty;
  bool get isSociety => type == 'society' || societyId.isNotEmpty;
  bool get isRoom => !isDm;

  bool get isReadOnly {
    if (!isEvent || readOnlyAfter.isEmpty) return false;
    final parsed = DateTime.tryParse(readOnlyAfter);
    if (parsed == null) return false;
    return !parsed.isAfter(DateTime.now().toUtc());
  }

  String get displayTitle {
    if (title.trim().isNotEmpty) return title;
    if (isVenture) return 'Venture chat';
    if (isEvent) return 'Event chat';
    if (isSociety) return 'Society chat';
    return 'Deleted account';
  }

  String get roomSubtitle {
    if (isVenture) return 'Venture chat';
    if (isEvent) return 'Event chat';
    if (isSociety) return 'Society chat';
    return 'Direct message';
  }

  ChatThread copyWith({
    String? title,
    String? username,
    String? avatarPath,
    String? lastMessage,
    String? lastMessageAt,
    bool? lastSenderIsMe,
    int? unread,
    bool? muted,
    String? readOnlyAfter,
    bool? canModerate,
    String? requestState,
    bool? requestIncoming,
    String? pinnedAt,
    String? archivedAt,
    String? otherDeliveredAt,
    String? otherReadAt,
    String? otherId,
  }) {
    return ChatThread(
      id: id,
      type: type,
      title: title ?? this.title,
      username: username ?? this.username,
      avatarPath: avatarPath ?? this.avatarPath,
      ventureId: ventureId,
      eventId: eventId,
      societyId: societyId,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastSenderIsMe: lastSenderIsMe ?? this.lastSenderIsMe,
      unread: unread ?? this.unread,
      muted: muted ?? this.muted,
      readOnlyAfter: readOnlyAfter ?? this.readOnlyAfter,
      canModerate: canModerate ?? this.canModerate,
      requestState: requestState ?? this.requestState,
      requestIncoming: requestIncoming ?? this.requestIncoming,
      pinnedAt: pinnedAt ?? this.pinnedAt,
      archivedAt: archivedAt ?? this.archivedAt,
      otherDeliveredAt: otherDeliveredAt ?? this.otherDeliveredAt,
      otherReadAt: otherReadAt ?? this.otherReadAt,
      otherId: otherId ?? this.otherId,
    );
  }
}

extension ChatMessageHelpers on ChatMessage {
  String get excerpt {
    if (deleted) return 'Message deleted';
    if (body.trim().isNotEmpty) {
      final clean = body.trim();
      return clean.length > 140 ? clean.substring(0, 140) : clean;
    }
    if (shared) return 'Shared a post';
    if (media != null) return 'Image';
    return 'Message';
  }

  ChatMessage copyWith({
    String? id,
    String? body,
    MediaItem? media,
    bool clearMedia = false,
    String? createdAt,
    String? editedAt,
    bool? deleted,
    String? replyToId,
    String? replySenderId,
    String? replyExcerpt,
    List<ChatReaction>? reactions,
    bool? pinned,
    PostLinkPreview? link,
    bool clearLink = false,
    String? sharedPostId,
    bool? shared,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      senderId: senderId,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      media: clearMedia ? null : (media ?? this.media),
      editedAt: editedAt ?? this.editedAt,
      deleted: deleted ?? this.deleted,
      replyToId: replyToId ?? this.replyToId,
      replySenderId: replySenderId ?? this.replySenderId,
      replyExcerpt: replyExcerpt ?? this.replyExcerpt,
      reactions: reactions ?? this.reactions,
      pinned: pinned ?? this.pinned,
      link: clearLink ? null : (link ?? this.link),
      sharedPostId: sharedPostId ?? this.sharedPostId,
      shared: shared ?? this.shared,
    );
  }
}

/// Sorts inbox threads: pinned threads first (newest pin first), then newest activity first.
List<ChatThread> sortInboxThreads(Iterable<ChatThread> threads) {
  final list = List<ChatThread>.from(threads);
  list.sort((a, b) {
    if (a.isPinned != b.isPinned) {
      return a.isPinned ? -1 : 1;
    }
    if (a.isPinned && b.isPinned) {
      final pinCmp = b.pinnedAt.compareTo(a.pinnedAt);
      if (pinCmp != 0) return pinCmp;
    }
    final timeCmp = b.lastMessageAt.compareTo(a.lastMessageAt);
    if (timeCmp != 0) return timeCmp;
    return a.id.compareTo(b.id);
  });
  return list;
}

/// Formats a thread timestamp compactly for the inbox list.
String formatThreadTime(String iso, {DateTime? now}) {
  if (iso.isEmpty) return '';
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return '';
  final refNow = (now ?? DateTime.now()).toLocal();
  final sameDay = dt.year == refNow.year &&
      dt.month == refNow.month &&
      dt.day == refNow.day;
  if (sameDay) {
    return DateFormat('HH:mm').format(dt);
  }
  final diffDays = refNow.difference(dt).inDays;
  if (diffDays < 7 && diffDays >= 0) {
    return DateFormat('EEE').format(dt);
  }
  if (dt.year == refNow.year) {
    return DateFormat('d MMM').format(dt);
  }
  return DateFormat('d MMM y').format(dt);
}

/// Formats a message clock timestamp.
String formatMessageTime(String iso) {
  if (iso.isEmpty) return '';
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return '';
  return DateFormat('HH:mm').format(dt);
}

/// Formats a date separator pill between message days.
String formatDateSeparator(String iso, {DateTime? now}) {
  if (iso.isEmpty) return '';
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return '';
  final refNow = (now ?? DateTime.now()).toLocal();
  final today = DateTime(refNow.year, refNow.month, refNow.day);
  final msgDay = DateTime(dt.year, dt.month, dt.day);
  final diff = today.difference(msgDay).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return DateFormat('EEE, MMM d').format(dt);
}

/// Calendar day key (`YYYY-MM-DD`) in local time for grouping date separators.
String localDateKey(String iso) {
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return iso.length >= 10 ? iso.substring(0, 10) : iso;
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Human-readable live presence status for a DM partner.
String? formatPresence(PresenceStatus? status, {DateTime? now}) {
  if (status == null) return null;
  if (status.online) return 'Online';
  final last = status.lastActiveAt;
  if (last == null) return null;
  final refNow = now ?? DateTime.now().toUtc();
  final mins = refNow.difference(last.toUtc()).inMinutes;
  if (mins < 1) return 'Active just now';
  if (mins < 60) return 'Active $mins min ago';
  final hrs = mins ~/ 60;
  if (hrs < 24) return 'Active ${hrs}h ago';
  return null;
}

/// Optimistically toggles the viewer's single reaction on a message.
List<ChatReaction> optimisticToggleReaction(
  List<ChatReaction> current,
  String emoji,
) {
  final next = <ChatReaction>[];
  var alreadyMineOnSame = false;

  for (final r in current) {
    if (r.mine) {
      if (r.emoji == emoji) {
        alreadyMineOnSame = true;
        if (r.count > 1) {
          next.add(ChatReaction(emoji: r.emoji, count: r.count - 1, mine: false));
        }
      } else {
        if (r.count > 1) {
          next.add(ChatReaction(emoji: r.emoji, count: r.count - 1, mine: false));
        }
      }
    } else {
      next.add(r);
    }
  }

  if (!alreadyMineOnSame) {
    final idx = next.indexWhere((r) => r.emoji == emoji);
    if (idx >= 0) {
      final existing = next[idx];
      next[idx] = ChatReaction(
        emoji: existing.emoji,
        count: existing.count + 1,
        mine: true,
      );
    } else {
      next.add(ChatReaction(emoji: emoji, count: 1, mine: true));
    }
  }

  return next;
}
