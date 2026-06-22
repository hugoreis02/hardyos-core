import 'package:flutter/material.dart';

import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/widgets/hardyos_button.dart';
import '../../core/design_system/widgets/hardyos_section_title.dart';
import '../../core/organization/models/corporate_sector.dart';
import '../../core/organization/models/corporate_sector_status.dart';
import '../../core/organization/organization_context.dart';
import '../../shared/widgets/dashboard/hardyos_responsive_grid.dart';
import '../../core/organization/widgets/active_company_selector.dart';
import 'widgets/corporate_sector_card.dart';
import 'widgets/corporate_sector_form_dialog.dart';
import 'widgets/corporate_sectors_empty_state.dart';

/// Página de gerenciamento de setores corporativos do HardyOS.
class CorporateSectorsPage extends StatelessWidget {
  const CorporateSectorsPage({super.key});

  Future<void> _openCreateDialog(
    BuildContext context,
    String organizationId,
  ) async {
    final result = await showDialog<CorporateSectorFormResult>(
      context: context,
      builder: (_) => const CorporateSectorFormDialog(),
    );

    if (result == null || !context.mounted) return;

    OrganizationScope.read(context).addCorporateSector(
      organizationId: organizationId,
      name: result.name,
      status: result.status,
    );
  }

  Future<void> _openEditDialog(
    BuildContext context,
    CorporateSector sector,
  ) async {
    final result = await showDialog<CorporateSectorFormResult>(
      context: context,
      builder: (_) => CorporateSectorFormDialog(sector: sector),
    );

    if (result == null || !context.mounted) return;

    OrganizationScope.read(context).updateCorporateSector(
      sector.copyWith(
        name: result.name,
        status: result.status,
      ),
    );
  }

  void _toggleStatus(BuildContext context, CorporateSector sector) {
    final newStatus = sector.status == CorporateSectorStatus.active
        ? CorporateSectorStatus.inactive
        : CorporateSectorStatus.active;

    OrganizationScope.read(context).setCorporateSectorStatus(
      sector.id,
      newStatus,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: OrganizationScope.of(context),
      builder: (context, _) {
        final organizationContext = OrganizationScope.of(context);
        final selected = organizationContext.selectedOrganization;

        if (selected == null) {
          return const Center(
            child: Text(
              'Selecione uma organização para gerenciar setores corporativos.',
              style: TextStyle(color: HardyOsColors.textSecondary),
            ),
          );
        }

        final sectors = organizationContext.corporateSectors;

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
                  final isCompact = constraints.maxWidth <
                      HardyOsSpacing.breakpointDesktop / 2;

                  if (isCompact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HardyOsSectionTitle(
                          title: 'Setores Corporativos',
                          subtitle:
                              'Estrutura organizacional de ${selected.displayName}.',
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: HardyOsSpacing.md),
                        const ActiveCompanySelector(),
                        const SizedBox(height: HardyOsSpacing.md),
                        HardyOsButton(
                          label: 'Novo Setor',
                          icon: Icons.add,
                          isExpanded: true,
                          onPressed: () =>
                              _openCreateDialog(context, selected.id),
                        ),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: HardyOsSectionTitle(
                          title: 'Setores Corporativos',
                          subtitle:
                              'Estrutura organizacional de ${selected.displayName}.',
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const ActiveCompanySelector(),
                      const SizedBox(width: HardyOsSpacing.md),
                      HardyOsButton(
                        label: 'Novo Setor',
                        icon: Icons.add,
                        onPressed: () =>
                            _openCreateDialog(context, selected.id),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              if (sectors.isEmpty)
                CorporateSectorsEmptyState(
                  organizationName: selected.displayName,
                  onCreateFirst: () => _openCreateDialog(context, selected.id),
                )
              else
                HardyOsResponsiveGrid(
                  desktopColumns: 2,
                  tabletColumns: 1,
                  children: sectors
                      .map(
                        (sector) => CorporateSectorCard(
                          sector: sector,
                          onEdit: () => _openEditDialog(context, sector),
                          onToggleStatus: () =>
                              _toggleStatus(context, sector),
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
