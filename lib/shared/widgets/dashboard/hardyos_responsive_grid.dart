import 'package:flutter/material.dart';

import '../../../core/design_system/spacing/hardyos_spacing.dart';

/// Grid responsivo do HardyOS.
///
/// Desktop: [desktopColumns] colunas.
/// Tablet: [tabletColumns] colunas.
/// Mobile: 1 coluna.
class HardyOsResponsiveGrid extends StatelessWidget {
  const HardyOsResponsiveGrid({
    required this.children,
    super.key,
    this.desktopColumns = 4,
    this.tabletColumns = 2,
    this.spacing = HardyOsSpacing.md,
  });

  final List<Widget> children;
  final int desktopColumns;
  final int tabletColumns;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _resolveColumns(constraints.maxWidth);

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: children.map((child) {
            final itemWidth = _itemWidth(
              maxWidth: constraints.maxWidth,
              columns: columns,
              spacing: spacing,
            );

            return SizedBox(
              width: itemWidth,
              child: child,
            );
          }).toList(),
        );
      },
    );
  }

  int _resolveColumns(double width) {
    if (width >= HardyOsSpacing.breakpointDesktop) return desktopColumns;
    if (width >= HardyOsSpacing.breakpointDesktop / 2) return tabletColumns;
    return 1;
  }

  double _itemWidth({
    required double maxWidth,
    required int columns,
    required double spacing,
  }) {
    if (columns <= 1) return maxWidth;
    final totalSpacing = spacing * (columns - 1);
    return (maxWidth - totalSpacing) / columns;
  }
}
