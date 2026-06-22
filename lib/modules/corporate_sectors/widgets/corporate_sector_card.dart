import 'package:flutter/material.dart';

import '../../../core/design_system/colors/hardyos_colors.dart';
import '../../../core/design_system/radius/hardyos_radius.dart';
import '../../../core/design_system/shadows/hardyos_shadows.dart';
import '../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../core/design_system/typography/hardyos_typography.dart';
import '../../../core/design_system/widgets/hardyos_button.dart';
import '../../../core/design_system/widgets/hardyos_card.dart';
import '../../../core/organization/models/corporate_sector.dart';
import '../../../core/organization/models/corporate_sector_status.dart';

/// Card de setor corporativo exibido na listagem do HardyOS.
class CorporateSectorCard extends StatefulWidget {
  const CorporateSectorCard({
    required this.sector,
    required this.onEdit,
    required this.onToggleStatus,
    super.key,
  });

  final CorporateSector sector;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;

  @override
  State<CorporateSectorCard> createState() => _CorporateSectorCardState();
}

class _CorporateSectorCardState extends State<CorporateSectorCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isActive = widget.sector.status == CorporateSectorStatus.active;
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
                    Icons.account_tree_outlined,
                    color: HardyOsColors.highlight,
                  ),
                ),
                const SizedBox(width: HardyOsSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.sector.name,
                        style: HardyOsTypography.title.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: HardyOsSpacing.xxs),
                      Text(
                        'Criado em ${_formatDate(widget.sector.createdAt)}',
                        style: HardyOsTypography.caption.copyWith(
                          color: HardyOsColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(
                  label: widget.sector.status.label,
                  color: statusColor,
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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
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
