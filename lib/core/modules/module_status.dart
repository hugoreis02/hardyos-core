import 'package:flutter/material.dart';

/// Status operacional de um módulo do HardyOS.
enum ModuleStatus {
  /// Funcional e utilizável.
  active,

  /// Parcialmente implementado ou em construção.
  development,

  /// Indisponível no ecossistema visível.
  disabled,
}

/// Rótulos e cores visuais padronizados para [ModuleStatus].
extension ModuleStatusVisual on ModuleStatus {
  String get label => switch (this) {
        ModuleStatus.active => 'Ativo',
        ModuleStatus.development => 'Em Desenvolvimento',
        ModuleStatus.disabled => 'Desabilitado',
      };

  /// Cor da bolinha de status no menu lateral.
  Color get indicatorColor => switch (this) {
        ModuleStatus.active => const Color(0xFF22C55E),
        ModuleStatus.development => const Color(0xFFF59E0B),
        ModuleStatus.disabled => const Color(0xFFEF4444),
      };

  /// Valor serializado para controle dinâmico futuro do menu.
  String get value => switch (this) {
        ModuleStatus.active => 'active',
        ModuleStatus.development => 'development',
        ModuleStatus.disabled => 'disabled',
      };

  /// Indica se o módulo deve aparecer no ecossistema visível.
  bool get isVisibleInLauncher => this != ModuleStatus.disabled;

  static ModuleStatus fromValue(String value) => switch (value) {
        'active' => ModuleStatus.active,
        'development' => ModuleStatus.development,
        'disabled' => ModuleStatus.disabled,
        _ => ModuleStatus.disabled,
      };
}
