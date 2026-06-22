import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../state/analytics_catalog_state.dart';

/// Dropdown reativo de indicadores filtrados por setor.
class AnalyticsIndicatorDropdown extends StatelessWidget {
  const AnalyticsIndicatorDropdown({
    required this.catalog,
    required this.sectorId,
    required this.value,
    required this.onChanged,
    this.label = 'Indicador',
    this.isRequired = false,
    this.validator,
    super.key,
  });

  final AnalyticsCatalogState catalog;
  final String? sectorId;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String label;
  final bool isRequired;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: catalog,
      builder: (context, _) {
        final indicators = catalog.indicatorsForSector(sectorId);
        final items = indicators
            .map(
              (indicator) => DropdownMenuItem<String?>(
                value: indicator.id,
                child: Text(indicator.name),
              ),
            )
            .toList();

        final safeValue = value != null &&
                indicators.any((indicator) => indicator.id == value)
            ? value
            : null;

        final fieldLabel = isRequired ? '$label *' : label;
        final indicatorSignature =
            indicators.map((indicator) => indicator.id).join(',');

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fieldLabel,
              style: HardyOsTypography.caption.copyWith(
                color: HardyOsColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: HardyOsSpacing.xs),
            DropdownButtonFormField<String?>(
              key: ValueKey(
                'indicator-$sectorId-${catalog.revision}-$indicatorSignature-$safeValue',
              ),
              initialValue: safeValue,
              items: items,
              onChanged: indicators.isEmpty ? null : onChanged,
              validator: validator,
              dropdownColor: HardyOsColors.surfaceVariant,
              decoration: InputDecoration(
                filled: true,
                fillColor: HardyOsColors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: HardyOsRadius.borderSm,
                  borderSide: const BorderSide(color: HardyOsColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: HardyOsRadius.borderSm,
                  borderSide: const BorderSide(color: HardyOsColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: HardyOsRadius.borderSm,
                  borderSide: const BorderSide(color: HardyOsColors.highlight),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: HardyOsSpacing.md,
                  vertical: HardyOsSpacing.sm,
                ),
              ),
              style: HardyOsTypography.body.copyWith(
                color: HardyOsColors.textPrimary,
              ),
            ),
          ],
        );
      },
    );
  }
}
