import 'package:flutter/material.dart';

import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/spacing/hardyos_spacing.dart';
import 'hardyos_sidebar.dart';
import 'hardyos_topbar.dart';
import 'sidebar_controller.dart';

/// Shell estrutural do HardyOS.
///
/// Organiza sidebar, topbar e área central de conteúdo.
class HardyOsShell extends StatefulWidget {
  const HardyOsShell({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  State<HardyOsShell> createState() => _HardyOsShellState();
}

class _HardyOsShellState extends State<HardyOsShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final SidebarController _sidebarController;

  @override
  void initState() {
    super.initState();
    _sidebarController = SidebarController();
  }

  @override
  void dispose() {
    _sidebarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop =
            constraints.maxWidth >= HardyOsSpacing.breakpointDesktop;

        if (isDesktop) {
          return SidebarScope(
            controller: _sidebarController,
            child: Scaffold(
              backgroundColor: HardyOsColors.background,
              body: Row(
                children: [
                  const HardyOsSidebar(isCollapsible: true),
                  Expanded(child: _buildMainColumn(showMenuButton: false)),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: HardyOsColors.background,
          drawer: const Drawer(
            backgroundColor: HardyOsColors.sidebar,
            child: HardyOsSidebar(isCollapsible: false),
          ),
          body: _buildMainColumn(
            showMenuButton: true,
            onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        );
      },
    );
  }

  Widget _buildMainColumn({
    required bool showMenuButton,
    VoidCallback? onMenuTap,
  }) {
    return Column(
      children: [
        HardyOsTopbar(
          showMenuButton: showMenuButton,
          onMenuTap: onMenuTap,
        ),
        Expanded(
          child: ColoredBox(
            color: HardyOsColors.background,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}
