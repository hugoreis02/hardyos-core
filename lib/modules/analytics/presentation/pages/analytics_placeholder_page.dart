import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_card.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';

/// Página placeholder para seções futuras do Hardy Analytics.
class AnalyticsPlaceholderPage extends StatelessWidget {
  const AnalyticsPlaceholderPage({
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.md,
        vertical: HardyOsSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HardyOsSectionTitle(
            title: title,
            subtitle: subtitle,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: HardyOsSpacing.xl),
          HardyOsCard(
            padding: const EdgeInsets.all(HardyOsSpacing.xxl),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: HardyOsSpacing.section,
                    color: HardyOsColors.textDisabled,
                  ),
                  const SizedBox(height: HardyOsSpacing.lg),
                  Text(
                    'Em breve',
                    style: HardyOsTypography.title.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: HardyOsSpacing.sm),
                  Text(
                    'Esta seção será disponibilizada em uma fase futura.',
                    style: HardyOsTypography.body.copyWith(
                      color: HardyOsColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
