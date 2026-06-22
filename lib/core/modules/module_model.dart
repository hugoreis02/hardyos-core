import 'package:flutter/material.dart';

import 'module_category.dart';
import 'module_status.dart';

/// Modelo oficial de um módulo do ecossistema HardyOS.
///
/// Fonte única de verdade para App Launcher, Central Operacional e navegação.
class ModuleModel {
  const ModuleModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.status,
    required this.icon,
    String? route,
  }) : route = route ?? id;

  final String id;
  final String name;
  final String description;
  final ModuleCategory category;
  final ModuleStatus status;
  final IconData icon;

  /// Rota de navegação do módulo (padrão: [id]).
  final String route;
}
