import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../models/analytics_nav_item.dart';

/// Navegação interna do aplicativo Hardy Analytics.
class AnalyticsInternalNav extends StatelessWidget {
  const AnalyticsInternalNav({
    required this.selectedItem,
    required this.onItemSelected,
    super.key,
  });

  final AnalyticsNavItem selectedItem;
  final ValueChanged<AnalyticsNavItem> onItemSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact =
            constraints.maxWidth < HardyOsSpacing.breakpointDesktop / 2;

        if (isCompact) {
          return _AnalyticsInternalNavCompact(
            selectedItem: selectedItem,
            onItemSelected: onItemSelected,
          );
        }

        return _AnalyticsInternalNavExpanded(
          selectedItem: selectedItem,
          onItemSelected: onItemSelected,
        );
      },
    );
  }
}

class _AnalyticsInternalNavExpanded extends StatelessWidget {
  const _AnalyticsInternalNavExpanded({
    required this.selectedItem,
    required this.onItemSelected,
  });

  final AnalyticsNavItem selectedItem;
  final ValueChanged<AnalyticsNavItem> onItemSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: HardyOsSpacing.layout * 4,
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.md,
        vertical: HardyOsSpacing.lg,
      ),
      decoration: const BoxDecoration(
        color: HardyOsColors.surface,
        border: Border(
          right: BorderSide(color: HardyOsColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Hardy Analytics',
            style: HardyOsTypography.caption.copyWith(
              color: HardyOsColors.textDisabled,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: HardyOsSpacing.md),
          for (final group in AnalyticsNavItem.orderedGroups) ...[
            Text(
              group.label.toUpperCase(),
              style: HardyOsTypography.caption.copyWith(
                color: HardyOsColors.textDisabled,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: HardyOsSpacing.xs),
            for (final item in AnalyticsNavItem.itemsForGroup(group)) ...[
              _AnalyticsNavTile(
                item: item,
                isSelected: item == selectedItem,
                onTap: () => onItemSelected(item),
              ),
              const SizedBox(height: HardyOsSpacing.xxs),
            ],
            const SizedBox(height: HardyOsSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _AnalyticsInternalNavCompact extends StatelessWidget {
  const _AnalyticsInternalNavCompact({
    required this.selectedItem,
    required this.onItemSelected,
  });

  final AnalyticsNavItem selectedItem;
  final ValueChanged<AnalyticsNavItem> onItemSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.md,
        vertical: HardyOsSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: HardyOsColors.surface,
        border: Border(
          bottom: BorderSide(color: HardyOsColors.border),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final group in AnalyticsNavItem.orderedGroups)
              for (final item in AnalyticsNavItem.itemsForGroup(group)) ...[
                _AnalyticsNavChip(
                  item: item,
                  isSelected: item == selectedItem,
                  onTap: () => onItemSelected(item),
                ),
                const SizedBox(width: HardyOsSpacing.xs),
              ],
          ],
        ),
      ),
    );
  }
}

class _AnalyticsNavTile extends StatefulWidget {
  const _AnalyticsNavTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final AnalyticsNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_AnalyticsNavTile> createState() => _AnalyticsNavTileState();
}

class _AnalyticsNavTileState extends State<_AnalyticsNavTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isActive = widget.isSelected || _isHovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: HardyOsRadius.borderSm,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: HardyOsSpacing.sm,
              vertical: HardyOsSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: widget.isSelected
                  ? HardyOsColors.surfaceHighlight
                  : _isHovered
                      ? HardyOsColors.surfaceVariant
                      : Colors.transparent,
              borderRadius: HardyOsRadius.borderSm,
              border: Border.all(
                color: widget.isSelected
                    ? HardyOsColors.highlight
                    : _isHovered
                        ? HardyOsColors.border
                        : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  widget.item.icon,
                  size: HardyOsSpacing.lg,
                  color: isActive
                      ? HardyOsColors.highlight
                      : HardyOsColors.textSecondary,
                ),
                const SizedBox(width: HardyOsSpacing.sm),
                Expanded(
                  child: Text(
                    widget.item.label,
                    style: HardyOsTypography.body.copyWith(
                      color: HardyOsColors.textPrimary,
                      fontWeight:
                          widget.isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnalyticsNavChip extends StatelessWidget {
  const _AnalyticsNavChip({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final AnalyticsNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: HardyOsRadius.borderSm,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: HardyOsSpacing.md,
            vertical: HardyOsSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? HardyOsColors.surfaceHighlight
                : HardyOsColors.surfaceVariant,
            borderRadius: HardyOsRadius.borderSm,
            border: Border.all(
              color: isSelected
                  ? HardyOsColors.highlight
                  : HardyOsColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                item.icon,
                size: HardyOsSpacing.md,
                color: isSelected
                    ? HardyOsColors.highlight
                    : HardyOsColors.textSecondary,
              ),
              const SizedBox(width: HardyOsSpacing.xs),
              Text(
                item.label,
                style: HardyOsTypography.caption.copyWith(
                  color: HardyOsColors.textPrimary,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
