import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/features/chat/data/chat_disk.dart';
import 'package:skilient/providers.dart';

/// What someone wrote in each chat and hasn't sent, by thread id. Kept on this phone until they sign out.
final draftsProvider = NotifierProvider<Drafts, Map<String, String>>(Drafts.new);

class Drafts extends Notifier<Map<String, String>> {
  static const _file = 'drafts', _saveAfter = Duration(milliseconds: 400);

  Future<void> _ready = Future.value();
  Timer? _timer;

  @override
  Map<String, String> build() {
    final user = ref.watch(viewerIdProvider);
    final disk = ref.watch(chatDiskProvider);
    ref.onDispose(() => _timer?.cancel());
    _ready = user == null ? disk.clear() : _load(ref, disk, user);
    return const {};
  }

  Future<void> _load(Ref ref, ChatDisk disk, String user) async {
    final saved = await disk.read(_file);
    // Someone else's, from before a sign-out this phone didn't finish: written over by the next save.
    if (!ref.mounted || saved == null || saved['user'] != user) return;
    if (saved['drafts'] case final Map<String, Object?> drafts) {
      state = {
        for (final MapEntry(:key, :value) in drafts.entries)
          if (value is String) key: value,
        ...state,
      };
    }
  }

  /// The chat's draft, once what was saved has been read.
  Future<String> of(String threadId) async {
    final ref = this.ref;
    await _ready;
    return ref.mounted ? state[threadId] ?? '' : '';
  }

  void set(String threadId, String text) {
    if ((state[threadId] ?? '') == text) return;
    state = text.trim().isEmpty ? ({...state}..remove(threadId)) : {...state, threadId: text};
    _timer?.cancel();
    _timer = Timer(_saveAfter, save);
  }

  /// Writes now: the app is leaving the screen and may not come back.
  void save() {
    _timer?.cancel();
    final user = ref.read(viewerIdProvider);
    if (user == null) return;
    final disk = ref.read(chatDiskProvider), ref_ = ref;
    unawaited(_ready.then((_) => ref_.mounted ? disk.write(_file, {'user': user, 'drafts': state}) : null));
  }
}
