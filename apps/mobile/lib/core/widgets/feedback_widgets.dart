import 'package:flutter/material.dart';
import '../theme/skilient_theme.dart';
import 'skilient_button.dart';
import 'skilient_card.dart';

/// Displays structured server refusals or network errors clearly with optional retry.
class RefusalBanner extends StatelessWidget {
  const RefusalBanner({
    super.key,
    required this.message,
    this.title,
    this.onRetry,
    this.onDismiss,
  });

  final String message;
  final String? title;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.signalWash,
        borderRadius: SkilientRadii.wellBorder,
        border: Border.all(color: c.errorInk.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            SkilientIcons.warning,
            size: 20,
            color: c.errorInk,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(
                    title!,
                    style: SkilientTypography.ui(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: c.errorInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: SkilientTypography.ui(
                    fontSize: 13,
                    color: c.ink,
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 10),
                  SkilientButton(
                    label: 'Try again',
                    size: SkilientButtonSize.compact,
                    variant: SkilientButtonVariant.secondary,
                    onPressed: onRetry,
                  ),
                ],
              ],
            ),
          ),
          if (onDismiss != null)
            IconButton(
              icon: Icon(SkilientIcons.close, size: 18, color: c.muted),
              onPressed: onDismiss,
              visualDensity: VisualDensity.compact,
              tooltip: 'Dismiss',
            ),
        ],
      ),
    );
  }
}

/// Subtle animated skeleton block for loading states (60fps, zero heavy shaders).
class SkeletonLoader extends StatefulWidget {
  const SkeletonLoader({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = SkilientRadii.well,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 0.95).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: c.surfaceSunk,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Calm, structured empty state with Phosphor icon, clear copy, and optional action.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SkilientCard(
          variant: SkilientCardVariant.subtle,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: c.surfaceSunk,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.glassBorder),
                ),
                child: Icon(icon, size: 24, color: c.muted),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.sklText.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                body,
                textAlign: TextAlign.center,
                style: context.sklText.bodyMedium?.copyWith(color: c.muted),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 18),
                SkilientButton(
                  label: actionLabel!,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
