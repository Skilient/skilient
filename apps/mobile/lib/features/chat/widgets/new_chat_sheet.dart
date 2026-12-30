import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/data/threads.dart';
import 'package:skilient/features/chat/widgets/chat_search.dart';
import 'package:skilient/shared/people_cards.dart';

/// Picks a friend and opens the chat with them (web's `NewMessagePicker`).
Future<void> startChat(BuildContext context) => showSkSheet<void>(context, title: 'New message', builder: (_) => const _NewChat());

class _NewChat extends ConsumerStatefulWidget {
  const _NewChat();

  @override
  ConsumerState<_NewChat> createState() => _NewChatState();
}

class _NewChatState extends ConsumerState<_NewChat> {
  String _query = '';
  String? _opening, _problem;

  Future<void> _open(PersonCard friend) async {
    if (_opening != null) return;
    setState(() {
      _opening = friend.username;
      _problem = null;
    });
    final router = GoRouter.of(context), sheet = Navigator.of(context);
    try {
      final id = await ref.read(threadsProvider.notifier).openDm(friend.username);
      if (!mounted) return;
      sheet.pop();
      router.push('/chat/$id').ignore();
    } catch (error) {
      if (mounted) {
        setState(() {
          _opening = null;
          _problem = ApiFailure.from(error).message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => SkAsync(
    value: ref.watch(chatFriendsProvider),
    onRetry: () => ref.invalidate(chatFriendsProvider),
    loading: (_) => Column(
      children: [
        for (var i = 0; i < 3; i++) const Padding(padding: EdgeInsets.only(bottom: 12), child: SkSkeleton(height: 48, radius: SkRadii.md)),
      ],
    ),
    builder: (context, friends) {
      if (friends.isEmpty) {
        return SkEmpty(
          icon: Ph.usersThree,
          title: 'No friends here yet',
          description: 'Add classmates in Friends, then message them here.',
          actionLabel: 'Go to Friends',
          onAction: () {
            final router = GoRouter.of(context);
            Navigator.pop(context);
            router.push('/friends').ignore();
          },
        );
      }
      final shown = [for (final f in friends) if (matchesFriend(f, _query)) f];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SkField(label: 'Friend', hint: 'Name or @username', onChanged: (value) => setState(() => _query = value.trim())),
          if (_problem != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(liveRegion: true, child: Text(_problem!, style: context.skText.bodySm.copyWith(color: context.sk.textError))),
            ),
          const SizedBox(height: 8),
          if (shown.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text('No friends match "$_query".', style: context.skText.bodySm)),
          for (final f in shown)
            ListTile(
              contentPadding: EdgeInsets.zero,
              minTileHeight: 56,
              enabled: _opening == null,
              leading: SkAvatar(name: f.name, imageUrl: f.avatarUrl, decorative: true),
              title: Text(f.name),
              subtitle: Text(_opening == f.username ? 'Opening…' : '@${f.username}'),
              onTap: () => _open(f),
            ),
        ],
      );
    },
  );
}
