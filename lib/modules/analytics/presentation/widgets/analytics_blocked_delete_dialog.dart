import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_button.dart';
import '../../domain/results/analytics_delete_result.dart';

/// Diálogo exibido quando a exclusão é bloqueada por dependências.
class AnalyticsBlockedDeleteDialog extends StatelessWidget {
  const AnalyticsBlockedDeleteDialog({
    required this.title,
    required this.message,
    super.key,
  });

  factory AnalyticsBlockedDeleteDialog.fromResult(
    AnalyticsDeleteResult result,
  ) {
    return AnalyticsBlockedDeleteDialog(
      title: result.blockTitle,
      message: result.blockMessage,
    );
  }

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: HardyOsColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: HardyOsRadius.borderMd,
        side: const BorderSide(color: HardyOsColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: HardyOsSpacing.layout * 8),
        child: Padding(
          padding: const EdgeInsets.all(HardyOsSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.block_outlined,
                    color: HardyOsColors.warning,
                    size: HardyOsSpacing.xl,
                  ),
                  const SizedBox(width: HardyOsSpacing.sm),
                  Expanded(
                    child: Text(
                      title,
                      style: HardyOsTypography.title.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HardyOsSpacing.sm),
              Text(
                message,
                style: HardyOsTypography.body.copyWith(
                  color: HardyOsColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              HardyOsButton(
                label: 'Entendi',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
