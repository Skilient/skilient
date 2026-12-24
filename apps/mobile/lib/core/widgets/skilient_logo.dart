import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/skilient_theme.dart';

enum SkilientLogoVariant {
  icon,
  horizontal,
  wordmark,
}

/// Renders official Skilient brand SVGs from `assets/brand/`.
class SkilientLogo extends StatelessWidget {
  const SkilientLogo({
    super.key,
    this.variant = SkilientLogoVariant.horizontal,
    this.height = 28,
  });

  final SkilientLogoVariant variant;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = context.skl.isDark;
    final assetPath = switch (variant) {
      SkilientLogoVariant.icon => 'assets/brand/skilient-icon.svg',
      SkilientLogoVariant.horizontal => isDark
          ? 'assets/brand/skilient-logo-reversed.svg'
          : 'assets/brand/skilient-logo.svg',
      SkilientLogoVariant.wordmark => isDark
          ? 'assets/brand/skilient-wordmark-reversed.svg'
          : 'assets/brand/skilient-wordmark.svg',
    };

    return SvgPicture.asset(
      assetPath,
      height: height,
      semanticsLabel: 'Skilient',
    );
  }
}
