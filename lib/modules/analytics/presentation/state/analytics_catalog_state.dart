import 'dart:collection';

import 'package:flutter/material.dart';

import '../../../../core/organization/models/corporate_sector.dart';
import '../../../../core/organization/models/corporate_sector_status.dart';
import '../../../../core/organization/organization_context.dart';
import '../../application/analytics_service.dart';
import '../../domain/entities/analytics_indicator.dart';
import '../../domain/entities/analytics_indicator_entry.dart';

/// Estado compartilhado do Hardy Analytics — única fonte de verdade dos dados.
///
/// Setores corporativos vêm do [OrganizationContext].
/// Indicadores e lançamentos são carregados do repositório e filtrados
/// pela organização selecionada.
class AnalyticsCatalogState extends ChangeNotifier {
  AnalyticsCatalogState(
    this._service,
    this._organizationContext,
  ) {
    _organizationContext.addListener(_onOrganizationChanged);
  }

  final AnalyticsService _service;
  final OrganizationContext _organizationContext;

  int _revision = 0;
  int _sectorRevision = 0;

  bool _isLoadingIndicators = true;
  bool _isLoadingEntries = true;

  List<AnalyticsIndicator> _allIndicators = const [];
  List<AnalyticsIndicatorEntry> _allEntries = const [];

  int get revision => _revision;

  int get sectorRevision => _sectorRevision;

  String get sectorIdsSignature => corporateSectors
      .map((sector) => sector.id)
      .join(',');

  bool get isLoadingSectors => false;

  bool get isLoadingIndicators => _isLoadingIndicators;

  bool get isLoadingEntries => _isLoadingEntries;

  /// Setores corporativos da organização selecionada (fonte: Core).
  List<CorporateSector> get corporateSectors =>
      _organizationContext.corporateSectors;

  /// Setores ativos disponíveis para vincular novos indicadores.
  List<CorporateSector> get selectableSectors => corporateSectors
      .where((sector) => sector.status == CorporateSectorStatus.active)
      .toList();

  /// Alias de compatibilidade com consumidores existentes.
  List<CorporateSector> get sectors => corporateSectors;

  List<AnalyticsIndicator> get indicators => UnmodifiableListView(
        _allIndicators.where(_indicatorBelongsToCurrentOrganization),
      );

  List<AnalyticsIndicatorEntry> get entries => UnmodifiableListView(
        _allEntries.where(_entryBelongsToCurrentOrganization),
      );

  bool get hasSectors => selectableSectors.isNotEmpty;

  bool get hasCorporateSectors => corporateSectors.isNotEmpty;

  bool get hasIndicators => indicators.isNotEmpty;

  String? get selectedOrganizationId =>
      _organizationContext.selectedOrganization?.id;

  String? get selectedOrganizationName =>
      _organizationContext.selectedOrganization?.displayName;

  /// Carrega indicadores e lançamentos do repositório.
  Future<void> loadAll({bool showLoading = true}) async {
    if (showLoading) {
      _isLoadingIndicators = true;
      _isLoadingEntries = true;
      notifyListeners();
    }

    await _reloadAllData();

    if (showLoading) {
      _isLoadingIndicators = false;
      _isLoadingEntries = false;
    }
    notifyListeners();
  }

  Future<void> loadIndicators({bool showLoading = true}) async {
    if (showLoading) {
      _isLoadingIndicators = true;
      notifyListeners();
    }

    _allIndicators = await _service.getIndicators();
    _bumpRevision();

    if (showLoading) {
      _isLoadingIndicators = false;
    }
    notifyListeners();
  }

  Future<void> loadEntries({bool showLoading = true}) async {
    if (showLoading) {
      _isLoadingEntries = true;
      notifyListeners();
    }

    await _reloadAllData();

    if (showLoading) {
      _isLoadingEntries = false;
    }
    notifyListeners();
  }

  /// Recarrega indicadores e lançamentos sem estado de loading.
  Future<void> refreshAll() async {
    await _reloadAllData();
    notifyListeners();
  }

  AnalyticsIndicator? indicatorFor(String indicatorId) {
    for (final indicator in indicators) {
      if (indicator.id == indicatorId) return indicator;
    }
    return null;
  }

  String sectorNameFor(String sectorId) {
    final sector = _organizationContext.findCorporateSector(sectorId);
    if (sector == null) return 'Setor não encontrado';
    if (sector.status == CorporateSectorStatus.inactive) {
      return '${sector.name} (Inativo)';
    }
    return sector.name;
  }

  String indicatorNameFor(String indicatorId) {
    return indicatorFor(indicatorId)?.name ?? 'Indicador não encontrado';
  }

  int indicatorCountForSector(String sectorId) {
    return indicators
        .where((indicator) => indicator.sectorId == sectorId)
        .length;
  }

  List<AnalyticsIndicator> indicatorsForSector(String? sectorId) {
    if (sectorId == null) return indicators;
    return indicators
        .where((indicator) => indicator.sectorId == sectorId)
        .toList();
  }

  bool isValidSectorForIndicator(
    String sectorId, {
    bool requireActive = true,
  }) {
    final sector = _organizationContext.findCorporateSector(sectorId);
    if (sector == null) return false;

    final organizationId = selectedOrganizationId;
    if (organizationId == null || sector.organizationId != organizationId) {
      return false;
    }

    if (requireActive && sector.status != CorporateSectorStatus.active) {
      return false;
    }

    return true;
  }

  Future<void> _reloadAllData() async {
    final results = await Future.wait([
      _service.getEntries(),
      _service.getIndicators(),
    ]);

    _allEntries = results[0] as List<AnalyticsIndicatorEntry>;
    _allIndicators = results[1] as List<AnalyticsIndicator>;
    _bumpRevision();
  }

  void _onOrganizationChanged() {
    _sectorRevision++;
    loadAll(showLoading: false);
  }

  bool _indicatorBelongsToCurrentOrganization(AnalyticsIndicator indicator) {
    final organizationId = selectedOrganizationId;
    if (organizationId == null) return false;

    final sector = _organizationContext.findCorporateSector(indicator.sectorId);
    return sector != null && sector.organizationId == organizationId;
  }

  bool _entryBelongsToCurrentOrganization(AnalyticsIndicatorEntry entry) {
    final indicator = _allIndicators
        .where((item) => item.id == entry.indicatorId)
        .firstOrNull;
    if (indicator == null) return false;
    return _indicatorBelongsToCurrentOrganization(indicator);
  }

  void _bumpRevision() {
    _revision++;
  }

  @override
  void dispose() {
    _organizationContext.removeListener(_onOrganizationChanged);
    super.dispose();
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return null;
    return iterator.current;
  }
}
