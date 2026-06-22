import 'package:flutter/material.dart';

import '../colors/hardyos_colors.dart';
import '../spacing/hardyos_spacing.dart';
import '../typography/hardyos_typography.dart';

/// Título de seção padronizado do HardyOS.
class HardyOsSectionTitle extends StatelessWidget {
  const HardyOsSectionTitle({
    required this.title,
    super.key,
    this.subtitle,
    this.action,
    this.padding,
  });

  final String title;
  final String? subtitle;
  final Widget? action;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.only(bottom: HardyOsSpacing.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < HardyOsSpacing.layout * 5;

          if (isCompact || action == null) {
            return _buildContent(isCompact);
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildContent(isCompact)),
              const SizedBox(width: HardyOsSpacing.md),
              action!,
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(bool isCompact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: HardyOsTypography.title,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: HardyOsSpacing.xxs),
          Text(
            subtitle!,
            style: HardyOsTypography.caption.copyWith(
              color: HardyOsColors.textSecondary,
            ),
          ),
        ],
        if (isCompact && action != null) ...[
          const SizedBox(height: HardyOsSpacing.sm),
          action!,
        ],
      ],
    );
  }
}
