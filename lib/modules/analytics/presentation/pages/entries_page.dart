import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_button.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';
import '../../domain/entities/analytics_indicator_entry.dart';
import '../controllers/entries_controller.dart';
import '../widgets/analytics_sector_dropdown.dart';
import '../widgets/entries_empty_state.dart';
import '../widgets/entries_history_table.dart';
import '../widgets/entry_form_dialog.dart';
import '../widgets/entry_summary_card.dart';

/// Página de lançamentos de indicadores do Hardy Analytics.
class EntriesPage extends StatelessWidget {
  const EntriesPage({
    required this.controller,
    super.key,
  });

  final EntriesController controller;

  Future<void> _openCreateDialog(BuildContext context) async {
    if (!controller.hasSectors || !controller.hasIndicators) return;

    final result = await showDialog<EntryFormResult>(
      context: context,
      builder: (_) => EntryFormDialog(
        catalog: controller.catalog,
        initialSectorId: controller.filterSectorId,
        initialIndicatorId: controller.filterIndicatorId,
      ),
    );

    if (result == null) return;

    await controller.createEntry(
      indicatorId: result.indicatorId,
      period: result.period,
      actualValue: result.actualValue,
      targetValue: result.targetValue,
      notes: result.notes,
    );
  }

  Future<void> _openEditDialog(
    BuildContext context,
    AnalyticsIndicatorEntry entry,
  ) async {
    final result = await showDialog<EntryFormResult>(
      context: context,
      builder: (_) => EntryFormDialog(
        catalog: controller.catalog,
        entry: entry,
      ),
    );

    if (result == null) return;

    await controller.updateEntry(
      entry.copyWith(
        indicatorId: result.indicatorId,
        period: result.period,
        actualValue: result.actualValue,
        targetValue: result.targetValue,
        notes: result.notes,
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AnalyticsIndicatorEntry entry,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const EntryDeleteDialog(),
    );

    if (confirmed != true) return;

    await controller.deleteEntry(entry.id);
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
              _EntriesPageHeader(
                controller: controller,
                onCreate: () => _openCreateDialog(context),
              ),
              const SizedBox(height: HardyOsSpacing.lg),
              _EntriesFiltersRow(controller: controller),
              const SizedBox(height: HardyOsSpacing.lg),
              EntrySummaryCard(controller: controller),
              const SizedBox(height: HardyOsSpacing.lg),
              if (controller.isEmpty)
                EntriesEmptyState(
                  controller: controller,
                  onCreate: () => _openCreateDialog(context),
                )
              else
                EntriesHistoryTable(
                  controller: controller,
                  entries: controller.filteredEntries,
                  onEdit: (entry) => _openEditDialog(context, entry),
                  onDelete: (entry) => _confirmDelete(context, entry),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _EntriesPageHeader extends StatelessWidget {
  const _EntriesPageHeader({
    required this.controller,
    required this.onCreate,
  });

  final EntriesController controller;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact =
            constraints.maxWidth < HardyOsSpacing.breakpointDesktop / 2;

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HardyOsSectionTitle(
                title: 'Lançamentos de Indicadores',
                subtitle:
                    'Registre e acompanhe o histórico de valores dos indicadores.',
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: HardyOsSpacing.md),
              HardyOsButton(
                label: 'Novo Lançamento',
                icon: Icons.add,
                onPressed:
                    controller.hasSectors && controller.hasIndicators
                        ? onCreate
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
                title: 'Lançamentos de Indicadores',
                subtitle:
                    'Registre e acompanhe o histórico de valores dos indicadores.',
                padding: EdgeInsets.zero,
              ),
            ),
            HardyOsButton(
              label: 'Novo Lançamento',
              icon: Icons.add,
              onPressed:
                  controller.hasSectors && controller.hasIndicators
                      ? onCreate
                      : null,
            ),
          ],
        );
      },
    );
  }
}

class _EntriesFiltersRow extends StatelessWidget {
  const _EntriesFiltersRow({required this.controller});

  final EntriesController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.catalog,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth <
                HardyOsSpacing.breakpointDesktop / 2;

            final sectorFilter = AnalyticsSectorDropdown(
              catalog: controller.catalog,
              label: 'Setor',
              includeAllOption: true,
              value: controller.filterSectorId,
              onChanged: controller.setFilterSector,
            );

            final indicatorFilter = _FilterDropdown<String?>(
              label: 'Indicador',
              dataRevision: controller.catalog.revision,
              value: controller.filterIndicatorId,
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Todos'),
                ),
                ...controller.indicatorsForFilterSector.map(
                  (indicator) => DropdownMenuItem<String?>(
                    value: indicator.id,
                    child: Text(indicator.name),
                  ),
                ),
              ],
              onChanged: controller.setFilterIndicator,
            );

            final periodFilter = _FilterDropdown<String?>(
              label: 'Período',
              dataRevision: controller.catalog.revision,
              value: controller.filterPeriod,
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Todos'),
                ),
                ...controller.availablePeriods.map(
                  (period) => DropdownMenuItem<String?>(
                    value: period,
                    child: Text(period),
                  ),
                ),
              ],
              onChanged: controller.setFilterPeriod,
            );

            if (isCompact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  sectorFilter,
                  const SizedBox(height: HardyOsSpacing.md),
                  indicatorFilter,
                  const SizedBox(height: HardyOsSpacing.md),
                  periodFilter,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: sectorFilter),
                const SizedBox(width: HardyOsSpacing.md),
                Expanded(child: indicatorFilter),
                const SizedBox(width: HardyOsSpacing.md),
                Expanded(child: periodFilter),
              ],
            );
          },
        );
      },
    );
  }
}

class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.dataRevision,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final int dataRevision;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  String get _itemsSignature =>
      items.map((item) => '${item.value}').join(',');

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: HardyOsTypography.caption.copyWith(
            color: HardyOsColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: HardyOsSpacing.xs),
        DropdownButtonFormField<T>(
          key: ValueKey('$label-$dataRevision-$_itemsSignature-$value'),
          initialValue: value,
          items: items,
          onChanged: onChanged,
          dropdownColor: HardyOsColors.surfaceVariant,
          decoration: InputDecoration(
            filled: true,
            fillColor: HardyOsColors.surfaceVariant,
            border: OutlineInputBorder(
              borderRadius: HardyOsRadius.borderSm,
              borderSide: const BorderSide(color: HardyOsColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: HardyOsRadius.borderSm,
              borderSide: const BorderSide(color: HardyOsColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: HardyOsRadius.borderSm,
              borderSide: const BorderSide(color: HardyOsColors.highlight),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: HardyOsSpacing.md,
              vertical: HardyOsSpacing.sm,
            ),
          ),
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
