import 'package:flutter/material.dart';

import '../colors/hardyos_colors.dart';
import '../radius/hardyos_radius.dart';
import '../spacing/hardyos_spacing.dart';
import '../typography/hardyos_typography.dart';
import 'hardyos_card.dart';

/// Card de métrica para dashboards e painéis analíticos.
///
/// Exibe título, valor principal e variação percentual opcional.
class HardyOsMetricCard extends StatelessWidget {
  const HardyOsMetricCard({
    required this.title,
    required this.value,
    super.key,
    this.variation,
    this.icon,
    this.onTap,
    this.compact = false,
  });

  final String title;
  final String value;
  final double? variation;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return HardyOsCard(
      onTap: onTap,
      padding: compact
          ? const EdgeInsets.all(HardyOsSpacing.md)
          : null,
      backgroundColor: HardyOsColors.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Container(
                      padding: const EdgeInsets.all(HardyOsSpacing.xs),
                      decoration: BoxDecoration(
                        color: HardyOsColors.surfaceVariant,
                        borderRadius: HardyOsRadius.borderXs,
                        border: const Border.fromBorderSide(
                          BorderSide(color: HardyOsColors.divider),
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: HardyOsSpacing.lg,
                        color: HardyOsColors.highlight,
                      ),
                    ),
                    const SizedBox(width: HardyOsSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      style: HardyOsTypography.caption.copyWith(
                        color: HardyOsColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HardyOsSpacing.md),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: HardyOsTypography.headline.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              if (variation != null) ...[
                const SizedBox(height: HardyOsSpacing.xs),
                _VariationBadge(variation: variation!),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _VariationBadge extends StatelessWidget {
  const _VariationBadge({required this.variation});

  final double variation;

  @override
  Widget build(BuildContext context) {
    final isPositive = variation > 0;
    final isNegative = variation < 0;
    final color = isPositive
        ? HardyOsColors.success
        : isNegative
            ? HardyOsColors.danger
            : HardyOsColors.textSecondary;

    final icon = isPositive
        ? Icons.trending_up
        : isNegative
            ? Icons.trending_down
            : Icons.trending_flat;

    final prefix = isPositive ? '+' : '';
    final formatted = '$prefix${variation.toStringAsFixed(1)}%';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.xs,
        vertical: HardyOsSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: HardyOsRadius.borderXs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: HardyOsSpacing.md, color: color),
          const SizedBox(width: HardyOsSpacing.xxs),
          Text(
            formatted,
            style: HardyOsTypography.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
