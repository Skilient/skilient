import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/media/media_uploader.dart';
import 'package:skilient/core/storage/key_value_store.dart';
import 'package:skilient/features/post/post.dart';
import 'package:skilient/features/post/retry.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';
import 'package:skilient/providers.dart';

/// Lets the person choose up to `room` pictures. A provider, so a test can choose some.
final pickPostImagesProvider = Provider<Future<List<Uint8List>> Function(int room)>(
  (ref) => (room) async {
    // As large as web keeps them (2,000 px); the uploader makes them smaller still where it can.
    final picked = await ImagePicker().pickMultiImage(limit: room, maxWidth: 2000, maxHeight: 2000, imageQuality: 90, requestFullMetadata: false);
    // Older phones ignore the limit.
    return [for (final file in picked.take(room)) await file.readAsBytes()];
  },
);

/// Where a draft waits: what someone hasn't posted yet is theirs alone, so it goes in the encrypted storage.
final draftStoreProvider = Provider<KeyValueStore>((ref) => const SecureKeyValueStore());

/// A graduate posts to the Global Feed only (PRD 5.25).
final isGraduateProvider = Provider<bool>((ref) => ref.watch(sessionProvider.select((s) => s?.claims?.gate?['status'] == 'graduate')));

/// A photo on its way to a post: sent as soon as it is chosen.
@immutable
class DraftImage {
  const DraftImage({required this.id, required this.bytes, this.progress = 0, this.uploaded, this.failure});

  final int id;
  final Uint8List bytes;
  final double progress;
  final UploadedImage? uploaded;
  final Object? failure;

  bool get sending => uploaded == null && failure == null;
}

@immutable
class ComposerState {
  const ComposerState({
    this.poll = false,
    this.global = false,
    this.body = '',
    this.options = const ['', ''],
    this.days = 3,
    this.images = const [],
    this.posting = false,
    this.failure,
  });

  /// A poll rather than a post.
  final bool poll;

  /// For the Global Feed rather than the University Feed.
  final bool global;
  final String body;
  final List<String> options;
  final int days;
  final List<DraftImage> images;
  final bool posting;
  final Object? failure;

  int get filledOptions => options.where((o) => o.trim().isNotEmpty).length;
  bool get sendingImages => !poll && images.any((i) => i.sending);

  /// What is still missing, in web's words; null when it can be posted.
  String? get hint {
    if (poll) return body.trim().isNotEmpty && filledOptions >= 2 ? null : 'Add a question and at least 2 options to post.';
    if (images.any((i) => i.failure != null)) return "A photo didn't upload. Try it again or remove it.";
    return body.trim().isNotEmpty || images.isNotEmpty ? null : 'Write something or add a photo to post.';
  }

  ComposerState copyWith({bool? poll, bool? global, String? body, List<String>? options, int? days, List<DraftImage>? images, bool? posting, Object? failure}) => ComposerState(
    poll: poll ?? this.poll,
    global: global ?? this.global,
    body: body ?? this.body,
    options: options ?? this.options,
    days: days ?? this.days,
    images: images ?? this.images,
    posting: posting ?? this.posting,
    failure: failure,
  );
}

/// The post being written. It outlives its screen: the words and the poll are kept on the phone until they are
/// posted, and the photos until the app closes.
final composerProvider = AsyncNotifierProvider<ComposerController, ComposerState>(ComposerController.new);

class ComposerController extends AsyncNotifier<ComposerState> {
  final _retry = RetryKey();
  Timer? _pause;
  int _nextImage = 0;

  @override
  Future<ComposerState> build() async {
    final viewer = ref.watch(viewerIdProvider);
    ref.onDispose(() => _pause?.cancel());
    final graduate = ref.read(isGraduateProvider);
    try {
      return _read(await ref.read(draftStoreProvider).read(_place(viewer))).copyWith(global: graduate ? true : null);
    } on Exception {
      return ComposerState(global: graduate);
    }
  }

  static String _place(String? viewer) => 'post_draft_$viewer';

  static ComposerState _read(String? saved) {
    final draft = saved == null ? null : readObject(saved);
    if (draft == null) return const ComposerState();
    final options = draft['options'];
    final days = draft['days'];
    return ComposerState(
      poll: draft['poll'] == true,
      global: draft['global'] == true,
      body: draft['body'] is String ? draft['body']! as String : '',
      options: options is List && options.length >= 2 && options.length <= pollOptionsMax ? options.whereType<String>().toList() : const ['', ''],
      days: days is int && days >= 1 && days <= pollDaysMax ? days : 3,
    );
  }

  ComposerState get _now => state.requireValue;
  set _now(ComposerState next) => state = AsyncData(next);

  /// Changes the draft and keeps it, a moment after the last key.
  void edit(ComposerState Function(ComposerState draft) change) {
    if (_now.posting) return;
    _now = change(_now);
    _pause?.cancel();
    _pause = Timer(const Duration(milliseconds: 400), () => unawaited(save()));
  }

  /// Writes the draft now: the screen closes, or the app leaves.
  Future<void> save() async {
    _pause?.cancel();
    final draft = state.value;
    if (draft == null) return;
    final store = ref.read(draftStoreProvider);
    final place = _place(ref.read(viewerIdProvider));
    try {
      if (draft.body.trim().isEmpty && !(draft.poll && draft.filledOptions > 0)) {
        await store.delete(place);
      } else {
        await store.write(place, jsonEncode({'poll': draft.poll, 'global': draft.global, 'body': draft.body, 'options': draft.options, 'days': draft.days}));
      }
    } on Exception {
      // It is still in memory while the app runs.
    }
  }

  Future<void> addImages() async {
    final room = postImagesMax - _now.images.length;
    if (room <= 0 || _now.posting) return;
    final List<Uint8List> picked;
    try {
      picked = await ref.read(pickPostImagesProvider)(room);
    } on PlatformException {
      if (!ref.mounted) return;
      _now = _now.copyWith(
        failure: const ApiFailure(kind: FailureKind.refused, message: "Couldn't open those pictures. Try others."),
      );
      return;
    }
    if (!ref.mounted || picked.isEmpty) return;
    final added = [for (final bytes in picked) DraftImage(id: _nextImage++, bytes: bytes)];
    _now = _now.copyWith(images: [..._now.images, ...added]);
    for (final image in added) {
      unawaited(_upload(image));
    }
  }

  void retryImage(DraftImage image) {
    final again = DraftImage(id: image.id, bytes: image.bytes);
    _set(again);
    unawaited(_upload(again));
  }

  void removeImage(DraftImage image) {
    if (_now.posting) return;
    _now = _now.copyWith(
      images: [
        for (final i in _now.images)
          if (i.id != image.id) i,
      ],
    );
  }

  /// Does nothing for a photo that was removed while it was on its way.
  void _set(DraftImage image) {
    if (!ref.mounted || !state.hasValue || !_now.images.any((i) => i.id == image.id)) return;
    _now = _now.copyWith(images: [for (final i in _now.images) i.id == image.id ? image : i], failure: _now.failure);
  }

  Future<void> _upload(DraftImage image) async {
    try {
      final uploaded = await ref
          .read(mediaUploaderProvider)
          .upload(
            image.bytes,
            kind: UploadKind.post,
            onProgress: (p) => _set(DraftImage(id: image.id, bytes: image.bytes, progress: p)),
          );
      _set(DraftImage(id: image.id, bytes: image.bytes, progress: 1, uploaded: uploaded));
    } catch (error) {
      _set(DraftImage(id: image.id, bytes: image.bytes, failure: error));
    }
  }

  /// Posts it and returns its id, or null with the reason in the state. The same draft sent twice is one post.
  Future<String?> post() async {
    final draft = _now;
    if (draft.posting || draft.hint != null || draft.sendingImages) return null;
    final request = CreatePostRequest(
      type: draft.poll ? 'poll' : 'general',
      audience: draft.global ? 'global' : 'university',
      body: draft.body.trim(),
      media: draft.poll ? null : [for (final i in draft.images) Media(path: i.uploaded!.path, width: i.uploaded!.width, height: i.uploaded!.height)],
      poll: draft.poll
          ? PollDetails(
              options: [
                for (final o in draft.options)
                  if (o.trim().isNotEmpty) o.trim(),
              ],
              days: draft.days,
            )
          : null,
    );
    _now = draft.copyWith(posting: true);
    try {
      final reply = await ref.read(apiClientProvider).content.createPost(request, headers: _retry.of(base64Encode(request.writeToBuffer())).headers);
      _retry.done();
      if (!ref.mounted) return reply.postId;
      _now = ComposerState(global: draft.global);
      await save();
      return reply.postId;
    } catch (error) {
      if (ref.mounted) _now = draft.copyWith(failure: error);
      return null;
    }
  }
}
