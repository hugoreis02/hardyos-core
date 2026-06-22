import 'package:flutter/material.dart';

import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/typography/hardyos_typography.dart';
import '../../core/design_system/widgets/hardyos_card.dart';
import '../../core/modules/module_registry.dart';

/// Fallback exibido quando um módulo ainda não possui página implementada.
class ModuleDevelopmentPlaceholder extends StatelessWidget {
  const ModuleDevelopmentPlaceholder({
    required this.moduleId,
    this.message = 'Aplicativo em desenvolvimento',
    super.key,
  });

  final String moduleId;
  final String message;

  @override
  Widget build(BuildContext context) {
    final module = ModuleRegistry.findById(moduleId);
    final moduleName = module?.name ?? moduleId;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(HardyOsSpacing.xl),
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: HardyOsSpacing.layout * 10),
          child: HardyOsCard(
            padding: const EdgeInsets.all(HardyOsSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  module?.icon ?? Icons.apps_outlined,
                  size: HardyOsSpacing.section,
                  color: HardyOsColors.textDisabled,
                ),
                const SizedBox(height: HardyOsSpacing.lg),
                Text(
                  moduleName,
                  style: HardyOsTypography.title.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: HardyOsSpacing.sm),
                Text(
                  message,
                  style: HardyOsTypography.body.copyWith(
                    color: HardyOsColors.textSecondary,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
