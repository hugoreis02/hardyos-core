import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_card.dart';
import '../controllers/entries_controller.dart';
import '../utils/indicator_value_formatter.dart';

/// Card resumo do indicador selecionado nos filtros.
class EntrySummaryCard extends StatelessWidget {
  const EntrySummaryCard({
    required this.controller,
    super.key,
  });

  final EntriesController controller;

  @override
  Widget build(BuildContext context) {
    final indicator = controller.summaryIndicator;
    final latestEntry = controller.summaryLatestEntry;

    if (indicator == null) {
      return HardyOsCard(
        padding: const EdgeInsets.all(HardyOsSpacing.lg),
        child: Text(
          'Selecione um indicador no filtro para visualizar o resumo.',
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textSecondary,
          ),
        ),
      );
    }

    return HardyOsCard(
      padding: const EdgeInsets.all(HardyOsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Indicador Selecionado',
            style: HardyOsTypography.caption.copyWith(
              color: HardyOsColors.textDisabled,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: HardyOsSpacing.sm),
          Text(
            indicator.name,
            style: HardyOsTypography.title.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: HardyOsSpacing.md),
          if (latestEntry == null)
            Text(
              'Nenhum lançamento registrado para este indicador.',
              style: HardyOsTypography.body.copyWith(
                color: HardyOsColors.textSecondary,
              ),
            )
          else ...[
            _SummaryRow(
              label: 'Último Valor',
              value: IndicatorValueFormatter.format(
                latestEntry.actualValue,
                indicator.unit,
              ),
            ),
            const SizedBox(height: HardyOsSpacing.xs),
            _SummaryRow(
              label: 'Meta',
              value: latestEntry.targetValue == null
                  ? '—'
                  : IndicatorValueFormatter.format(
                      latestEntry.targetValue!,
                      indicator.unit,
                    ),
            ),
            const SizedBox(height: HardyOsSpacing.xs),
            _SummaryRow(
              label: 'Performance',
              value: latestEntry.targetValue == null
                  ? '—'
                  : IndicatorValueFormatter.formatPerformance(
                      latestEntry.actualValue,
                      latestEntry.targetValue!,
                    ),
              highlight: latestEntry.targetValue != null,
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label:',
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textSecondary,
          ),
        ),
        const SizedBox(width: HardyOsSpacing.xs),
        Text(
          value,
          style: HardyOsTypography.body.copyWith(
            color: highlight ? HardyOsColors.highlight : HardyOsColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
