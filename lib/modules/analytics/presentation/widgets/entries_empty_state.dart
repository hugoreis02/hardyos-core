import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_button.dart';
import '../controllers/entries_controller.dart';

/// Estado vazio da listagem de lançamentos.
class EntriesEmptyState extends StatelessWidget {
  const EntriesEmptyState({
    required this.controller,
    required this.onCreate,
    super.key,
  });

  final EntriesController controller;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final hasActiveFilters = controller.filterSectorId != null ||
        controller.filterIndicatorId != null ||
        controller.filterPeriod != null;

    String title;
    String subtitle;
    bool showCreateButton;

    if (!controller.hasSectors) {
      title = 'Nenhum setor corporativo ativo.';
      subtitle =
          'Cadastre setores corporativos no Core antes de registrar lançamentos.';
      showCreateButton = false;
    } else if (!controller.hasIndicators) {
      title = 'Nenhum indicador cadastrado.';
      subtitle =
          'Cadastre indicadores vinculados a setores corporativos para registrar lançamentos.';
      showCreateButton = false;
    } else if (hasActiveFilters) {
      title = 'Nenhum lançamento encontrado.';
      subtitle =
          'Ajuste os filtros ou registre um novo lançamento para este indicador.';
      showCreateButton = true;
    } else {
      title = 'Nenhum lançamento registrado.';
      subtitle =
          'Registre o primeiro valor histórico de um indicador cadastrado.';
      showCreateButton = true;
    }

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
                Icons.post_add_outlined,
                size: HardyOsSpacing.section,
                color: HardyOsColors.textDisabled,
              ),
              const SizedBox(height: HardyOsSpacing.lg),
              Text(
                title,
                style: HardyOsTypography.title.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: HardyOsSpacing.sm),
              Text(
                subtitle,
                style: HardyOsTypography.body.copyWith(
                  color: HardyOsColors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              if (showCreateButton) ...[
                const SizedBox(height: HardyOsSpacing.xl),
                HardyOsButton(
                  label: 'Novo Lançamento',
                  icon: Icons.add,
                  onPressed: onCreate,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
