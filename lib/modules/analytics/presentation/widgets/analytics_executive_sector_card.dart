import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/shadows/hardyos_shadows.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_card.dart';
import '../../../../core/organization/models/corporate_sector_status.dart';
import '../../../../core/organization/models/corporate_sector.dart';

/// Card clicável de setor corporativo no Dashboard Executivo.
class AnalyticsExecutiveSectorCard extends StatefulWidget {
  const AnalyticsExecutiveSectorCard({
    required this.sector,
    required this.indicatorCount,
    required this.onTap,
    super.key,
  });

  final CorporateSector sector;
  final int indicatorCount;
  final VoidCallback onTap;

  @override
  State<AnalyticsExecutiveSectorCard> createState() =>
      _AnalyticsExecutiveSectorCardState();
}

class _AnalyticsExecutiveSectorCardState
    extends State<AnalyticsExecutiveSectorCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isActive = widget.sector.status == CorporateSectorStatus.active;
    final statusLabel = widget.sector.status.label;
    final statusColor =
        isActive ? const Color(0xFF22C55E) : HardyOsColors.textDisabled;
    final indicatorLabel = widget.indicatorCount == 1
        ? '1 indicador'
        : '${widget.indicatorCount} indicadores';

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: HardyOsCard(
        onTap: widget.onTap,
        padding: const EdgeInsets.all(HardyOsSpacing.lg),
        shadows: _isHovered ? HardyOsShadows.md : HardyOsShadows.sm,
        backgroundColor: _isHovered
            ? HardyOsColors.surfaceHighlight
            : HardyOsColors.surface,
        child: Row(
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
                  Row(
                    children: [
                      Container(
                        width: HardyOsSpacing.xs,
                        height: HardyOsSpacing.xs,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: HardyOsSpacing.xxs),
                      Text(
                        statusLabel,
                        style: HardyOsTypography.caption.copyWith(
                          color: HardyOsColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: HardyOsSpacing.sm),
                      Text(
                        indicatorLabel,
                        style: HardyOsTypography.caption.copyWith(
                          color: HardyOsColors.textDisabled,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: _isHovered
                  ? HardyOsColors.highlight
                  : HardyOsColors.textDisabled,
            ),
          ],
        ),
      ),
    );
  }
}
