import 'package:flutter/material.dart';

import '../../../core/design_system/colors/hardyos_colors.dart';
import '../../../core/design_system/radius/hardyos_radius.dart';
import '../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../core/design_system/typography/hardyos_typography.dart';
import '../../../core/design_system/widgets/hardyos_button.dart';

/// Estado vazio da listagem de setores corporativos.
class CorporateSectorsEmptyState extends StatelessWidget {
  const CorporateSectorsEmptyState({
    required this.organizationName,
    required this.onCreateFirst,
    super.key,
  });

  final String organizationName;
  final VoidCallback onCreateFirst;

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
                'Nenhum setor corporativo cadastrado.',
                style: HardyOsTypography.title.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: HardyOsSpacing.sm),
              Text(
                'Crie o primeiro setor corporativo para $organizationName.',
                style: HardyOsTypography.body.copyWith(
                  color: HardyOsColors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              HardyOsButton(
                label: 'Criar primeiro setor',
                icon: Icons.add,
                onPressed: onCreateFirst,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
