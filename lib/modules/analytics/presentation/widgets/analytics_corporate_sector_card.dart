import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/shadows/hardyos_shadows.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_card.dart';
import '../../../../core/modules/module_context.dart';
import '../../../../core/modules/module_registry.dart';
import '../../../../core/organization/models/corporate_sector.dart';
import '../../../../core/organization/models/corporate_sector_status.dart';

/// Card somente leitura de setor corporativo no Hardy Analytics.
class AnalyticsCorporateSectorCard extends StatelessWidget {
  const AnalyticsCorporateSectorCard({
    required this.sector,
    required this.indicatorCount,
    super.key,
  });

  final CorporateSector sector;
  final int indicatorCount;

  @override
  Widget build(BuildContext context) {
    final isActive = sector.status == CorporateSectorStatus.active;
    final statusLabel = isActive ? 'Ativo' : 'Inativo';
    final statusColor =
        isActive ? const Color(0xFF22C55E) : HardyOsColors.textDisabled;

    return HardyOsCard(
      padding: const EdgeInsets.all(HardyOsSpacing.lg),
      shadows: HardyOsShadows.sm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: HardyOsSpacing.xxxl,
                height: HardyOsSpacing.xxxl,
                decoration: BoxDecoration(
                  color: HardyOsColors.surfaceVariant,
                  borderRadius: HardyOsRadius.borderSm,
                  border: Border.all(color: HardyOsColors.border),
                ),
                child: const Icon(
                  Icons.account_tree_outlined,
                  color: HardyOsColors.highlight,
                ),
              ),
              const SizedBox(width: HardyOsSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sector.name,
                      style: HardyOsTypography.title.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: HardyOsSpacing.xxs),
                    Row(
                      children: [
                        Container(
                          width: HardyOsSpacing.xs,
                          height: HardyOsSpacing.xs,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: HardyOsSpacing.xxs),
                        Text(
                          statusLabel,
                          style: HardyOsTypography.caption.copyWith(
                            color: HardyOsColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: HardyOsSpacing.md),
          Text(
            '$indicatorCount indicador${indicatorCount == 1 ? '' : 'es'} vinculado${indicatorCount == 1 ? '' : 's'}',
            style: HardyOsTypography.body.copyWith(
              color: HardyOsColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Estado vazio da consulta de setores corporativos no Analytics.
class AnalyticsCorporateSectorsEmptyState extends StatelessWidget {
  const AnalyticsCorporateSectorsEmptyState({
    required this.organizationName,
    required this.onOpenCoreModule,
    super.key,
  });

  final String organizationName;
  final VoidCallback onOpenCoreModule;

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
                'Nenhum setor corporativo em $organizationName.',
                style: HardyOsTypography.title.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: HardyOsSpacing.sm),
              Text(
                'Os setores são gerenciados no módulo Setores Corporativos do Core.',
                style: HardyOsTypography.body.copyWith(
                  color: HardyOsColors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              FilledButton.icon(
                onPressed: onOpenCoreModule,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Abrir Setores Corporativos'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Navega para o módulo Setores Corporativos do Core.
void openCorporateSectorsModule(BuildContext context) {
  ModuleScope.read(context).selectModule(ModuleRegistry.setoresCorporativos.id);
}
