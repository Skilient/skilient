import 'dart:async';
import 'dart:typed_data';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/media/media_uploader.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/features/chat/data/chat_disk.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' as pb;
import 'package:skilient/providers.dart';

/// A message the server took, and the bubble it was.
typedef SentMessage = ({Outgoing outgoing, ChatMessage message});

/// Every message on its way, in the order it was written, whichever chat is on screen.
///
/// Each chat's messages leave one at a time, so they arrive in order. One that can't leave waits for the connection to
/// come back; when it still can't, it and those behind it say so, and a tap sends them again. The server keeps one
/// copy however often a message is sent, by its idempotency key. What is waiting is also on disk, so closing the app
/// doesn't lose it.
final outboxProvider = NotifierProvider<Outbox, List<Outgoing>>(Outbox.new);

class Outbox extends Notifier<List<Outgoing>> {
  static const _file = 'outbox';

  /// Between tries while the app is online, before it gives up.
  static const pauses = [Duration(seconds: 1), Duration(seconds: 3)];

  /// While offline, in case the connection is back and only the socket isn't.
  static const _lookAgain = Duration(seconds: 20);

  /// The server forgets an idempotency key after a day. An older message is only sent again by its writer, who can
  /// see whether it arrived.
  static const _tooOld = Duration(hours: 20);

  final _sent = StreamController<SentMessage>.broadcast(sync: true);
  final _sending = <String>{};
  final _tries = <String, int>{};
  final _pauses = <String, Timer>{};
  Timer? _again;
  Future<void> _ready = Future.value();

  /// Each message as the server takes it, before it leaves [state].
  Stream<SentMessage> get sent => _sent.stream;

  bool get _online => ref.read(realtimeClientProvider).status == RealtimeStatus.online;

  @override
  List<Outgoing> build() {
    final user = ref.watch(viewerIdProvider);
    final disk = ref.watch(chatDiskProvider);
    final statuses = ref.watch(realtimeClientProvider).statuses.listen((status) {
      if (status == RealtimeStatus.online) _connected();
    });
    ref.onDispose(() {
      statuses.cancel();
      _again?.cancel();
      for (final timer in _pauses.values) {
        timer.cancel();
      }
      _pauses.clear();
      _sending.clear();
      _tries.clear();
    });
    _ready = user == null ? disk.clear() : _load(ref, disk, user);
    return const [];
  }

  Future<void> _load(Ref ref, ChatDisk disk, String user) async {
    final saved = await disk.read(_file);
    if (!ref.mounted) return;
    final now = DateTime.now();
    final waiting = [
      if (saved != null && saved['user'] == user)
        if (saved['messages'] case final List<Object?> messages)
          for (final json in messages)
            if (Outgoing.fromJson(json) case final m?)
              now.difference(m.writtenAt) < _tooOld ? m : m.copyWith(status: SendStatus.failed, problem: () => 'This was written a while ago and never sent.'),
    ];
    if (waiting.isNotEmpty) state = [...waiting, ...state];
    // Those of messages that have gone.
    await disk.dropImages(keep: {for (final m in waiting) ?m.image?.file});
    if (!ref.mounted) return;
    for (final thread in {for (final m in waiting) m.threadId}) {
      unawaited(_pump(thread));
    }
  }

  void _save() {
    final user = ref.read(viewerIdProvider);
    if (user == null) return;
    unawaited(ref.read(chatDiskProvider).write(_file, {'user': user, 'messages': [for (final m in state) m.toJson()]}));
  }

  Iterable<Outgoing> of(String threadId) => state.where((m) => m.threadId == threadId);

  /// Shows the message as sending, and sends it. [photo]'s bytes are kept until it has gone.
  Future<void> add(Outgoing message, {Uint8List? photo}) async {
    final ref = this.ref;
    state = [...state, message];
    await _ready;
    if (!ref.mounted) return;
    if (photo != null) {
      try {
        final file = await ref.read(chatDiskProvider).keepImage(message.id, photo);
        if (!ref.mounted) return;
        final image = message.image!;
        _change(message.id, (m) => m.copyWith(image: ChatImage(width: image.width, height: image.height, file: file)));
      } on Object {
        if (!ref.mounted) return;
        _change(message.id, (m) => m.copyWith(status: SendStatus.failed, problem: () => "This photo couldn't be kept on your phone. Free some space, then attach it again."));
      }
    }
    _save();
    await _pump(message.threadId);
  }

  /// Sends a failed message again, and with it the chat's others that weren't refused for what they are.
  void retry(String id) {
    final thread = state.where((m) => m.id == id).firstOrNull?.threadId;
    if (thread == null) return;
    state = [
      for (final m in state)
        m.threadId == thread && m.status == SendStatus.failed && (m.id == id || m.problem == null) ? m.copyWith(status: SendStatus.sending, problem: () => null) : m,
    ];
    _tries.remove(thread);
    unawaited(_pump(thread));
  }

  /// Forgets a message that wasn't sent.
  void discard(String id) {
    state = [for (final m in state) if (m.id != id) m];
    _save();
  }

  /// The bubble a live or fetched copy of this person's own message belongs to, when its reply hasn't come yet. That
  /// bubble leaves the outbox's rows, and the message takes its place.
  String? claim(String threadId, ChatMessage message, {required bool live}) {
    for (final m in of(threadId)) {
      if (m.arrivedAs == message.id) return m.id;
      final same = m.inFlight && m.arrivedAs == null && m.body == message.body && (m.image?.path ?? '') == (message.image?.path ?? '') && m.replyTo?.id == message.replyTo?.id;
      // An earlier message can say the same words: a fetched one must be newer than what was there at the time.
      if (!same || (!live && (m.after == null || !message.createdAt.isAfter(m.after!)))) continue;
      _change(m.id, (m) => m.copyWith(arrivedAs: () => message.id));
      return m.id;
    }
    return null;
  }

  void _change(String id, Outgoing Function(Outgoing m) change) => state = [for (final m in state) m.id == id ? change(m) : m];

  void _connected() {
    _again?.cancel();
    _tries.clear();
    for (final timer in _pauses.values) {
      timer.cancel();
    }
    _pauses.clear();
    _pumpAll();
  }

  void _pumpAll() {
    for (final thread in {for (final m in state) if (m.status == SendStatus.sending) m.threadId}) {
      unawaited(_pump(thread));
    }
  }

  Future<void> _pump(String threadId) async {
    final ref = this.ref;
    if (!_sending.add(threadId)) return;
    try {
      while (ref.mounted) {
        final next = of(threadId).where((m) => m.status == SendStatus.sending).firstOrNull;
        // A photo still being written to disk: [add] comes back here.
        if (next == null || (next.image != null && next.image!.path.isEmpty && next.image!.file == null)) return;
        if (!await _send(ref, next)) return;
      }
    } finally {
      if (ref.mounted) _sending.remove(threadId);
    }
  }

  /// One try. False when the ones behind it must wait.
  Future<bool> _send(Ref ref, Outgoing message) async {
    final id = message.id;
    try {
      final image = message.image;
      if (image != null && image.path.isEmpty) await _upload(ref, message);
      if (!ref.mounted) return false;
      final now = state.where((m) => m.id == id).firstOrNull;
      // Discarded meanwhile.
      if (now == null) return true;
      _change(id, (m) => m.copyWith(inFlight: true));
      final reply = await ref.read(apiClientProvider).messaging.sendMessage(
        pb.SendMessageRequest(
          threadId: now.threadId,
          body: now.body,
          replyToId: now.replyTo?.id,
          media: now.image == null ? null : pb.Media(path: now.image!.path, width: now.image!.width, height: now.image!.height),
        ),
        headers: UserAction(id).headers,
      );
      if (!ref.mounted) return false;
      _tries.remove(message.threadId);
      _sent.add((outgoing: now, message: _delivered(ref, now, reply.messageId)));
      state = [for (final m in state) if (m.id != id) m];
      _save();
      return true;
    } catch (error) {
      if (!ref.mounted) return false;
      return _failed(message, ApiFailure.from(error));
    }
  }

  static ChatMessage _delivered(Ref ref, Outgoing m, String id) => ChatMessage(
    id: id,
    localId: m.id,
    senderId: ref.read(viewerIdProvider) ?? '',
    // The server's own time comes with the live copy; until then its id is closer than this phone's clock.
    createdAt: ChatMessage.timeOfId(id) ?? DateTime.now().toUtc(),
    body: m.body,
    image: m.image,
    replyTo: m.replyTo,
  );

  Future<void> _upload(Ref ref, Outgoing message) async {
    final image = message.image!;
    final bytes = await ref.read(chatDiskProvider).readImage(image.file!);
    if (bytes == null) throw const ApiFailure(kind: FailureKind.refused, message: 'The photo is no longer on this phone. Attach it again.');
    var shown = 0.0;
    final stored = await ref.read(mediaUploaderProvider).upload(
      bytes,
      kind: UploadKind.chat,
      threadId: message.threadId,
      onProgress: (progress) {
        if (!ref.mounted || (progress - shown < 0.05 && progress < 1)) return;
        shown = progress;
        _change(message.id, (m) => m.copyWith(progress: () => progress));
      },
    );
    if (!ref.mounted) return;
    _change(message.id, (m) => m.copyWith(progress: () => null, image: ChatImage(path: stored.path, width: stored.width, height: stored.height, file: image.file)));
    // A retry after a restart must send the same image, or the server would see another message.
    _save();
  }

  bool _failed(Outgoing message, ApiFailure failure) {
    final thread = message.threadId;
    _change(message.id, (m) => m.copyWith(inFlight: false, progress: () => null));
    // Whoever signs in next sends it, if it is the same person.
    if (failure.kind == FailureKind.signedOut) return false;
    if (failure.canRetry && !_online) {
      _again?.cancel();
      _again = Timer(_lookAgain, _pumpAll);
      return false;
    }
    final tries = _tries[thread] ?? 0;
    if (failure.canRetry && tries < pauses.length) {
      _tries[thread] = tries + 1;
      _pauses[thread]?.cancel();
      _pauses[thread] = Timer(pauses[tries], () => _pump(thread));
      return false;
    }
    _tries.remove(thread);
    // Refused for what it is: the others can still go. Refused for sending too fast, or no answer at all: they'd
    // meet the same, and would overtake this one if they didn't.
    final all = failure.canRetry || failure.code == connect.Code.resourceExhausted;
    state = [
      for (final m in state)
        m.id == message.id || (all && m.threadId == thread && m.status == SendStatus.sending)
            ? m.copyWith(status: SendStatus.failed, problem: () => m.id == message.id && !failure.canRetry ? failure.message : null, arrivedAs: () => null)
            : m,
    ];
    _save();
    return !all;
  }
}
