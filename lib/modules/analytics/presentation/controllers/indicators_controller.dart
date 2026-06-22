import 'package:flutter/material.dart';

import '../../../../core/organization/models/corporate_sector.dart';
import '../../application/analytics_service.dart';
import '../../domain/entities/analytics_indicator.dart';
import '../../domain/entities/indicator_unit.dart';
import '../../domain/results/analytics_delete_result.dart';
import '../state/analytics_catalog_state.dart';

/// Controlador de gerenciamento de indicadores do Hardy Analytics.
class IndicatorsController extends ChangeNotifier {
  IndicatorsController({
    required AnalyticsService service,
    required AnalyticsCatalogState catalog,
    Future<void> Function()? onIndicatorMutated,
  })  : _service = service,
        _catalog = catalog,
        _onIndicatorMutated = onIndicatorMutated {
    _catalog.addListener(_handleCatalogChanged);
  }

  final AnalyticsService _service;
  final AnalyticsCatalogState _catalog;
  Future<void> Function()? _onIndicatorMutated;

  String? _filterSectorId;

  bool get isLoading => _catalog.isLoadingIndicators;

  String? get filterSectorId => _filterSectorId;

  bool get hasSectorFilter => _filterSectorId != null;

  List<AnalyticsIndicator> get indicators => _catalog.indicators;

  List<AnalyticsIndicator> get displayedIndicators {
    if (_filterSectorId == null) return indicators;
    return _catalog.indicatorsForSector(_filterSectorId);
  }

  List<CorporateSector> get sectors => _catalog.corporateSectors;

  AnalyticsCatalogState get catalog => _catalog;

  bool get isEmpty => !isLoading && displayedIndicators.isEmpty;

  bool get hasSectors => _catalog.hasSectors;

  void configureMutationSync(Future<void> Function() callback) {
    _onIndicatorMutated = callback;
  }

  void _handleCatalogChanged() {
    _sanitizeSectorFilter();
    notifyListeners();
  }

  void _sanitizeSectorFilter() {
    if (_filterSectorId == null) return;
    final exists = _catalog.corporateSectors
        .any((sector) => sector.id == _filterSectorId);
    if (!exists) _filterSectorId = null;
  }

  String sectorNameFor(String sectorId) => _catalog.sectorNameFor(sectorId);

  String? get filterSectorName =>
      _filterSectorId == null ? null : sectorNameFor(_filterSectorId!);

  void setFilterSector(String? sectorId) {
    _filterSectorId = sectorId;
    notifyListeners();
  }

  void clearSectorFilter() {
    _filterSectorId = null;
    notifyListeners();
  }

  Future<void> loadIndicators({bool showLoading = true}) {
    return _catalog.loadIndicators(showLoading: showLoading);
  }

  Future<void> createIndicator({
    required String name,
    required String description,
    required String sectorId,
    required IndicatorUnit unit,
  }) async {
    if (!_catalog.isValidSectorForIndicator(sectorId)) return;

    await _service.createIndicator(
      name: name,
      description: description,
      sectorId: sectorId,
      unit: unit,
    );
    await _onIndicatorMutated?.call();
  }

  Future<void> updateIndicator(AnalyticsIndicator indicator) async {
    if (!_catalog.isValidSectorForIndicator(
      indicator.sectorId,
      requireActive: false,
    )) {
      return;
    }

    final updated = await _service.updateIndicator(indicator);
    if (updated == null) return;

    await _onIndicatorMutated?.call();
  }

  Future<AnalyticsDeleteResult> deleteIndicator(String id) async {
    final result = await _service.deleteIndicator(id);
    if (result.success) {
      await _onIndicatorMutated?.call();
    }
    return result;
  }

  @override
  void dispose() {
    _catalog.removeListener(_handleCatalogChanged);
    super.dispose();
  }
}
