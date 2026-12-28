import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/auth_rules.dart';
import 'package:skilient/features/auth/auth_state.dart';

/// The university email, filled in with what was typed on the screen before.
class EmailField extends ConsumerStatefulWidget {
  const EmailField({super.key, this.error, this.help, this.hint, this.onChanged, this.onSubmitted, this.textInputAction, this.autofocus = false});

  final String? error, help, hint;
  final VoidCallback? onChanged, onSubmitted;
  final TextInputAction? textInputAction;
  final bool autofocus;

  @override
  ConsumerState<EmailField> createState() => _EmailFieldState();
}

class _EmailFieldState extends ConsumerState<EmailField> {
  late final _text = TextEditingController(text: ref.read(typedEmailProvider));

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Set from elsewhere too: a suggested domain, or the screen on top of this one.
    ref.listen(typedEmailProvider, (_, email) {
      if (email == _text.text) return;
      _text.value = TextEditingValue(
        text: email,
        selection: TextSelection.collapsed(offset: email.length),
      );
    });
    return SkField(
      label: 'University email',
      controller: _text,
      hint: widget.hint,
      help: widget.help,
      error: widget.error,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.emailAddress,
      textInputAction: widget.textInputAction,
      autofillHints: const [AutofillHints.username, AutofillHints.email],
      onChanged: (email) {
        ref.read(typedEmailProvider.notifier).set(email);
        widget.onChanged?.call();
      },
      onSubmitted: (_) => widget.onSubmitted?.call(),
    );
  }
}

/// A password with show and hide and, for a new one, how strong it looks.
class PasswordField extends StatefulWidget {
  const PasswordField({super.key, required this.controller, this.label = 'Password', this.isNew = false, this.meter = false, this.error, this.onSubmitted, this.textInputAction});

  final TextEditingController controller;
  final String label;
  final bool isNew, meter;
  final String? error;
  final VoidCallback? onSubmitted;
  final TextInputAction? textInputAction;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SkField(
        label: widget.label,
        controller: widget.controller,
        obscure: !_visible,
        error: widget.error,
        // Tells the keyboard not to learn or suggest it once it is shown.
        keyboardType: TextInputType.visiblePassword,
        textInputAction: widget.textInputAction,
        autofillHints: [widget.isNew ? AutofillHints.newPassword : AutofillHints.password],
        inputFormatters: [LengthLimitingTextInputFormatter(passwordMax)],
        onSubmitted: (_) => widget.onSubmitted?.call(),
        suffix: SkIconButton(icon: _visible ? Ph.eyeSlash : Ph.eye, label: _visible ? 'Hide password' : 'Show password', onPressed: () => setState(() => _visible = !_visible)),
      ),
      if (widget.meter) ...[const SizedBox(height: 8), ListenableBuilder(listenable: widget.controller, builder: (context, _) => _Meter(widget.controller.text))],
    ],
  );
}

class _Meter extends StatelessWidget {
  const _Meter(this.password);

  final String password;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final strength = passwordStrength(password);
    final color = switch (strength.score) {
      1 => t.error,
      2 => t.warning,
      _ => t.success,
    };
    return Row(
      children: [
        for (var bar = 1; bar <= 3; bar++) ...[
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(color: strength.score >= bar ? color : t.borderDefault, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(width: 4),
        ],
        const SizedBox(width: 8),
        Semantics(liveRegion: true, child: Text(password.isEmpty ? 'At least $passwordMin characters' : strength.label, style: context.skText.caption)),
      ],
    );
  }
}

/// A 6-digit code: one text field drawn as six boxes, so pasting, the keyboard's one-time-code suggestion and
/// TalkBack all work as in any field. [onComplete] runs each time the sixth digit goes in.
class CodeField extends StatefulWidget {
  const CodeField({super.key, required this.controller, required this.onComplete, this.label = '6-digit code', this.error});

  final TextEditingController controller;
  final VoidCallback onComplete;
  final String label;
  final String? error;

  @override
  State<CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<CodeField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final text = context.skText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(widget.label, style: text.label)),
        const SizedBox(height: 6),
        Stack(
          children: [
            ExcludeSemantics(
              child: ListenableBuilder(
                listenable: Listenable.merge([widget.controller, _focus]),
                builder: (context, _) {
                  final code = widget.controller.text;
                  return Row(
                    children: [
                      for (var i = 0; i < 6; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: _Box(digit: i < code.length ? code[i] : '', current: _focus.hasFocus && i == code.length.clamp(0, 5), wrong: widget.error != null),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            Positioned.fill(
              child: Semantics(
                label: widget.label,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  autofocus: true,
                  expands: true,
                  maxLines: null,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  // In this order, so "123 456" or a whole sentence pasted from the email still gives the code.
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                  onChanged: (code) {
                    if (code.length == 6) widget.onComplete();
                  },
                  showCursor: false,
                  style: const TextStyle(color: Colors.transparent, fontSize: 1),
                  decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero),
                ),
              ),
            ),
          ],
        ),
        if (widget.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
              liveRegion: true,
              child: Text(widget.error!, style: text.bodySm.copyWith(color: t.textError)),
            ),
          ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.digit, required this.current, required this.wrong});

  final String digit;
  final bool current, wrong;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    return Container(
      height: MediaQuery.textScalerOf(context).scale(24) + 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.surfaceHi,
        borderRadius: BorderRadius.circular(SkRadii.md),
        border: Border.all(
          color: wrong
              ? t.error
              : current
              ? t.focusRing
              : t.borderDefault,
          width: current ? 2 : 1,
        ),
      ),
      child: Text(digit, style: context.skText.mono.copyWith(fontSize: 24, height: 1.2, color: t.textPrimary)),
    );
  }
}

/// Asks for another code, with a wait between two (web's 60 seconds).
class ResendButton extends ConsumerWidget {
  const ResendButton({super.key, required this.cooldown, required this.onPressed, this.busy = false});

  /// The name of the wait in [cooldownProvider].
  final String cooldown;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final left = ref.watch(cooldownProvider(cooldown));
    return SkButton(label: left > 0 ? 'Send a new code in ${left}s' : 'Send a new code', variant: SkButtonVariant.ghost, loading: busy, onPressed: left > 0 ? null : onPressed);
  }
}

/// A choice from a list, drawn as a field: it opens a sheet, with a search box when the list is long.
class PickField<T> extends StatelessWidget {
  const PickField({
    super.key,
    required this.label,
    required this.options,
    required this.optionLabel,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Choose',
    this.help,
    this.error,
    this.searchHint,
    this.noMatch = 'Nothing matches.',
  });

  final String label, placeholder, noMatch;
  final List<T> options;
  final String Function(T option) optionLabel;
  final T? value;
  final ValueChanged<T> onChanged;
  final String? help, error;

  /// Turns the search box on.
  final String? searchHint;

  Future<void> _pick(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showSkSheet<T>(
      context,
      title: label,
      builder: (context) => _PickList(options: options, optionLabel: optionLabel, value: value, searchHint: searchHint, noMatch: noMatch),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final text = context.skText;
    final chosen = value == null ? null : optionLabel(value as T);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(label, style: text.label)),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label: label,
          value: chosen ?? placeholder,
          excludeSemantics: true,
          onTap: () => _pick(context),
          child: Material(
            color: t.surfaceHi,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SkRadii.md),
              side: BorderSide(color: error == null ? t.borderDefault : t.error),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _pick(context),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(chosen ?? placeholder, style: text.body.copyWith(color: chosen == null ? t.textSecondary : t.textPrimary)),
                      ),
                      const SizedBox(width: 8),
                      Icon(Ph.caretDown, size: 18, color: t.textSecondary),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
              liveRegion: true,
              child: Text(error!, style: text.bodySm.copyWith(color: t.textError)),
            ),
          )
        else if (help != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(help!, style: text.bodySm),
          ),
      ],
    );
  }
}

class _PickList<T> extends StatefulWidget {
  const _PickList({required this.options, required this.optionLabel, required this.value, required this.searchHint, required this.noMatch});

  final List<T> options;
  final String Function(T option) optionLabel;
  final T? value;
  final String? searchHint;
  final String noMatch;

  @override
  State<_PickList<T>> createState() => _PickListState<T>();
}

class _PickListState<T> extends State<_PickList<T>> {
  String _query = '';

  /// Those that start with what was typed, then those that have it anywhere.
  List<T> get _matches {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.options;
    String name(T o) => widget.optionLabel(o).toLowerCase();
    return [
      for (final o in widget.options)
        if (name(o).startsWith(q)) o,
      for (final o in widget.options)
        if (!name(o).startsWith(q) && name(o).contains(q)) o,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final matches = _matches;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.searchHint != null) ...[SkField(label: 'Search', hint: widget.searchHint, onChanged: (q) => setState(() => _query = q)), const SizedBox(height: 8)],
        if (matches.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(widget.noMatch, style: context.skText.bodySm),
          ),
        for (final option in matches)
          Semantics(
            button: true,
            selected: option == widget.value,
            child: InkWell(
              onTap: () => Navigator.pop(context, option),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(child: Text(widget.optionLabel(option), style: context.skText.body)),
                    if (option == widget.value) Icon(Ph.check, size: 20, color: context.sk.accentFill),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// One thing to agree to or pick, as a whole row to press.
class TickRow extends StatelessWidget {
  const TickRow({super.key, required this.label, required this.value, required this.onChanged, this.error});

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      MergeSemantics(
        child: InkWell(
          onTap: onChanged == null ? null : () => onChanged!(!value),
          borderRadius: BorderRadius.circular(SkRadii.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Checkbox(
                  value: value,
                  isError: error != null,
                  onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                const SizedBox(width: 4),
                Expanded(child: Text(label, style: context.skText.body)),
              ],
            ),
          ),
        ),
      ),
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(left: 44),
          child: Semantics(
            liveRegion: true,
            child: Text(error!, style: context.skText.bodySm.copyWith(color: context.sk.textError)),
          ),
        ),
    ],
  );
}

/// Runs a screen's request: one at a time, with its failure kept for the screen to show.
mixin Submits<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  bool busy = false;
  Object? problem;

  /// True when [action] finished and the screen is still here.
  Future<bool> submit(Future<void> Function() action) async {
    if (busy) return false;
    setState(() {
      busy = true;
      problem = null;
    });
    try {
      await action();
      if (mounted) setState(() => busy = false);
      return mounted;
    } catch (error) {
      if (mounted) {
        setState(() {
          busy = false;
          problem = error;
        });
      }
      return false;
    }
  }
}
