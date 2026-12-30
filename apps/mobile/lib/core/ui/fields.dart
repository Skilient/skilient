import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:skilient/core/theme/theme.dart';
import 'package:skilient/core/theme/tokens.g.dart';

/// A labelled text field. The label is always visible; [error] is read out when it appears.
class SkField extends StatelessWidget {
  const SkField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.help,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscure = false,
    this.enabled = true,
    this.autofocus = false,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.focusNode,
    this.suffix,
    this.prefix,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint, help, error;
  final ValueChanged<String>? onChanged, onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscure, enabled, autofocus;
  final int? minLines, maxLines, maxLength;
  final FocusNode? focusNode;
  final Widget? suffix, prefix;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final text = context.skText;
    OutlineInputBorder line(Color color, [double width = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(SkRadii.md), borderSide: BorderSide(color: color, width: width));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Text(label, style: text.label)),
        const SizedBox(height: 6),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            obscureText: obscure,
            enabled: enabled,
            autofocus: autofocus,
            minLines: minLines,
            maxLines: obscure ? 1 : maxLines,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            textCapitalization: textCapitalization,
            style: enabled ? text.body : text.body.copyWith(color: t.textSecondary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: text.body.copyWith(color: t.textSecondary),
              filled: true,
              fillColor: enabled ? t.surfaceHi : t.bgMuted,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              prefixIcon: prefix,
              suffixIcon: suffix,
              enabledBorder: line(error == null ? t.borderStrong : t.error),
              disabledBorder: line(t.borderDefault),
              focusedBorder: line(error == null ? t.focusRing : t.error, 2),
              counterStyle: text.caption,
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(liveRegion: true, child: Text(error!, style: text.bodySm.copyWith(color: t.textError))),
          )
        else if (help != null)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text(help!, style: text.bodySm)),
      ],
    );
  }
}

/// A setting that is on or off, as one 48 dp row.
class SkSwitchRow extends StatelessWidget {
  const SkSwitchRow({super.key, required this.title, required this.value, required this.onChanged, this.subtitle});

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    value: value,
    onChanged: onChanged,
    title: Text(title, style: onChanged == null ? context.skText.body.copyWith(color: context.sk.textDisabled) : context.skText.body),
    subtitle: subtitle == null ? null : Text(subtitle!, style: context.skText.bodySm),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
  );
}
