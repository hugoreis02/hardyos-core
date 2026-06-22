import 'package:flutter/material.dart';

/// Controla o estado retrátil da sidebar do HardyOS.
///
/// Utiliza [ChangeNotifier] para propagar alterações na árvore de widgets
/// via [SidebarScope], sem dependências externas.
class SidebarController extends ChangeNotifier {
  bool _isCollapsed = false;

  /// Indica se a sidebar está no estado recolhido.
  bool get isCollapsed => _isCollapsed;

  /// Expande a sidebar para o estado completo.
  void expand() {
    if (!_isCollapsed) return;
    _isCollapsed = false;
    notifyListeners();
  }

  /// Recolhe a sidebar para exibir apenas ícones.
  void collapse() {
    if (_isCollapsed) return;
    _isCollapsed = true;
    notifyListeners();
  }

  /// Alterna entre expandida e recolhida.
  void toggle() {
    _isCollapsed = !_isCollapsed;
    notifyListeners();
  }
}

/// Disponibiliza o [SidebarController] para a árvore de widgets.
class SidebarScope extends InheritedNotifier<SidebarController> {
  const SidebarScope({
    required SidebarController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  /// Retorna o [SidebarController] e reconstrói quando o estado mudar.
  static SidebarController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<SidebarScope>();
    assert(
      scope != null,
      'SidebarScope não encontrado na árvore de widgets.',
    );
    return scope!.notifier!;
  }

  /// Retorna o [SidebarController] sem escutar alterações.
  static SidebarController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<SidebarScope>();
    assert(
      scope != null,
      'SidebarScope não encontrado na árvore de widgets.',
    );
    return scope!.notifier!;
  }
}
