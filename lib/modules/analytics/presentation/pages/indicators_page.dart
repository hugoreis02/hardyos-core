import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_button.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';
import '../../../../shared/widgets/dashboard/hardyos_responsive_grid.dart';
import '../../domain/entities/analytics_indicator.dart';
import '../controllers/indicators_controller.dart';
import '../widgets/analytics_blocked_delete_dialog.dart';
import '../widgets/indicator_card.dart';
import '../widgets/indicator_form_dialog.dart';
import '../widgets/indicators_empty_state.dart';

/// Página de gerenciamento de indicadores do Hardy Analytics.
class IndicatorsPage extends StatelessWidget {
  const IndicatorsPage({
    required this.controller,
    super.key,
  });

  final IndicatorsController controller;

  Future<void> _openCreateDialog(BuildContext context) async {
    if (!controller.hasSectors) return;

    final result = await showDialog<IndicatorFormResult>(
      context: context,
      builder: (_) => IndicatorFormDialog(catalog: controller.catalog),
    );

    if (result == null) return;

    await controller.createIndicator(
      name: result.name,
      description: result.description,
      sectorId: result.sectorId,
      unit: result.unit,
    );
  }

  Future<void> _openEditDialog(
    BuildContext context,
    AnalyticsIndicator indicator,
  ) async {
    final result = await showDialog<IndicatorFormResult>(
      context: context,
      builder: (_) => IndicatorFormDialog(
        catalog: controller.catalog,
        indicator: indicator,
      ),
    );

    if (result == null) return;

    await controller.updateIndicator(
      indicator.copyWith(
        name: result.name,
        description: result.description,
        sectorId: result.sectorId,
        unit: result.unit,
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AnalyticsIndicator indicator,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const IndicatorDeleteDialog(),
    );

    if (confirmed != true) return;

    final result = await controller.deleteIndicator(indicator.id);
    if (!context.mounted) return;

    if (result.isBlocked) {
      await showDialog<void>(
        context: context,
        builder: (_) => AnalyticsBlockedDeleteDialog.fromResult(result),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: HardyOsColors.highlight,
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: HardyOsSpacing.md,
            vertical: HardyOsSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact =
                      constraints.maxWidth < HardyOsSpacing.breakpointDesktop / 2;

                  if (isCompact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const HardyOsSectionTitle(
                          title: 'Indicadores',
                          subtitle:
                              'Gerencie indicadores vinculados aos setores corporativos do Core.',
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: HardyOsSpacing.md),
                        HardyOsButton(
                          label: 'Novo Indicador',
                          icon: Icons.add,
                          isExpanded: true,
                          onPressed: controller.hasSectors
                              ? () => _openCreateDialog(context)
                              : null,
                        ),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: HardyOsSectionTitle(
                          title: 'Indicadores',
                          subtitle:
                              'Gerencie indicadores vinculados aos setores corporativos do Core.',
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      HardyOsButton(
                        label: 'Novo Indicador',
                        icon: Icons.add,
                        onPressed: controller.hasSectors
                            ? () => _openCreateDialog(context)
                            : null,
                      ),
                    ],
                  );
                },
              ),
              if (controller.hasSectorFilter) ...[
                const SizedBox(height: HardyOsSpacing.lg),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(HardyOsSpacing.md),
                  decoration: BoxDecoration(
                    color: HardyOsColors.surfaceVariant,
                    borderRadius: HardyOsRadius.borderSm,
                    border: Border.all(color: HardyOsColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.filter_alt_outlined,
                        size: HardyOsSpacing.lg,
                        color: HardyOsColors.highlight,
                      ),
                      const SizedBox(width: HardyOsSpacing.sm),
                      Expanded(
                        child: Text(
                          'Filtrando por setor: ${controller.filterSectorName}',
                          style: HardyOsTypography.body.copyWith(
                            color: HardyOsColors.textSecondary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: controller.clearSectorFilter,
                        child: const Text('Limpar filtro'),
                      ),
                    ],
                  ),
                ),
              ],
              if (!controller.hasSectors) ...[
                const SizedBox(height: HardyOsSpacing.lg),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(HardyOsSpacing.lg),
                  decoration: BoxDecoration(
                    color: HardyOsColors.surfaceVariant,
                    borderRadius: HardyOsRadius.borderSm,
                    border: Border.all(color: HardyOsColors.border),
                  ),
                  child: Text(
                    'Cadastre ao menos um setor corporativo ativo no Core antes de criar indicadores.',
                    style: HardyOsTypography.body.copyWith(
                      color: HardyOsColors.textSecondary,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: HardyOsSpacing.xl),
              if (controller.isEmpty)
                IndicatorsEmptyState(
                  onCreateFirst: controller.hasSectors
                      ? () => _openCreateDialog(context)
                      : () {},
                )
              else
                HardyOsResponsiveGrid(
                  desktopColumns: 2,
                  tabletColumns: 1,
                  children: controller.displayedIndicators
                      .map(
                        (indicator) => IndicatorCard(
                          indicator: indicator,
                          sectorName:
                              controller.sectorNameFor(indicator.sectorId),
                          onEdit: () => _openEditDialog(context, indicator),
                          onDelete: () => _confirmDelete(context, indicator),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        );
      },
    );
  }
}
