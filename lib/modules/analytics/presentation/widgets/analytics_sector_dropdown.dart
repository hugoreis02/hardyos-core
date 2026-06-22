import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/organization/models/corporate_sector.dart';
import '../../../../core/organization/models/corporate_sector_status.dart';
import '../state/analytics_catalog_state.dart';

/// Dropdown reativo de setores corporativos do Core.
class AnalyticsSectorDropdown extends StatelessWidget {
  const AnalyticsSectorDropdown({
    required this.catalog,
    required this.value,
    required this.onChanged,
    this.label = 'Setor Corporativo',
    this.includeAllOption = false,
    this.allOptionLabel = 'Todos',
    this.isRequired = false,
    this.forSelection = false,
    this.includeInactiveSectorId,
    this.validator,
    super.key,
  });

  final AnalyticsCatalogState catalog;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String label;
  final bool includeAllOption;
  final String allOptionLabel;
  final bool isRequired;
  final bool forSelection;
  final String? includeInactiveSectorId;
  final FormFieldValidator<String>? validator;

  List<CorporateSector> _resolveSectors() {
    if (forSelection) {
      final sectors = List<CorporateSector>.from(catalog.selectableSectors);
      if (includeInactiveSectorId != null &&
          !sectors.any((sector) => sector.id == includeInactiveSectorId)) {
        final inactive = catalog.corporateSectors
            .where((sector) => sector.id == includeInactiveSectorId);
        sectors.addAll(inactive);
      }
      return sectors;
    }
    return catalog.corporateSectors;
  }

  String _sectorLabel(CorporateSector sector) {
    if (sector.status == CorporateSectorStatus.inactive) {
      return '${sector.name} (Inativo)';
    }
    return sector.name;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: catalog,
      builder: (context, _) {
        final sectors = _resolveSectors();
        final sectorRevision = catalog.sectorRevision;
        final items = <DropdownMenuItem<String?>>[
          if (includeAllOption)
            DropdownMenuItem<String?>(
              value: null,
              child: Text(allOptionLabel),
            ),
          ...sectors.map(
            (sector) => DropdownMenuItem<String?>(
              value: sector.id,
              child: Text(_sectorLabel(sector)),
            ),
          ),
        ];

        final safeValue =
            value != null && sectors.any((sector) => sector.id == value)
                ? value
                : null;

        final fieldLabel = isRequired ? '$label *' : label;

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
                'sector-$sectorRevision-${catalog.sectorIdsSignature}-$safeValue',
              ),
              initialValue: safeValue,
              items: items,
              onChanged: sectors.isEmpty ? null : onChanged,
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
