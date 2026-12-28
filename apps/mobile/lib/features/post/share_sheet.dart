import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/post.dart';
import 'package:skilient/features/post/retry.dart';
import 'package:skilient/features/post/widgets/face.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart';
import 'package:skilient/providers.dart';

/// Android's own share sheet. A provider, so a test can see what was shared.
final systemShareProvider = Provider<Future<void> Function(Uri url)>(
  (ref) =>
      (url) => SharePlus.instance.share(ShareParams(uri: url)),
);

/// A post's address on the website this build talks to.
Uri postAddress(Uri webUrl, String postId) => webUrl.replace(path: '/post/$postId');

final _targetsProvider = FutureProvider.autoDispose.family<List<ShareTargetsResponse_Target>, String>(
  (ref, q) async => (await ref.watch(apiClientProvider).messaging.shareTargets(ShareTargetsRequest(q: q))).targets,
);

/// "Hira", "Hira and Ali", "Hira and 2 others".
String sentTo(List<String> names) => 'Sent to ${names.length > 2 ? '${names.first} and ${names.length - 1} others' : names.join(' and ')}';

/// Messaging takes a share back for 15 seconds after it was sent.
const undoShareFor = Duration(seconds: 15);

/// Shares a post into up to five chats, or anywhere else as a link (apps/web/components/posts/share-sheet.tsx).
/// Nothing on the post counts it.
Future<void> showShareSheet(BuildContext context, String postId) async {
  final lasting = lastingContext(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final sent = await showSkSheet<_Sent>(context, title: 'Share to a chat', builder: (_) => _ShareForm(postId));
  if (sent == null || !lasting.mounted) return;
  final left = undoShareFor - sent.took;
  if (left <= Duration.zero) return showSkToast(lasting, sentTo(sent.names));
  ScaffoldMessenger.of(lasting)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(sentTo(sent.names)),
        duration: left,
        // Gone once it no longer works.
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: () => unawaited(_undo(lasting, container, sent.messageIds))),
      ),
    );
}

typedef _Sent = ({List<String> names, List<String> messageIds, Duration took});

Future<void> _undo(BuildContext lasting, ProviderContainer container, List<String> messageIds) async {
  String said;
  try {
    await container.read(apiClientProvider).messaging.undoShare(UndoShareRequest(messageIds: messageIds), headers: UserAction().headers);
    said = 'Share taken back.';
  } catch (error) {
    said = ApiFailure.from(error).message;
  }
  if (lasting.mounted) showSkToast(lasting, said);
}

class _ShareForm extends ConsumerStatefulWidget {
  const _ShareForm(this.postId);

  final String postId;

  @override
  ConsumerState<_ShareForm> createState() => _ShareFormState();
}

class _ShareFormState extends ConsumerState<_ShareForm> {
  final _note = TextEditingController();
  final _key = RetryKey();
  final _picked = <String, ShareTargetsResponse_Target>{};
  Timer? _pause;
  String _q = '';
  bool _busy = false;
  Object? _problem;

  /// Stays in the list while the next search loads.
  List<ShareTargetsResponse_Target>? _last;

  @override
  void dispose() {
    _pause?.cancel();
    _note.dispose();
    super.dispose();
  }

  void _search(String q) {
    _pause?.cancel();
    _pause = Timer(const Duration(milliseconds: 250), () => setState(() => _q = q.trim()));
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    final note = _note.text.trim();
    final threads = _picked.keys.toList();
    final names = [for (final t in _picked.values) _title(t)];
    final clock = Stopwatch()..start();
    try {
      final reply = await ref
          .read(apiClientProvider)
          .messaging
          .sharePost(
            SharePostRequest(postId: widget.postId, threadIds: threads, note: note),
            headers: _key.of('$threads $note').headers,
          );
      if (mounted) Navigator.pop<_Sent>(context, (names: names, messageIds: reply.messageIds, took: clock.elapsed));
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _problem = error;
        });
      }
    }
  }

  Uri get _address => postAddress(ref.read(appEnvProvider).webUrl, widget.postId);

  Future<void> _copy() async {
    final lasting = lastingContext(context);
    await Clipboard.setData(ClipboardData(text: '$_address'));
    if (!mounted) return;
    Navigator.pop(context);
    if (lasting.mounted) showSkToast(lasting, 'Link copied');
  }

  static String _title(ShareTargetsResponse_Target t) => t.title.isEmpty ? 'Chat' : t.title;

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    final targets = ref.watch(_targetsProvider(_q));
    if (targets.hasValue) _last = targets.requireValue;
    final shown = _last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Send this post to up to $shareChatsMax of your DMs or venture chats. Nobody sees a share count.', style: text.bodySm),
        const SizedBox(height: 14),
        SkField(
          label: 'Search your chats',
          hint: 'Name or venture',
          prefix: const Icon(Ph.magnifyingGlass, size: 20),
          textInputAction: TextInputAction.search,
          inputFormatters: [LengthLimitingTextInputFormatter(80)],
          onChanged: _search,
        ),
        const SizedBox(height: 10),
        if (targets.hasError && !targets.isLoading)
          SkError(error: targets.error!, title: "Couldn't load your chats", onRetry: () => ref.invalidate(_targetsProvider(_q)))
        else if (shown == null)
          Semantics(
            label: 'Loading your chats',
            child: Column(
              children: [
                for (var i = 0; i < 3; i++)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: SkSkeleton(height: 36, radius: SkRadii.md),
                  ),
              ],
            ),
          )
        else if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(_q.isEmpty ? 'No chats yet. Message a friend or join a venture first.' : 'No chat matches.', style: text.body),
          )
        else ...[
          Semantics(liveRegion: true, child: Text('${_picked.length}/$shareChatsMax picked', style: text.caption)),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: ListView(shrinkWrap: true, padding: EdgeInsets.zero, children: [for (final target in shown) _row(context, target)]),
          ),
        ],
        const SizedBox(height: 10),
        SkField(
          label: 'Add a note (optional)',
          controller: _note,
          minLines: 1,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [LengthLimitingTextInputFormatter(shareNoteMax)],
        ),
        if (_problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Semantics(
              liveRegion: true,
              child: Text(ApiFailure.from(_problem!).message, style: text.bodySm.copyWith(color: context.sk.textError)),
            ),
          ),
        const SizedBox(height: 14),
        SkButton(label: 'Send', loading: _busy, onPressed: _picked.isEmpty ? null : _send),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            TextButton.icon(onPressed: _copy, icon: const Icon(Ph.linkSimple, size: 20), label: const Text('Copy link')),
            TextButton.icon(
              onPressed: () => unawaited(ref.read(systemShareProvider)(_address)),
              icon: const Icon(Ph.shareNetwork, size: 20),
              label: const Text('Share outside Skilient'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _row(BuildContext context, ShareTargetsResponse_Target target) {
    final on = _picked.containsKey(target.id);
    final title = _title(target);
    return CheckboxListTile(
      value: on,
      onChanged: _busy || (!on && _picked.length >= shareChatsMax) ? null : (value) => setState(() => value! ? _picked[target.id] = target : _picked.remove(target.id)),
      secondary: Face(name: title, url: ref.watch(appConfigProvider)?.imageUrl('avatars', target.avatarPath), size: 36),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.skText.body),
      subtitle: Text(target.type == 'group' ? 'Venture chat' : 'DM', style: context.skText.caption),
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }
}
