import 'package:flutter/material.dart';

import '../../../core/design_system/colors/hardyos_colors.dart';
import '../../../core/design_system/radius/hardyos_radius.dart';
import '../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../core/design_system/typography/hardyos_typography.dart';
import '../../../core/design_system/widgets/hardyos_button.dart';

/// Estado vazio da listagem de usuários organizacionais.
class OrganizationUsersEmptyState extends StatelessWidget {
  const OrganizationUsersEmptyState({
    required this.organizationName,
    required this.hasSectors,
    required this.onCreateFirst,
    super.key,
  });

  final String organizationName;
  final bool hasSectors;
  final VoidCallback onCreateFirst;

  @override
  Widget build(BuildContext context) {
    final title = hasSectors
        ? 'Nenhum usuário cadastrado.'
        : 'Cadastre setores corporativos primeiro.';
    final subtitle = hasSectors
        ? 'Crie o primeiro usuário organizacional para $organizationName.'
        : 'Usuários devem ser vinculados a um setor corporativo da organização.';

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
                Icons.group_outlined,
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
              if (hasSectors) ...[
                const SizedBox(height: HardyOsSpacing.xl),
                HardyOsButton(
                  label: 'Criar primeiro usuário',
                  icon: Icons.add,
                  onPressed: onCreateFirst,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
