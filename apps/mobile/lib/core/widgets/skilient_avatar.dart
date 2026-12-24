import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/skilient_theme.dart';

/// Circular user avatar with optional Tier ring and crisp initials fallback.
class SkilientAvatar extends StatelessWidget {
  const SkilientAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.tier,
    this.size = 42,
    this.onTap,
  });

  final String name;
  final String? imageUrl;
  final SkilientTier? tier;
  final double size;
  final VoidCallback? onTap;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final ringColor = tier != null ? c.tierColor(tier!) : c.glassBorder;
    final ringWidth = tier != null ? 2.0 : 1.0;

    final inner = Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ringWidth),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: ringWidth),
      ),
      child: ClipOval(
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) => _Fallback(
                  initials: _initials,
                  size: size,
                ),
                errorWidget: (_, _, _) => _Fallback(
                  initials: _initials,
                  size: size,
                ),
              )
            : _Fallback(initials: _initials, size: size),
      ),
    );

    if (onTap == null) return inner;
    return GestureDetector(onTap: onTap, child: inner);
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.initials, required this.size});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Container(
      color: c.surfaceSunk,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: SkilientTypography.ui(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: c.ink,
        ),
      ),
    );
  }
}
