import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_button.dart';
import '../../../../core/design_system/widgets/hardyos_metric_card.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';
import '../../../../shared/widgets/dashboard/hardyos_responsive_grid.dart';
import '../controllers/analytics_controller.dart';
import '../widgets/analytics_activity_card.dart';
import '../widgets/analytics_corporate_sector_card.dart';
import '../widgets/analytics_daily_trend_card.dart';
import '../widgets/analytics_events_by_type_card.dart';
import '../widgets/analytics_executive_sector_card.dart';

/// Dashboard Executivo Organizacional do Hardy Analytics.
class AnalyticsHomePage extends StatelessWidget {
  const AnalyticsHomePage({
    required this.controller,
    required this.onSectorSelected,
    super.key,
  });

  final AnalyticsController controller;
  final ValueChanged<String> onSectorSelected;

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

        final sectors = controller.corporateSectors;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: HardyOsSpacing.md,
            vertical: HardyOsSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              HardyOsSectionTitle(
                title: 'Dashboard Executivo',
                subtitle: controller.organizationName,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: HardyOsSpacing.xs),
              Text(
                'Visão consolidada dos indicadores organizacionais.',
                style: HardyOsTypography.body.copyWith(
                  color: HardyOsColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              HardyOsResponsiveGrid(
                desktopColumns: 4,
                tabletColumns: 2,
                children: [
                  HardyOsMetricCard(
                    title: 'Total de Indicadores',
                    value: '${controller.totalIndicators}',
                    icon: Icons.query_stats_outlined,
                    compact: true,
                  ),
                  HardyOsMetricCard(
                    title: 'Total de Setores',
                    value: '${controller.totalSectors}',
                    icon: Icons.account_tree_outlined,
                    compact: true,
                  ),
                  HardyOsMetricCard(
                    title: 'Indicadores Ativos',
                    value: '${controller.activeIndicatorsCount}',
                    icon: Icons.check_circle_outline,
                    compact: true,
                  ),
                  HardyOsMetricCard(
                    title: 'Total de Lançamentos',
                    value: '${controller.totalEntries}',
                    icon: Icons.post_add_outlined,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              const HardyOsSectionTitle(
                title: 'Inteligência Operacional',
                subtitle:
                    'Métricas de eventos persistidos da organização ativa.',
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: HardyOsSpacing.md),
              HardyOsResponsiveGrid(
                desktopColumns: 4,
                tabletColumns: 2,
                children: [
                  HardyOsMetricCard(
                    title: 'Total de Eventos',
                    value: '${controller.totalEvents}',
                    icon: Icons.event_available_outlined,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: HardyOsSpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final useSideBySide = constraints.maxWidth >= 720;

                  final eventsByType = AnalyticsEventsByTypeCard(
                    eventsByType: controller.eventsByType,
                  );
                  final dailyTrend = AnalyticsDailyTrendCard(
                    dailyActivity:
                        controller.metrics?.dailyActivityTrend ?? const [],
                  );

                  if (useSideBySide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: eventsByType),
                        const SizedBox(width: HardyOsSpacing.md),
                        Expanded(child: dailyTrend),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      eventsByType,
                      const SizedBox(height: HardyOsSpacing.md),
                      dailyTrend,
                    ],
                  );
                },
              ),
              const SizedBox(height: HardyOsSpacing.md),
              AnalyticsActivityCard(
                title: 'Atividade Recente',
                activities: controller.recentActivities,
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              const HardyOsSectionTitle(
                title: 'Indicadores por Setor',
                subtitle:
                    'Clique em um setor para visualizar seus indicadores.',
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: HardyOsSpacing.md),
              if (sectors.isEmpty)
                _ExecutiveSectorsEmptyState(
                  organizationName: controller.organizationName,
                  onOpenCorporateSectors: () =>
                      openCorporateSectorsModule(context),
                )
              else
                Column(
                  children: sectors
                      .map(
                        (sector) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: HardyOsSpacing.sm,
                          ),
                          child: AnalyticsExecutiveSectorCard(
                            sector: sector,
                            indicatorCount: controller
                                .indicatorCountForSector(sector.id),
                            onTap: () => onSectorSelected(sector.id),
                          ),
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

class _ExecutiveSectorsEmptyState extends StatelessWidget {
  const _ExecutiveSectorsEmptyState({
    required this.organizationName,
    required this.onOpenCorporateSectors,
  });

  final String organizationName;
  final VoidCallback onOpenCorporateSectors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: HardyOsSpacing.layout * 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(HardyOsSpacing.xxl),
          decoration: BoxDecoration(
            color: HardyOsColors.surfaceVariant,
            borderRadius: HardyOsRadius.borderMd,
            border: Border.all(color: HardyOsColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.account_tree_outlined,
                size: HardyOsSpacing.section,
                color: HardyOsColors.textDisabled,
              ),
              const SizedBox(height: HardyOsSpacing.lg),
              Text(
                'Nenhum setor corporativo encontrado.',
                style: HardyOsTypography.title.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: HardyOsSpacing.sm),
              Text(
                'Cadastre setores no módulo Setores Corporativos do Core '
                'para $organizationName.',
                style: HardyOsTypography.body.copyWith(
                  color: HardyOsColors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              HardyOsButton(
                label: 'Abrir Setores Corporativos',
                icon: Icons.open_in_new,
                onPressed: onOpenCorporateSectors,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
