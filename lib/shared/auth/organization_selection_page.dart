import 'package:flutter/material.dart';

import '../../core/auth/auth_context.dart';
import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/radius/hardyos_radius.dart';
import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/typography/hardyos_typography.dart';
import '../../core/design_system/widgets/hardyos_button.dart';
import '../../core/domain/entities/organization.dart';
import 'login_page.dart';

/// Permite selecionar a organização ativa quando o usuário possui múltiplas.
class OrganizationSelectionPage extends StatelessWidget {
  const OrganizationSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthScope.of(context),
      builder: (context, _) {
        final auth = AuthScope.of(context);
        final organizations = auth.availableOrganizations;

        return Scaffold(
          backgroundColor: HardyOsColors.background,
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(HardyOsSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: HardyOsSpacing.layout * 12,
                ),
                child: HardyOsAuthCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Selecione a organização',
                        style: HardyOsTypography.title.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: HardyOsSpacing.sm),
                      Text(
                        'Sua conta possui acesso a ${organizations.length} organizações. '
                        'Escolha qual deseja operar nesta sessão.',
                        style: HardyOsTypography.body.copyWith(
                          color: HardyOsColors.textSecondary,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: HardyOsSpacing.xl),
                      ...organizations.map(
                        (organization) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: HardyOsSpacing.sm,
                          ),
                          child: _OrganizationOptionCard(
                            organization: organization,
                            onSelect: () =>
                                auth.selectOrganization(organization.id),
                          ),
                        ),
                      ),
                      const SizedBox(height: HardyOsSpacing.md),
                      HardyOsButton(
                        label: 'Sair',
                        icon: Icons.logout,
                        variant: HardyOsButtonVariant.secondary,
                        isExpanded: true,
                        onPressed: () => auth.logout(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OrganizationOptionCard extends StatelessWidget {
  const _OrganizationOptionCard({
    required this.organization,
    required this.onSelect,
  });

  final Organization organization;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HardyOsColors.surfaceVariant,
      borderRadius: HardyOsRadius.borderSm,
      child: InkWell(
        onTap: onSelect,
        borderRadius: HardyOsRadius.borderSm,
        child: Container(
          padding: const EdgeInsets.all(HardyOsSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: HardyOsRadius.borderSm,
            border: Border.all(color: HardyOsColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.business_outlined,
                color: HardyOsColors.highlight,
              ),
              const SizedBox(width: HardyOsSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      organization.displayName,
                      style: HardyOsTypography.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      organization.name,
                      style: HardyOsTypography.caption.copyWith(
                        color: HardyOsColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: HardyOsColors.textDisabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
