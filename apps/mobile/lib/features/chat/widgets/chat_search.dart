import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/data/chat_api.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/threads.dart';
import 'package:skilient/features/chat/widgets/chat_parts.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show ListFriendsRequest;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/people_cards.dart';
import 'package:skilient/shared/time.dart';

/// This person's friends, for starting a chat.
final chatFriendsProvider = FutureProvider.autoDispose<List<PersonCard>>((ref) async {
  final reply = await ref.watch(apiClientProvider).people.listFriends(ListFriendsRequest());
  final config = ref.read(appConfigProvider) ?? await ref.read(configRepositoryProvider).load();
  return [
    for (final f in reply.friends)
      PersonCard(userId: f.person.userId, name: f.person.fullName, username: f.person.username, avatarUrl: config.imageUrl('avatars', f.person.avatarPath), department: f.person.department),
  ];
});

bool matchesFriend(PersonCard friend, String query) {
  final q = query.toLowerCase().replaceFirst('@', '');
  return friend.name.toLowerCase().contains(q) || friend.username.toLowerCase().contains(q) || friend.department.toLowerCase().contains(q);
}

typedef ChatQuery = ({String text, String threadId});

/// Messages that hold the words, a moment after the last letter.
final chatHitsProvider = FutureProvider.autoDispose.family<List<ChatHit>, ChatQuery>((ref, query) async {
  var left = false;
  ref.onDispose(() => left = true);
  await Future<void>.delayed(const Duration(milliseconds: 250));
  return left ? const [] : ref.read(chatApiProvider).search(query.text, threadId: query.threadId);
});

/// The shortest search messaging answers.
const shortestSearch = 2;

/// People and messages that match, in place of the list.
class ChatResults extends ConsumerWidget {
  const ChatResults({super.key, required this.query, required this.onThread, required this.onFriend, required this.onHit});

  final String query;
  final void Function(ChatThread thread) onThread;
  final void Function(PersonCard friend) onFriend;
  final void Function(ChatHit hit) onHit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = query.toLowerCase();
    final threads = [
      for (final t in ref.watch(threadsProvider).value ?? const <ChatThread>[])
        if (t.title.toLowerCase().contains(q) || t.username.toLowerCase().contains(q)) t,
    ];
    final known = {for (final t in threads) t.otherId};
    final friends = [
      for (final f in ref.watch(chatFriendsProvider).value ?? const <PersonCard>[])
        if (!known.contains(f.userId) && matchesFriend(f, q)) f,
    ];
    final hits = ref.watch(chatHitsProvider((text: query, threadId: '')));
    final people = [
      for (final t in threads.take(6)) ListTile(minTileHeight: 56, leading: ThreadAvatar(t, size: 36), title: Text(t.title), onTap: () => onThread(t)),
      for (final f in friends.take(6))
        ListTile(
          minTileHeight: 56,
          leading: SkAvatar(name: f.name, imageUrl: f.avatarUrl, size: 36, decorative: true),
          title: Text(f.name),
          subtitle: Text('@${f.username}'),
          onTap: () => onFriend(f),
        ),
    ];
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        if (people.isNotEmpty) ...[const _Heading('People and chats'), ...people],
        ...switch (hits) {
          AsyncValue(hasValue: true, value: final found?) when found.isNotEmpty => [const _Heading('Messages'), for (final h in found) HitTile(h, onTap: () => onHit(h))],
          AsyncValue(hasValue: true) when people.isEmpty => [const SkEmpty(icon: Ph.magnifyingGlass, title: 'No people or messages match', description: 'Try a name, or a word from the message.')],
          AsyncValue(hasError: true, :final error?) => [SkError(error: error, onRetry: () => ref.invalidate(chatHitsProvider))],
          AsyncValue(isLoading: true) => [const Padding(padding: EdgeInsets.all(24), child: Center(child: SkSkeleton(height: 48, radius: SkRadii.md)))],
          _ => const <Widget>[],
        },
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), child: Semantics(header: true, child: Text(text, style: context.skText.label)));
}

/// A message found by search.
class HitTile extends StatelessWidget {
  const HitTile(this.hit, {super.key, required this.onTap, this.inThread = false});

  final ChatHit hit;
  final VoidCallback onTap;

  /// Every hit is from the same chat, so its name isn't repeated.
  final bool inThread;

  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 56,
    contentPadding: inThread ? EdgeInsets.zero : null,
    title: Row(
      children: [
        Expanded(child: Text(inThread ? hit.senderName : hit.threadTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.skText.label)),
        if (hit.createdAt case final at?) Text(shortTime(at), style: context.skText.caption.copyWith(fontSize: 12)),
      ],
    ),
    subtitle: Text(inThread ? hit.excerpt : '${hit.senderName}: ${hit.excerpt}', maxLines: 2, overflow: TextOverflow.ellipsis),
    onTap: onTap,
  );
}

/// Searches one chat; gives the message someone chose.
Future<ChatHit?> searchThread(BuildContext context, String threadId) => showSkSheet<ChatHit>(context, title: 'Search this chat', builder: (context) => _ThreadSearch(threadId));

class _ThreadSearch extends ConsumerStatefulWidget {
  const _ThreadSearch(this.threadId);

  final String threadId;

  @override
  ConsumerState<_ThreadSearch> createState() => _ThreadSearchState();
}

class _ThreadSearchState extends ConsumerState<_ThreadSearch> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = (text: _query, threadId: widget.threadId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkField(label: 'Words in the message', autofocus: true, textInputAction: TextInputAction.search, onChanged: (value) => setState(() => _query = value.trim())),
        const SizedBox(height: 12),
        if (_query.length >= shortestSearch)
          SkAsync(
            value: ref.watch(chatHitsProvider(query)),
            onRetry: () => ref.invalidate(chatHitsProvider(query)),
            loading: (_) => const SkSkeleton(height: 48, radius: SkRadii.md),
            builder: (context, hits) => hits.isEmpty
                ? Text('No messages match.', style: context.skText.bodySm)
                : Column(children: [for (final h in hits) HitTile(h, inThread: true, onTap: () => Navigator.pop(context, h))]),
          ),
      ],
    );
  }
}
