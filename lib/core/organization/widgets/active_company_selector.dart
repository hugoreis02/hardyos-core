import 'package:flutter/material.dart';

import '../../design_system/colors/hardyos_colors.dart';
import '../../design_system/radius/hardyos_radius.dart';
import '../../design_system/spacing/hardyos_spacing.dart';
import '../../design_system/typography/hardyos_typography.dart';
import '../company_context.dart';
import '../models/organization.dart';
import '../models/organization_type.dart';

/// Seletor de organização selecionada exibido na topbar do HardyOS.
class ActiveCompanySelector extends StatelessWidget {
  const ActiveCompanySelector({
    this.showLabel = true,
    super.key,
  });

  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CompanyScope.of(context),
      builder: (context, _) {
        final companyContext = CompanyScope.of(context);
        final organizations = companyContext.organizations;
        final selected = companyContext.selectedOrganization;

        if (organizations.isEmpty || selected == null) {
          return const SizedBox.shrink();
        }

        return PopupMenuButton<String>(
          onSelected: companyContext.setSelectedOrganization,
          offset: const Offset(0, HardyOsSpacing.xxxl),
          color: HardyOsColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: HardyOsRadius.borderSm,
            side: const BorderSide(color: HardyOsColors.border),
          ),
          itemBuilder: (context) => organizations
              .map(
                (organization) => PopupMenuItem<String>(
                  value: organization.id,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              organization.displayName,
                              style: HardyOsTypography.body.copyWith(
                                fontWeight:
                                    companyContext.isSelected(organization.id)
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${organization.type.shortLabel} · ${organization.document}',
                              style: HardyOsTypography.caption.copyWith(
                                color: HardyOsColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (companyContext.isSelected(organization.id))
                        const Icon(
                          Icons.check,
                          size: HardyOsSpacing.lg,
                          color: HardyOsColors.highlight,
                        ),
                    ],
                  ),
                ),
              )
              .toList(),
          child: _SelectedOrganizationButton(
            organization: selected,
            showLabel: showLabel,
          ),
        );
      },
    );
  }
}

class _SelectedOrganizationButton extends StatefulWidget {
  const _SelectedOrganizationButton({
    required this.organization,
    required this.showLabel,
  });

  final Organization organization;
  final bool showLabel;

  @override
  State<_SelectedOrganizationButton> createState() =>
      _SelectedOrganizationButtonState();
}

class _SelectedOrganizationButtonState
    extends State<_SelectedOrganizationButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: HardyOsSpacing.sm,
          vertical: HardyOsSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: _isHovered
              ? HardyOsColors.surfaceHighlight
              : HardyOsColors.surfaceVariant,
          borderRadius: HardyOsRadius.borderSm,
          border: Border.all(
            color: _isHovered ? HardyOsColors.border : HardyOsColors.divider,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.organization.type == OrganizationType.pf
                  ? Icons.person_outline
                  : Icons.business_outlined,
              size: HardyOsSpacing.lg,
              color: HardyOsColors.highlight,
            ),
            if (widget.showLabel) ...[
              const SizedBox(width: HardyOsSpacing.xs),
              Text(
                'Organização Selecionada:',
                style: HardyOsTypography.caption.copyWith(
                  color: HardyOsColors.textSecondary,
                ),
              ),
              const SizedBox(width: HardyOsSpacing.xxs),
            ],
            Flexible(
              child: Text(
                widget.organization.displayName,
                style: HardyOsTypography.caption.copyWith(
                  color: HardyOsColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: HardyOsSpacing.xxs),
            Icon(
              Icons.keyboard_arrow_down,
              size: HardyOsSpacing.lg,
              color: _isHovered
                  ? HardyOsColors.textPrimary
                  : HardyOsColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
