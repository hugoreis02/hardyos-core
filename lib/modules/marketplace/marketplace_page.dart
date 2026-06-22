import 'package:flutter/material.dart';

import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/radius/hardyos_radius.dart';
import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/typography/hardyos_typography.dart';
import '../../core/design_system/widgets/hardyos_button.dart';
import '../../core/design_system/widgets/hardyos_card.dart';
import '../../core/modules/module_context.dart';
import '../../core/modules/module_registry.dart';

/// Página institucional do Marketplace HardyOS.
class MarketplacePage extends StatelessWidget {
  const MarketplacePage({super.key});

  static const List<String> _comingSoonApps = [
    'Hard CRM',
    'Hard Finance',
    'Hard RH',
    'Hard Support',
    'AgendaPsi',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.md,
        vertical: HardyOsSpacing.xl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: HardyOsSpacing.layout * 12),
          child: HardyOsCard(
            padding: const EdgeInsets.all(HardyOsSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  size: HardyOsSpacing.section,
                  color: HardyOsColors.highlight,
                ),
                const SizedBox(height: HardyOsSpacing.lg),
                Text(
                  'Marketplace HardyOS',
                  style: HardyOsTypography.title.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: HardyOsSpacing.sm),
                Text(
                  'Descubra novos aplicativos para expandir seu ecossistema.',
                  style: HardyOsTypography.body.copyWith(
                    color: HardyOsColors.textSecondary,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: HardyOsSpacing.xl),
                Container(
                  padding: const EdgeInsets.all(HardyOsSpacing.lg),
                  decoration: BoxDecoration(
                    color: HardyOsColors.surfaceVariant,
                    borderRadius: HardyOsRadius.borderSm,
                    border: Border.all(color: HardyOsColors.border),
                  ),
                  child: Text(
                    'Os aplicativos instalados aparecerão automaticamente '
                    'na seção Aplicativos.',
                    style: HardyOsTypography.body.copyWith(
                      color: HardyOsColors.textSecondary,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: HardyOsSpacing.xl),
                Text(
                  'Em breve',
                  style: HardyOsTypography.caption.copyWith(
                    color: HardyOsColors.textDisabled,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: HardyOsSpacing.md),
                ..._comingSoonApps.map(
                  (app) => Padding(
                    padding: const EdgeInsets.only(bottom: HardyOsSpacing.sm),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.apps_outlined,
                          size: HardyOsSpacing.lg,
                          color: HardyOsColors.textDisabled,
                        ),
                        const SizedBox(width: HardyOsSpacing.sm),
                        Text(
                          app,
                          style: HardyOsTypography.body.copyWith(
                            color: HardyOsColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: HardyOsSpacing.xl),
                HardyOsButton(
                  label: 'Voltar para Central Operacional',
                  icon: Icons.space_dashboard_outlined,
                  isExpanded: true,
                  onPressed: () => ModuleScope.read(context)
                      .selectModule(ModuleRegistry.central.id),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
