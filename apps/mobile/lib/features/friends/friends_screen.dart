import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show Submits;
import 'package:skilient/features/friends/friends_data.dart';
import 'package:skilient/features/friends/person_tile.dart';
import 'package:skilient/features/friends/suggestions.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' show GetOrCreateDmRequest;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/providers.dart';

/// Web's tabs, by the names in its addresses (`/friends?tab=received`).
const friendTabs = ['friends', 'received', 'sent', 'blocked'];

/// /friends: friends, requests both ways, and who is blocked or muted.
class FriendsScreen extends ConsumerWidget {
  const FriendsScreen({super.key, this.tab = 'friends'});

  final String tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(friendRequestsProvider).value;
    final hidden = ref.watch(hiddenPeopleProvider).value;
    String counted(String label, int? n) => (n ?? 0) > 0 ? '$label ($n)' : label;
    return DefaultTabController(
      length: friendTabs.length,
      initialIndex: friendTabs.contains(tab) ? friendTabs.indexOf(tab) : 0,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Friends'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: counted('Friends', ref.watch(friendsProvider).value?.length)),
              Tab(text: counted('Received', requests?.received.length)),
              Tab(text: counted('Sent', requests?.sent.length)),
              Tab(text: counted('Blocked', hidden?.blocked.length)),
            ],
          ),
        ),
        body: const TabBarView(children: [_Friends(), _Received(), _Sent(), HiddenPeopleList()]),
      ),
    );
  }
}

/// A tab over one provider: pull to load again, and its own loading, error and empty states.
class _Tab<T> extends ConsumerWidget {
  const _Tab({required this.provider, required this.rows, required this.empty, this.above = const [], super.key});

  final FutureProvider<T> provider;
  final List<Widget> Function(T data) rows;
  final Widget empty;
  final List<Widget> above;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(provider);
    final built = value.hasValue ? rows(value.requireValue) : const <Widget>[];
    return PullList(
      onRefresh: () {
        ref.invalidate(provider);
        return settled(ref.read(provider.future));
      },
      children: [
        ...above,
        if (!value.hasValue)
          SkAsync(value: value, onRetry: () => ref.invalidate(provider), loading: (_) => const BlocksLoading([64, 64, 64]), builder: (_, _) => const SizedBox.shrink())
        else if (built.isEmpty)
          empty
        else
          ...built,
      ],
    );
  }
}

class _Friends extends ConsumerWidget {
  const _Friends();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Tab(
    provider: friendsProvider,
    above: const [AddByUsername(), Suggestions(), Heading('Your friends')],
    empty: const SkEmpty(
      icon: Ph.usersThree,
      title: 'No friends yet',
      description: 'Add classmates and teammates by username. Friends see your friends-only profile and can message you.',
    ),
    rows: (friends) => [for (final f in friends) _FriendRow(f, key: ValueKey(f.userId))],
  );
}

class _FriendRow extends ConsumerStatefulWidget {
  const _FriendRow(this.person, {super.key});

  final PersonCard person;

  @override
  ConsumerState<_FriendRow> createState() => _FriendRowState();
}

class _FriendRowState extends ConsumerState<_FriendRow> with Submits {
  final _message = UserAction(), _unfriend = UserAction(), _block = UserAction();

  Future<void> _do(Future<void> Function() action) async {
    if (!await submit(action) && mounted && problem != null) showSkFailure(context, problem!, onRetry: () => _do(action));
  }

  Future<void> _openChat() => _do(() async {
    final router = GoRouter.of(context);
    final reply = await ref.read(apiClientProvider).messaging.getOrCreateDm(GetOrCreateDmRequest(username: widget.person.username), headers: _message.headers);
    await router.push('/chat/${reply.threadId}');
  });

  Future<void> _end({required bool block}) async {
    final p = widget.person;
    final first = p.fullName.split(' ').first;
    final sure = await confirmSk(
      context,
      title: block ? 'Block ${p.fullName}?' : 'Unfriend ${p.fullName}?',
      message: block
          ? "You'll stop seeing each other's profiles, posts and ventures, and any friendship or request between you ends. $first isn't told. In a venture you share, you'll see each other only as \"Blocked member\"."
          : "You'll go back to being strangers. Either of you can send a new request later.",
      confirmLabel: block ? 'Block' : 'Unfriend',
      destructive: true,
    );
    if (!sure || !mounted) return;
    final people = ref.read(apiClientProvider).people;
    await _do(() async {
      block
          ? await people.blockUser(BlockUserRequest(username: p.username), headers: _block.headers)
          : await people.unfriend(UnfriendRequest(username: p.username), headers: _unfriend.headers);
      if (mounted) friendsChanged(ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    return PersonTile(
      name: p.fullName,
      username: p.username,
      avatarPath: p.avatarPath,
      meta: studyLine(p.department, p.graduationYear),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SkIconButton(icon: Ph.chatCircleText, label: 'Message ${p.fullName}', onPressed: busy ? null : _openChat),
          PopupMenuButton<bool>(
            tooltip: 'More for ${p.fullName}',
            icon: Icon(Ph.dotsThreeVertical, color: context.sk.textPrimary),
            enabled: !busy,
            onSelected: (block) => _end(block: block),
            itemBuilder: (context) => [
              const PopupMenuItem(value: false, child: Text('Unfriend')),
              PopupMenuItem(
                value: true,
                child: Text('Block', style: TextStyle(color: context.sk.textError)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Add someone by their exact username; a leading "@" is fine.
class AddByUsername extends ConsumerStatefulWidget {
  const AddByUsername({super.key});

  @override
  ConsumerState<AddByUsername> createState() => _AddByUsernameState();
}

class _AddByUsernameState extends ConsumerState<AddByUsername> with Submits {
  final _text = TextEditingController();
  var _action = UserAction();
  String? _sent, _wrong;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final username = _text.text.trim().replaceFirst(RegExp('^@'), '').toLowerCase();
    setState(() {
      _sent = null;
      _wrong = username.isEmpty
          ? 'Enter a username.'
          : RegExp(r'^[a-z0-9_]{3,30}$').hasMatch(username)
          ? null
          : 'Usernames are 3 to 30 letters, numbers or underscores.';
    });
    if (_wrong != null) return;
    final people = ref.read(apiClientProvider).people;
    String? status;
    if (!await submit(() async => status = (await people.sendFriendRequest(SendFriendRequestRequest(username: username), headers: _action.headers)).status)) return;
    _action = UserAction();
    _text.clear();
    setState(() => _sent = status == 'accepted' ? 'You and @$username are now friends.' : 'Request sent to @$username.');
    friendsChanged(ref);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SkField(
        label: 'Add a friend by username',
        controller: _text,
        hint: '@username',
        error: _wrong ?? (problem == null ? null : ApiFailure.from(problem!).message),
        keyboardType: TextInputType.visiblePassword,
        textInputAction: TextInputAction.send,
        onChanged: (_) {
          // Another person is another request.
          _action = UserAction();
        },
        onSubmitted: (_) => _send(),
        suffix: SkIconButton(icon: Ph.paperPlaneTilt, label: 'Send request', onPressed: busy ? null : _send),
      ),
      if (_sent != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Semantics(liveRegion: true, child: Text(_sent!, style: context.skText.bodySm)),
        ),
    ],
  );
}

class _Received extends ConsumerWidget {
  const _Received();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> answer(ListFriendRequestsResponse_Request request, UserAction action, {required bool accept}) async {
      await ref
          .read(apiClientProvider)
          .people
          .respondFriendRequest(
            RespondFriendRequestRequest(requestId: request.id, accept: accept),
            headers: action.headers,
          );
      friendsChanged(ref);
    }

    return _Tab(
      provider: friendRequestsProvider,
      empty: const SkEmpty(icon: Ph.tray, title: 'No requests waiting', description: "When someone asks to be your friend, you'll accept or decline here."),
      rows: (requests) => [
        for (final r in requests.received)
          Column(
            key: ValueKey(r.id),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PersonTile(name: r.person.fullName, username: r.person.username, avatarPath: r.person.avatarPath, meta: studyLine(r.person.department, r.person.graduationYear)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ActButton(
                      label: 'Accept',
                      name: "Accept ${r.person.fullName}'s request",
                      variant: SkButtonVariant.primary,
                      expand: true,
                      done: 'You and ${r.person.fullName} are now friends.',
                      run: (action) => answer(r, action, accept: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ActButton(label: 'Decline', name: "Decline ${r.person.fullName}'s request", expand: true, run: (action) => answer(r, action, accept: false)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ),
      ],
    );
  }
}

class _Sent extends ConsumerWidget {
  const _Sent();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Tab(
    provider: friendRequestsProvider,
    empty: const SkEmpty(icon: Ph.paperPlaneTilt, title: 'No requests sent', description: "Requests you send stay here until they're answered."),
    rows: (requests) => [
      for (final r in requests.sent)
        PersonTile(
          key: ValueKey(r.id),
          name: r.person.fullName,
          username: r.person.username,
          avatarPath: r.person.avatarPath,
          meta: studyLine(r.person.department, r.person.graduationYear),
          trailing: ActButton(
            label: 'Cancel',
            name: 'Cancel your request to ${r.person.fullName}',
            run: (action) async {
              await ref.read(apiClientProvider).people.cancelFriendRequest(CancelFriendRequestRequest(requestId: r.id), headers: action.headers);
              friendsChanged(ref);
            },
          ),
        ),
    ],
  );
}

/// Who is blocked and who is muted, each with its way back. Also a part of Settings, Privacy.
class HiddenPeopleList extends ConsumerWidget {
  const HiddenPeopleList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Tab(
    provider: hiddenPeopleProvider,
    empty: const SkEmpty(
      icon: Ph.prohibit,
      title: "You haven't blocked anyone",
      description: "Block someone from their profile. They aren't told, and you stop seeing each other.",
    ),
    rows: (hidden) => hidden.blocked.isEmpty && hidden.muted.isEmpty ? const [] : [HiddenPeopleRows(hidden)],
  );
}

class HiddenPeopleRows extends ConsumerWidget {
  const HiddenPeopleRows(this.hidden, {super.key});

  final HiddenPeople hidden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.read(apiClientProvider).people;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hidden.blocked.isNotEmpty)
          RowsCard(
            children: [
              for (final b in hidden.blocked)
                _HiddenRow(
                  key: ValueKey('blocked ${b.username}'),
                  name: b.fullName,
                  username: b.username,
                  button: ActButton(
                    label: 'Unblock',
                    name: 'Unblock ${b.fullName}',
                    confirm: (
                      title: 'Unblock ${b.fullName}?',
                      message: "You'll be able to see each other again. Your old friendship isn't restored; either of you can send a new request.",
                      confirmLabel: 'Unblock',
                      destructive: false,
                    ),
                    run: (action) async {
                      await people.unblockUser(UnblockUserRequest(username: b.username), headers: action.headers);
                      friendsChanged(ref);
                    },
                  ),
                ),
            ],
          ),
        if (hidden.muted.isNotEmpty) ...[
          const Heading('Muted'),
          Text("Their posts stay out of your feeds. They aren't told, and nothing else changes.", style: context.skText.bodySm),
          const SizedBox(height: 10),
          RowsCard(
            children: [
              for (final m in hidden.muted)
                _HiddenRow(
                  key: ValueKey('muted ${m.username}'),
                  name: m.fullName,
                  username: m.username,
                  button: ActButton(
                    label: 'Unmute',
                    name: 'Unmute ${m.fullName}',
                    run: (action) async {
                      await people.muteUser(MuteUserRequest(username: m.username, mute: false), headers: action.headers);
                      ref.invalidate(hiddenPeopleProvider);
                    },
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// No link to the profile: someone blocked can't be opened.
class _HiddenRow extends StatelessWidget {
  const _HiddenRow({super.key, required this.name, required this.username, required this.button});

  final String name, username;
  final Widget button;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
    child: Row(
      children: [
        Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.skText.h4.copyWith(fontSize: 16)),
                Text('@$username', style: context.skText.bodySm),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        button,
      ],
    ),
  );
}
