import 'package:flutter/material.dart';

import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/widgets/hardyos_button.dart';
import '../../core/design_system/widgets/hardyos_section_title.dart';
import '../../core/modules/module_context.dart';
import '../../core/modules/module_model.dart';
import '../../core/modules/module_registry.dart';
import '../../shared/layout/hardyos_shell.dart';
import '../../shared/widgets/dashboard/hardyos_module_card.dart';
import '../../shared/widgets/dashboard/hardyos_responsive_grid.dart';
import '../../shared/widgets/hardy/hardy_assistant_card.dart';

/// Central operacional do HardyOS.
///
/// Representa o centro de comando do ecossistema empresarial.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return HardyOsShell(
      child: DashboardPage.buildWorkspaceContent(),
    );
  }

  /// Conteúdo da Central Operacional para a área de trabalho do HardyOS.
  static Widget buildWorkspaceContent() {
    return const SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.md,
        vertical: HardyOsSpacing.xl,
      ),
      child: _DashboardContent(),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent();

  static const double _moduleCardHeight = 220;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const HardyOsSectionTitle(
          title: 'CENTRAL OPERACIONAL HARDYOS',
          subtitle: 'Centro de comando do ecossistema empresarial',
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: HardyOsSpacing.xl),
        const HardyAssistantCard(),
        const SizedBox(height: HardyOsSpacing.xl),
        const HardyOsSectionTitle(
          title: 'MÓDULOS DO ECOSSISTEMA',
          subtitle: 'Aplicativos instalados no ambiente.',
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: HardyOsSpacing.md),
        ListenableBuilder(
          listenable: ModuleScope.of(context),
          builder: (context, _) {
            final currentModuleId = ModuleScope.of(context).currentModule.id;
            final installedApps = ModuleRegistry.installedApps;

            if (installedApps.isEmpty) {
              return const Text(
                'Nenhum aplicativo instalado no momento.',
                style: TextStyle(color: HardyOsColors.textSecondary),
              );
            }

            return HardyOsResponsiveGrid(
              desktopColumns: 4,
              tabletColumns: 2,
              children: installedApps
                  .map(
                    (module) => SizedBox(
                      height: _moduleCardHeight,
                      child: _LauncherModuleCard(
                        module: module,
                        isActive: module.id == currentModuleId,
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _LauncherModuleCard extends StatelessWidget {
  const _LauncherModuleCard({
    required this.module,
    required this.isActive,
  });

  final ModuleModel module;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: HardyOsModuleCard(
            module: module,
            isActive: isActive,
            onTap: () => ModuleScope.read(context).selectModule(module.id),
          ),
        ),
        const SizedBox(height: HardyOsSpacing.sm),
        HardyOsButton(
          label: 'Abrir',
          icon: Icons.open_in_new_rounded,
          variant: HardyOsButtonVariant.secondary,
          compact: true,
          isExpanded: true,
          onPressed: () => ModuleScope.read(context).selectModule(module.id),
        ),
      ],
    );
  }
}
