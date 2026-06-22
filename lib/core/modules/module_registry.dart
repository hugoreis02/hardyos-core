import 'package:flutter/material.dart';

import 'module_category.dart';
import 'module_model.dart';
import 'module_status.dart';

/// Registro central e única fonte de verdade de módulos do HardyOS.
abstract final class ModuleRegistry {
  // ── CORE ───────────────────────────────────────────────────────────────────

  static const ModuleModel central = ModuleModel(
    id: 'central',
    name: 'Central Operacional',
    description: 'Centro de comando do ecossistema HardyOS.',
    category: ModuleCategory.core,
    status: ModuleStatus.active,
    icon: Icons.space_dashboard_outlined,
  );

  static const ModuleModel empresas = ModuleModel(
    id: 'empresas',
    name: 'Organizações',
    description: 'Gestão de empresas e organizações.',
    category: ModuleCategory.core,
    status: ModuleStatus.development,
    icon: Icons.business_outlined,
  );

  static const ModuleModel usuarios = ModuleModel(
    id: 'usuarios',
    name: 'Usuários',
    description: 'Gestão de usuários e convites do ambiente.',
    category: ModuleCategory.core,
    status: ModuleStatus.development,
    icon: Icons.group_outlined,
  );

  static const ModuleModel setoresCorporativos = ModuleModel(
    id: 'setores_corporativos',
    name: 'Setores Corporativos',
    description: 'Estrutura organizacional da empresa.',
    category: ModuleCategory.core,
    status: ModuleStatus.development,
    icon: Icons.account_tree_outlined,
  );

  // ── APPS ───────────────────────────────────────────────────────────────────

  static const ModuleModel analytics = ModuleModel(
    id: 'analytics',
    name: 'Hardy Analytics',
    description:
        'Plataforma de indicadores, dashboards e inteligência operacional.',
    category: ModuleCategory.apps,
    status: ModuleStatus.active,
    icon: Icons.insights_outlined,
  );

  // ── MARKETPLACE ────────────────────────────────────────────────────────────

  static const ModuleModel marketplace = ModuleModel(
    id: 'marketplace',
    name: 'Marketplace',
    description: 'Contratação e gestão de aplicativos do ecossistema.',
    category: ModuleCategory.marketplace,
    status: ModuleStatus.development,
    icon: Icons.storefront_outlined,
  );

  /// Catálogo oficial completo de módulos do HardyOS.
  static const List<ModuleModel> modules = [
    central,
    empresas,
    usuarios,
    setoresCorporativos,
    analytics,
    marketplace,
  ];

  /// Módulos internos do Core (exclui a Central Operacional).
  static List<ModuleModel> get coreModules => modules
      .where(
        (module) =>
            module.category == ModuleCategory.core &&
            module.id != central.id &&
            module.status.isVisibleInLauncher,
      )
      .toList(growable: false);

  /// Aplicativos instalados no ecossistema (categoria APPS).
  static List<ModuleModel> get installedApps => modules
      .where(
        (module) =>
            module.category == ModuleCategory.apps &&
            module.status.isVisibleInLauncher,
      )
      .toList(growable: false);

  /// Itens do dropdown superior: Central, aplicativos instalados e Marketplace.
  static List<ModuleModel> get dropdownModules => [
        if (central.status.isVisibleInLauncher) central,
        ...installedApps,
        if (marketplace.status.isVisibleInLauncher) marketplace,
      ];

  /// Módulos monitorados pelo ecossistema (Central, apps instalados e Marketplace).
  static List<ModuleModel> get ecosystemMonitoredModules => dropdownModules;

  /// Módulo padrão selecionado na inicialização.
  static const ModuleModel defaultModule = central;

  /// Busca um módulo pelo [id].
  static ModuleModel? findById(String id) {
    for (final module in modules) {
      if (module.id == id) return module;
    }
    return null;
  }

  /// Módulos de uma categoria específica.
  static List<ModuleModel> modulesByCategory(ModuleCategory category) {
    return modules
        .where((module) => module.category == category)
        .toList(growable: false);
  }

  /// Indica se o módulo pertence à plataforma (CORE ou MARKETPLACE).
  static bool isPlatformModule(String id) {
    final module = findById(id);
    if (module == null) return false;

    return module.category == ModuleCategory.core ||
        module.category == ModuleCategory.marketplace;
  }
}
