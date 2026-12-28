import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show Submits;
import 'package:skilient/providers.dart';

/// Pieces the Me, Events, Tickets, Friends, Explore and Settings screens share.

/// A full-screen page: its title, and a list that can be pulled down to load it again.
class ListPage extends StatelessWidget {
  const ListPage({super.key, required this.title, required this.children, this.onRefresh, this.actions, this.bottomBar});

  final String title;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final List<Widget>? actions;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: PullList(onRefresh: onRefresh, children: children),
    bottomNavigationBar: bottomBar,
  );
}

class PullList extends StatelessWidget {
  const PullList({super.key, required this.children, this.onRefresh});

  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(16, 12, 16, 32 + MediaQuery.paddingOf(context).bottom),
      children: children,
    );
    return onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}

/// Waits for a provider to load again, for a pull to refresh. A failure shows on the page, not here.
Future<void> settled(Future<Object?> loading) => loading.then<void>((_) {}, onError: (Object _) {});

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.top = 24});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 10),
    child: Semantics(header: true, child: Text(text, style: context.skText.h3)),
  );
}

/// Rows in one card, with a line between them.
class RowsCard extends StatelessWidget {
  const RowsCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SkCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[if (i > 0) const Divider(), child],
      ],
    ),
  );
}

/// A row that opens something. With [web] it opens that page of the website, and says so.
class OpenRow extends ConsumerWidget {
  const OpenRow({super.key, required this.title, this.icon, this.subtitle, this.onTap, this.web, this.badge = 0, this.danger = false});

  final String title;
  final IconData? icon;
  final String? subtitle;
  final VoidCallback? onTap;

  /// A path on skilient.com.
  final String? web;
  final int badge;
  final bool danger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.sk;
    final text = context.skText;
    final below = [?subtitle, if (web != null) 'Opens the website'].join(' · ');
    return Semantics(
      container: true,
      button: true,
      child: InkWell(
        onTap: web == null ? onTap : () => openWeb(context, ref, web!),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                if (icon != null) ...[Icon(icon, size: 24, color: danger ? t.textError : t.signalInk), const SizedBox(width: 14)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.h4.copyWith(fontSize: 16, color: danger ? t.textError : null)),
                      if (below.isNotEmpty) Text(below, style: text.bodySm.copyWith(height: 1.35)),
                    ],
                  ),
                ),
                if (badge > 0) ...[
                  const SizedBox(width: 8),
                  Badge(
                    label: Text(badge > 99 ? '99+' : '$badge', semanticsLabel: '$badge waiting'),
                    backgroundColor: t.signal,
                    textColor: t.textOnPrimary,
                  ),
                ],
                const SizedBox(width: 8),
                Icon(web == null ? Ph.caretRight : Ph.arrowSquareOut, size: 18, color: t.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a page of the website; says so when the phone has no browser.
Future<void> openWeb(BuildContext context, WidgetRef ref, String path) async {
  try {
    await ref.read(webOpenerProvider).open(path);
  } catch (error) {
    if (context.mounted) showSkFailure(context, error);
  }
}

/// A button for something the app leaves to the website. Its label ends in "on the website".
class WebButton extends ConsumerWidget {
  const WebButton(this.label, {super.key, required this.path, this.variant = SkButtonVariant.secondary, this.expand = false});

  final String label, path;
  final SkButtonVariant variant;
  final bool expand;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      SkButton(label: '$label on the website', icon: Ph.arrowSquareOut, variant: variant, expand: expand, onPressed: () => openWeb(context, ref, path));
}

typedef Question = ({String title, String message, String confirmLabel, bool destructive});

/// A button that does one thing: asks first when [confirm] is given, does it once however often it is tried again, and
/// says why when it fails.
class ActButton extends ConsumerStatefulWidget {
  const ActButton({
    super.key,
    required this.label,
    required this.run,
    this.name,
    this.confirm,
    this.variant = SkButtonVariant.secondary,
    this.icon,
    this.expand = false,
    this.done,
  });

  final String label;

  /// What TalkBack says when the label isn't enough among many ("Accept Ayesha's request").
  final String? name;
  final Future<void> Function(UserAction action) run;
  final Question? confirm;
  final SkButtonVariant variant;
  final IconData? icon;
  final bool expand;

  /// Said at the bottom once it worked.
  final String? done;

  @override
  ConsumerState<ActButton> createState() => _ActButtonState();
}

class _ActButtonState extends ConsumerState<ActButton> with Submits {
  var _action = UserAction();

  Future<void> _press() async {
    if (widget.confirm case final q?) {
      if (!await confirmSk(context, title: q.title, message: q.message, confirmLabel: q.confirmLabel, destructive: q.destructive) || !mounted) return;
    }
    await _run();
  }

  Future<void> _run() async {
    final messenger = ScaffoldMessenger.of(context);
    var worked = false;
    await submit(() async {
      await widget.run(_action);
      worked = true;
    });
    if (!worked) {
      if (mounted && problem != null) showSkFailure(context, problem!, onRetry: _run);
      return;
    }
    _action = UserAction();
    // The row this button is in may have gone with what it did, so this doesn't need it.
    if (widget.done case final done? when messenger.mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(done)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final button = SkButton(label: widget.label, variant: widget.variant, icon: widget.icon, expand: widget.expand, loading: busy, onPressed: _press);
    if (widget.name == null) return button;
    return Semantics(container: true, button: true, enabled: !busy, label: widget.name, excludeSemantics: true, onTap: busy ? null : _press, child: button);
  }
}

/// A setting that is on or off, saved as soon as it is pressed. It moves at once, and goes back when saving fails.
class SavedSwitch extends ConsumerStatefulWidget {
  const SavedSwitch({super.key, required this.title, required this.value, required this.save, this.subtitle, this.enabled = true});

  final String title;
  final String? subtitle;

  /// What is saved now.
  final bool value;
  final bool enabled;
  final Future<void> Function(bool on, UserAction action) save;

  @override
  ConsumerState<SavedSwitch> createState() => _SavedSwitchState();
}

class _SavedSwitchState extends ConsumerState<SavedSwitch> with Submits {
  late bool _on = widget.value;

  @override
  void didUpdateWidget(SavedSwitch old) {
    super.didUpdateWidget(old);
    if (!busy && old.value != widget.value) _on = widget.value;
  }

  Future<void> _set(bool on, UserAction action) async {
    setState(() => _on = on);
    if (await submit(() => widget.save(on, action)) || !mounted) return;
    setState(() => _on = !on);
    showSkFailure(context, problem!, onRetry: () => _set(on, action));
  }

  @override
  Widget build(BuildContext context) =>
      SkSwitchRow(title: widget.title, subtitle: widget.subtitle, value: _on, onChanged: widget.enabled && !busy ? (on) => _set(on, UserAction()) : null);
}

/// One choice of a few, saved as soon as it is made. It moves at once, and goes back when saving fails.
class SavedChoice<T extends Object> extends StatelessWidget {
  const SavedChoice({super.key, required this.options, required this.value, required this.save});

  final List<({T value, String title, String? subtitle})> options;

  /// What is saved now.
  final T value;
  final Future<void> Function(T value, UserAction action) save;

  @override
  Widget build(BuildContext context) => _Saved<T>(
    value: value,
    save: save,
    builder: (context, chosen, choose) => RadioGroup<T>(
      groupValue: chosen,
      onChanged: (value) => value == null ? null : choose(value),
      child: Column(
        children: [
          for (final o in options)
            RadioListTile<T>(
              value: o.value,
              title: Text(o.title, style: context.skText.body),
              subtitle: o.subtitle == null ? null : Text(o.subtitle!, style: context.skText.bodySm),
              activeColor: context.sk.accentFill,
            ),
        ],
      ),
    ),
  );
}

/// The same with pills, for short options; [name] is what they are about.
class SavedPills<T extends Object> extends StatelessWidget {
  const SavedPills({super.key, required this.name, required this.options, required this.value, required this.save});

  final String name;
  final Map<T, String> options;
  final T value;
  final Future<void> Function(T value, UserAction action) save;

  @override
  Widget build(BuildContext context) => _Saved<T>(
    value: value,
    save: save,
    builder: (context, chosen, choose) => Wrap(
      spacing: 8,
      children: [
        for (final MapEntry(key: value, value: label) in options.entries)
          Semantics(
            container: true,
            button: true,
            inMutuallyExclusiveGroup: true,
            selected: value == chosen,
            label: '$name: $label',
            excludeSemantics: true,
            onTap: () => choose(value),
            // A short word makes a pill narrower than a finger.
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48),
              child: SkChoice(label: label, selected: value == chosen, onChanged: (_) => choose(value)),
            ),
          ),
      ],
    ),
  );
}

class _Saved<T extends Object> extends ConsumerStatefulWidget {
  const _Saved({required this.value, required this.save, required this.builder});

  final T value;
  final Future<void> Function(T value, UserAction action) save;
  final Widget Function(BuildContext context, T chosen, ValueChanged<T> choose) builder;

  @override
  ConsumerState<_Saved<T>> createState() => _SavedState<T>();
}

class _SavedState<T extends Object> extends ConsumerState<_Saved<T>> with Submits {
  late T _chosen = widget.value;

  @override
  void didUpdateWidget(_Saved<T> old) {
    super.didUpdateWidget(old);
    if (!busy && old.value != widget.value) _chosen = widget.value;
  }

  Future<void> _set(T value, UserAction action) async {
    final before = _chosen;
    if (busy || value == before) return;
    setState(() => _chosen = value);
    if (await submit(() => widget.save(value, action)) || !mounted) return;
    setState(() => _chosen = before);
    showSkFailure(context, problem!, onRetry: () => _set(value, action));
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _chosen, (value) => _set(value, UserAction()));
}

enum Tone { neutral, info, success, warning, error }

/// A status in words, with a colour to match.
class ToneTag extends StatelessWidget {
  const ToneTag(this.label, {super.key, this.tone = Tone.neutral, this.icon});

  final String label;
  final Tone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    return SkTag(
      label,
      icon: icon,
      color: switch (tone) {
        Tone.neutral => t.textSecondary,
        Tone.info => t.infoInk,
        Tone.success => t.successInk,
        Tone.warning => t.warningInk,
        Tone.error => t.errorInk,
      },
    );
  }
}

/// Something to know, sunk into the page.
class Notice extends StatelessWidget {
  const Notice(this.message, {super.key, this.title, this.icon, this.action, this.live = false});

  final String message;
  final String? title;
  final IconData? icon;
  final Widget? action;

  /// Read out when it appears.
  final bool live;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    return Semantics(
      liveRegion: live,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.bgSubtle,
          borderRadius: BorderRadius.circular(SkRadii.well),
          border: Border.all(color: t.borderDefault),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[Icon(icon, size: 20, color: t.signalInk), const SizedBox(width: 10)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) Text(title!, style: context.skText.h4),
                  Text(message, style: context.skText.bodySm.copyWith(color: t.textPrimary)),
                  if (action != null) ...[const SizedBox(height: 10), action!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One number: its label above, its evidence below.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.hint});

  final String label, value;
  final String? hint;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: context.sk.bgSubtle, borderRadius: BorderRadius.circular(SkRadii.well)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.skText.caption),
          const SizedBox(height: 4),
          Text(value, style: context.skText.mono.copyWith(fontSize: 24, height: 1.15, color: context.sk.textPrimary)),
          if (hint != null) ...[const SizedBox(height: 4), Text(hint!, style: context.skText.mono)],
        ],
      ),
    ),
  );
}

/// Two tiles side by side, as tall as each other; one under the other when the text is large.
class TilePair extends StatelessWidget {
  const TilePair(this.first, this.second, {super.key});

  final Widget first, second;

  @override
  Widget build(BuildContext context) => MediaQuery.textScalerOf(context).scale(10) > 12.5
      ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [first, const SizedBox(height: 10), second])
      : IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: first),
              const SizedBox(width: 10),
              Expanded(child: second),
            ],
          ),
        );
}

const tiers = ['raw', 'spark', 'flare', 'shine', 'radiant', 'luminary'];

/// "Spark"; empty for a tier this build doesn't know.
String tierLabel(String? tier) => tier == null || !tiers.contains(tier) ? '' : '${tier[0].toUpperCase()}${tier.substring(1)}';

/// A tier by name on its own finish, with the step every tier wears.
class TierTag extends StatelessWidget {
  const TierTag(this.tier, {super.key});

  final String tier;

  static const _ink = Color(0xFF0D1018);

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    if (!tiers.contains(tier)) return const SizedBox.shrink();
    return Semantics(
      label: '${tierLabel(tier)} tier',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: switch (tier) {
            'spark' => t.tierSpark,
            'flare' => t.tierFlare,
            'shine' => t.tierShine,
            'radiant' => t.tierRadiant,
            'luminary' => t.tierLuminary,
            _ => t.tierRaw,
          },
          borderRadius: BorderRadius.circular(SkRadii.tag),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Ph.stairs, size: 14, color: _ink),
            const SizedBox(width: 4),
            Text(tierLabel(tier), style: context.skText.label.copyWith(fontSize: 12, height: 1.3, color: _ink)),
          ],
        ),
      ),
    );
  }
}

/// Grey blocks the size of what is coming.
class BlocksLoading extends StatelessWidget {
  const BlocksLoading(this.heights, {super.key});

  final List<double> heights;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final height in heights) ...[SkSkeleton(height: height, radius: SkRadii.card), const SizedBox(height: 12)],
    ],
  );
}

/// "3 seats", "1 seat".
String plural(int n, String one, [String? many]) => '$n ${n == 1 ? one : many ?? '${one}s'}';

/// 12345 as "12,345".
String grouped(num n) => '${n.round()}'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

/// "PKR 1,500".
String pkr(num n) => 'PKR ${grouped(n)}';
