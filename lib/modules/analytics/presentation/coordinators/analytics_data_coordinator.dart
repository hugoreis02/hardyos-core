import '../state/analytics_catalog_state.dart';

/// Coordena a sincronização de dados entre as telas do Hardy Analytics.
class AnalyticsDataCoordinator {
  AnalyticsDataCoordinator({required AnalyticsCatalogState catalog})
      : _catalog = catalog;

  final AnalyticsCatalogState _catalog;

  /// Sincroniza após criar, editar ou excluir indicadores.
  Future<void> syncAfterIndicatorMutation() => _catalog.refreshAll();

  /// Sincroniza após criar, editar ou excluir lançamentos.
  Future<void> syncAfterEntryMutation() => _catalog.refreshAll();
}
