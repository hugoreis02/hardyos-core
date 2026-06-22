import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_card.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';
import '../models/analytics_activity_item.dart';

/// Card de atividades recentes do Hardy Analytics.
class AnalyticsActivityCard extends StatelessWidget {
  const AnalyticsActivityCard({
    required this.activities,
    super.key,
    this.title = 'Atividades Recentes',
  });

  final String title;
  final List<AnalyticsActivityItem> activities;

  @override
  Widget build(BuildContext context) {
    return HardyOsCard(
      padding: const EdgeInsets.all(HardyOsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HardyOsSectionTitle(
            title: title,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: HardyOsSpacing.md),
          ...List.generate(activities.length, (index) {
            final activity = activities[index];
            final isLast = index == activities.length - 1;

            return Column(
              children: [
                _AnalyticsActivityItem(activity: activity),
                if (!isLast) ...[
                  const SizedBox(height: HardyOsSpacing.sm),
                  const Divider(color: HardyOsColors.divider, height: 1),
                  const SizedBox(height: HardyOsSpacing.sm),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _AnalyticsActivityItem extends StatefulWidget {
  const _AnalyticsActivityItem({required this.activity});

  final AnalyticsActivityItem activity;

  @override
  State<_AnalyticsActivityItem> createState() => _AnalyticsActivityItemState();
}

class _AnalyticsActivityItemState extends State<_AnalyticsActivityItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: HardyOsSpacing.xs,
          vertical: HardyOsSpacing.xs,
        ),
        decoration: BoxDecoration(
          color:
              _isHovered ? HardyOsColors.surfaceVariant : Colors.transparent,
          borderRadius: HardyOsRadius.borderSm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(HardyOsSpacing.xs),
              decoration: BoxDecoration(
                color: HardyOsColors.surfaceVariant,
                borderRadius: HardyOsRadius.borderXs,
                border: Border.all(
                  color: _isHovered
                      ? HardyOsColors.border
                      : HardyOsColors.divider,
                ),
              ),
              child: Icon(
                widget.activity.icon,
                size: HardyOsSpacing.lg,
                color: _isHovered
                    ? HardyOsColors.highlight
                    : HardyOsColors.textSecondary,
              ),
            ),
            const SizedBox(width: HardyOsSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.activity.title,
                    style: HardyOsTypography.body.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: HardyOsSpacing.xxs),
                  Text(
                    widget.activity.description,
                    style: HardyOsTypography.caption.copyWith(
                      color: HardyOsColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: HardyOsSpacing.sm),
            Text(
              widget.activity.time,
              style: HardyOsTypography.caption.copyWith(
                color: HardyOsColors.textDisabled,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
