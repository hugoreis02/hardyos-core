import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_card.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';
import '../../analytics_mock_data.dart';

/// Card de indicadores estratégicos do Hardy Analytics.
class AnalyticsStrategicIndicatorsCard extends StatelessWidget {
  const AnalyticsStrategicIndicatorsCard({
    required this.indicators,
    super.key,
    this.title = 'Indicadores Estratégicos',
  });

  final String title;
  final List<AnalyticsStrategicIndicatorItem> indicators;

  @override
  Widget build(BuildContext context) {
    return HardyOsCard(
      padding: const EdgeInsets.all(HardyOsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HardyOsSectionTitle(
            title: title,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: HardyOsSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact =
                  constraints.maxWidth < HardyOsSpacing.breakpointDesktop / 2;

              if (isCompact) {
                return Column(
                  children: [
                    for (var i = 0; i < indicators.length; i++) ...[
                      if (i > 0) const SizedBox(height: HardyOsSpacing.sm),
                      _StrategicIndicatorTile(indicator: indicators[i]),
                    ],
                  ],
                );
              }

              return Row(
                children: [
                  for (var i = 0; i < indicators.length; i++) ...[
                    if (i > 0) const SizedBox(width: HardyOsSpacing.sm),
                    Expanded(
                      child: _StrategicIndicatorTile(indicator: indicators[i]),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StrategicIndicatorTile extends StatefulWidget {
  const _StrategicIndicatorTile({required this.indicator});

  final AnalyticsStrategicIndicatorItem indicator;

  @override
  State<_StrategicIndicatorTile> createState() =>
      _StrategicIndicatorTileState();
}

class _StrategicIndicatorTileState extends State<_StrategicIndicatorTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isPositiveTrend = widget.indicator.trend.startsWith('+');

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(HardyOsSpacing.md),
        decoration: BoxDecoration(
          color: _isHovered
              ? HardyOsColors.surfaceHighlight
              : HardyOsColors.surfaceVariant,
          borderRadius: HardyOsRadius.borderSm,
          border: Border.all(
            color: _isHovered ? HardyOsColors.border : HardyOsColors.divider,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  widget.indicator.icon,
                  size: HardyOsSpacing.lg,
                  color: HardyOsColors.highlight,
                ),
                const Spacer(),
                Text(
                  widget.indicator.trend,
                  style: HardyOsTypography.caption.copyWith(
                    color: isPositiveTrend
                        ? HardyOsColors.success
                        : HardyOsColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: HardyOsSpacing.sm),
            Text(
              widget.indicator.label,
              style: HardyOsTypography.caption.copyWith(
                color: HardyOsColors.textSecondary,
              ),
            ),
            const SizedBox(height: HardyOsSpacing.xxs),
            Text(
              widget.indicator.value,
              style: HardyOsTypography.title.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
