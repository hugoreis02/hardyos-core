import 'package:flutter/material.dart';

import '../../application/analytics_indicator_service.dart';
import '../../application/analytics_query_service.dart';
import '../../domain/entities/analytics_indicator_definition.dart';
import '../../domain/entities/analytics_indicator_execution_result.dart';
import '../../domain/entities/analytics_indicator_source_type.dart';
import '../../domain/entities/analytics_metric_type.dart';
import '../../domain/entities/analytics_visualization_type.dart';

/// Estado de um indicador dinâmico com resultado executado.
class DynamicIndicatorViewModel {
  const DynamicIndicatorViewModel({
    required this.definition,
    required this.result,
    this.isLoading = false,
    this.errorMessage,
  });

  final AnalyticsIndicatorDefinition definition;
  final AnalyticsIndicatorExecutionResult result;
  final bool isLoading;
  final String? errorMessage;

  DynamicIndicatorViewModel copyWith({
    AnalyticsIndicatorDefinition? definition,
    AnalyticsIndicatorExecutionResult? result,
    bool? isLoading,
    String? errorMessage,
  }) {
    return DynamicIndicatorViewModel(
      definition: definition ?? this.definition,
      result: result ?? this.result,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

/// Controlador do construtor e dashboard dinâmico (Fase 7.3).
class AnalyticsIndicatorController extends ChangeNotifier {
  AnalyticsIndicatorController({
    required AnalyticsIndicatorService indicatorService,
    required AnalyticsQueryService queryService,
  })  : _indicatorService = indicatorService,
        _queryService = queryService;

  final AnalyticsIndicatorService _indicatorService;
  final AnalyticsQueryService _queryService;

  bool _isLoading = false;
  String? _errorMessage;
  List<AnalyticsIndicatorDefinition> _definitions = const [];
  final Map<String, DynamicIndicatorViewModel> _viewModels = {};

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  List<AnalyticsIndicatorDefinition> get definitions =>
      List.unmodifiable(_definitions);

  List<DynamicIndicatorViewModel> get viewModels =>
      _definitions
          .map(
            (definition) =>
                _viewModels[definition.id] ??
                DynamicIndicatorViewModel(
                  definition: definition,
                  result: AnalyticsIndicatorExecutionResult.empty(),
                ),
          )
          .toList(growable: false);

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _definitions = await _indicatorService.getIndicatorsByOrganization();
      await _executeAllDefinitions();
    } catch (error) {
      _errorMessage = error.toString();
      _definitions = const [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createIndicator({
    required String name,
    required String description,
    required AnalyticsIndicatorSourceType sourceType,
    required AnalyticsMetricType metricType,
    String? groupBy,
    Map<String, dynamic> filters = const {},
    required AnalyticsVisualizationType visualizationType,
  }) async {
    _errorMessage = null;
    final created = await _indicatorService.createIndicator(
      name: name,
      description: description,
      sourceType: sourceType,
      metricType: metricType,
      groupBy: groupBy,
      filters: filters,
      visualizationType: visualizationType,
    );

    _definitions = [created, ..._definitions];
    await _executeDefinition(created);
    notifyListeners();
  }

  Future<void> updateIndicator(AnalyticsIndicatorDefinition definition) async {
    _errorMessage = null;
    final updated = await _indicatorService.updateIndicator(definition);
    if (updated == null) return;

    _definitions = _definitions
        .map((item) => item.id == updated.id ? updated : item)
        .toList(growable: false);
    await _executeDefinition(updated);
    notifyListeners();
  }

  Future<void> deleteIndicator(String id) async {
    _errorMessage = null;
    final deleted = await _indicatorService.deleteIndicator(id);
    if (!deleted) return;

    _definitions = _definitions.where((item) => item.id != id).toList();
    _viewModels.remove(id);
    notifyListeners();
  }

  Future<void> refreshExecutions() async {
    await _executeAllDefinitions();
    notifyListeners();
  }

  Future<void> _executeAllDefinitions() async {
    for (final definition in _definitions) {
      await _executeDefinition(definition);
    }
  }

  Future<void> _executeDefinition(
    AnalyticsIndicatorDefinition definition,
  ) async {
    _viewModels[definition.id] = DynamicIndicatorViewModel(
      definition: definition,
      result: AnalyticsIndicatorExecutionResult.empty(),
      isLoading: true,
    );
    notifyListeners();

    try {
      final result = await _queryService.executeIndicator(definition);
      _viewModels[definition.id] = DynamicIndicatorViewModel(
        definition: definition,
        result: result,
      );
    } catch (error) {
      _viewModels[definition.id] = DynamicIndicatorViewModel(
        definition: definition,
        result: AnalyticsIndicatorExecutionResult.empty(),
        errorMessage: error.toString(),
      );
    }
  }
}
