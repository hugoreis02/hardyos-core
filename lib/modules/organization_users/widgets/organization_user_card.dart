import 'package:flutter/material.dart';

import '../../../core/design_system/colors/hardyos_colors.dart';
import '../../../core/design_system/radius/hardyos_radius.dart';
import '../../../core/design_system/shadows/hardyos_shadows.dart';
import '../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../core/design_system/typography/hardyos_typography.dart';
import '../../../core/design_system/widgets/hardyos_button.dart';
import '../../../core/design_system/widgets/hardyos_card.dart';
import '../../../core/organization/models/organization_user.dart';
import '../../../core/organization/models/organization_user_status.dart';

/// Card de usuário organizacional exibido na listagem do HardyOS.
class OrganizationUserCard extends StatefulWidget {
  const OrganizationUserCard({
    required this.user,
    required this.sectorName,
    required this.onEdit,
    required this.onToggleStatus,
    super.key,
  });

  final OrganizationUser user;
  final String sectorName;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;

  @override
  State<OrganizationUserCard> createState() => _OrganizationUserCardState();
}

class _OrganizationUserCardState extends State<OrganizationUserCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isActive = widget.user.status == OrganizationUserStatus.active;
    final statusColor =
        isActive ? const Color(0xFF22C55E) : HardyOsColors.textDisabled;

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
                  child: const Icon(
                    Icons.person_outline,
                    color: HardyOsColors.highlight,
                  ),
                ),
                const SizedBox(width: HardyOsSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user.name,
                        style: HardyOsTypography.title.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: HardyOsSpacing.xxs),
                      Text(
                        widget.user.email,
                        style: HardyOsTypography.body.copyWith(
                          color: HardyOsColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: HardyOsSpacing.xxs),
                      Text(
                        'Setor: ${widget.sectorName}',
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
                    _Badge(label: widget.user.role.label),
                    const SizedBox(height: HardyOsSpacing.xxs),
                    _Badge(
                      label: widget.user.status.label,
                      color: statusColor,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: HardyOsSpacing.lg),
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
                const SizedBox(width: HardyOsSpacing.sm),
                Expanded(
                  child: HardyOsButton(
                    label: isActive ? 'Inativar' : 'Ativar',
                    icon: isActive
                        ? Icons.pause_circle_outline
                        : Icons.play_circle_outline,
                    variant: HardyOsButtonVariant.secondary,
                    compact: true,
                    onPressed: widget.onToggleStatus,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    this.color,
  });

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final badgeColor = color ?? HardyOsColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.sm,
        vertical: HardyOsSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: HardyOsRadius.borderSm,
        border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: HardyOsTypography.caption.copyWith(
          color: badgeColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
