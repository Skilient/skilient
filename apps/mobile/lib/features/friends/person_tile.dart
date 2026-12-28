import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show Submits;
import 'package:skilient/features/friends/friends_data.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show SendFriendRequestRequest;
import 'package:skilient/providers.dart';

/// "Computer Science · Batch of 2027".
String studyLine(String department, int batch, [String university = '']) =>
    [if (department.isNotEmpty) department, if (batch > 0) 'Batch of $batch', if (university.isNotEmpty) university].join(' · ');

/// One person in a list: the row opens their profile, and [trailing] is what can be done from here.
class PersonTile extends ConsumerWidget {
  const PersonTile({super.key, required this.name, required this.username, this.avatarPath = '', this.meta = '', this.tier, this.below, this.trailing, this.onOpen});

  final String name, username, avatarPath, meta;
  final String? tier;
  final Widget? below, trailing;

  /// Also told when the profile is opened.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.sk.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              button: true,
              child: InkWell(
                onTap: () {
                  onOpen?.call();
                  context.push('/profile/$username');
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 64),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        SkAvatar(name: name, imageUrl: ref.watch(appConfigProvider)?.imageUrl('avatars', avatarPath), size: 44, decorative: true),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(name, style: text.h4.copyWith(fontSize: 16)),
                                  if (tier case final tier?) TierTag(tier),
                                ],
                              ),
                              Text(meta.isEmpty ? '@$username' : '@$username · $meta', maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodySm.copyWith(height: 1.35)),
                              ?below,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// "Add friend" in a list; it settles to "Requested", or "Friends" when they had already asked.
class AddFriendButton extends ConsumerStatefulWidget {
  const AddFriendButton({super.key, required this.username, required this.name});

  final String username, name;

  @override
  ConsumerState<AddFriendButton> createState() => _AddFriendButtonState();
}

class _AddFriendButtonState extends ConsumerState<AddFriendButton> with Submits {
  final _action = UserAction();
  String? _status;

  Future<void> _add() async {
    final people = ref.read(apiClientProvider).people;
    String? status;
    if (await submit(() async => status = (await people.sendFriendRequest(SendFriendRequestRequest(username: widget.username), headers: _action.headers)).status)) {
      setState(() => _status = status);
      friendsChanged(ref);
    } else if (mounted && problem != null) {
      showSkFailure(context, problem!, onRetry: _add);
    }
  }

  @override
  Widget build(BuildContext context) => _status == null
      ? SkIconButton(icon: Ph.userPlus, label: 'Add friend: ${widget.name}', onPressed: busy ? null : _add)
      : Semantics(liveRegion: true, child: SkTag(_status == 'accepted' ? 'Friends' : 'Requested', icon: Ph.check));
}
