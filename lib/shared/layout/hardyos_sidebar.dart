import 'package:flutter/material.dart';

import '../../core/branding/hardyos_branding.dart';
import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/radius/hardyos_radius.dart';
import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/typography/hardyos_typography.dart';
import '../../core/modules/module_context.dart';
import '../../core/modules/module_model.dart';
import '../../core/modules/module_registry.dart';
import '../../core/modules/module_status.dart';
import 'sidebar_controller.dart';

/// Modelo de grupo de menu da sidebar.
class HardyOsSidebarMenuGroup {
  const HardyOsSidebarMenuGroup({
    required this.label,
    required this.items,
  });

  final String label;
  final List<HardyOsSidebarMenuItem> items;
}

/// Sidebar lateral retrátil do HardyOS.
///
/// Suporta estados expandido e recolhido em desktop.
/// Em mobile, permanece sempre expandida dentro do drawer.
class HardyOsSidebar extends StatelessWidget {
  const HardyOsSidebar({
    super.key,
    this.isCollapsible = true,
  });

  /// Quando `false`, a sidebar permanece expandida (ex.: drawer mobile).
  final bool isCollapsible;

  @override
  Widget build(BuildContext context) {
    if (!isCollapsible) {
      return const _HardyOsSidebarContent(
        isCollapsed: false,
        isCollapsible: false,
      );
    }

    return ListenableBuilder(
      listenable: SidebarScope.of(context),
      builder: (context, _) {
        final isCollapsed = SidebarScope.of(context).isCollapsed;
        return _HardyOsSidebarContent(
          isCollapsed: isCollapsed,
          isCollapsible: true,
        );
      },
    );
  }

  /// Grupos do App Launcher corporativo gerados a partir do registro central.
  static List<HardyOsSidebarMenuGroup> get menuGroups => [
        HardyOsSidebarMenuGroup(
          label: '',
          items: [
            HardyOsSidebarMenuItem.fromModule(ModuleRegistry.central),
            ...ModuleRegistry.coreModules
                .map(HardyOsSidebarMenuItem.fromModule),
          ],
        ),
        HardyOsSidebarMenuGroup(
          label: 'APLICATIVOS',
          items: ModuleRegistry.installedApps
              .map(HardyOsSidebarMenuItem.fromModule)
              .toList(),
        ),
        HardyOsSidebarMenuGroup(
          label: 'MARKETPLACE',
          items: ModuleRegistry.marketplace.status.isVisibleInLauncher
              ? [HardyOsSidebarMenuItem.fromModule(ModuleRegistry.marketplace)]
              : const [],
        ),
      ];

  /// Itens de menu preparados para navegação modular futura.
  static List<HardyOsSidebarMenuItem> get menuItems => menuGroups
      .expand((group) => group.items)
      .toList(growable: false);
}

/// Modelo de item de menu da sidebar.
class HardyOsSidebarMenuItem {
  const HardyOsSidebarMenuItem({
    required this.module,
  });

  final ModuleModel module;

  factory HardyOsSidebarMenuItem.fromModule(ModuleModel module) {
    return HardyOsSidebarMenuItem(module: module);
  }

  String get label => module.name;
  IconData get icon => module.icon;
  String get moduleId => module.route;
}

class _HardyOsSidebarContent extends StatelessWidget {
  const _HardyOsSidebarContent({
    required this.isCollapsed,
    required this.isCollapsible,
  });

  final bool isCollapsed;
  final bool isCollapsible;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: HardyOsSpacing.sidebarTransitionDuration,
      curve: Curves.easeInOut,
      width: isCollapsed
          ? HardyOsSpacing.sidebarWidthCollapsed
          : HardyOsSpacing.sidebarWidthExpanded,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(
        color: HardyOsColors.sidebar,
        border: Border(
          right: BorderSide(color: HardyOsColors.border),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isCollapsible)
              _SidebarToggleBar(isCollapsed: isCollapsed),
            _SidebarBrandArea(isCollapsed: isCollapsed),
            SizedBox(
              height: isCollapsed ? HardyOsSpacing.sm : HardyOsSpacing.md,
            ),
            Expanded(
              child: _SidebarMenuArea(
                menuGroups: HardyOsSidebar.menuGroups,
                isCollapsed: isCollapsed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarToggleBar extends StatelessWidget {
  const _SidebarToggleBar({required this.isCollapsed});

  final bool isCollapsed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isCollapsed ? HardyOsSpacing.xs : HardyOsSpacing.md,
        HardyOsSpacing.sm,
        isCollapsed ? HardyOsSpacing.xs : HardyOsSpacing.md,
        HardyOsSpacing.xs,
      ),
      child: Align(
        alignment:
            isCollapsed ? Alignment.center : Alignment.centerRight,
        child: _SidebarIconButton(
          icon: isCollapsed ? Icons.chevron_right : Icons.chevron_left,
          tooltip: isCollapsed ? 'Expandir sidebar' : 'Recolher sidebar',
          onTap: () => SidebarScope.read(context).toggle(),
        ),
      ),
    );
  }
}

class _SidebarBrandArea extends StatelessWidget {
  const _SidebarBrandArea({required this.isCollapsed});

  final bool isCollapsed;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding =
        isCollapsed ? HardyOsSpacing.xs : HardyOsSpacing.lg;
    final sidebarWidth = isCollapsed
        ? HardyOsSpacing.sidebarWidthCollapsed
        : HardyOsSpacing.sidebarWidthExpanded;
    final usableWidth = sidebarWidth - horizontalPadding * 2;
    final logoWidth = isCollapsed
        ? usableWidth - HardyOsSpacing.xs
        : usableWidth - HardyOsSpacing.sm;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: isCollapsed ? HardyOsSpacing.sm : HardyOsSpacing.md,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: HardyOsColors.divider),
        ),
      ),
      child: Center(
        child: _SidebarFloatingLogo(
          isCollapsed: isCollapsed,
          logoWidth: logoWidth,
        ),
      ),
    );
  }
}

/// Logo flutuante da sidebar com profundidade e transição entre estados.
class _SidebarFloatingLogo extends StatelessWidget {
  const _SidebarFloatingLogo({
    required this.isCollapsed,
    required this.logoWidth,
  });

  final bool isCollapsed;
  final double logoWidth;

  @override
  Widget build(BuildContext context) {
    final logoHeight = isCollapsed
        ? logoWidth
        : HardyOsSpacing.layout * 3.5;

    return AnimatedSwitcher(
      duration: HardyOsSpacing.sidebarTransitionDuration,
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1).animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              ),
            ),
            child: child,
          ),
        );
      },
      child: _SidebarFloatingLogoLayer(
        key: ValueKey<bool>(isCollapsed),
        width: logoWidth,
        height: logoHeight,
        child: isCollapsed
            ? _SidebarSymbolLogo(logoWidth: logoWidth)
            : _SidebarFullLogo(logoWidth: logoWidth),
      ),
    );
  }
}

/// Camada neutra da logo — apenas centraliza o child, sem efeitos visuais.
class _SidebarFloatingLogoLayer extends StatelessWidget {
  const _SidebarFloatingLogoLayer({
    required this.width,
    required this.height,
    required this.child,
    super.key,
  });

  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Center(child: child),
    );
  }
}

/// Logo horizontal completa — símbolo, HardyOS e tagline.
class _SidebarFullLogo extends StatelessWidget {
  const _SidebarFullLogo({required this.logoWidth});

  final double logoWidth;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      HardyOsBranding.logoHorizontal,
      width: logoWidth,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Image.asset(
        HardyOsBranding.fallbackAsset,
        width: logoWidth,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

/// Símbolo HardyOS — asset dedicado para o sidebar recolhido.
class _SidebarSymbolLogo extends StatelessWidget {
  const _SidebarSymbolLogo({required this.logoWidth});

  final double logoWidth;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      HardyOsBranding.logoCompact,
      width: logoWidth,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Image.asset(
        HardyOsBranding.favicon,
        width: logoWidth,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

class _SidebarMenuArea extends StatelessWidget {
  const _SidebarMenuArea({
    required this.menuGroups,
    required this.isCollapsed,
  });

  final List<HardyOsSidebarMenuGroup> menuGroups;
  final bool isCollapsed;

  @override
  Widget build(BuildContext context) {
    final hasItems = menuGroups.any((group) => group.items.isNotEmpty);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isCollapsed ? HardyOsSpacing.xs : HardyOsSpacing.md,
      ),
      child: hasItems
          ? ListView.builder(
              itemCount: menuGroups.length,
              itemBuilder: (context, groupIndex) {
                final group = menuGroups[groupIndex];
                if (group.items.isEmpty) return const SizedBox.shrink();

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: groupIndex < menuGroups.length - 1
                        ? HardyOsSpacing.md
                        : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!isCollapsed && group.label.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: HardyOsSpacing.xs,
                          ),
                          child: Text(
                            group.label,
                            style: HardyOsTypography.caption.copyWith(
                              color: HardyOsColors.textDisabled,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: HardyOsSpacing.sm),
                      ],
                      for (var i = 0; i < group.items.length; i++) ...[
                        if (i > 0) const SizedBox(height: HardyOsSpacing.xxs),
                        _SidebarMenuItemTile(
                          item: group.items[i],
                          isCollapsed: isCollapsed,
                        ),
                      ],
                    ],
                  ),
                );
              },
            )
          : _SidebarMenuPlaceholder(isCollapsed: isCollapsed),
    );
  }
}

class _SidebarMenuPlaceholder extends StatelessWidget {
  const _SidebarMenuPlaceholder({required this.isCollapsed});

  final bool isCollapsed;

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(
      child: Padding(
        padding: const EdgeInsets.all(HardyOsSpacing.lg),
        child: isCollapsed
            ? const Icon(
                Icons.apps_outlined,
                size: HardyOsSpacing.lg,
                color: HardyOsColors.textDisabled,
              )
            : Text(
                'Módulos em breve',
                style: HardyOsTypography.caption.copyWith(
                  color: HardyOsColors.textDisabled,
                ),
                textAlign: TextAlign.center,
              ),
      ),
    );

    if (isCollapsed) {
      return Tooltip(
        message: 'Módulos em breve',
        waitDuration: const Duration(milliseconds: 400),
        child: placeholder,
      );
    }

    return placeholder;
  }
}

class _SidebarMenuItemTile extends StatefulWidget {
  const _SidebarMenuItemTile({
    required this.item,
    required this.isCollapsed,
  });

  final HardyOsSidebarMenuItem item;
  final bool isCollapsed;

  @override
  State<_SidebarMenuItemTile> createState() => _SidebarMenuItemTileState();
}

class _SidebarMenuItemTileState extends State<_SidebarMenuItemTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ModuleScope.of(context),
      builder: (context, _) {
        final isSelected =
            ModuleScope.of(context).currentModule.id == widget.item.moduleId;

        final tile = MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: isSelected
                  ? HardyOsColors.surfaceHighlight
                  : _isHovered
                      ? HardyOsColors.surfaceHighlight.withValues(alpha: 0.6)
                      : Colors.transparent,
              borderRadius: HardyOsRadius.borderSm,
              border: Border.all(
                color: isSelected
                    ? HardyOsColors.highlight.withValues(alpha: 0.4)
                    : _isHovered
                        ? HardyOsColors.border
                        : Colors.transparent,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () =>
                    ModuleScope.read(context).selectModule(widget.item.moduleId),
                borderRadius: HardyOsRadius.borderSm,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isCollapsed
                        ? HardyOsSpacing.xs
                        : HardyOsSpacing.sm,
                    vertical: HardyOsSpacing.sm,
                  ),
                  child: widget.isCollapsed
                      ? _CollapsedMenuItemContent(
                          item: widget.item,
                          isHovered: _isHovered,
                          isSelected: isSelected,
                        )
                      : _ExpandedMenuItemContent(
                          item: widget.item,
                          isHovered: _isHovered,
                          isSelected: isSelected,
                        ),
                ),
              ),
            ),
          ),
        );

        if (widget.isCollapsed) {
          return Tooltip(
            message: widget.item.label,
            waitDuration: const Duration(milliseconds: 400),
            preferBelow: false,
            child: tile,
          );
        }

        return tile;
      },
    );
  }
}

class _ExpandedMenuItemContent extends StatelessWidget {
  const _ExpandedMenuItemContent({
    required this.item,
    required this.isHovered,
    required this.isSelected,
  });

  final HardyOsSidebarMenuItem item;
  final bool isHovered;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final iconColor = isSelected || isHovered
        ? HardyOsColors.highlight
        : HardyOsColors.textSecondary;

    return Row(
      children: [
        Icon(
          item.icon,
          size: HardyOsSpacing.lg,
          color: iconColor,
        ),
        const SizedBox(width: HardyOsSpacing.sm),
        Expanded(
          child: Text(
            item.label,
            style: HardyOsTypography.body.copyWith(
              color: HardyOsColors.textPrimary,
              fontWeight: isSelected || isHovered
                  ? FontWeight.w500
                  : FontWeight.w400,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _CollapsedMenuItemContent extends StatelessWidget {
  const _CollapsedMenuItemContent({
    required this.item,
    required this.isHovered,
    required this.isSelected,
  });

  final HardyOsSidebarMenuItem item;
  final bool isHovered;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final iconColor = isSelected || isHovered
        ? HardyOsColors.highlight
        : HardyOsColors.textSecondary;

    return Icon(
      item.icon,
      size: HardyOsSpacing.lg,
      color: iconColor,
    );
  }
}

class _SidebarIconButton extends StatefulWidget {
  const _SidebarIconButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  State<_SidebarIconButton> createState() => _SidebarIconButtonState();
}

class _SidebarIconButtonState extends State<_SidebarIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final button = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: _isHovered
              ? HardyOsColors.surfaceHighlight
              : HardyOsColors.surfaceVariant,
          borderRadius: HardyOsRadius.borderSm,
          border: Border.all(
            color: _isHovered ? HardyOsColors.border : HardyOsColors.divider,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: HardyOsRadius.borderSm,
            child: SizedBox(
              width: HardyOsSpacing.xxxl,
              height: HardyOsSpacing.xxxl,
              child: Icon(
                widget.icon,
                size: HardyOsSpacing.lg,
                color: _isHovered
                    ? HardyOsColors.textPrimary
                    : HardyOsColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(
        message: widget.tooltip!,
        waitDuration: const Duration(milliseconds: 400),
        child: button,
      );
    }

    return button;
  }
}
