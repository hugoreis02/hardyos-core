import 'package:flutter/material.dart';

import '../../../core/branding/hardyos_branding.dart';
import '../../../core/design_system/spacing/hardyos_spacing.dart';

/// Componente reutilizável da logo oficial do HardyOS.
///
/// Suporta variantes horizontal, compacta, favicon e splash.
/// Mantém proporções originais com [BoxFit.contain].
class HardyOsLogo extends StatelessWidget {
  const HardyOsLogo({
    super.key,
    this.variant = HardyOsLogoAsset.horizontal,
    this.height,
    this.width,
    this.alignment = Alignment.centerLeft,
    this.semanticLabel = 'HardyOS',
  });

  final HardyOsLogoAsset variant;
  final double? height;
  final double? width;
  final Alignment alignment;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolvedHeight = height ?? _defaultHeight;
    final assetPath = HardyOsBranding.assetFor(variant);

    return Semantics(
      label: semanticLabel,
      image: true,
      child: Align(
        alignment: alignment,
        child: Image.asset(
          assetPath,
          height: resolvedHeight,
          width: width,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, __, ___) => Image.asset(
            HardyOsBranding.fallbackAsset,
            height: resolvedHeight,
            width: width,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }

  double get _defaultHeight => switch (variant) {
        HardyOsLogoAsset.horizontal => HardyOsSpacing.logoHeightSidebar,
        HardyOsLogoAsset.compact => HardyOsSpacing.logoHeightCompact,
        HardyOsLogoAsset.favicon => HardyOsSpacing.xl,
        HardyOsLogoAsset.splash => HardyOsSpacing.logoHeightSplash,
      };
}
