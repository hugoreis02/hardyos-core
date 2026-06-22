import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_card.dart';
import '../../../../core/design_system/widgets/hardyos_metric_card.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';
import '../../domain/entities/analytics_indicator_execution_result.dart';
import '../../domain/entities/analytics_visualization_type.dart';
import '../controllers/analytics_indicator_controller.dart';
import '../utils/analytics_event_presenter.dart';
import 'analytics_daily_trend_card.dart';

/// Renderiza um indicador dinâmico conforme [visualization_type].
class DynamicIndicatorVisualization extends StatelessWidget {
  const DynamicIndicatorVisualization({
    required this.viewModel,
    super.key,
  });

  final DynamicIndicatorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return const HardyOsCard(
        padding: EdgeInsets.all(HardyOsSpacing.xl),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: HardyOsColors.highlight,
            ),
          ),
        ),
      );
    }

    if (viewModel.errorMessage != null) {
      return HardyOsCard(
        padding: const EdgeInsets.all(HardyOsSpacing.lg),
        child: Text(
          'Erro ao executar indicador.',
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textSecondary,
          ),
        ),
      );
    }

    return switch (viewModel.definition.visualizationType) {
      AnalyticsVisualizationType.number => _NumberVisualization(
          title: viewModel.definition.name,
          result: viewModel.result,
        ),
      AnalyticsVisualizationType.pie => _GroupedVisualization(
          title: viewModel.definition.name,
          result: viewModel.result,
          chartType: _GroupedChartType.pie,
        ),
      AnalyticsVisualizationType.bar => _GroupedVisualization(
          title: viewModel.definition.name,
          result: viewModel.result,
          chartType: _GroupedChartType.bar,
        ),
      AnalyticsVisualizationType.line => AnalyticsDailyTrendCard(
          dailyActivity: viewModel.result.series,
          daysLabel: viewModel.definition.name,
        ),
    };
  }
}

class _NumberVisualization extends StatelessWidget {
  const _NumberVisualization({
    required this.title,
    required this.result,
  });

  final String title;
  final AnalyticsIndicatorExecutionResult result;

  @override
  Widget build(BuildContext context) {
    final formatted = _formatValue(result.value);

    return HardyOsMetricCard(
      title: title,
      value: formatted,
      icon: Icons.insights_outlined,
      compact: true,
    );
  }

  String _formatValue(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }
}

enum _GroupedChartType { pie, bar }

class _GroupedVisualization extends StatelessWidget {
  const _GroupedVisualization({
    required this.title,
    required this.result,
    required this.chartType,
  });

  final String title;
  final AnalyticsIndicatorExecutionResult result;
  final _GroupedChartType chartType;

  @override
  Widget build(BuildContext context) {
    final entries = result.groupedValues.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (entries.isEmpty) {
      return HardyOsCard(
        padding: const EdgeInsets.all(HardyOsSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HardyOsSectionTitle(title: title, padding: EdgeInsets.zero),
            const SizedBox(height: HardyOsSpacing.sm),
            Text(
              _formatValue(result.value),
              style: HardyOsTypography.title.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    final maxValue = entries.fold<double>(
      0,
      (max, entry) => entry.value > max ? entry.value : max,
    );

    return HardyOsCard(
      padding: const EdgeInsets.all(HardyOsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HardyOsSectionTitle(title: title, padding: EdgeInsets.zero),
          const SizedBox(height: HardyOsSpacing.md),
          if (chartType == _GroupedChartType.pie) ...[
            SizedBox(
              height: 16,
              child: Row(
                children: entries.map((entry) {
                  final fraction = maxValue == 0 ? 0.0 : entry.value / maxValue;
                  return Expanded(
                    flex: (fraction * 1000).round().clamp(1, 1000),
                    child: Container(
                      margin: const EdgeInsets.only(right: 2),
                      decoration: BoxDecoration(
                        color: _colorForKey(entry.key),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: HardyOsSpacing.md),
          ],
          ...entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: HardyOsSpacing.sm),
              child: Row(
                children: [
                  if (chartType == _GroupedChartType.pie)
                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(right: HardyOsSpacing.sm),
                      decoration: BoxDecoration(
                        color: _colorForKey(entry.key),
                        shape: BoxShape.circle,
                      ),
                    ),
                  Expanded(
                    child: Text(
                      AnalyticsEventPresenter.labelForType(entry.key),
                      style: HardyOsTypography.body,
                    ),
                  ),
                  if (chartType == _GroupedChartType.bar)
                    Expanded(
                      flex: 2,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = maxValue == 0
                              ? 0.0
                              : (entry.value / maxValue) * constraints.maxWidth;
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              height: 10,
                              width: width,
                              decoration: BoxDecoration(
                                color: HardyOsColors.highlight,
                                borderRadius: HardyOsRadius.borderXs,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(width: HardyOsSpacing.sm),
                  Text(
                    _formatValue(entry.value),
                    style: HardyOsTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatValue(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  Color _colorForKey(String key) {
    final hash = key.hashCode.abs();
    final colors = [
      HardyOsColors.highlight,
      HardyOsColors.textSecondary,
      HardyOsColors.textDisabled,
    ];
    return colors[hash % colors.length];
  }
}
