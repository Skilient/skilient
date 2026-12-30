import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/theme/icons.g.dart';
import 'package:skilient/core/theme/theme.dart';
import 'package:skilient/core/theme/tokens.g.dart';
import 'package:skilient/core/ui/buttons.dart';

/// Nothing here yet: one sentence and one thing to do.
class SkEmpty extends StatelessWidget {
  const SkEmpty({super.key, required this.title, this.description, this.icon = Ph.tray, this.actionLabel, this.onAction});

  final String title;
  final String? description;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _Message(
    icon: Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(shape: BoxShape.circle, color: context.sk.bgSubtle),
      child: Icon(icon, size: 28, color: context.sk.signalInk),
    ),
    title: title,
    description: description,
    action: actionLabel == null ? null : SkButton(label: actionLabel!, onPressed: onAction, variant: SkButtonVariant.secondary),
  );
}

/// What failed and how to try again; an outage shows its reference for a report.
class SkError extends StatelessWidget {
  const SkError({super.key, required this.error, this.onRetry, this.title});

  final Object error;
  final VoidCallback? onRetry;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final failure = ApiFailure.from(error);
    final offline = failure.kind == FailureKind.offline;
    return Semantics(
      liveRegion: true,
      child: _Message(
        icon: Icon(offline ? Ph.wifiSlash : Ph.warningCircle, size: 32, color: offline ? context.sk.textSecondary : context.sk.error),
        title: title ?? (offline ? "You're offline" : 'Something went wrong'),
        description: failure.message,
        reference: failure.kind == FailureKind.unavailable && failure.requestId.length >= 8 ? 'Ref: ${failure.requestId.substring(0, 8)}' : null,
        action: onRetry == null ? null : SkButton(label: 'Try again', onPressed: onRetry, variant: SkButtonVariant.secondary),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, this.description, this.reference, this.action});

  final Widget icon;
  final String title;
  final String? description, reference;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(child: icon),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: context.skText.h4),
          if (description != null) ...[const SizedBox(height: 6), Text(description!, textAlign: TextAlign.center, style: context.skText.bodySm)],
          if (reference != null) ...[const SizedBox(height: 6), Text(reference!, style: context.skText.mono)],
          if (action != null) ...[const SizedBox(height: 18), action!],
        ],
      ),
    ),
  );
}

/// A still, grey block where content is loading.
class SkSkeleton extends StatelessWidget {
  const SkSkeleton({super.key, this.width, this.height = 14, this.radius = SkRadii.sm});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) =>
      Container(width: width, height: height, decoration: BoxDecoration(color: context.sk.borderMuted, borderRadius: BorderRadius.circular(radius)));
}

/// Loading, error and content for one provider. Content already on screen stays there while it is fetched again, or
/// when that fails.
class SkAsync<T> extends StatelessWidget {
  const SkAsync({super.key, required this.value, required this.loading, required this.builder, this.onRetry});

  final AsyncValue<T> value;
  final WidgetBuilder loading;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) return builder(context, value.requireValue);
    if (value.hasError) return SkError(error: value.error!, onRetry: onRetry);
    return Semantics(label: 'Loading', liveRegion: true, child: ExcludeSemantics(child: loading(context)));
  }
}
