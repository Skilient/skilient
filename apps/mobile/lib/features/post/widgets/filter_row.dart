import 'package:flutter/material.dart';
import 'package:skilient/core/ui/ui.dart';

/// One choice out of several, in a row that scrolls sideways: filters, and the tabs of a profile.
class FilterRow<T> extends StatelessWidget {
  const FilterRow({super.key, required this.options, required this.label, required this.selected, required this.onSelected});

  final List<T> options;
  final String Function(T option) label;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    child: Row(
      children: [
        for (final option in options)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            // A short word makes a pill too narrow to press.
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48),
              child: SkChoice(label: label(option), selected: option == selected, onChanged: (_) => onSelected(option)),
            ),
          ),
      ],
    ),
  );
}
