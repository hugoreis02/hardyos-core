import 'package:flutter/material.dart';

import '../../../core/design_system/colors/hardyos_colors.dart';
import '../../../core/design_system/radius/hardyos_radius.dart';
import '../../../core/design_system/shadows/hardyos_shadows.dart';
import '../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../core/design_system/typography/hardyos_typography.dart';
import '../../../core/design_system/widgets/hardyos_card.dart';
import '../../../core/modules/module_model.dart';
import '../../../core/modules/widgets/module_status_indicator.dart';

/// Card de módulo do ecossistema HardyOS.
class HardyOsModuleCard extends StatelessWidget {
  const HardyOsModuleCard({
    required this.module,
    super.key,
    this.isActive = false,
    this.onTap,
  });

  final ModuleModel module;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return HardyOsCard(
      onTap: onTap,
      shadows: isActive ? HardyOsShadows.md : HardyOsShadows.sm,
      backgroundColor:
          isActive ? HardyOsColors.surfaceHighlight : HardyOsColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(HardyOsSpacing.sm),
                decoration: BoxDecoration(
                  color: HardyOsColors.surfaceVariant,
                  borderRadius: HardyOsRadius.borderSm,
                  border: Border.all(
                    color: isActive
                        ? HardyOsColors.highlight
                        : HardyOsColors.divider,
                  ),
                ),
                child: Icon(
                  module.icon,
                  size: HardyOsSpacing.xl,
                  color: isActive
                      ? HardyOsColors.highlight
                      : HardyOsColors.textSecondary,
                ),
              ),
              const Spacer(),
              ModuleStatusIndicator(status: module.status),
            ],
          ),
          const SizedBox(height: HardyOsSpacing.md),
          Text(
            module.name,
            style: HardyOsTypography.title.copyWith(
              color: HardyOsColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: HardyOsSpacing.xxs),
          Text(
            module.description,
            style: HardyOsTypography.body.copyWith(
              color: HardyOsColors.textSecondary,
              height: 1.5,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
