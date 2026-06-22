import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/organization/organization_context.dart';
import '../state/analytics_catalog_state.dart';

/// Banner discreto com o contexto organizacional do Hardy Analytics.
class AnalyticsOrganizationBanner extends StatelessWidget {
  const AnalyticsOrganizationBanner({
    required this.catalog,
    super.key,
  });

  final AnalyticsCatalogState catalog;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        catalog,
        OrganizationScope.of(context),
      ]),
      builder: (context, _) {
        final organizationName =
            catalog.selectedOrganizationName ?? 'Nenhuma organização selecionada';
        final sectorCount = catalog.corporateSectors.length;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: HardyOsSpacing.md,
            vertical: HardyOsSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: HardyOsColors.surfaceVariant,
            border: Border(
              bottom: BorderSide(color: HardyOsColors.border.withValues(alpha: 0.6)),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.business_outlined,
                size: HardyOsSpacing.lg,
                color: HardyOsColors.textDisabled,
              ),
              const SizedBox(width: HardyOsSpacing.sm),
              Expanded(
                child: Wrap(
                  spacing: HardyOsSpacing.lg,
                  runSpacing: HardyOsSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _BannerItem(
                      label: 'Organização',
                      value: organizationName,
                    ),
                    _BannerItem(
                      label: 'Setor(es)',
                      value: '$sectorCount',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BannerItem extends StatelessWidget {
  const _BannerItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label:',
          style: HardyOsTypography.caption.copyWith(
            color: HardyOsColors.textDisabled,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: HardyOsSpacing.xxs),
        Text(
          value,
          style: HardyOsTypography.caption.copyWith(
            color: HardyOsColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
