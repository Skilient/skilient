import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.connect.client.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' as pb;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';

/// Messaging's reads as chat's own types.
class ChatApi {
  ChatApi(this._ref);

  final Ref _ref;

  MessagingServiceClient get _messaging => _ref.read(apiClientProvider).messaging;

  Future<String? Function(String path)> _avatars() async {
    final config = _ref.read(appConfigProvider) ?? await _ref.read(configRepositoryProvider).load();
    return (String path) => config.imageUrl('avatars', path);
  }

  Future<List<ChatThread>> threads() async {
    final reply = await _messaging.myThreads(pb.MyThreadsRequest());
    final avatar = await _avatars();
    return [for (final t in reply.threads) ChatThread.fromProto(t, avatar: avatar)];
  }

  Future<({ChatThread thread, bool canPin})> thread(String id) async {
    final reply = await _messaging.getThread(pb.GetThreadRequest(threadId: id));
    final avatar = await _avatars();
    return (thread: ChatThread.fromProto(reply.thread, avatar: avatar), canPin: reply.canPin);
  }

  Future<List<ChatPerson>> people(String id) async {
    final reply = await _messaging.threadPeople(pb.ThreadPeopleRequest(threadId: id));
    final avatar = await _avatars();
    return [for (final p in reply.people) ChatPerson(userId: p.userId, name: p.name, username: p.username, avatarUrl: avatar(p.avatarPath), blocked: p.blocked, isMe: p.isMe)];
  }

  /// The newest [limit] messages from before [before], or of all; newest first.
  Future<List<ChatMessage>> page(String id, {DateTime? before, required int limit}) async {
    final reply = await _messaging.threadMessages(pb.ThreadMessagesRequest(threadId: id, before: before?.toUtc().toIso8601String(), limit: limit));
    return [for (final m in reply.messages) ChatMessage.fromProto(m)];
  }

  Future<List<ChatPin>> pins(String id) async => [
    for (final p in (await _messaging.threadPins(pb.ThreadPinsRequest(threadId: id))).pins) ChatPin(messageId: p.messageId, senderId: p.senderId, excerpt: p.excerpt),
  ];

  Future<Map<String, List<ChatReaction>>> reactions(Iterable<String> ids) async => {
    for (final m in (await _messaging.reactionSummary(pb.ReactionSummaryRequest(messageIds: ids))).messages) m.messageId: ChatMessage.reactionsFrom(m.reactions),
  };

  /// When the other person last read the DM; null unless both share it.
  Future<DateTime?> readAt(String id) async => parseTime((await _messaging.dmReceipt(pb.DmReceiptRequest(threadId: id))).readAt);

  Future<List<ChatHit>> search(String query, {String threadId = ''}) async => [
    for (final h in (await _messaging.searchChats(pb.SearchChatsRequest(q: query, threadId: threadId))).hits)
      ChatHit(messageId: h.messageId, threadId: h.threadId, threadTitle: h.threadTitle, senderName: h.senderName, excerpt: h.excerpt, createdAt: parseTime(h.createdAt)),
  ];
}

final chatApiProvider = Provider<ChatApi>(ChatApi.new);
