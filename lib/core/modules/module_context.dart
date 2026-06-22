import 'package:flutter/material.dart';

import 'module_model.dart';
import 'module_registry.dart';

/// Controla o módulo atualmente selecionado no HardyOS.
///
/// Utiliza [ChangeNotifier] para propagar alterações na árvore de widgets
/// via [ModuleScope], sem dependências externas.
class ModuleContext extends ChangeNotifier {
  ModuleContext() : _currentModule = ModuleRegistry.defaultModule;

  ModuleModel _currentModule;

  /// Módulo atualmente ativo no contexto do sistema.
  ModuleModel get currentModule => _currentModule;

  /// Seleciona um módulo pelo [id].
  void selectModule(String id) {
    final module = ModuleRegistry.findById(id);
    if (module == null || module.id == _currentModule.id) return;

    _currentModule = module;
    notifyListeners();
  }
}

/// Disponibiliza o [ModuleContext] para a árvore de widgets.
class ModuleScope extends InheritedNotifier<ModuleContext> {
  const ModuleScope({
    required ModuleContext moduleContext,
    required super.child,
    super.key,
  }) : super(notifier: moduleContext);

  /// Retorna o [ModuleContext] e reconstrói quando o módulo mudar.
  static ModuleContext of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<ModuleScope>();
    assert(scope != null, 'ModuleScope não encontrado na árvore de widgets.');
    return scope!.notifier!;
  }

  /// Retorna o [ModuleContext] sem escutar alterações.
  static ModuleContext read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ModuleScope>();
    assert(scope != null, 'ModuleScope não encontrado na árvore de widgets.');
    return scope!.notifier!;
  }
}
