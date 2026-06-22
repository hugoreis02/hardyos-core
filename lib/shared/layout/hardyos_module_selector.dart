import 'package:flutter/material.dart';



import '../../core/design_system/colors/hardyos_colors.dart';

import '../../core/design_system/radius/hardyos_radius.dart';

import '../../core/design_system/shadows/hardyos_shadows.dart';

import '../../core/design_system/spacing/hardyos_spacing.dart';

import '../../core/design_system/typography/hardyos_typography.dart';

import '../../core/modules/module_context.dart';

import '../../core/modules/module_model.dart';

import '../../core/modules/module_registry.dart';

import '../../core/modules/widgets/module_status_indicator.dart';



/// Seletor de módulo exibido na topbar do HardyOS.

///

/// Representa aplicativos instalados, Central Operacional e Marketplace.

class HardyOsModuleSelector extends StatelessWidget {

  const HardyOsModuleSelector({

    super.key,

    this.showLabel = true,

  });



  final bool showLabel;



  @override

  Widget build(BuildContext context) {

    final moduleContext = ModuleScope.of(context);



    return ListenableBuilder(

      listenable: moduleContext,

      builder: (context, _) {

        final currentModule = moduleContext.currentModule;



        return PopupMenuButton<String>(

          onSelected: moduleContext.selectModule,

          offset: const Offset(0, HardyOsSpacing.xxxl),

          color: HardyOsColors.surface,

          elevation: 0,

          shadowColor: Colors.transparent,

          shape: RoundedRectangleBorder(

            borderRadius: HardyOsRadius.borderSm,

            side: const BorderSide(color: HardyOsColors.border),

          ),

          itemBuilder: (context) => ModuleRegistry.dropdownModules

              .map((module) => _buildMenuItem(module, currentModule))

              .toList(),

          child: _ModuleSelectorButton(

            module: currentModule,

            showLabel: showLabel,

          ),

        );

      },

    );

  }



  PopupMenuItem<String> _buildMenuItem(

    ModuleModel module,

    ModuleModel currentModule,

  ) {

    final isSelected = module.id == currentModule.id;



    return PopupMenuItem<String>(

      value: module.id,

      child: Row(

        children: [

          Container(

            padding: const EdgeInsets.all(HardyOsSpacing.xs),

            decoration: BoxDecoration(

              color: isSelected

                  ? HardyOsColors.surfaceHighlight

                  : HardyOsColors.surfaceVariant,

              borderRadius: HardyOsRadius.borderXs,

            ),

            child: Icon(

              module.icon,

              size: HardyOsSpacing.lg,

              color: isSelected

                  ? HardyOsColors.highlight

                  : HardyOsColors.textSecondary,

            ),

          ),

          const SizedBox(width: HardyOsSpacing.sm),

          Expanded(

            child: Text(

              module.name,

              style: HardyOsTypography.body.copyWith(

                color: HardyOsColors.textPrimary,

                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,

              ),

              maxLines: 1,

              overflow: TextOverflow.ellipsis,

            ),

          ),

          const SizedBox(width: HardyOsSpacing.xs),

          ModuleStatusIndicator(status: module.status),

        ],

      ),

    );

  }

}



class _ModuleSelectorButton extends StatefulWidget {

  const _ModuleSelectorButton({

    required this.module,

    required this.showLabel,

  });



  final ModuleModel module;

  final bool showLabel;



  @override

  State<_ModuleSelectorButton> createState() => _ModuleSelectorButtonState();

}



class _ModuleSelectorButtonState extends State<_ModuleSelectorButton> {

  bool _isHovered = false;



  @override

  Widget build(BuildContext context) {

    return MouseRegion(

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

          boxShadow: _isHovered ? HardyOsShadows.sm : HardyOsShadows.none,

        ),

        child: Padding(

          padding: const EdgeInsets.symmetric(

            horizontal: HardyOsSpacing.sm,

            vertical: HardyOsSpacing.xs,

          ),

          child: Row(

            mainAxisSize: MainAxisSize.min,

            children: [

              Icon(

                widget.module.icon,

                size: HardyOsSpacing.lg,

                color: HardyOsColors.highlight,

              ),

              if (widget.showLabel) ...[

                const SizedBox(width: HardyOsSpacing.sm),

                Flexible(

                  child: Text(

                    widget.module.name,

                    style: HardyOsTypography.caption.copyWith(

                      color: HardyOsColors.textPrimary,

                      fontWeight: FontWeight.w600,

                    ),

                    overflow: TextOverflow.ellipsis,

                  ),

                ),

              ],

              const SizedBox(width: HardyOsSpacing.xxs),

              ModuleStatusIndicator(status: widget.module.status),

              const SizedBox(width: HardyOsSpacing.xxs),

              const Icon(

                Icons.unfold_more,

                size: HardyOsSpacing.md,

                color: HardyOsColors.textSecondary,

              ),

            ],

          ),

        ),

      ),

    );

  }

}


