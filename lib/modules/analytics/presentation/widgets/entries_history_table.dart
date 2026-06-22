import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_button.dart';
import '../../../../core/design_system/widgets/hardyos_card.dart';
import '../../domain/entities/analytics_indicator_entry.dart';
import '../controllers/entries_controller.dart';
import '../utils/indicator_value_formatter.dart';

/// Tabela de histórico de lançamentos de indicadores.
class EntriesHistoryTable extends StatelessWidget {
  const EntriesHistoryTable({
    required this.controller,
    required this.entries,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final EntriesController controller;
  final List<AnalyticsIndicatorEntry> entries;
  final ValueChanged<AnalyticsIndicatorEntry> onEdit;
  final ValueChanged<AnalyticsIndicatorEntry> onDelete;

  @override
  Widget build(BuildContext context) {
    return HardyOsCard(
      padding: const EdgeInsets.all(HardyOsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _EntriesTableHeader(),
          const SizedBox(height: HardyOsSpacing.md),
          const Divider(color: HardyOsColors.divider, height: 1),
          for (var i = 0; i < entries.length; i++) ...[
            const SizedBox(height: HardyOsSpacing.sm),
            _EntriesTableRow(
              controller: controller,
              entry: entries[i],
              onEdit: () => onEdit(entries[i]),
              onDelete: () => onDelete(entries[i]),
            ),
            if (i < entries.length - 1) ...[
              const SizedBox(height: HardyOsSpacing.sm),
              const Divider(color: HardyOsColors.divider, height: 1),
            ],
          ],
        ],
      ),
    );
  }
}

class _EntriesTableHeader extends StatelessWidget {
  const _EntriesTableHeader();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact =
            constraints.maxWidth < HardyOsSpacing.breakpointDesktop / 2;

        if (isCompact) {
          return Text(
            'Histórico de Lançamentos',
            style: HardyOsTypography.caption.copyWith(
              color: HardyOsColors.textDisabled,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          );
        }

        return const Row(
          children: [
            Expanded(flex: 2, child: _HeaderCell('Período')),
            Expanded(flex: 2, child: _HeaderCell('Indicador')),
            Expanded(flex: 2, child: _HeaderCell('Realizado')),
            Expanded(flex: 2, child: _HeaderCell('Meta')),
            Expanded(flex: 3, child: _HeaderCell('Observação')),
            SizedBox(width: HardyOsSpacing.layout * 2),
          ],
        );
      },
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: HardyOsTypography.caption.copyWith(
        color: HardyOsColors.textDisabled,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    );
  }
}

class _EntriesTableRow extends StatelessWidget {
  const _EntriesTableRow({
    required this.controller,
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final EntriesController controller;
  final AnalyticsIndicatorEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final indicator = controller.indicatorFor(entry.indicatorId);
    final unit = indicator?.unit;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact =
            constraints.maxWidth < HardyOsSpacing.breakpointDesktop / 2;

        final actualText = unit == null
            ? entry.actualValue.toString()
            : IndicatorValueFormatter.format(entry.actualValue, unit);
        final targetText = entry.targetValue == null
            ? '—'
            : unit == null
                ? entry.targetValue.toString()
                : IndicatorValueFormatter.format(entry.targetValue!, unit);

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.period,
                style: HardyOsTypography.body.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: HardyOsSpacing.xxs),
              Text(
                controller.indicatorNameFor(entry.indicatorId),
                style: HardyOsTypography.caption.copyWith(
                  color: HardyOsColors.textSecondary,
                ),
              ),
              const SizedBox(height: HardyOsSpacing.xs),
              Text('Realizado: $actualText'),
              Text('Meta: $targetText'),
              if (entry.notes != null && entry.notes!.isNotEmpty)
                Text(
                  entry.notes!,
                  style: HardyOsTypography.caption.copyWith(
                    color: HardyOsColors.textSecondary,
                  ),
                ),
              const SizedBox(height: HardyOsSpacing.sm),
              Row(
                children: [
                  HardyOsButton(
                    label: 'Editar',
                    icon: Icons.edit_outlined,
                    variant: HardyOsButtonVariant.secondary,
                    compact: true,
                    onPressed: onEdit,
                  ),
                  const SizedBox(width: HardyOsSpacing.sm),
                  HardyOsButton(
                    label: 'Excluir',
                    icon: Icons.delete_outline,
                    variant: HardyOsButtonVariant.danger,
                    compact: true,
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: Text(entry.period)),
            Expanded(
              flex: 2,
              child: Text(controller.indicatorNameFor(entry.indicatorId)),
            ),
            Expanded(flex: 2, child: Text(actualText)),
            Expanded(flex: 2, child: Text(targetText)),
            Expanded(
              flex: 3,
              child: Text(
                entry.notes ?? '—',
                style: HardyOsTypography.body.copyWith(
                  color: HardyOsColors.textSecondary,
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HardyOsButton(
                  label: 'Editar',
                  icon: Icons.edit_outlined,
                  variant: HardyOsButtonVariant.secondary,
                  compact: true,
                  onPressed: onEdit,
                ),
                const SizedBox(width: HardyOsSpacing.xs),
                HardyOsButton(
                  label: 'Excluir',
                  icon: Icons.delete_outline,
                  variant: HardyOsButtonVariant.danger,
                  compact: true,
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
