import 'package:flutter/material.dart';

import '../../core/auth/auth_context.dart';
import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/typography/hardyos_typography.dart';
import '../../core/design_system/widgets/hardyos_button.dart';
import 'login_page.dart';

/// Exibida quando o usuário autenticado não possui vínculo organizacional.
class NoOrganizationAccessPage extends StatelessWidget {
  const NoOrganizationAccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthScope.of(context),
      builder: (context, _) {
        final auth = AuthScope.of(context);
        final userName = auth.coreUser?.name ?? 'Usuário';

        return Scaffold(
          backgroundColor: HardyOsColors.background,
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: HardyOsSpacing.layout * 10,
              ),
              child: HardyOsAuthCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.domain_disabled_outlined,
                      size: HardyOsSpacing.layout * 2,
                      color: HardyOsColors.textDisabled,
                    ),
                    const SizedBox(height: HardyOsSpacing.lg),
                    Text(
                      'Acesso organizacional pendente',
                      style: HardyOsTypography.title.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: HardyOsSpacing.sm),
                    Text(
                      'Olá, $userName. Sua conta foi sincronizada ao Core HardyOS, '
                      'mas ainda não está vinculada a nenhuma organização.',
                      style: HardyOsTypography.body.copyWith(
                        color: HardyOsColors.textSecondary,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: HardyOsSpacing.xl),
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
        );
      },
    );
  }
}
