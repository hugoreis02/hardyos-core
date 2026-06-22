import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';
import '../../../../shared/widgets/dashboard/hardyos_responsive_grid.dart';
import '../state/analytics_catalog_state.dart';
import '../widgets/analytics_corporate_sector_card.dart';

/// Consulta somente leitura dos setores corporativos no Hardy Analytics.
class CorporateSectorsOverviewPage extends StatelessWidget {
  const CorporateSectorsOverviewPage({
    required this.catalog,
    super.key,
  });

  final AnalyticsCatalogState catalog;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: catalog,
      builder: (context, _) {
        final organizationName =
            catalog.selectedOrganizationName ?? 'organização selecionada';
        final sectors = catalog.corporateSectors;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: HardyOsSpacing.md,
            vertical: HardyOsSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HardyOsSectionTitle(
                title: 'Setores Corporativos',
                subtitle:
                    'Setores de $organizationName consumidos do Core Organizacional.',
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: HardyOsSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(HardyOsSpacing.lg),
                decoration: BoxDecoration(
                  color: HardyOsColors.surfaceVariant,
                  borderRadius: HardyOsRadius.borderSm,
                  border: Border.all(color: HardyOsColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: HardyOsColors.highlight,
                      size: HardyOsSpacing.lg,
                    ),
                    const SizedBox(width: HardyOsSpacing.sm),
                    Expanded(
                      child: Text(
                        'Gerencie os setores no módulo Setores Corporativos do Core.',
                        style: HardyOsTypography.body.copyWith(
                          color: HardyOsColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: HardyOsSpacing.sm),
                    TextButton.icon(
                      onPressed: () => openCorporateSectorsModule(context),
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('Abrir módulo'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              if (sectors.isEmpty)
                AnalyticsCorporateSectorsEmptyState(
                  organizationName: organizationName,
                  onOpenCoreModule: () => openCorporateSectorsModule(context),
                )
              else
                HardyOsResponsiveGrid(
                  desktopColumns: 2,
                  tabletColumns: 1,
                  children: sectors
                      .map(
                        (sector) => AnalyticsCorporateSectorCard(
                          sector: sector,
                          indicatorCount:
                              catalog.indicatorCountForSector(sector.id),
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
