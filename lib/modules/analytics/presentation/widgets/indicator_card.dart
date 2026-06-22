import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/shadows/hardyos_shadows.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_button.dart';
import '../../../../core/design_system/widgets/hardyos_card.dart';
import '../../domain/entities/analytics_indicator.dart';
import '../../domain/entities/indicator_unit.dart';

/// Card de indicador exibido na listagem do Hardy Analytics.
class IndicatorCard extends StatefulWidget {
  const IndicatorCard({
    required this.indicator,
    required this.sectorName,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final AnalyticsIndicator indicator;
  final String sectorName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<IndicatorCard> createState() => _IndicatorCardState();
}

class _IndicatorCardState extends State<IndicatorCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: HardyOsCard(
        padding: const EdgeInsets.all(HardyOsSpacing.lg),
        shadows: _isHovered ? HardyOsShadows.md : HardyOsShadows.sm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.indicator.name,
              style: HardyOsTypography.title.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (widget.indicator.description.isNotEmpty) ...[
              const SizedBox(height: HardyOsSpacing.xs),
              Text(
                widget.indicator.description,
                style: HardyOsTypography.body.copyWith(
                  color: HardyOsColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
            const SizedBox(height: HardyOsSpacing.md),
            _IndicatorMetaRow(
              label: 'Setor',
              value: widget.sectorName,
            ),
            const SizedBox(height: HardyOsSpacing.xs),
            _IndicatorMetaRow(
              label: 'Unidade',
              value: widget.indicator.unit.label,
            ),
            const SizedBox(height: HardyOsSpacing.lg),
            Row(
              children: [
                HardyOsButton(
                  label: 'Editar',
                  icon: Icons.edit_outlined,
                  variant: HardyOsButtonVariant.secondary,
                  compact: true,
                  onPressed: widget.onEdit,
                ),
                const SizedBox(width: HardyOsSpacing.sm),
                HardyOsButton(
                  label: 'Excluir',
                  icon: Icons.delete_outline,
                  variant: HardyOsButtonVariant.danger,
                  compact: true,
                  onPressed: widget.onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IndicatorMetaRow extends StatelessWidget {
  const _IndicatorMetaRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label:',
          style: HardyOsTypography.caption.copyWith(
            color: HardyOsColors.textSecondary,
          ),
        ),
        const SizedBox(width: HardyOsSpacing.xs),
        Text(
          value,
          style: HardyOsTypography.body.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
