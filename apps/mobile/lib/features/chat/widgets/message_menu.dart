import 'package:flutter/material.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/data/rules.dart';
import 'package:skilient/features/chat/widgets/chat_parts.dart';

enum MessageChoice {
  retry(Ph.arrowClockwise, 'Try again'),
  reply(Ph.arrowBendUpLeft, 'Reply'),
  copy(Ph.copy, 'Copy text'),
  edit(Ph.pencilSimple, 'Edit'),
  pin(Ph.pushPin, 'Pin for everyone'),
  unpin(Ph.pushPinSlash, 'Unpin'),
  report(Ph.flag, 'Report'),
  delete(Ph.trash, 'Delete');

  const MessageChoice(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// What someone chose: something to do, or an emoji to react with.
typedef MenuResult = ({MessageChoice? choice, String? emoji});

/// The long-press menu. [mine] is this person's reaction now, if [canReact].
Future<MenuResult?> showMessageMenu(BuildContext context, {required List<MessageChoice> choices, required bool canReact, String? mine}) => showSkSheet<MenuResult>(
  context,
  title: 'Message',
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (canReact) ...[_Emoji(mine: mine), const Divider(height: 20)],
      for (final c in choices) SheetAction(icon: c.icon, label: c.label, danger: c == MessageChoice.delete, onTap: () => Navigator.pop(context, (choice: c, emoji: null))),
    ],
  ),
);

/// The six usual reactions, the rest behind "More", and a field for any other emoji.
class _Emoji extends StatefulWidget {
  const _Emoji({this.mine});

  final String? mine;

  @override
  State<_Emoji> createState() => _EmojiState();
}

class _EmojiState extends State<_Emoji> {
  late bool _more = widget.mine != null && !quickReactions.contains(widget.mine);
  String? _problem;

  void _choose(String emoji) => Navigator.pop(context, (choice: null, emoji: emoji));

  void _typed(String value, {bool done = false}) {
    final text = value.trim();
    if (isSingleEmoji(text)) return _choose(text);
    setState(() => _problem = done || text.isNotEmpty ? 'Enter a single emoji.' : null);
  }

  Widget _button(String emoji) {
    final mine = emoji == widget.mine;
    return Semantics(
      button: true,
      selected: mine,
      label: mine ? 'Take back $emoji' : 'React with $emoji',
      excludeSemantics: true,
      onTap: () => _choose(emoji),
      child: Material(
        color: mine ? context.sk.selectedBg : Colors.transparent,
        shape: CircleBorder(side: mine ? BorderSide(color: context.sk.selectedBorder) : BorderSide.none),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _choose(emoji),
          child: SizedBox.square(dimension: 48, child: Center(child: Text(emoji, textScaler: TextScaler.noScaling, style: const TextStyle(fontSize: 24)))),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        children: [
          for (final e in quickReactions) _button(e),
          if (!_more) SkIconButton(icon: Ph.dotsThree, label: 'More reactions', onPressed: () => setState(() => _more = true)),
          if (_more) for (final e in moreReactions) _button(e),
        ],
      ),
      if (_more)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SkField(label: 'Any other emoji', hint: 'Choose one on your keyboard', error: _problem, onChanged: _typed, onSubmitted: (value) => _typed(value, done: true)),
        ),
    ],
  );
}
