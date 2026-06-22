import 'package:flutter/material.dart';

import '../../core/modules/module_context.dart';
import '../../core/modules/module_page_registry.dart';
import 'hardyos_shell.dart';

/// Orquestrador central do HardyOS.
///
/// Observa [ModuleContext] e troca apenas o conteúdo da área de trabalho,
/// mantendo Sidebar, TopBar e Shell.
class HardyOsWorkspace extends StatelessWidget {
  const HardyOsWorkspace({super.key});

  @override
  Widget build(BuildContext context) {
    final moduleContext = ModuleScope.of(context);

    return ListenableBuilder(
      listenable: moduleContext,
      builder: (context, _) {
        final currentModule = moduleContext.currentModule;

        return HardyOsShell(
          child: KeyedSubtree(
            key: ValueKey<String>(currentModule.id),
            child: ModulePageRegistry.build(context, currentModule.id),
          ),
        );
      },
    );
  }
}
