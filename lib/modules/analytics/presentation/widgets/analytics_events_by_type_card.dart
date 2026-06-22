import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_card.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';
import '../utils/analytics_event_presenter.dart';

/// Lista de eventos agrupados por tipo.
class AnalyticsEventsByTypeCard extends StatelessWidget {
  const AnalyticsEventsByTypeCard({
    required this.eventsByType,
    super.key,
  });

  final Map<String, int> eventsByType;

  @override
  Widget build(BuildContext context) {
    final entries = eventsByType.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return HardyOsCard(
      padding: const EdgeInsets.all(HardyOsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const HardyOsSectionTitle(
            title: 'Eventos por Tipo',
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: HardyOsSpacing.md),
          if (entries.isEmpty)
            Text(
              'Nenhum evento registrado ainda.',
              style: HardyOsTypography.body.copyWith(
                color: HardyOsColors.textSecondary,
              ),
            )
          else
            ...entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: HardyOsSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        AnalyticsEventPresenter.labelForType(entry.key),
                        style: HardyOsTypography.body,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: HardyOsSpacing.sm,
                        vertical: HardyOsSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: HardyOsColors.surfaceVariant,
                        borderRadius: HardyOsRadius.borderSm,
                        border: Border.all(color: HardyOsColors.border),
                      ),
                      child: Text(
                        '${entry.value}',
                        style: HardyOsTypography.caption.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
