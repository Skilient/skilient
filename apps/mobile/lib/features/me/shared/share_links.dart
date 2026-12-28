import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show Submits;
import 'package:skilient/features/auth/widgets/auth_frame.dart' show AuthAlert;
import 'package:skilient/features/me/record_data.dart' show ShareLink;
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/shared/time.dart';

/// Android's share sheet. A provider, so a test can see what was shared.
final shareTextProvider = Provider<Future<void> Function(String text)>(
  (ref) =>
      (text) async => SharePlus.instance.share(ShareParams(text: text)),
);

/// "Copy" and "Share" for something the person takes out of the app.
class CopyAndShare extends ConsumerWidget {
  const CopyAndShare(this.text, {super.key, this.copied = 'Link copied.', this.onTaken});

  final String text, copied;
  final VoidCallback? onTaken;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: 10,
    runSpacing: 8,
    children: [
      SkButton(
        label: 'Copy',
        icon: Ph.copy,
        variant: SkButtonVariant.secondary,
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: text));
          onTaken?.call();
          if (context.mounted) showSkToast(context, copied);
        },
      ),
      SkButton(
        label: 'Share',
        icon: Ph.shareNetwork,
        variant: SkButtonVariant.secondary,
        onPressed: () async {
          await ref.read(shareTextProvider)(text);
          onTaken?.call();
        },
      ),
    ],
  );
}

/// Links to the Record or the CV (web's `RecordShare` and `ShareLinks`): make one, which is shown once, and take any
/// back.
class ShareLinks extends ConsumerStatefulWidget {
  const ShareLinks({
    super.key,
    required this.links,
    required this.create,
    required this.revoke,
    required this.hint,
    this.lasting = false,
    this.most,
    this.full = '',
    this.revoked = '',
  });

  final List<ShareLink> links;

  /// Answers the address. [days] is 0 for a link without an end.
  final Future<String> Function(String label, int days, UserAction action) create;
  final Future<void> Function(ShareLink link, UserAction action) revoke;

  /// An example label.
  final String hint;

  /// Whether a link without an end may be made.
  final bool lasting;

  /// How many may be active at once; [full] says so.
  final int? most;
  final String full;

  /// What taking a link back means.
  final String revoked;

  @override
  ConsumerState<ShareLinks> createState() => _ShareLinksState();
}

class _ShareLinksState extends ConsumerState<ShareLinks> with Submits {
  final _label = TextEditingController();
  var _action = UserAction();
  int _days = 30;
  String? _made;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    String? made;
    if (!await submit(() async => made = await widget.create(_label.text.trim(), _days, _action))) return;
    _action = UserAction();
    _label.clear();
    setState(() => _made = made);
  }

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    final now = DateTime.now();
    final active = widget.links.where((l) => !l.expired(now)).length;
    final full = widget.most != null && active >= widget.most!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_made case final link?) ...[Notice(link, title: "Copy your link now: it won't be shown again.", live: true, action: CopyAndShare(link)), const SizedBox(height: 14)],
        if (full)
          Text(widget.full, style: text.bodySm)
        else ...[
          SkField(label: 'Label (optional)', controller: _label, hint: widget.hint, inputFormatters: [LengthLimitingTextInputFormatter(60)]),
          const SizedBox(height: 10),
          Text('Expires after', style: text.label),
          Wrap(
            spacing: 8,
            children: [
              for (final (days, label) in [(7, '7 days'), (30, '30 days'), (90, '90 days'), if (widget.lasting) (0, 'No expiry')])
                SkChoice(label: label, selected: _days == days, onChanged: (_) => setState(() => _days = days)),
            ],
          ),
          const SizedBox(height: 10),
          if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 10)],
          SkButton(label: 'Make a share link', variant: SkButtonVariant.secondary, loading: busy, onPressed: _create),
        ],
        const SizedBox(height: 12),
        if (widget.links.isEmpty) Text('No share links yet.', style: text.bodySm),
        for (final link in widget.links)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: context.sk.borderDefault)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(link.label, style: text.label.copyWith(fontSize: 14)),
                      Text(
                        [
                          if (link.createdAt != null) 'Made ${dayLabel(link.createdAt!)}',
                          if (link.expiresAt == null) 'no expiry' else '${link.expired(now) ? 'expired' : 'expires'} ${dayLabel(link.expiresAt!)}',
                          plural(link.views, 'view'),
                        ].join(' · '),
                        style: text.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (link.expired(now))
                  const SkTag('Expired')
                else
                  ActButton(
                    key: ValueKey(link.id),
                    label: 'Revoke',
                    name: 'Revoke ${link.label}',
                    confirm: (title: 'Revoke ${link.label}?', message: widget.revoked, confirmLabel: 'Revoke link', destructive: true),
                    done: 'Share link revoked.',
                    run: (action) async {
                      await widget.revoke(link, action);
                      if (mounted) setState(() => _made = null);
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
