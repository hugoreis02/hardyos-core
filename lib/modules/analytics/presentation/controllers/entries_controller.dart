import 'package:flutter/material.dart';

import '../../../../core/organization/models/corporate_sector.dart';
import '../../application/analytics_service.dart';
import '../../domain/entities/analytics_indicator.dart';
import '../../domain/entities/analytics_indicator_entry.dart';
import '../state/analytics_catalog_state.dart';

/// Controlador de lançamentos de indicadores do Hardy Analytics.
class EntriesController extends ChangeNotifier {
  EntriesController({
    required AnalyticsService service,
    required AnalyticsCatalogState catalog,
    Future<void> Function()? onEntryMutated,
  })  : _service = service,
        _catalog = catalog,
        _onEntryMutated = onEntryMutated {
    _catalog.addListener(_handleCatalogChanged);
  }

  final AnalyticsService _service;
  final AnalyticsCatalogState _catalog;
  Future<void> Function()? _onEntryMutated;

  String? _filterSectorId;
  String? _filterIndicatorId;
  String? _filterPeriod;

  bool get isLoading => _catalog.isLoadingEntries;

  AnalyticsCatalogState get catalog => _catalog;

  int get dataRevision => _catalog.revision;

  List<CorporateSector> get sectors => _catalog.corporateSectors;

  List<AnalyticsIndicator> get indicators => _catalog.indicators;

  String? get filterSectorId => _filterSectorId;

  String? get filterIndicatorId => _filterIndicatorId;

  String? get filterPeriod => _filterPeriod;

  bool get hasSectors => _catalog.hasSectors;

  bool get hasIndicators => _catalog.hasIndicators;

  void configureMutationSync(Future<void> Function() callback) {
    _onEntryMutated = callback;
  }

  void _handleCatalogChanged() {
    _sanitizeFilters();
    notifyListeners();
  }

  List<AnalyticsIndicator> get indicatorsForFilterSector {
    if (_filterSectorId == null) return indicators;
    return _catalog.indicatorsForSector(_filterSectorId);
  }

  List<String> get availablePeriods {
    final periods = _entriesWithoutPeriodFilter
        .map((entry) => entry.period)
        .toSet()
        .toList()
      ..sort();
    return periods;
  }

  List<AnalyticsIndicatorEntry> get _entriesWithoutPeriodFilter {
    return _catalog.entries.where((entry) {
      final indicator = indicatorFor(entry.indicatorId);
      if (indicator == null) return false;

      if (_filterSectorId != null && indicator.sectorId != _filterSectorId) {
        return false;
      }
      if (_filterIndicatorId != null &&
          entry.indicatorId != _filterIndicatorId) {
        return false;
      }
      return true;
    }).toList();
  }

  List<AnalyticsIndicatorEntry> get filteredEntries {
    return _entriesWithoutPeriodFilter.where((entry) {
      if (_filterPeriod != null && entry.period != _filterPeriod) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  bool get isEmpty => !isLoading && filteredEntries.isEmpty;

  AnalyticsIndicator? get summaryIndicator {
    if (_filterIndicatorId != null) {
      return indicatorFor(_filterIndicatorId!);
    }
    if (_filterSectorId != null) {
      final sectorIndicators = indicatorsForFilterSector;
      if (sectorIndicators.length == 1) {
        return sectorIndicators.first;
      }
    }
    return null;
  }

  AnalyticsIndicatorEntry? get summaryLatestEntry {
    final indicator = summaryIndicator;
    if (indicator == null) return null;

    final indicatorEntries = _catalog.entries
        .where((entry) => entry.indicatorId == indicator.id)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return indicatorEntries.isEmpty ? null : indicatorEntries.first;
  }

  Future<void> loadEntries({bool showLoading = true}) {
    return _catalog.loadEntries(showLoading: showLoading);
  }

  void _sanitizeFilters() {
    if (_filterSectorId != null &&
        !_catalog.corporateSectors.any((sector) => sector.id == _filterSectorId)) {
      _filterSectorId = null;
    }

    if (_filterIndicatorId != null) {
      final indicator = indicatorFor(_filterIndicatorId!);
      if (indicator == null) {
        _filterIndicatorId = null;
      } else if (_filterSectorId != null &&
          indicator.sectorId != _filterSectorId) {
        _filterIndicatorId = null;
      }
    }

    if (_filterPeriod != null &&
        !_catalog.entries.any((entry) => entry.period == _filterPeriod)) {
      _filterPeriod = null;
    }
  }

  void setFilterSector(String? sectorId) {
    _filterSectorId = sectorId;
    if (_filterIndicatorId != null) {
      final indicator = indicatorFor(_filterIndicatorId!);
      if (indicator == null || indicator.sectorId != sectorId) {
        _filterIndicatorId = null;
      }
    }
    notifyListeners();
  }

  void setFilterIndicator(String? indicatorId) {
    _filterIndicatorId = indicatorId;
    if (indicatorId != null) {
      final indicator = indicatorFor(indicatorId);
      if (indicator != null) {
        _filterSectorId = indicator.sectorId;
      }
    }
    notifyListeners();
  }

  void setFilterPeriod(String? period) {
    _filterPeriod = period;
    notifyListeners();
  }

  AnalyticsIndicator? indicatorFor(String indicatorId) {
    return _catalog.indicatorFor(indicatorId);
  }

  String sectorNameFor(String sectorId) => _catalog.sectorNameFor(sectorId);

  String indicatorNameFor(String indicatorId) =>
      _catalog.indicatorNameFor(indicatorId);

  List<AnalyticsIndicator> indicatorsForSector(String? sectorId) {
    return _catalog.indicatorsForSector(sectorId);
  }

  Future<void> createEntry({
    required String indicatorId,
    required String period,
    required double actualValue,
    double? targetValue,
    String? notes,
  }) async {
    await _service.createEntry(
      indicatorId: indicatorId,
      period: period,
      actualValue: actualValue,
      targetValue: targetValue,
      notes: notes,
    );
    await _onEntryMutated?.call();
  }

  Future<void> updateEntry(AnalyticsIndicatorEntry entry) async {
    final updated = await _service.updateEntry(entry);
    if (updated == null) return;

    await _onEntryMutated?.call();
  }

  Future<bool> deleteEntry(String id) async {
    final deleted = await _service.deleteEntry(id);
    if (!deleted) return false;

    await _onEntryMutated?.call();
    return true;
  }

  @override
  void dispose() {
    _catalog.removeListener(_handleCatalogChanged);
    super.dispose();
  }
}
