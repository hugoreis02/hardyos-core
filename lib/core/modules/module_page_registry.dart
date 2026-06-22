import 'package:flutter/material.dart';

import '../../modules/analytics/analytics_page.dart';
import '../../modules/companies/companies_page.dart';
import '../../modules/corporate_sectors/corporate_sectors_page.dart';
import '../../modules/dashboard/dashboard_page.dart';
import '../../modules/marketplace/marketplace_page.dart';
import '../../modules/organization_users/organization_users_page.dart';
import '../../shared/widgets/module_development_placeholder.dart';
import 'module_registry.dart';

/// Registro central de páginas dos módulos do ecossistema HardyOS.
abstract final class ModulePageRegistry {
  /// Constrói o conteúdo da área de trabalho para o [moduleId] informado.
  static Widget build(BuildContext context, String moduleId) {
    return switch (moduleId) {
      _ when moduleId == ModuleRegistry.central.id =>
        DashboardPage.buildWorkspaceContent(),
      _ when moduleId == ModuleRegistry.analytics.id =>
        const AnalyticsWorkspaceContent(),
      _ when moduleId == ModuleRegistry.empresas.id =>
        const CompaniesPage(),
      _ when moduleId == ModuleRegistry.setoresCorporativos.id =>
        const CorporateSectorsPage(),
      _ when moduleId == ModuleRegistry.usuarios.id =>
        const OrganizationUsersPage(),
      _ when moduleId == ModuleRegistry.marketplace.id =>
        const MarketplacePage(),
      _ when ModuleRegistry.isPlatformModule(moduleId) =>
        ModuleDevelopmentPlaceholder(
          moduleId: moduleId,
          message: 'Disponível em breve',
        ),
      _ => ModuleDevelopmentPlaceholder(moduleId: moduleId),
    };
  }
}
