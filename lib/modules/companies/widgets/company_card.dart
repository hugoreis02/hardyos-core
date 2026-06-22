import 'package:flutter/material.dart';

import '../../../core/design_system/colors/hardyos_colors.dart';
import '../../../core/design_system/radius/hardyos_radius.dart';
import '../../../core/design_system/shadows/hardyos_shadows.dart';
import '../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../core/design_system/typography/hardyos_typography.dart';
import '../../../core/design_system/widgets/hardyos_button.dart';
import '../../../core/design_system/widgets/hardyos_card.dart';
import '../../../core/organization/models/organization.dart';
import '../../../core/organization/models/organization_status.dart';
import '../../../core/organization/models/organization_type.dart';
import '../../../core/organization/organization_context.dart';

/// Card de organização exibido na listagem do HardyOS.
class OrganizationCard extends StatefulWidget {
  const OrganizationCard({
    required this.organization,
    required this.isSelected,
    required this.onSelect,
    required this.onEdit,
    super.key,
  });

  final Organization organization;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onEdit;

  @override
  State<OrganizationCard> createState() => _OrganizationCardState();
}

/// Alias de compatibilidade.
typedef CompanyCard = OrganizationCard;

class _OrganizationCardState extends State<OrganizationCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final org = widget.organization;
    final isOrgActive = org.status == OrganizationStatus.active;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: HardyOsCard(
        padding: const EdgeInsets.all(HardyOsSpacing.lg),
        shadows: _isHovered ? HardyOsShadows.md : HardyOsShadows.sm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: HardyOsSpacing.xxxl,
                  height: HardyOsSpacing.xxxl,
                  decoration: BoxDecoration(
                    color: HardyOsColors.surfaceVariant,
                    borderRadius: HardyOsRadius.borderSm,
                    border: Border.all(color: HardyOsColors.border),
                  ),
                  child: Icon(
                    org.type == OrganizationType.pf
                        ? Icons.person_outline
                        : Icons.business_outlined,
                    color: HardyOsColors.highlight,
                  ),
                ),
                const SizedBox(width: HardyOsSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        org.displayName,
                        style: HardyOsTypography.title.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (org.type == OrganizationType.pj &&
                          org.tradeName != null) ...[
                        const SizedBox(height: HardyOsSpacing.xxs),
                        Text(
                          org.name,
                          style: HardyOsTypography.body.copyWith(
                            color: HardyOsColors.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: HardyOsSpacing.xxs),
                      Text(
                        '${org.type.documentLabel}: ${org.document}',
                        style: HardyOsTypography.caption.copyWith(
                          color: HardyOsColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _TypeBadge(label: org.type.shortLabel),
                    const SizedBox(height: HardyOsSpacing.xxs),
                    _StatusBadge(
                      label: org.status.label,
                      isActive: isOrgActive,
                    ),
                    if (widget.isSelected) ...[
                      const SizedBox(height: HardyOsSpacing.xxs),
                      const _SelectedBadge(),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: HardyOsSpacing.md),
            _OrganizationCounters(organizationId: org.id),
            const SizedBox(height: HardyOsSpacing.md),
            Row(
              children: [
                Expanded(
                  child: HardyOsButton(
                    label: 'Editar',
                    icon: Icons.edit_outlined,
                    variant: HardyOsButtonVariant.secondary,
                    compact: true,
                    onPressed: widget.onEdit,
                  ),
                ),
                if (!widget.isSelected) ...[
                  const SizedBox(width: HardyOsSpacing.sm),
                  Expanded(
                    child: HardyOsButton(
                      label: 'Selecionar',
                      icon: Icons.check_circle_outline,
                      variant: HardyOsButtonVariant.secondary,
                      compact: true,
                      onPressed: widget.onSelect,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.sm,
        vertical: HardyOsSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: HardyOsColors.surfaceVariant,
        borderRadius: HardyOsRadius.borderSm,
        border: Border.all(color: HardyOsColors.border),
      ),
      child: Text(
        label,
        style: HardyOsTypography.caption.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.isActive,
  });

  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color =
        isActive ? const Color(0xFF22C55E) : HardyOsColors.textDisabled;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.sm,
        vertical: HardyOsSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: HardyOsRadius.borderSm,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: HardyOsTypography.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SelectedBadge extends StatelessWidget {
  const _SelectedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.sm,
        vertical: HardyOsSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: HardyOsColors.surfaceHighlight,
        borderRadius: HardyOsRadius.borderSm,
        border: Border.all(color: HardyOsColors.highlight),
      ),
      child: Text(
        'Selecionada',
        style: HardyOsTypography.caption.copyWith(
          color: HardyOsColors.highlight,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _OrganizationCounters extends StatelessWidget {
  const _OrganizationCounters({required this.organizationId});

  final String organizationId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: OrganizationScope.of(context),
      builder: (context, _) {
        final organizationContext = OrganizationScope.of(context);
        final sectorCount =
            organizationContext.sectorCountForOrganization(organizationId);
        final userCount =
            organizationContext.userCountForOrganization(organizationId);

        return Row(
          children: [
            _CounterChip(
              icon: Icons.account_tree_outlined,
              label: '$sectorCount Setores Corporativos',
            ),
            const SizedBox(width: HardyOsSpacing.sm),
            _CounterChip(
              icon: Icons.group_outlined,
              label: '$userCount Usuários',
            ),
          ],
        );
      },
    );
  }
}

class _CounterChip extends StatelessWidget {
  const _CounterChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: HardyOsSpacing.sm,
          vertical: HardyOsSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: HardyOsColors.surfaceVariant,
          borderRadius: HardyOsRadius.borderSm,
          border: Border.all(color: HardyOsColors.divider),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: HardyOsSpacing.md,
              color: HardyOsColors.textDisabled,
            ),
            const SizedBox(width: HardyOsSpacing.xxs),
            Expanded(
              child: Text(
                label,
                style: HardyOsTypography.caption.copyWith(
                  color: HardyOsColors.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
