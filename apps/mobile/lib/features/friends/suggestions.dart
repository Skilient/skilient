import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/friends/friends_data.dart';
import 'package:skilient/features/friends/person_tile.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/providers.dart';

/// People you may know, with why (web's `PeopleYouMayKnow`). Someone dismissed never comes back, so that is only sent
/// once the chance to undo it is over.
class Suggestions extends ConsumerStatefulWidget {
  const Suggestions({super.key, this.quiet = false});

  /// Nothing at all when there is no one to suggest, or the list can't be loaded.
  final bool quiet;

  @override
  ConsumerState<Suggestions> createState() => _SuggestionsState();
}

class _SuggestionsState extends ConsumerState<Suggestions> {
  static const _undoFor = Duration(seconds: 7);

  /// Dismissed here, with the call that tells people; null once it went.
  final _dismissed = <String, (Timer, Future<void> Function())?>{};

  @override
  void dispose() {
    for (final (timer, send) in _dismissed.values.nonNulls) {
      timer.cancel();
      unawaited(send());
    }
    super.dispose();
  }

  void _dismiss(PeopleYouMayKnowResponse_Suggestion person) {
    final people = ref.read(apiClientProvider).people;
    final action = UserAction();
    Future<void> send() async {
      try {
        await people.dismissSuggestion(DismissSuggestionRequest(username: person.username), headers: action.headers);
      } catch (error) {
        if (!mounted) return;
        setState(() => _dismissed.remove(person.username));
        showSkFailure(context, error);
      }
    }

    final timer = Timer(_undoFor, () {
      _dismissed[person.username] = null;
      unawaited(send());
    });
    setState(() => _dismissed[person.username] = (timer, send));
    showSkToast(
      context,
      'Dismissed ${person.fullName}',
      actionLabel: 'Undo',
      onAction: () {
        if (!mounted || _dismissed[person.username] == null) return;
        timer.cancel();
        setState(() => _dismissed.remove(person.username));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(suggestionsProvider);
    final requests = ref.watch(friendRequestsProvider).value;
    final asked = {
      for (final r in [...?requests?.received, ...?requests?.sent]) r.person.username,
    };
    final people = [
      for (final p in value.value ?? const <PeopleYouMayKnowResponse_Suggestion>[])
        if (!asked.contains(p.username) && !_dismissed.containsKey(p.username)) p,
    ];
    if (widget.quiet && people.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Heading('People you may know'),
        SkAsync(
          value: value,
          onRetry: () => ref.invalidate(suggestionsProvider),
          loading: (_) => const BlocksLoading([64, 64]),
          builder: (context, _) => people.isEmpty
              ? Text('No suggestions right now. They come from your batch, mutual friends, ventures and societies.', style: context.skText.bodySm)
              : Column(
                  children: [
                    for (final p in people)
                      PersonTile(
                        key: ValueKey(p.username),
                        name: p.fullName,
                        username: p.username,
                        avatarPath: p.avatarPath,
                        meta: studyLine(p.department, p.graduationYear),
                        below: Text(p.reason, style: context.skText.caption.copyWith(color: context.sk.signalInk)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AddFriendButton(username: p.username, name: p.fullName),
                            SkIconButton(icon: Ph.x, label: 'Dismiss ${p.fullName}', onPressed: () => _dismiss(p)),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
