import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart' show PostCard, PostCardsRequest;
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' show ImageLinksRequest;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';

/// Things bubbles need that come from another call: asked for as they come on screen, all of a frame's in one call,
/// and kept for a while.
abstract class _Batch<T> extends Notifier<Map<String, T>> {
  /// How long an answer is good for.
  Duration get keep;

  /// The most one call takes.
  static const _atOnce = 50;

  /// An answer for every one of [ids].
  Future<Map<String, T>> ask(List<String> ids);

  final _at = <String, DateTime>{};
  final _wanted = <String>{};

  @override
  Map<String, T> build() {
    ref.watch(viewerIdProvider);
    ref.onDispose(() {
      _at.clear();
      _wanted.clear();
    });
    return const {};
  }

  /// Safe to call from a build. What is already there stays until the new answer comes.
  void want(String id) {
    final at = _at[id];
    if (_wanted.contains(id) || (at != null && DateTime.now().difference(at) < keep)) return;
    if (_wanted.isEmpty) scheduleMicrotask(() => _flush(ref));
    _wanted.add(id);
  }

  Future<void> _flush(Ref ref) async {
    // Those that come while a call is out go in the next one.
    while (ref.mounted && _wanted.isNotEmpty) {
      final ids = _wanted.take(_atOnce).toList();
      try {
        final found = await ask(ids);
        if (!ref.mounted) return;
        final now = DateTime.now();
        for (final id in ids) {
          _at[id] = now;
        }
        state = {...state, ...found};
      } on Object {
        // Asked again the next time it comes on screen.
        if (!ref.mounted) return;
      }
      _wanted.removeAll(ids);
    }
  }
}

/// A shared post as its reader may see it (web's `SharedPreview`).
@immutable
class SharedPost {
  const SharedPost({required this.id, required this.author, required this.excerpt, required this.when, required this.images});

  factory SharedPost.of(PostCard card) {
    final text = card.body.replaceAll(RegExp(r'\s+'), ' ').trim();
    final at = parseTime(card.createdAt);
    return SharedPost(
      id: card.id,
      author: _society(card.societyJson) ?? card.authorName,
      excerpt: text.isNotEmpty ? text : (card.hasEvent() ? 'An event' : (card.hasPoll() ? 'A poll' : 'A post')),
      when: at == null ? '' : shortTime(at),
      images: card.media.length,
    );
  }

  final String id, author, excerpt, when;
  final int images;

  /// A post made as a society is the society's.
  static String? _society(String json) {
    try {
      return switch (json.isEmpty ? null : jsonDecode(json)) {
        {'name': final String name} => name,
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }
}

/// By post id; null for one this person can't see.
final sharedPostsProvider = NotifierProvider<SharedPosts, Map<String, SharedPost?>>(SharedPosts.new);

class SharedPosts extends _Batch<SharedPost?> {
  @override
  Duration get keep => const Duration(minutes: 5);

  @override
  Future<Map<String, SharedPost?>> ask(List<String> ids) async {
    final reply = await ref.read(apiClientProvider).content.postCards(PostCardsRequest(postIds: ids));
    return {for (final id in ids) id: null, for (final card in reply.cards) card.id: SharedPost.of(card)};
  }
}

/// Links to a chat's images, by path; null for one that is gone. Media signs each for 10 minutes; a photo that has
/// loaded stays on the phone after that.
final chatImagesProvider = NotifierProvider.family<ChatImages, Map<String, String?>, String>(ChatImages.new);

class ChatImages extends _Batch<String?> {
  ChatImages(this.threadId);

  final String threadId;

  @override
  Duration get keep => const Duration(minutes: 8);

  @override
  Future<Map<String, String?>> ask(List<String> ids) async {
    final reply = await ref.read(apiClientProvider).messaging.imageLinks(ImageLinksRequest(threadId: threadId, paths: ids));
    return {for (final id in ids) id: null, for (final link in reply.links) link.path: link.url};
  }
}
