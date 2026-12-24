import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/models/chat_models.dart';
import '../../core/models/json_helpers.dart';
import '../../core/models/openings_models.dart';
import '../../core/network/media_uploader.dart';
import '../../core/network/skilient_rpc_client.dart';
import '../../core/providers.dart';

/// Result of `messaging/GetThread`.
class ThreadDetailResult {
  const ThreadDetailResult({
    required this.thread,
    required this.canPin,
  });

  final ChatThread thread;
  final bool canPin;
}

/// Typed RPC & media repository for the Messaging & Realtime Chat feature.
/// Every RPC method and lowerCamelCase proto3 JSON field matches
/// `apps/web/lib/services/mobile-gateway.ts` and `packages/contracts/proto/skilient/messaging/v1/messaging.proto`.
class ChatRepository {
  ChatRepository({
    required this.rpc,
    required this.mediaUploader,
  });

  final SkilientRpcClient rpc;
  final MediaUploader mediaUploader;

  SkilientRpcClient get _rpc => rpc;
  MediaUploader get _mediaUploader => mediaUploader;

  // ---- Threads ----

  Future<List<ChatThread>> myThreads() async {
    final res = await _rpc.query('messaging', 'MyThreads');
    return readMapList(res, 'threads').map(ChatThread.fromJson).toList();
  }

  Future<int> unreadChatCount() async {
    final res = await _rpc.query('messaging', 'UnreadChatCount');
    return readInt(res, 'count');
  }

  Future<String> getOrCreateDm(String username) async {
    final clean = username.trim().toLowerCase().replaceFirst(RegExp(r'^@'), '');
    final res = await _rpc.mutate('messaging', 'GetOrCreateDm', {
      'username': clean,
    });
    return readString(res, 'threadId', snake: 'thread_id');
  }

  Future<ThreadDetailResult?> getThread(String threadId) async {
    final res = await _rpc.query('messaging', 'GetThread', {
      'threadId': threadId,
    });
    final threadMap = readMap(res, 'thread');
    if (threadMap == null || readString(threadMap, 'id').isEmpty) {
      return null;
    }
    return ThreadDetailResult(
      thread: ChatThread.fromJson(threadMap),
      canPin: readBool(res, 'canPin', snake: 'can_pin'),
    );
  }

  Future<List<ChatPerson>> threadPeople(String threadId) async {
    final res = await _rpc.query('messaging', 'ThreadPeople', {
      'threadId': threadId,
    });
    return readMapList(res, 'people').map(ChatPerson.fromJson).toList();
  }

  Future<List<ChatMessage>> threadMessages(
    String threadId, {
    String before = '',
    int limit = 40,
  }) async {
    final res = await _rpc.query('messaging', 'ThreadMessages', {
      'threadId': threadId,
      'before': before,
      'limit': limit,
    });
    return readMapList(res, 'messages').map(ChatMessage.fromJson).toList();
  }

  Future<Map<String, String>> imageLinks(
    String threadId,
    List<String> paths,
  ) async {
    final unique = paths.where((p) => p.isNotEmpty).toSet().toList();
    if (unique.isEmpty) return const {};
    final res = await _rpc.query('messaging', 'ImageLinks', {
      'threadId': threadId,
      'paths': unique.take(50).toList(),
    });
    final links = <String, String>{};
    for (final entry in readMapList(res, 'links')) {
      final path = readString(entry, 'path');
      final url = readString(entry, 'url');
      if (path.isNotEmpty && url.isNotEmpty) {
        links[path] = url;
      }
    }
    return links;
  }

  Future<Map<String, List<ChatReaction>>> reactionSummary(
    List<String> messageIds,
  ) async {
    final ids = messageIds.where((id) => id.isNotEmpty).toSet().toList();
    if (ids.isEmpty) return const {};
    final res = await _rpc.query('messaging', 'ReactionSummary', {
      'messageIds': ids.take(100).toList(),
    });
    final result = <String, List<ChatReaction>>{};
    for (final entry in readMapList(res, 'messages')) {
      final id = readString(entry, 'messageId', snake: 'message_id');
      if (id.isNotEmpty) {
        result[id] = readMapList(entry, 'reactions')
            .map(ChatReaction.fromJson)
            .toList();
      }
    }
    return result;
  }

  Future<List<ChatPin>> threadPins(String threadId) async {
    final res = await _rpc.query('messaging', 'ThreadPins', {
      'threadId': threadId,
    });
    return readMapList(res, 'pins').map(ChatPin.fromJson).toList();
  }

  Future<String> dmReceipt(String threadId) async {
    final res = await _rpc.query('messaging', 'DmReceipt', {
      'threadId': threadId,
    });
    return readString(res, 'readAt', snake: 'read_at');
  }

  // ---- Thread mutations ----

  Future<void> pinThread(String threadId, {required bool pin}) async {
    await _rpc.mutate('messaging', 'PinThread', {
      'threadId': threadId,
      'pin': pin,
    });
  }

  Future<void> archiveThread(String threadId, {required bool archive}) async {
    await _rpc.mutate('messaging', 'ArchiveThread', {
      'threadId': threadId,
      'archive': archive,
    });
  }

  Future<void> muteThread(String threadId, {required int hours}) async {
    await _rpc.mutate('messaging', 'MuteThread', {
      'threadId': threadId,
      'hours': hours,
    });
  }

  Future<void> markThreadRead(String threadId) async {
    await _rpc.mutate('messaging', 'MarkThreadRead', {
      'threadId': threadId,
    });
  }

  Future<void> markThreadDelivered(String threadId) async {
    await _rpc.mutate('messaging', 'MarkThreadDelivered', {
      'threadId': threadId,
    });
  }

  Future<void> respondDmRequest(
    String threadId, {
    required bool accept,
  }) async {
    await _rpc.mutate('messaging', 'RespondDmRequest', {
      'threadId': threadId,
      'accept': accept,
    });
  }

  Future<void> leaveThread(String threadId) async {
    await _rpc.mutate('messaging', 'LeaveThread', {
      'threadId': threadId,
    });
  }

  Future<void> moderateThread({
    required String threadId,
    required String action,
    String messageId = '',
    String userId = '',
    int hours = 0,
  }) async {
    await _rpc.mutate('messaging', 'ModerateThread', {
      'threadId': threadId,
      'action': action,
      'messageId': messageId,
      'userId': userId,
      'hours': hours,
    });
  }

  // ---- Message mutations ----

  Future<String> sendMessage({
    required String threadId,
    required String body,
    UploadedMedia? media,
    String replyToId = '',
    String? idempotencyKey,
  }) async {
    final payload = <String, dynamic>{
      'threadId': threadId,
      'body': body,
      if (replyToId.isNotEmpty) 'replyToId': replyToId,
      if (media != null)
        'media': {
          'path': media.path,
          'width': media.width.clamp(1, 4000),
          'height': media.height.clamp(1, 4000),
        },
    };
    final res = await _rpc.mutate(
      'messaging',
      'SendMessage',
      payload,
      idempotencyKey,
    );
    return readString(res, 'messageId', snake: 'message_id');
  }

  Future<void> editMessage(String messageId, String body) async {
    await _rpc.mutate('messaging', 'EditMessage', {
      'messageId': messageId,
      'body': body,
    });
  }

  Future<String> deleteMessage(String messageId) async {
    final res = await _rpc.mutate('messaging', 'DeleteMessage', {
      'messageId': messageId,
    });
    return readString(res, 'mediaPath', snake: 'media_path');
  }

  Future<bool> toggleReaction(String messageId, String emoji) async {
    final res = await _rpc.mutate('messaging', 'ToggleReaction', {
      'messageId': messageId,
      'emoji': emoji,
    });
    return readBool(res, 'on');
  }

  Future<void> pinMessage(String messageId, {required bool pin}) async {
    await _rpc.mutate('messaging', 'PinMessage', {
      'messageId': messageId,
      'pin': pin,
    });
  }

  // ---- Search ----

  Future<List<ChatSearchHit>> searchChats(
    String query, {
    String threadId = '',
  }) async {
    final res = await _rpc.query('messaging', 'SearchChats', {
      'q': query.trim(),
      if (threadId.isNotEmpty) 'threadId': threadId,
    });
    return readMapList(res, 'hits').map(ChatSearchHit.fromJson).toList();
  }

  // ---- Media upload ----

  Future<UploadedMedia> uploadChatImage({
    required String threadId,
    required Uint8List bytes,
  }) {
    return _mediaUploader.uploadImage(
      bucket: 'chat-media',
      bytes: bytes,
      folder: threadId,
    );
  }

  // ---- People helpers for New DM picker & Block ----

  Future<List<PersonCard>> listFriends() async {
    final res = await _rpc.query('people', 'ListFriends');
    final friends = <PersonCard>[];
    for (final item in readMapList(res, 'friends')) {
      final person = readMap(item, 'person');
      if (person != null) {
        friends.add(PersonCard.fromJson(person));
      }
    }
    return friends;
  }

  Future<List<PersonCard>> listClassmates({int limit = 20}) async {
    final res = await _rpc.query('people', 'Classmates', {'limit': limit});
    return readMapList(res, 'people').map(PersonCard.fromJson).toList();
  }

  Future<List<PersonCard>> searchPeople(String query) async {
    final res = await _rpc.query('people', 'SearchPeople', {
      'q': query.trim(),
    });
    final people = <PersonCard>[];
    for (final entry in readMapList(res, 'results')) {
      final person = readMap(entry, 'person');
      if (person != null) {
        people.add(PersonCard.fromJson(person));
      }
    }
    return people;
  }

  Future<void> blockUser(String username) async {
    await _rpc.mutate('people', 'BlockUser', {
      'username': username.trim().toLowerCase(),
    });
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(
    rpc: ref.watch(rpcClientProvider),
    mediaUploader: ref.watch(mediaUploaderProvider),
  );
});

/// Overridable single-image picker callback so widget tests can inject image bytes
/// without requiring native Android gallery plugins.
typedef ChatImagePickFn = Future<Uint8List?> Function();

final chatImagePickerProvider = Provider<ChatImagePickFn>((ref) {
  final picker = ImagePicker();
  return () async {
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
    if (picked == null) return null;
    return picked.readAsBytes();
  };
});
