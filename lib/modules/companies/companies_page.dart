import 'package:flutter/material.dart';

import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/widgets/hardyos_button.dart';
import '../../core/design_system/widgets/hardyos_section_title.dart';
import '../../core/organization/company_context.dart';
import '../../core/organization/models/organization.dart';
import '../../core/organization/organization_context.dart';
import '../../shared/widgets/dashboard/hardyos_responsive_grid.dart';
import '../../core/organization/widgets/active_company_selector.dart';
import 'widgets/company_card.dart';
import 'widgets/company_form_dialog.dart';

/// Página de gerenciamento de organizações do HardyOS.
class CompaniesPage extends StatelessWidget {
  const CompaniesPage({super.key});

  Future<void> _openCreateDialog(BuildContext context) async {
    final result = await showDialog<OrganizationFormResult>(
      context: context,
      builder: (_) => const OrganizationFormDialog(),
    );

    if (result == null || !context.mounted) return;

    CompanyScope.read(context).addOrganization(
      type: result.type,
      document: result.document,
      name: result.name,
      tradeName: result.tradeName,
      status: result.status,
    );
  }

  Future<void> _openEditDialog(
    BuildContext context,
    Organization organization,
  ) async {
    final result = await showDialog<OrganizationFormResult>(
      context: context,
      builder: (_) => OrganizationFormDialog(organization: organization),
    );

    if (result == null || !context.mounted) return;

    CompanyScope.read(context).updateOrganization(
      organization.copyWith(
        document: result.document,
        name: result.name,
        tradeName: result.tradeName,
        status: result.status,
        clearTradeName: result.tradeName == null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        CompanyScope.of(context),
        OrganizationScope.of(context),
      ]),
      builder: (context, _) {
        final companyContext = CompanyScope.of(context);
        final organizations = companyContext.organizations;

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
                        const HardyOsSectionTitle(
                          title: 'Organizações',
                          subtitle:
                              'Gerencie Pessoas Físicas e Jurídicas do HardyOS.',
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: HardyOsSpacing.md),
                        const ActiveCompanySelector(),
                        const SizedBox(height: HardyOsSpacing.md),
                        HardyOsButton(
                          label: 'Nova Organização',
                          icon: Icons.add,
                          isExpanded: true,
                          onPressed: () => _openCreateDialog(context),
                        ),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: HardyOsSectionTitle(
                          title: 'Organizações',
                          subtitle:
                              'Gerencie Pessoas Físicas e Jurídicas do HardyOS.',
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const ActiveCompanySelector(),
                      const SizedBox(width: HardyOsSpacing.md),
                      HardyOsButton(
                        label: 'Nova Organização',
                        icon: Icons.add,
                        onPressed: () => _openCreateDialog(context),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              HardyOsResponsiveGrid(
                desktopColumns: 2,
                tabletColumns: 1,
                children: organizations
                    .map(
                      (organization) => OrganizationCard(
                        organization: organization,
                        isSelected:
                            companyContext.isSelected(organization.id),
                        onSelect: () => companyContext
                            .setSelectedOrganization(organization.id),
                        onEdit: () => _openEditDialog(context, organization),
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
