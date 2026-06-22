import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_card.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';
import '../../domain/entities/analytics_daily_activity.dart';

/// Tendência diária simples de eventos (últimos N dias).
class AnalyticsDailyTrendCard extends StatelessWidget {
  const AnalyticsDailyTrendCard({
    required this.dailyActivity,
    this.daysLabel = 'Últimos 7 dias',
    super.key,
  });

  final List<AnalyticsDailyActivity> dailyActivity;
  final String daysLabel;

  @override
  Widget build(BuildContext context) {
    final maxCount = dailyActivity.fold<int>(
      0,
      (max, item) => item.count > max ? item.count : max,
    );

    return HardyOsCard(
      padding: const EdgeInsets.all(HardyOsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HardyOsSectionTitle(
            title: 'Tendência de Atividade',
            subtitle: daysLabel,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: HardyOsSpacing.md),
          if (dailyActivity.isEmpty)
            Text(
              'Sem atividade no período.',
              style: HardyOsTypography.body.copyWith(
                color: HardyOsColors.textSecondary,
              ),
            )
          else
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: dailyActivity.map((item) {
                  final barHeight = maxCount == 0
                      ? 4.0
                      : (item.count / maxCount) * 72 + 4;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: HardyOsSpacing.xxs,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${item.count}',
                            style: HardyOsTypography.caption.copyWith(
                              color: HardyOsColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: HardyOsSpacing.xxs),
                          Container(
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: item.count > 0
                                  ? HardyOsColors.highlight
                                  : HardyOsColors.divider,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: HardyOsSpacing.xxs),
                          Text(
                            '${item.date.day}/${item.date.month}',
                            style: HardyOsTypography.caption.copyWith(
                              color: HardyOsColors.textDisabled,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
