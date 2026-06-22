import 'package:flutter/material.dart';

import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/widgets/hardyos_button.dart';
import '../../core/design_system/widgets/hardyos_section_title.dart';
import '../../core/organization/models/organization_user.dart';
import '../../core/organization/models/organization_user_status.dart';
import '../../core/organization/organization_context.dart';
import '../../shared/widgets/dashboard/hardyos_responsive_grid.dart';
import '../../core/organization/widgets/active_company_selector.dart';
import 'widgets/organization_user_card.dart';
import 'widgets/organization_user_form_dialog.dart';
import 'widgets/organization_users_empty_state.dart';

/// Página de gerenciamento de usuários organizacionais do HardyOS.
class OrganizationUsersPage extends StatelessWidget {
  const OrganizationUsersPage({super.key});

  Future<void> _openCreateDialog(
    BuildContext context,
    String organizationId,
  ) async {
    final organizationContext = OrganizationScope.read(context);
    final sectors = organizationContext.sectorsForOrganization(organizationId);

    final result = await showDialog<OrganizationUserFormResult>(
      context: context,
      builder: (_) => OrganizationUserFormDialog(sectors: sectors),
    );

    if (result == null || !context.mounted) return;

    organizationContext.addOrganizationUser(
      organizationId: organizationId,
      corporateSectorId: result.corporateSectorId,
      name: result.name,
      email: result.email,
      role: result.role,
      status: result.status,
    );
  }

  Future<void> _openEditDialog(
    BuildContext context,
    OrganizationUser user,
  ) async {
    final organizationContext = OrganizationScope.read(context);
    final sectors =
        organizationContext.sectorsForOrganization(user.organizationId);

    final result = await showDialog<OrganizationUserFormResult>(
      context: context,
      builder: (_) => OrganizationUserFormDialog(
        sectors: sectors,
        user: user,
      ),
    );

    if (result == null || !context.mounted) return;

    organizationContext.updateOrganizationUser(
      user.copyWith(
        name: result.name,
        email: result.email,
        corporateSectorId: result.corporateSectorId,
        role: result.role,
        status: result.status,
      ),
    );
  }

  void _toggleStatus(BuildContext context, OrganizationUser user) {
    final newStatus = user.status == OrganizationUserStatus.active
        ? OrganizationUserStatus.inactive
        : OrganizationUserStatus.active;

    OrganizationScope.read(context).setOrganizationUserStatus(
      user.id,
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
              'Selecione uma organização para gerenciar usuários.',
              style: TextStyle(color: HardyOsColors.textSecondary),
            ),
          );
        }

        final users = organizationContext.organizationUsers;
        final sectors = organizationContext.corporateSectors;
        final hasSectors = sectors.isNotEmpty;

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
                          title: 'Usuários',
                          subtitle:
                              'Usuários organizacionais de ${selected.displayName}.',
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: HardyOsSpacing.md),
                        const ActiveCompanySelector(),
                        const SizedBox(height: HardyOsSpacing.md),
                        HardyOsButton(
                          label: 'Novo Usuário',
                          icon: Icons.add,
                          isExpanded: true,
                          onPressed: hasSectors
                              ? () => _openCreateDialog(context, selected.id)
                              : null,
                        ),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: HardyOsSectionTitle(
                          title: 'Usuários',
                          subtitle:
                              'Usuários organizacionais de ${selected.displayName}.',
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const ActiveCompanySelector(),
                      const SizedBox(width: HardyOsSpacing.md),
                      HardyOsButton(
                        label: 'Novo Usuário',
                        icon: Icons.add,
                        onPressed: hasSectors
                            ? () => _openCreateDialog(context, selected.id)
                            : null,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              if (users.isEmpty)
                OrganizationUsersEmptyState(
                  organizationName: selected.displayName,
                  hasSectors: hasSectors,
                  onCreateFirst: () =>
                      _openCreateDialog(context, selected.id),
                )
              else
                HardyOsResponsiveGrid(
                  desktopColumns: 2,
                  tabletColumns: 1,
                  children: users
                      .map(
                        (user) => OrganizationUserCard(
                          user: user,
                          sectorName: organizationContext
                                  .sectorNameForUser(user) ??
                              'Setor não encontrado',
                          onEdit: () => _openEditDialog(context, user),
                          onToggleStatus: () =>
                              _toggleStatus(context, user),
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
