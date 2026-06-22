import 'package:flutter/material.dart';

import '../../application/analytics_query_service.dart';
import '../../domain/entities/analytics_indicator.dart';
import '../../domain/entities/analytics_metrics.dart';
import '../../../../core/organization/models/corporate_sector.dart';
import '../../../../core/organization/models/corporate_sector_status.dart';
import '../models/analytics_activity_item.dart';
import '../state/analytics_catalog_state.dart';
import '../utils/analytics_event_presenter.dart';

/// Controlador do Dashboard Executivo do Hardy Analytics.
///
/// Consolida métricas organizacionais a partir do [AnalyticsCatalogState]
/// e inteligência de leitura via [AnalyticsQueryService].
class AnalyticsController extends ChangeNotifier {
  AnalyticsController({
    required AnalyticsCatalogState catalog,
    required AnalyticsQueryService queryService,
  })  : _catalog = catalog,
        _queryService = queryService {
    _catalog.addListener(_handleCatalogChanged);
  }

  final AnalyticsCatalogState _catalog;
  final AnalyticsQueryService _queryService;

  bool _isLoading = true;
  bool _isLoadingIntelligence = false;
  AnalyticsMetrics? _metrics;

  bool get isLoading =>
      _isLoading || _catalog.isLoadingIndicators || _isLoadingIntelligence;

  AnalyticsCatalogState get catalog => _catalog;

  AnalyticsMetrics? get metrics => _metrics;

  int get totalEvents => _metrics?.totalEvents ?? 0;

  Map<String, int> get eventsByType => _metrics?.eventsByType ?? const {};

  List<AnalyticsActivityItem> get recentActivities =>
      (_metrics?.recentActivity ?? const [])
          .map(AnalyticsEventPresenter.fromEvent)
          .toList(growable: false);

  String get organizationName =>
      _catalog.selectedOrganizationName ?? 'Organização não selecionada';

  List<CorporateSector> get corporateSectors => _catalog.corporateSectors;

  int get totalIndicators => _catalog.indicators.length;

  int get totalSectors => _catalog.corporateSectors.length;

  /// Indicadores vinculados a setores corporativos ativos.
  int get activeIndicatorsCount => _catalog.indicators
      .where(_indicatorLinkedToActiveSector)
      .length;

  int get totalEntries => _catalog.entries.length;

  int indicatorCountForSector(String sectorId) =>
      _catalog.indicatorCountForSector(sectorId);

  Future<void> load() async {
    _isLoading = true;
    _isLoadingIntelligence = true;
    notifyListeners();

    await Future.wait([
      _catalog.loadIndicators(showLoading: false),
      _loadIntelligenceMetrics(),
    ]);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadIntelligenceMetrics() async {
    try {
      _metrics = await _queryService.getMetrics();
    } catch (_) {
      _metrics = AnalyticsMetrics.empty();
    } finally {
      _isLoadingIntelligence = false;
    }
  }

  void _handleCatalogChanged() {
    if (_catalog.isLoadingIndicators) return;
    _loadIntelligenceMetrics().then((_) => notifyListeners());
  }

  bool _indicatorLinkedToActiveSector(AnalyticsIndicator indicator) {
    for (final sector in _catalog.corporateSectors) {
      if (sector.id != indicator.sectorId) continue;
      return sector.status == CorporateSectorStatus.active;
    }
    return false;
  }

  @override
  void dispose() {
    _catalog.removeListener(_handleCatalogChanged);
    super.dispose();
  }
}
