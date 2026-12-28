import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/providers.dart';

/// Opens an address from someone's text: a page of ours in the app, anything else in the browser.
void openAddress(BuildContext context, WidgetRef ref, Uri url) {
  final ours = ref.read(appEnvProvider).webUrl;
  if (url.isScheme('https') && url.host == ours.host) {
    context.push(url.hasQuery ? '${url.path}?${url.query}' : (url.path.isEmpty ? '/feed' : url.path));
  } else {
    ref.read(webOpenerProvider).openExternal(url);
  }
}

/// What someone wrote, with its web addresses to tap.
class LinkedText extends ConsumerStatefulWidget {
  const LinkedText(this.text, {super.key, this.style, this.linkColor, this.maxLines});

  final String text;
  final TextStyle? style;
  final Color? linkColor;
  final int? maxLines;

  @override
  ConsumerState<LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends ConsumerState<LinkedText> {
  static final _address = RegExp(r'https?://[^\s<>"]+', caseSensitive: false);
  static final _trailing = RegExp(r'''[.,;:!?)\]}'"]+$''');
  final _taps = <TapGestureRecognizer>[];

  @override
  void dispose() {
    _forget();
    super.dispose();
  }

  void _forget() {
    for (final tap in _taps) {
      tap.dispose();
    }
    _taps.clear();
  }

  @override
  Widget build(BuildContext context) {
    _forget();
    final style = widget.style ?? context.skText.body;
    final spans = <InlineSpan>[];
    var at = 0;
    for (final match in _address.allMatches(widget.text)) {
      // A full stop or bracket after an address belongs to the sentence.
      final address = match.group(0)!.replaceFirst(_trailing, '');
      final url = Uri.tryParse(address);
      if (url == null || url.host.isEmpty) continue;
      if (match.start > at) spans.add(TextSpan(text: widget.text.substring(at, match.start)));
      at = match.start + address.length;
      final tap = TapGestureRecognizer()..onTap = () => openAddress(context, ref, url);
      _taps.add(tap);
      spans.add(TextSpan(text: address, recognizer: tap, style: TextStyle(color: widget.linkColor ?? context.sk.infoInk, decoration: TextDecoration.underline)));
    }
    if (at < widget.text.length) spans.add(TextSpan(text: widget.text.substring(at)));
    return Text.rich(TextSpan(children: spans), style: style, maxLines: widget.maxLines, overflow: widget.maxLines == null ? null : TextOverflow.ellipsis);
  }
}
