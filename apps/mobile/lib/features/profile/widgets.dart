import 'package:flutter/material.dart';
import 'package:skilient/core/ui/ui.dart';

/// One titled part of a profile.
class ProfileSection extends StatelessWidget {
  const ProfileSection({super.key, required this.title, required this.child, this.action, this.onAction, this.serif = false});

  final String title;
  final Widget child;
  final String? action;
  final VoidCallback? onAction;

  /// Spectral, for the Record.
  final bool serif;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
    child: SkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: serif ? context.skText.belief.copyWith(fontSize: 20) : context.skText.h4),
                ),
              ),
              if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
            ],
          ),
          SizedBox(height: action == null ? 10 : 2),
          child,
        ],
      ),
    ),
  );
}

/// A line that leads somewhere, tall enough to press.
class LinkRow extends StatelessWidget {
  const LinkRow({super.key, required this.label, required this.icon, required this.onTap, this.semanticsLabel});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    label: semanticsLabel ?? label,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SkRadii.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: context.sk.textSecondary),
            const SizedBox(width: 8),
            Flexible(child: Text(label, style: context.skText.mono.copyWith(fontSize: 13, color: context.sk.infoInk))),
          ],
        ),
      ),
    ),
  );
}
