import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show Submits;
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/posts.dart';
import 'package:skilient/features/post/widgets/post_menu.dart' show confirmBlock, firstName;
import 'package:skilient/features/post/widgets/post_parts.dart' show InlineProblem;
import 'package:skilient/features/profile/profile_state.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' show GetOrCreateDmRequest;
import 'package:skilient/gen/skilient/people/v1/people.connect.client.dart' show PeopleServiceClient;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/badges.dart';
import 'package:skilient/shared/report_sheet.dart';

/// What someone can do about another person (apps/web/components/friends/profile-friend-actions.tsx): add them, answer
/// their request, message them, and, in the menu, unfriend, block or report.
class RelationActions extends ConsumerStatefulWidget {
  const RelationActions({super.key, required this.userId, required this.username, required this.fullName});

  final String userId, username, fullName;

  @override
  ConsumerState<RelationActions> createState() => _RelationActionsState();
}

enum _More { unfriend, block, report }

class _RelationActionsState extends ConsumerState<RelationActions> with Submits {
  /// One write, then what it changed: the relation, what it lets this reader see, and the Friends badge.
  Future<bool> _change(Future<void> Function(PeopleServiceClient people, UserAction action) call) async {
    final people = ref.read(apiClientProvider).people;
    final done = await submit(() => call(people, UserAction()));
    if (done) {
      ref
        ..invalidate(relationProvider(widget.username))
        ..invalidate(profileProvider(widget.username));
      unawaited(ref.read(navBadgesProvider.notifier).refresh());
    }
    return done;
  }

  Future<void> _message() async {
    final messaging = ref.read(apiClientProvider).messaging;
    String? thread;
    final done = await submit(() async => thread = (await messaging.getOrCreateDm(GetOrCreateDmRequest(username: widget.username), headers: UserAction().headers)).threadId);
    if (done && mounted) openPath(context, '/chat/$thread');
  }

  Future<void> _more(_More choice) async {
    switch (choice) {
      case _More.report:
        await showReportSheet(context, target: ReportTarget.profile, id: widget.userId);
      case _More.unfriend:
        final sure = await confirmSk(
          context,
          title: 'Unfriend ${widget.fullName}?',
          message: "You'll go back to being strangers. Either of you can send a new request later.",
          confirmLabel: 'Unfriend',
          destructive: true,
        );
        if (sure) await _change((people, action) => people.unfriend(UnfriendRequest(username: widget.username), headers: action.headers));
      case _More.block:
        if (!await confirmBlock(context, widget.fullName)) return;
        if (!await _change((people, action) => people.blockUser(BlockUserRequest(username: widget.username), headers: action.headers))) return;
        ref.read(postsProvider.notifier).forgetAuthor(widget.userId);
        if (!mounted) return;
        // The profile is gone for both: back to where it was opened from.
        showSkToast(context, 'You blocked ${firstName(widget.fullName)}.');
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/feed');
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final relation = ref.watch(relationProvider(widget.username));
    final text = context.skText;
    return SkAsync(
      value: relation,
      onRetry: () => ref.invalidate(relationProvider(widget.username)),
      loading: (_) => const SkSkeleton(width: 220, height: 48, radius: 24),
      builder: (context, relation) {
        final (:state, :requestId) = relation;
        if (state.isEmpty || state == 'self') return const SizedBox.shrink();
        final List<Widget> actions = switch (state) {
          'blocked' => [
            Text('You blocked ${firstName(widget.fullName)}.', style: text.bodySm),
            SkButton(
              label: 'Unblock',
              variant: SkButtonVariant.secondary,
              loading: busy,
              onPressed: () => _change((people, action) => people.unblockUser(UnblockUserRequest(username: widget.username), headers: action.headers)),
            ),
          ],
          'sent' => [
            const SkTag('Request sent', icon: Ph.check),
            SkButton(
              label: 'Cancel request',
              variant: SkButtonVariant.secondary,
              loading: busy,
              onPressed: () => _change((people, action) => people.cancelFriendRequest(CancelFriendRequestRequest(requestId: requestId), headers: action.headers)),
            ),
          ],
          'received' => [
            SkButton(label: 'Accept request', loading: busy, onPressed: () => _answer(requestId, accept: true)),
            SkButton(label: 'Decline', variant: SkButtonVariant.secondary, onPressed: busy ? null : () => _answer(requestId, accept: false)),
          ],
          'friends' => [SkButton(label: 'Message', icon: Ph.chatCircle, loading: busy, onPressed: _message), const SkTag('Friends', icon: Ph.checkCircle)],
          _ => [
            SkButton(
              label: 'Add friend',
              icon: Ph.userPlus,
              loading: busy,
              onPressed: () => _change((people, action) => people.sendFriendRequest(SendFriendRequestRequest(username: widget.username), headers: action.headers)),
            ),
          ],
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ...actions,
                      // Anyone may ask to talk; who gets through is the other person's setting, which messaging applies.
                      if (state != 'friends' && state != 'blocked') SkButton(label: 'Message', variant: SkButtonVariant.secondary, onPressed: busy ? null : _message),
                    ],
                  ),
                ),
                PopupMenuButton<_More>(
                  tooltip: 'More actions for ${widget.fullName}',
                  icon: const Icon(Ph.dotsThree),
                  onSelected: (choice) => unawaited(_more(choice)),
                  itemBuilder: (_) => [
                    if (state == 'friends') const PopupMenuItem(value: _More.unfriend, child: Text('Unfriend')),
                    if (state != 'blocked') const PopupMenuItem(value: _More.block, child: Text('Block')),
                    const PopupMenuItem(value: _More.report, child: Text('Report')),
                  ],
                ),
              ],
            ),
            InlineProblem(problem),
          ],
        );
      },
    );
  }

  Future<void> _answer(String requestId, {required bool accept}) => _change(
    (people, action) => people.respondFriendRequest(
      RespondFriendRequestRequest(requestId: requestId, accept: accept),
      headers: action.headers,
    ),
  );
}
