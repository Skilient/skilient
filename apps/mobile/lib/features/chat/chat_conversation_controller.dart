import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/models/chat_models.dart';
import '../../core/models/feed_models.dart';
import '../../core/models/json_helpers.dart';
import '../../core/network/media_uploader.dart';
import '../../core/network/realtime_socket.dart';
import '../../core/network/skilient_exception.dart';
import '../../core/providers.dart';
import 'chat_helpers.dart';
import 'chat_inbox_controller.dart';
import 'chat_repository.dart';

const int _kMessagePageSize = 40;
const Duration _kTypingDisplayDuration = Duration(seconds: 4);
const Duration _kTypingSendInterval = Duration(seconds: 2);

@immutable
class ReplyTarget {
  const ReplyTarget({
    required this.messageId,
    required this.senderId,
    required this.excerpt,
  });

  final String messageId;
  final String senderId;
  final String excerpt;
}

@immutable
class PendingRetryPayload {
  const PendingRetryPayload({
    required this.body,
    required this.idempotencyKey,
    this.imageBytes,
    this.replyTo,
  });

  final String body;
  final String idempotencyKey;
  final Uint8List? imageBytes;
  final ReplyTarget? replyTo;
}

@immutable
class ConversationItem {
  const ConversationItem({
    required this.message,
    this.status = ChatSendStatus.sent,
    this.clientId,
    this.signedImageUrl,
    this.localImageBytes,
    this.retryPayload,
  });

  final ChatMessage message;
  final ChatSendStatus status;
  final String? clientId;
  final String? signedImageUrl;
  final Uint8List? localImageBytes;
  final PendingRetryPayload? retryPayload;

  String get stableKey => clientId ?? message.id;

  ConversationItem copyWith({
    ChatMessage? message,
    ChatSendStatus? status,
    String? clientId,
    bool clearClientId = false,
    String? signedImageUrl,
    bool clearSignedImageUrl = false,
    Uint8List? localImageBytes,
    bool clearLocalImageBytes = false,
    PendingRetryPayload? retryPayload,
    bool clearRetryPayload = false,
  }) {
    return ConversationItem(
      message: message ?? this.message,
      status: status ?? this.status,
      clientId: clearClientId ? null : (clientId ?? this.clientId),
      signedImageUrl: clearSignedImageUrl
          ? null
          : (signedImageUrl ?? this.signedImageUrl),
      localImageBytes: clearLocalImageBytes
          ? null
          : (localImageBytes ?? this.localImageBytes),
      retryPayload:
          clearRetryPayload ? null : (retryPayload ?? this.retryPayload),
    );
  }
}

@immutable
class ChatConversationState {
  const ChatConversationState({
    required this.threadId,
    this.thread,
    this.canPin = false,
    this.people = const {},
    this.items = const [],
    this.pins = const [],
    this.otherReadAt = '',
    this.otherDeliveredAt = '',
    this.presence,
    this.typingUserIds = const {},
    this.replyTo,
    this.editingMessage,
    this.draftText = '',
    this.pendingImageBytes,
    this.loading = true,
    this.loadingOlder = false,
    this.hasOlder = false,
    this.uploadingImage = false,
    this.requestBusy = false,
    this.notAvailable = false,
    this.error,
    this.bannerError,
    this.searchOpen = false,
    this.searchQuery = '',
    this.searchHits = const [],
    this.searching = false,
    this.highlightedMessageId,
    this.connectionState = RealtimeConnectionState.connected,
  });

  final String threadId;
  final ChatThread? thread;
  final bool canPin;
  final Map<String, ChatPerson> people;
  final List<ConversationItem> items;
  final List<ChatPin> pins;
  final String otherReadAt;
  final String otherDeliveredAt;
  final PresenceStatus? presence;
  final Set<String> typingUserIds;
  final ReplyTarget? replyTo;
  final ChatMessage? editingMessage;
  final String draftText;
  final Uint8List? pendingImageBytes;
  final bool loading;
  final bool loadingOlder;
  final bool hasOlder;
  final bool uploadingImage;
  final bool requestBusy;
  final bool notAvailable;
  final String? error;
  final String? bannerError;
  final bool searchOpen;
  final String searchQuery;
  final List<ChatSearchHit> searchHits;
  final bool searching;
  final String? highlightedMessageId;
  final RealtimeConnectionState connectionState;

  bool get partnerGone =>
      thread != null &&
      thread!.isDm &&
      people.isNotEmpty &&
      !people.values.any((p) => !p.isMe);

  bool get isReadOnly => thread?.isReadOnly == true || partnerGone;

  bool get isPendingIncomingRequest => thread?.requestIncoming == true;

  bool get isPendingOutgoingRequest =>
      thread != null &&
      thread!.isDm &&
      thread!.requestState == 'pending' &&
      !thread!.requestIncoming;

  ChatConversationState copyWith({
    ChatThread? thread,
    bool? canPin,
    Map<String, ChatPerson>? people,
    List<ConversationItem>? items,
    List<ChatPin>? pins,
    String? otherReadAt,
    String? otherDeliveredAt,
    PresenceStatus? presence,
    Set<String>? typingUserIds,
    ReplyTarget? replyTo,
    bool clearReplyTo = false,
    ChatMessage? editingMessage,
    bool clearEditingMessage = false,
    String? draftText,
    Uint8List? pendingImageBytes,
    bool clearPendingImageBytes = false,
    bool? loading,
    bool? loadingOlder,
    bool? hasOlder,
    bool? uploadingImage,
    bool? requestBusy,
    bool? notAvailable,
    String? error,
    bool clearError = false,
    String? bannerError,
    bool clearBannerError = false,
    bool? searchOpen,
    String? searchQuery,
    List<ChatSearchHit>? searchHits,
    bool? searching,
    String? highlightedMessageId,
    bool clearHighlightedMessageId = false,
    RealtimeConnectionState? connectionState,
  }) {
    return ChatConversationState(
      threadId: threadId,
      thread: thread ?? this.thread,
      canPin: canPin ?? this.canPin,
      people: people ?? this.people,
      items: items ?? this.items,
      pins: pins ?? this.pins,
      otherReadAt: otherReadAt ?? this.otherReadAt,
      otherDeliveredAt: otherDeliveredAt ?? this.otherDeliveredAt,
      presence: presence ?? this.presence,
      typingUserIds: typingUserIds ?? this.typingUserIds,
      replyTo: clearReplyTo ? null : (replyTo ?? this.replyTo),
      editingMessage:
          clearEditingMessage ? null : (editingMessage ?? this.editingMessage),
      draftText: draftText ?? this.draftText,
      pendingImageBytes: clearPendingImageBytes
          ? null
          : (pendingImageBytes ?? this.pendingImageBytes),
      loading: loading ?? this.loading,
      loadingOlder: loadingOlder ?? this.loadingOlder,
      hasOlder: hasOlder ?? this.hasOlder,
      uploadingImage: uploadingImage ?? this.uploadingImage,
      requestBusy: requestBusy ?? this.requestBusy,
      notAvailable: notAvailable ?? this.notAvailable,
      error: clearError ? null : (error ?? this.error),
      bannerError: clearBannerError ? null : (bannerError ?? this.bannerError),
      searchOpen: searchOpen ?? this.searchOpen,
      searchQuery: searchQuery ?? this.searchQuery,
      searchHits: searchHits ?? this.searchHits,
      searching: searching ?? this.searching,
      highlightedMessageId: clearHighlightedMessageId
          ? null
          : (highlightedMessageId ?? this.highlightedMessageId),
      connectionState: connectionState ?? this.connectionState,
    );
  }
}

class ChatConversationController extends Notifier<ChatConversationState> {
  ChatConversationController(this.threadId);

  final String threadId;
  final Uuid _uuid = const Uuid();

  StreamSubscription<RealtimeEvent>? _realtimeSub;
  StreamSubscription<RealtimeConnectionState>? _stateSub;
  Timer? _presenceTimer;
  Timer? _searchDebounce;
  Timer? _highlightTimer;
  final Map<String, Timer> _typingExpiryTimers = {};
  DateTime? _lastTypingSentAt;
  int _searchSeq = 0;
  bool _initialized = false;

  @override
  ChatConversationState build() {
    final socket = ref.watch(realtimeSocketProvider);

    _realtimeSub?.cancel();
    _realtimeSub = socket.events.listen(_onRealtimeEvent);

    _stateSub?.cancel();
    _stateSub = socket.stateStream.listen((connState) {
      if (ref.mounted) {
        state = state.copyWith(connectionState: connState);
      }
    });

    socket.subscribeThread(threadId);

    _presenceTimer?.cancel();
    _presenceTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _queryDmPresence(),
    );

    ref.onDispose(() {
      _realtimeSub?.cancel();
      _realtimeSub = null;
      _stateSub?.cancel();
      _stateSub = null;
      _presenceTimer?.cancel();
      _presenceTimer = null;
      _searchDebounce?.cancel();
      _searchDebounce = null;
      _highlightTimer?.cancel();
      _highlightTimer = null;
      for (final timer in _typingExpiryTimers.values) {
        timer.cancel();
      }
      _typingExpiryTimers.clear();
      socket.unsubscribeThread(threadId);
    });

    if (!_initialized) {
      _initialized = true;
      Future.microtask(() {
        if (ref.mounted) unawaited(load());
      });
    }

    return ChatConversationState(
      threadId: threadId,
      connectionState: socket.state,
    );
  }

  ChatRepository get _repo => ref.read(chatRepositoryProvider);

  String get currentUserId {
    final fromPeople =
        state.people.values.where((p) => p.isMe).firstOrNull?.userId;
    if (fromPeople != null && fromPeople.isNotEmpty) return fromPeople;
    return ref.read(sessionProvider).shell?.me.userId ?? '';
  }

  /// Loads thread metadata, participants, initial message page, pins, receipt, signed image URLs, and saved draft.
  Future<void> load({bool refreshing = false}) async {
    if (!refreshing) {
      state = state.copyWith(
        loading: state.thread == null,
        notAvailable: false,
        clearError: true,
      );
    }

    try {
      final draftFuture = ref.read(offlineCacheProvider).getChatDraft(threadId);
      final detail = await _repo.getThread(threadId);
      if (!ref.mounted) return;
      if (detail == null) {
        state = state.copyWith(loading: false, notAvailable: true);
        return;
      }

      final thread = detail.thread;
      final futures = await Future.wait([
        _repo.threadPeople(threadId),
        _repo.threadMessages(threadId, limit: _kMessagePageSize),
        _repo.dmReceipt(threadId).catchError((_) => ''),
        thread.isRoom
            ? _repo.threadPins(threadId).catchError((_) => <ChatPin>[])
            : Future.value(<ChatPin>[]),
        draftFuture,
      ]);
      if (!ref.mounted) return;

      final peopleList = futures[0] as List<ChatPerson>;
      final rawMessages = futures[1] as List<ChatMessage>;
      final receiptAt = futures[2] as String;
      final pins = futures[3] as List<ChatPin>;
      final savedDraft = (futures[4] as String?) ?? '';

      // Server returns newest-first; conversation renders oldest-to-newest.
      final ordered = rawMessages.reversed.toList();
      final mediaPaths = ordered
          .map((m) => m.media?.path ?? '')
          .where((p) => p.isNotEmpty)
          .toList();
      final signedLinks = mediaPaths.isEmpty
          ? const <String, String>{}
          : await _repo
              .imageLinks(threadId, mediaPaths)
              .catchError((_) => const <String, String>{});
      if (!ref.mounted) return;

      final items = ordered
          .map(
            (m) => ConversationItem(
              message: m,
              status: ChatSendStatus.sent,
              signedImageUrl:
                  m.media != null ? signedLinks[m.media!.path] : null,
            ),
          )
          .toList();

      final peopleMap = {for (final p in peopleList) p.userId: p};

      state = state.copyWith(
        thread: thread,
        canPin: detail.canPin,
        people: peopleMap,
        items: items,
        pins: pins,
        otherReadAt: receiptAt.isNotEmpty ? receiptAt : thread.otherReadAt,
        otherDeliveredAt: thread.otherDeliveredAt,
        draftText: refreshing ? state.draftText : savedDraft,
        loading: false,
        hasOlder: rawMessages.length >= _kMessagePageSize,
        clearError: true,
      );

      _queryDmPresence();

      if (!thread.requestIncoming) {
        unawaited(_markReadAndSync());
      }
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return;
      if (err.reason == 'not_in_chat' || err.isNotFound || err.isForbidden) {
        state = state.copyWith(loading: false, notAvailable: true);
      } else {
        state = state.copyWith(loading: false, error: err.message);
      }
    } on SkilientNetworkException catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: err.message);
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        error: 'Could not open this conversation. Try again.',
      );
    }
  }

  /// Loads older messages before the oldest currently loaded timestamp.
  Future<void> loadOlderMessages() async {
    if (state.loadingOlder || !state.hasOlder) return;
    final oldestSent = state.items
        .where((it) => it.status == ChatSendStatus.sent)
        .firstOrNull;
    if (oldestSent == null || oldestSent.message.createdAt.isEmpty) return;

    state = state.copyWith(loadingOlder: true, clearBannerError: true);
    try {
      final page = await _repo.threadMessages(
        threadId,
        before: oldestSent.message.createdAt,
        limit: _kMessagePageSize,
      );
      if (!ref.mounted) return;

      final ordered = page.reversed.toList();
      final paths = ordered
          .map((m) => m.media?.path ?? '')
          .where((p) => p.isNotEmpty)
          .toList();
      final signed = paths.isEmpty
          ? const <String, String>{}
          : await _repo
              .imageLinks(threadId, paths)
              .catchError((_) => const <String, String>{});
      if (!ref.mounted) return;

      final knownIds = state.items.map((it) => it.message.id).toSet();
      final olderItems = ordered
          .where((m) => !knownIds.contains(m.id))
          .map(
            (m) => ConversationItem(
              message: m,
              status: ChatSendStatus.sent,
              signedImageUrl: m.media != null ? signed[m.media!.path] : null,
            ),
          )
          .toList();

      state = state.copyWith(
        items: [...olderItems, ...state.items],
        loadingOlder: false,
        hasOlder: page.length >= _kMessagePageSize,
      );
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(loadingOlder: false, bannerError: err.message);
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loadingOlder: false,
        bannerError: 'Could not load older messages.',
      );
    }
  }

  /// Updates draft text, persists it to `offlineCacheProvider`, and sends throttled typing signal.
  Future<void> onDraftChanged(String text) async {
    state = state.copyWith(draftText: text);
    await ref.read(offlineCacheProvider).saveChatDraft(threadId, text);
    unawaited(ref.read(chatInboxProvider.notifier).refreshDrafts());

    if (text.trim().isNotEmpty &&
        !state.isReadOnly &&
        !state.isPendingIncomingRequest) {
      final now = DateTime.now();
      if (_lastTypingSentAt == null ||
          now.difference(_lastTypingSentAt!) >= _kTypingSendInterval) {
        _lastTypingSentAt = now;
        ref.read(realtimeSocketProvider).sendTyping(threadId);
      }
    }
  }

  void setPendingImage(Uint8List? bytes) {
    if (bytes == null) {
      state = state.copyWith(clearPendingImageBytes: true);
    } else {
      state = state.copyWith(pendingImageBytes: bytes, clearBannerError: true);
    }
  }

  void setReplyTo(ChatMessage message) {
    state = state.copyWith(
      replyTo: ReplyTarget(
        messageId: message.id,
        senderId: message.senderId,
        excerpt: message.excerpt,
      ),
      clearEditingMessage: true,
    );
  }

  void clearReplyTo() {
    state = state.copyWith(clearReplyTo: true);
  }

  void startEditing(ChatMessage message) {
    state = state.copyWith(
      editingMessage: message,
      draftText: message.body,
      clearReplyTo: true,
    );
  }

  void cancelEditing() {
    state = state.copyWith(clearEditingMessage: true, draftText: '');
  }

  /// Sends a new text/image message (or saves an active edit) with `Idempotency-Key`.
  Future<bool> sendMessage({
    String? textOverride,
    Uint8List? imageOverride,
  }) async {
    final editing = state.editingMessage;
    final rawText = (textOverride ?? state.draftText).trim();
    if (editing != null) {
      if (rawText.isEmpty) return false;
      return _commitEdit(editing, rawText);
    }

    final imageBytes = imageOverride ?? state.pendingImageBytes;
    if (rawText.isEmpty && imageBytes == null) return false;

    final clientId = _uuid.v4();
    final idempotencyKey = _uuid.v4();
    final reply = state.replyTo;
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final meId = currentUserId;

    final optimisticItem = ConversationItem(
      message: ChatMessage(
        id: clientId,
        senderId: meId,
        body: rawText,
        createdAt: nowIso,
        replyToId: reply?.messageId ?? '',
        replySenderId: reply?.senderId ?? '',
        replyExcerpt: reply?.excerpt ?? '',
      ),
      status: ChatSendStatus.sending,
      clientId: clientId,
      localImageBytes: imageBytes,
      retryPayload: PendingRetryPayload(
        body: rawText,
        idempotencyKey: idempotencyKey,
        imageBytes: imageBytes,
        replyTo: reply,
      ),
    );

    state = state.copyWith(
      items: [...state.items, optimisticItem],
      draftText: '',
      clearPendingImageBytes: true,
      clearReplyTo: true,
      clearBannerError: true,
      uploadingImage: imageBytes != null,
    );

    await ref.read(offlineCacheProvider).clearChatDraft(threadId);
    unawaited(ref.read(chatInboxProvider.notifier).refreshDrafts());

    return _transmitMessage(
      clientId: clientId,
      body: rawText,
      imageBytes: imageBytes,
      replyTo: reply,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<bool> retryFailedMessage(String clientId) async {
    final item =
        state.items.where((it) => it.clientId == clientId).firstOrNull;
    final retry = item?.retryPayload;
    if (item == null || retry == null) return false;

    state = state.copyWith(
      items: state.items
          .map(
            (it) => it.clientId == clientId
                ? it.copyWith(status: ChatSendStatus.sending)
                : it,
          )
          .toList(),
      uploadingImage: retry.imageBytes != null,
      clearBannerError: true,
    );

    return _transmitMessage(
      clientId: clientId,
      body: retry.body,
      imageBytes: retry.imageBytes,
      replyTo: retry.replyTo,
      idempotencyKey: retry.idempotencyKey,
    );
  }

  void discardFailedMessage(String clientId) {
    state = state.copyWith(
      items: state.items.where((it) => it.clientId != clientId).toList(),
    );
  }

  Future<bool> _transmitMessage({
    required String clientId,
    required String body,
    required Uint8List? imageBytes,
    required ReplyTarget? replyTo,
    required String idempotencyKey,
  }) async {
    try {
      UploadedMedia? uploaded;
      if (imageBytes != null) {
        uploaded = await _repo.uploadChatImage(
          threadId: threadId,
          bytes: imageBytes,
        );
      }
      if (!ref.mounted) return false;
      state = state.copyWith(uploadingImage: false);

      final messageId = await _repo.sendMessage(
        threadId: threadId,
        body: body,
        media: uploaded,
        replyToId: replyTo?.messageId ?? '',
        idempotencyKey: idempotencyKey,
      );
      if (!ref.mounted) return false;

      String? signedUrl;
      if (uploaded != null) {
        final links = await _repo
            .imageLinks(threadId, [uploaded.path])
            .catchError((_) => const <String, String>{});
        signedUrl = links[uploaded.path];
      }
      if (!ref.mounted) return false;

      final alreadyDeliveredViaRealtime =
          state.items.any((it) => it.message.id == messageId && it.clientId == null);

      final nextItems = alreadyDeliveredViaRealtime
          ? state.items.where((it) => it.clientId != clientId).toList()
          : state.items.map((it) {
              if (it.clientId != clientId) return it;
              return it.copyWith(
                message: it.message.copyWith(
                  id: messageId,
                  media: uploaded != null
                      ? MediaItem(
                          path: uploaded.path,
                          width: uploaded.width,
                          height: uploaded.height,
                        )
                      : null,
                ),
                status: ChatSendStatus.sent,
                clearClientId: true,
                signedImageUrl: signedUrl ?? it.signedImageUrl,
                clearRetryPayload: true,
              );
            }).toList();

      state = state.copyWith(items: nextItems, uploadingImage: false);
      unawaited(ref.read(chatInboxProvider.notifier).load(silent: true));
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        uploadingImage: false,
        bannerError: err.message,
        items: state.items
            .map(
              (it) => it.clientId == clientId
                  ? it.copyWith(status: ChatSendStatus.failed)
                  : it,
            )
            .toList(),
      );
      return false;
    } on SkilientNetworkException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        uploadingImage: false,
        bannerError: err.message,
        items: state.items
            .map(
              (it) => it.clientId == clientId
                  ? it.copyWith(status: ChatSendStatus.failed)
                  : it,
            )
            .toList(),
      );
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        uploadingImage: false,
        bannerError: 'Message could not be sent. Tap retry.',
        items: state.items
            .map(
              (it) => it.clientId == clientId
                  ? it.copyWith(status: ChatSendStatus.failed)
                  : it,
            )
            .toList(),
      );
      return false;
    }
  }

  Future<bool> _commitEdit(ChatMessage target, String newBody) async {
    final previous = state.items;
    final editedIso = DateTime.now().toUtc().toIso8601String();
    state = state.copyWith(
      clearEditingMessage: true,
      draftText: '',
      clearBannerError: true,
      items: previous
          .map(
            (it) => it.message.id == target.id
                ? it.copyWith(
                    message: it.message.copyWith(
                      body: newBody,
                      editedAt: editedIso,
                    ),
                  )
                : it,
          )
          .toList(),
    );

    try {
      await _repo.editMessage(target.id, newBody);
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(items: previous, bannerError: err.message);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        items: previous,
        bannerError: 'Could not edit message.',
      );
      return false;
    }
  }

  Future<bool> deleteMessage(String messageId) async {
    final previous = state.items;
    state = state.copyWith(
      clearBannerError: true,
      items: previous
          .map(
            (it) => it.message.id == messageId
                ? it.copyWith(
                    message: it.message.copyWith(
                      body: '',
                      deleted: true,
                      clearMedia: true,
                      clearLink: true,
                      shared: false,
                    ),
                    clearSignedImageUrl: true,
                    clearLocalImageBytes: true,
                  )
                : it,
          )
          .toList(),
    );

    try {
      await _repo.deleteMessage(messageId);
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(items: previous, bannerError: err.message);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        items: previous,
        bannerError: 'Could not delete message.',
      );
      return false;
    }
  }

  Future<bool> toggleReaction(String messageId, String emoji) async {
    if (!isValidReactionEmoji(emoji)) {
      state = state.copyWith(bannerError: 'Pick a single emoji.');
      return false;
    }
    final cleanEmoji = emoji.trim();
    final previous = state.items;
    state = state.copyWith(
      clearBannerError: true,
      items: previous
          .map(
            (it) => it.message.id == messageId
                ? it.copyWith(
                    message: it.message.copyWith(
                      reactions: optimisticToggleReaction(
                        it.message.reactions,
                        cleanEmoji,
                      ),
                    ),
                  )
                : it,
          )
          .toList(),
    );

    try {
      await _repo.toggleReaction(messageId, cleanEmoji);
      if (!ref.mounted) return true;
      final fresh = await _repo
          .reactionSummary([messageId])
          .catchError((_) => const <String, List<ChatReaction>>{});
      if (!ref.mounted) return true;
      if (fresh.containsKey(messageId)) {
        state = state.copyWith(
          items: state.items
              .map(
                (it) => it.message.id == messageId
                    ? it.copyWith(
                        message: it.message.copyWith(
                          reactions: fresh[messageId]!,
                        ),
                      )
                    : it,
              )
              .toList(),
        );
      }
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(items: previous, bannerError: err.message);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        items: previous,
        bannerError: 'Could not update reaction.',
      );
      return false;
    }
  }

  Future<bool> togglePinMessage(ChatMessage message) async {
    final shouldPin = !message.pinned;
    state = state.copyWith(clearBannerError: true);
    try {
      await _repo.pinMessage(message.id, pin: shouldPin);
      if (!ref.mounted) return true;
      final pins = await _repo
          .threadPins(threadId)
          .catchError((_) => state.pins);
      if (!ref.mounted) return true;
      final pinnedIds = pins.map((p) => p.messageId).toSet();
      state = state.copyWith(
        pins: pins,
        items: state.items
            .map(
              (it) => it.copyWith(
                message: it.message.copyWith(
                  pinned: pinnedIds.contains(it.message.id),
                ),
              ),
            )
            .toList(),
      );
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(bannerError: err.message);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(bannerError: 'Could not update pinned message.');
      return false;
    }
  }

  Future<bool> acceptMessageRequest() async {
    state = state.copyWith(requestBusy: true, clearBannerError: true);
    try {
      await _repo.respondDmRequest(threadId, accept: true);
      if (!ref.mounted) return true;
      final current = state.thread;
      state = state.copyWith(
        requestBusy: false,
        thread: current?.copyWith(
          requestState: 'accepted',
          requestIncoming: false,
        ),
      );
      unawaited(_markReadAndSync());
      unawaited(ref.read(chatInboxProvider.notifier).load(silent: true));
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(requestBusy: false, bannerError: err.message);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        requestBusy: false,
        bannerError: 'Could not accept message request.',
      );
      return false;
    }
  }

  Future<bool> declineMessageRequest() async {
    state = state.copyWith(requestBusy: true, clearBannerError: true);
    try {
      await _repo.respondDmRequest(threadId, accept: false);
      if (!ref.mounted) return true;
      state = state.copyWith(requestBusy: false);
      ref.read(chatInboxProvider.notifier).removeLocalThread(threadId);
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(requestBusy: false, bannerError: err.message);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        requestBusy: false,
        bannerError: 'Could not decline message request.',
      );
      return false;
    }
  }

  Future<bool> blockDmSender() async {
    final username = state.thread?.username ?? '';
    if (username.isEmpty) {
      state = state.copyWith(
        bannerError: 'This person cannot be blocked from here.',
      );
      return false;
    }
    state = state.copyWith(requestBusy: true, clearBannerError: true);
    try {
      await _repo.blockUser(username);
      if (!ref.mounted) return true;
      state = state.copyWith(requestBusy: false);
      ref.read(chatInboxProvider.notifier).removeLocalThread(threadId);
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(requestBusy: false, bannerError: err.message);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        requestBusy: false,
        bannerError: 'Could not block this user right now.',
      );
      return false;
    }
  }

  Future<bool> toggleMute() async {
    final current = state.thread;
    if (current == null) return false;
    final nextMuted = !current.muted;
    state = state.copyWith(
      thread: current.copyWith(muted: nextMuted),
      clearBannerError: true,
    );
    try {
      await _repo.muteThread(threadId, hours: nextMuted ? 8760 : 0);
      unawaited(ref.read(chatInboxProvider.notifier).load(silent: true));
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(thread: current, bannerError: err.message);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        thread: current,
        bannerError: 'Could not update mute setting.',
      );
      return false;
    }
  }

  Future<bool> leaveEventChat() async {
    state = state.copyWith(clearBannerError: true);
    try {
      await _repo.leaveThread(threadId);
      ref.read(chatInboxProvider.notifier).removeLocalThread(threadId);
      return true;
    } on SkilientRefusalException catch (err) {
      if (!ref.mounted) return false;
      state = state.copyWith(bannerError: err.message);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(bannerError: 'Could not leave event chat.');
      return false;
    }
  }

  // ---- In-thread search & highlight ----

  void toggleSearch() {
    final next = !state.searchOpen;
    if (!next) {
      _searchDebounce?.cancel();
      _searchSeq++;
      state = state.copyWith(
        searchOpen: false,
        searchQuery: '',
        searchHits: const [],
        searching: false,
      );
    } else {
      state = state.copyWith(searchOpen: true);
    }
  }

  void setSearchQuery(String query) {
    final trimmed = query.trim();
    _searchDebounce?.cancel();
    final runSeq = ++_searchSeq;

    if (trimmed.length < 2) {
      state = state.copyWith(
        searchQuery: query,
        searchHits: const [],
        searching: false,
      );
      return;
    }

    state = state.copyWith(searchQuery: query, searching: true);
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      unawaited(_runThreadSearch(trimmed, runSeq));
    });
  }

  Future<void> _runThreadSearch(String query, int runSeq) async {
    try {
      final hits = await _repo.searchChats(query, threadId: threadId);
      if (!ref.mounted || runSeq != _searchSeq) return;
      state = state.copyWith(searchHits: hits, searching: false);
    } catch (_) {
      if (!ref.mounted || runSeq != _searchSeq) return;
      state = state.copyWith(searchHits: const [], searching: false);
    }
  }

  void highlightMessage(String messageId) {
    _highlightTimer?.cancel();
    state = state.copyWith(highlightedMessageId: messageId);
    _highlightTimer = Timer(const Duration(seconds: 3), () {
      if (ref.mounted && state.highlightedMessageId == messageId) {
        state = state.copyWith(clearHighlightedMessageId: true);
      }
    });
  }

  void dismissBannerError() {
    state = state.copyWith(clearBannerError: true);
  }

  // ---- Realtime & presence internals ----

  Future<void> _markReadAndSync() async {
    try {
      await _repo.markThreadRead(threadId);
      if (ref.mounted) {
        ref.read(chatInboxProvider.notifier).markLocalRead(threadId);
      }
    } catch (_) {
      // Read mark failure is non-fatal.
    }
  }

  void _queryDmPresence() {
    if (!ref.mounted) return;
    final otherId = state.thread?.otherId ?? '';
    if (state.thread?.isDm == true && otherId.isNotEmpty) {
      ref.read(realtimeSocketProvider).queryPresence([otherId]);
    }
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    if (!ref.mounted) return;

    if (event is RealtimeReadyEvent) {
      _queryDmPresence();
      return;
    }

    if (event is RealtimePresenceEvent) {
      final otherId = state.thread?.otherId ?? '';
      if (otherId.isNotEmpty && event.users.containsKey(otherId)) {
        state = state.copyWith(presence: event.users[otherId]);
      }
      return;
    }

    if (event is RealtimeSubscribedEvent && event.topic == 'thread:$threadId') {
      unawaited(_catchUpLatestMessages());
      return;
    }

    if (event is! RealtimeMessageEvent) return;
    if (event.topic != 'thread:$threadId') return;

    final p = event.payload;
    switch (event.event) {
      case 'message.sent':
        unawaited(_handleIncomingMessage(p));
      case 'message.edited':
        final id = readString(p, 'id');
        final body = readString(p, 'body');
        if (id.isNotEmpty) {
          state = state.copyWith(
            items: state.items
                .map(
                  (it) => it.message.id == id
                      ? it.copyWith(
                          message: it.message.copyWith(
                            body: body.isNotEmpty ? body : it.message.body,
                            editedAt: DateTime.now().toUtc().toIso8601String(),
                          ),
                        )
                      : it,
                )
                .toList(),
          );
        }
      case 'message.deleted':
        final id = readString(p, 'id');
        if (id.isNotEmpty) {
          state = state.copyWith(
            items: state.items
                .map(
                  (it) => it.message.id == id
                      ? it.copyWith(
                          message: it.message.copyWith(
                            body: '',
                            deleted: true,
                            clearMedia: true,
                            clearLink: true,
                            shared: false,
                          ),
                          clearSignedImageUrl: true,
                        )
                      : it,
                )
                .toList(),
          );
        }
      case 'message.removed':
        final id = readString(p, 'id');
        if (id.isNotEmpty) {
          state = state.copyWith(
            items: state.items.where((it) => it.message.id != id).toList(),
          );
        }
      case 'reaction.changed':
        final messageId = readString(p, 'messageId', snake: 'message_id');
        if (messageId.isNotEmpty) {
          unawaited(_refreshMessageReactions(messageId));
        }
      case 'pins.changed':
        unawaited(_refreshPins());
      case 'read':
        unawaited(_refreshReceipt());
      case 'delivered':
        final at = readString(p, 'at').isNotEmpty
            ? readString(p, 'at')
            : DateTime.now().toUtc().toIso8601String();
        state = state.copyWith(otherDeliveredAt: at);
      case 'request.accepted':
        final current = state.thread;
        if (current != null) {
          state = state.copyWith(
            thread: current.copyWith(
              requestState: 'accepted',
              requestIncoming: false,
            ),
          );
        }
      case 'typing':
        final who = readString(p, 'userId', snake: 'user_id');
        if (who.isNotEmpty && who != currentUserId) {
          _recordTyping(who);
        }
    }
  }

  Future<void> _handleIncomingMessage(Map<String, dynamic> p) async {
    final id = readString(p, 'id');
    if (id.isEmpty) return;

    final senderId = readString(p, 'senderId', snake: 'sender_id');
    final body = readString(p, 'body');
    final createdAt = readString(
      p,
      'createdAt',
      snake: 'created_at',
      fallback: DateTime.now().toUtc().toIso8601String(),
    );
    final mediaPath = readString(p, 'mediaPath', snake: 'media_path');
    final mediaWidth = readInt(p, 'mediaWidth', snake: 'media_width');
    final mediaHeight = readInt(p, 'mediaHeight', snake: 'media_height');
    final replyToId = readString(p, 'replyToId', snake: 'reply_to_id');
    final sharedPostId =
        readString(p, 'sharedPostId', snake: 'shared_post_id');
    final shared = readBool(p, 'shared');

    String? signedUrl;
    if (mediaPath.isNotEmpty) {
      final links = await _repo
          .imageLinks(threadId, [mediaPath])
          .catchError((_) => const <String, String>{});
      signedUrl = links[mediaPath];
    }
    if (!ref.mounted) return;

    // Clear sender from typing set.
    _clearTyping(senderId);

    if (state.items.any((it) => it.message.id == id)) return;

    final quoted = replyToId.isNotEmpty
        ? state.items
            .where((it) => it.message.id == replyToId)
            .firstOrNull
            ?.message
        : null;

    final incoming = ConversationItem(
      message: ChatMessage(
        id: id,
        senderId: senderId,
        body: body,
        createdAt: createdAt,
        media: mediaPath.isNotEmpty
            ? MediaItem(
                path: mediaPath,
                width: mediaWidth,
                height: mediaHeight,
              )
            : null,
        replyToId: replyToId,
        replySenderId: quoted?.senderId ?? '',
        replyExcerpt:
            quoted != null ? quoted.excerpt : (replyToId.isNotEmpty ? 'Earlier message' : ''),
        sharedPostId: sharedPostId,
        shared: shared,
      ),
      status: ChatSendStatus.sent,
      signedImageUrl: signedUrl,
    );

    // Deduplicate against our own in-flight optimistic bubble.
    final pendingIdx = senderId == currentUserId
        ? state.items.indexWhere(
            (it) =>
                it.status == ChatSendStatus.sending &&
                it.clientId != null &&
                it.message.body == body,
          )
        : -1;

    final nextItems = List<ConversationItem>.from(state.items);
    if (pendingIdx >= 0) {
      final prev = nextItems[pendingIdx];
      nextItems[pendingIdx] = incoming.copyWith(
        signedImageUrl: incoming.signedImageUrl ?? prev.signedImageUrl,
        localImageBytes: prev.localImageBytes,
      );
    } else {
      nextItems.add(incoming);
    }

    state = state.copyWith(items: nextItems);

    if (senderId != currentUserId && !state.isPendingIncomingRequest) {
      unawaited(_repo.markThreadDelivered(threadId).catchError((_) {}));
      unawaited(_markReadAndSync());
    }
  }

  Future<void> _catchUpLatestMessages() async {
    try {
      final latest = await _repo.threadMessages(threadId, limit: 20);
      if (!ref.mounted || latest.isEmpty) return;
      final ordered = latest.reversed.toList();
      final known = state.items.map((it) => it.message.id).toSet();
      final missing = ordered.where((m) => !known.contains(m.id)).toList();
      if (missing.isEmpty) return;

      final paths = missing
          .map((m) => m.media?.path ?? '')
          .where((p) => p.isNotEmpty)
          .toList();
      final signed = paths.isEmpty
          ? const <String, String>{}
          : await _repo
              .imageLinks(threadId, paths)
              .catchError((_) => const <String, String>{});
      if (!ref.mounted) return;

      final merged = [
        ...state.items,
        ...missing.map(
          (m) => ConversationItem(
            message: m,
            status: ChatSendStatus.sent,
            signedImageUrl: m.media != null ? signed[m.media!.path] : null,
          ),
        ),
      ]..sort((a, b) => a.message.createdAt.compareTo(b.message.createdAt));

      state = state.copyWith(items: merged);
    } catch (_) {
      // Catch-up is best-effort.
    }
  }

  Future<void> _refreshMessageReactions(String messageId) async {
    try {
      final map = await _repo.reactionSummary([messageId]);
      if (!ref.mounted) return;
      final reactions = map[messageId] ?? const <ChatReaction>[];
      state = state.copyWith(
        items: state.items
            .map(
              (it) => it.message.id == messageId
                  ? it.copyWith(
                      message: it.message.copyWith(reactions: reactions),
                    )
                  : it,
            )
            .toList(),
      );
    } catch (_) {}
  }

  Future<void> _refreshPins() async {
    try {
      final pins = await _repo.threadPins(threadId);
      if (!ref.mounted) return;
      final pinnedIds = pins.map((p) => p.messageId).toSet();
      state = state.copyWith(
        pins: pins,
        items: state.items
            .map(
              (it) => it.copyWith(
                message: it.message.copyWith(
                  pinned: pinnedIds.contains(it.message.id),
                ),
              ),
            )
            .toList(),
      );
    } catch (_) {}
  }

  Future<void> _refreshReceipt() async {
    try {
      final readAt = await _repo.dmReceipt(threadId);
      if (!ref.mounted) return;
      if (readAt.isNotEmpty) {
        state = state.copyWith(otherReadAt: readAt);
      }
    } catch (_) {}
  }

  void _recordTyping(String userId) {
    _typingExpiryTimers[userId]?.cancel();
    final updated = Set<String>.from(state.typingUserIds)..add(userId);
    state = state.copyWith(typingUserIds: updated);
    _typingExpiryTimers[userId] = Timer(_kTypingDisplayDuration, () {
      _clearTyping(userId);
    });
  }

  void _clearTyping(String userId) {
    _typingExpiryTimers.remove(userId)?.cancel();
    if (!ref.mounted || !state.typingUserIds.contains(userId)) return;
    final updated = Set<String>.from(state.typingUserIds)..remove(userId);
    state = state.copyWith(typingUserIds: updated);
  }
}

final chatConversationProvider = NotifierProvider.autoDispose
    .family<ChatConversationController, ChatConversationState, String>(
  ChatConversationController.new,
);
