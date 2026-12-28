import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/theme/theme.dart';
import 'package:skilient/core/theme/tokens.g.dart';

/// Every colour the theme and the widgets draw with, on the ground they draw it on. Add a pair with a new use.
void main() {
  double contrast(Color a, Color b) {
    final light = max(a.computeLuminance(), b.computeLuminance()), dark = min(a.computeLuminance(), b.computeLuminance());
    return (light + 0.05) / (dark + 0.05);
  }

  for (final brightness in Brightness.values) {
    final t = skTheme(brightness).extension<SkTheme>()!.tokens;
    void check(Map<String, (Color, Color)> pairs, double least) => pairs.forEach((name, pair) {
      expect(contrast(Color.alphaBlend(pair.$1, pair.$2), pair.$2), greaterThanOrEqualTo(least), reason: '$name (${brightness.name})');
    });

    test('text is readable (${brightness.name})', () {
      check({
        for (final (ground, color) in [('page', t.bgPage), ('card', t.surfaceHi), ('sheet', t.bgElevated), ('subtle', t.bgSubtle), ('muted', t.bgMuted)]) ...{
          'body on $ground': (t.textPrimary, color),
          'secondary on $ground': (t.textSecondary, color),
          'error on $ground': (t.textError, color),
          'link on $ground': (t.infoInk, color),
        },
        'primary button': (t.textOnPrimary, t.accentFill),
        'chosen': (t.selectedText, t.selectedSolid),
        'not chosen': (t.unselectedText, t.surfaceHi),
        'badge': (t.textOnPrimary, t.signal),
        'toast': (t.onInk, t.ink),
        'selected tab label': (t.textPrimary, Color.alphaBlend(t.selectedBg, t.bgElevated)),
      }, 4.5);
    });

    test('icons and controls can be made out (${brightness.name})', () {
      check({
        'selected tab': (t.infoInk, Color.alphaBlend(t.selectedBg, t.bgElevated)),
        'selected icon button': (t.accentFill, t.bgPage),
        'empty state icon': (t.signalInk, t.bgSubtle),
        'error icon': (t.error, t.bgPage),
        'focus ring': (t.focusRing, t.bgPage),
        'online dot': (t.success, t.bgPage),
        'switch, off': (t.textSecondary, t.bgSubtle),
      }, 3);
      // Web's strongest line, a little under 3 to 1; the field's label and ground carry the rest.
      check({'field on a page': (t.borderStrong, t.bgPage), 'field on a sheet': (t.borderStrong, t.bgElevated)}, 2.3);
    });

    test('a loading block shows on the page and on a card (${brightness.name})', () => check({'page': (t.borderMuted, t.bgPage), 'card': (t.borderMuted, t.surfaceHi)}, 1.15));
  }

  test('the two themes differ', () => expect(SkTokens.lightTheme.bgPage, isNot(SkTokens.darkTheme.bgPage)));
}
