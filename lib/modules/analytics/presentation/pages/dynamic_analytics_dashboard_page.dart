import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_button.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';
import '../../../../shared/widgets/dashboard/hardyos_responsive_grid.dart';
import '../controllers/analytics_indicator_controller.dart';
import '../widgets/dynamic_indicator_visualization.dart';

/// Dashboard dinâmico com indicadores configurados pela organização.
class DynamicAnalyticsDashboardPage extends StatelessWidget {
  const DynamicAnalyticsDashboardPage({
    required this.controller,
    super.key,
  });

  final AnalyticsIndicatorController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: HardyOsColors.highlight),
          );
        }

        final viewModels = controller.viewModels;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: HardyOsSpacing.md,
            vertical: HardyOsSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: HardyOsSectionTitle(
                      title: 'Dashboard Dinâmico',
                      subtitle:
                          'Indicadores configurados pela organização ativa.',
                      padding: EdgeInsets.zero,
                    ),
                  ),
                  HardyOsButton(
                    label: 'Atualizar',
                    icon: Icons.refresh,
                    variant: HardyOsButtonVariant.secondary,
                    onPressed: controller.refreshExecutions,
                  ),
                ],
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              if (viewModels.isEmpty)
                _EmptyDynamicDashboard(
                  onOpenBuilder: () {
                    // Navegação tratada externamente via nav item.
                  },
                )
              else
                HardyOsResponsiveGrid(
                  desktopColumns: 2,
                  tabletColumns: 1,
                  children: viewModels
                      .map(
                        (viewModel) => _DynamicIndicatorTile(
                          viewModel: viewModel,
                          onDelete: () => _confirmDelete(context, viewModel),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DynamicIndicatorViewModel viewModel,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: HardyOsColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: HardyOsRadius.borderMd,
          side: const BorderSide(color: HardyOsColors.border),
        ),
        title: const Text('Excluir indicador'),
        content: Text(
          'Deseja excluir "${viewModel.definition.name}"? '
          'Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.deleteIndicator(viewModel.definition.id);
    }
  }
}

class _DynamicIndicatorTile extends StatelessWidget {
  const _DynamicIndicatorTile({
    required this.viewModel,
    required this.onDelete,
  });

  final DynamicIndicatorViewModel viewModel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                viewModel.definition.description,
                style: HardyOsTypography.caption.copyWith(
                  color: HardyOsColors.textSecondary,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Excluir indicador',
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline,
                color: HardyOsColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: HardyOsSpacing.xs),
        DynamicIndicatorVisualization(viewModel: viewModel),
      ],
    );
  }
}

class _EmptyDynamicDashboard extends StatelessWidget {
  const _EmptyDynamicDashboard({required this.onOpenBuilder});

  final VoidCallback onOpenBuilder;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(HardyOsSpacing.xxl),
      decoration: BoxDecoration(
        color: HardyOsColors.surfaceVariant,
        borderRadius: HardyOsRadius.borderMd,
        border: Border.all(color: HardyOsColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.auto_graph_outlined,
            size: HardyOsSpacing.section,
            color: HardyOsColors.textDisabled,
          ),
          const SizedBox(height: HardyOsSpacing.lg),
          Text(
            'Nenhum indicador dinâmico configurado.',
            style: HardyOsTypography.title.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: HardyOsSpacing.sm),
          Text(
            'Use o Construtor de Indicadores para criar KPIs personalizados '
            'sem código.',
            style: HardyOsTypography.body.copyWith(
              color: HardyOsColors.textSecondary,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
