import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../models/analytics_nav_item.dart';
import '../state/analytics_catalog_state.dart';
import '../widgets/analytics_internal_nav.dart';
import '../widgets/analytics_organization_banner.dart';

/// Layout interno do Hardy Analytics com navegação lateral.
class AnalyticsModuleLayout extends StatelessWidget {
  const AnalyticsModuleLayout({
    required this.selectedItem,
    required this.onItemSelected,
    required this.catalog,
    required this.child,
    super.key,
  });

  final AnalyticsNavItem selectedItem;
  final ValueChanged<AnalyticsNavItem> onItemSelected;
  final AnalyticsCatalogState catalog;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact =
            constraints.maxWidth < HardyOsSpacing.breakpointDesktop / 2;

        final content = Column(
          children: [
            AnalyticsOrganizationBanner(catalog: catalog),
            Expanded(
              child: ColoredBox(
                color: HardyOsColors.background,
                child: child,
              ),
            ),
          ],
        );

        if (isCompact) {
          return Column(
            children: [
              AnalyticsInternalNav(
                selectedItem: selectedItem,
                onItemSelected: onItemSelected,
              ),
              Expanded(child: content),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnalyticsInternalNav(
              selectedItem: selectedItem,
              onItemSelected: onItemSelected,
            ),
            Expanded(child: content),
          ],
        );
      },
    );
  }
}
