import 'package:flutter/material.dart';

import 'data/models/analytics_indicator_model.dart';
import 'data/models/metric_model.dart';
import 'data/models/report_model.dart';
import 'domain/entities/indicator_unit.dart';
import 'presentation/models/analytics_activity_item.dart';

export 'presentation/models/analytics_activity_item.dart'
    show AnalyticsActivityItem;

/// Indicador estratégico simulado exibido na home do Hardy Analytics.
class AnalyticsStrategicIndicatorItem {
  const AnalyticsStrategicIndicatorItem({
    required this.label,
    required this.value,
    required this.trend,
    required this.icon,
  });

  final String label;
  final String value;
  final String trend;
  final IconData icon;
}

/// KPI demonstrativo exibido na home do Hardy Analytics.
class AnalyticsKpiItem {
  const AnalyticsKpiItem({
    required this.title,
    required this.value,
    required this.icon,
    this.variation,
  });

  final String title;
  final String value;
  final IconData icon;
  final double? variation;
}

/// Dados mockados do Hardy Analytics para a fundação do módulo.
abstract final class AnalyticsMockData {
  static List<AnalyticsIndicatorModel> get initialIndicators => [
        AnalyticsIndicatorModel(
          id: 'indicator-mimeg-faturamento',
          name: 'Faturamento',
          description: 'Receita total do setor comercial.',
          sectorId: 'sector-mimeg-comercial',
          unit: IndicatorUnit.currency,
          createdAt: DateTime(2026, 2, 1, 9, 0),
          updatedAt: DateTime(2026, 2, 1, 9, 0),
        ),
        AnalyticsIndicatorModel(
          id: 'indicator-mimeg-conversao',
          name: 'Conversão',
          description: 'Taxa de conversão de oportunidades.',
          sectorId: 'sector-mimeg-comercial',
          unit: IndicatorUnit.percentage,
          createdAt: DateTime(2026, 2, 2, 10, 0),
          updatedAt: DateTime(2026, 2, 2, 10, 0),
        ),
        AnalyticsIndicatorModel(
          id: 'indicator-mimeg-fluxo-caixa',
          name: 'Fluxo de Caixa',
          description: 'Movimentação financeira consolidada.',
          sectorId: 'sector-mimeg-financeiro',
          unit: IndicatorUnit.currency,
          createdAt: DateTime(2026, 2, 3, 11, 0),
          updatedAt: DateTime(2026, 2, 3, 11, 0),
        ),
        AnalyticsIndicatorModel(
          id: 'indicator-hardytech-projetos',
          name: 'Projetos Entregues',
          description: 'Quantidade de projetos concluídos no período.',
          sectorId: 'sector-hardytech-engenharia',
          unit: IndicatorUnit.number,
          createdAt: DateTime(2026, 2, 4, 9, 0),
          updatedAt: DateTime(2026, 2, 4, 9, 0),
        ),
        AnalyticsIndicatorModel(
          id: 'indicator-hardytech-tickets',
          name: 'Tickets Resolvidos',
          description: 'Volume de atendimentos concluídos pelo suporte.',
          sectorId: 'sector-hardytech-suporte',
          unit: IndicatorUnit.number,
          createdAt: DateTime(2026, 2, 5, 10, 0),
          updatedAt: DateTime(2026, 2, 5, 10, 0),
        ),
      ];

  /// Indicadores iniciais para compatibilidade com consumidores existentes.
  static List<AnalyticsIndicatorModel> get indicators => initialIndicators;

  static const List<MetricModel> metrics = [
    MetricModel(
      id: 'revenue',
      title: 'Receita',
      value: 'R\$ 1,2M',
      variationPercent: 18.4,
    ),
    MetricModel(
      id: 'growth',
      title: 'Crescimento',
      value: '24,8%',
      variationPercent: 4.1,
    ),
    MetricModel(
      id: 'indicators_count',
      title: 'Indicadores',
      value: '48',
      variationPercent: 6.0,
    ),
    MetricModel(
      id: 'reports_count',
      title: 'Relatórios',
      value: '86',
      variationPercent: 12.1,
    ),
  ];

  static final List<ReportModel> reports = [
    ReportModel(
      id: 'sales_monthly',
      title: 'Relatório de Vendas Mensal',
      description: 'Consolidação de receita e conversão por canal.',
      generatedAt: DateTime(2026, 6, 15, 9, 30),
      status: 'Concluído',
    ),
    ReportModel(
      id: 'operations_weekly',
      title: 'Painel Operacional Semanal',
      description: 'Indicadores de eficiência e produtividade.',
      generatedAt: DateTime(2026, 6, 14, 16, 0),
      status: 'Concluído',
    ),
    ReportModel(
      id: 'finance_snapshot',
      title: 'Snapshot Financeiro',
      description: 'Visão executiva do fluxo de caixa.',
      generatedAt: DateTime(2026, 6, 13, 11, 15),
      status: 'Em revisão',
    ),
  ];

  static const List<AnalyticsKpiItem> homeKpis = [
    AnalyticsKpiItem(
      title: 'Receita',
      value: 'R\$ 1,2M',
      icon: Icons.payments_outlined,
      variation: 18.4,
    ),
    AnalyticsKpiItem(
      title: 'Crescimento',
      value: '24,8%',
      icon: Icons.trending_up,
      variation: 4.1,
    ),
    AnalyticsKpiItem(
      title: 'Indicadores',
      value: '48',
      icon: Icons.query_stats_outlined,
      variation: 6.0,
    ),
    AnalyticsKpiItem(
      title: 'Relatórios',
      value: '86',
      icon: Icons.assessment_outlined,
      variation: 12.1,
    ),
  ];

  static const List<AnalyticsActivityItem> recentActivities = [
    AnalyticsActivityItem(
      title: 'Relatório de vendas gerado',
      description: 'Análise mensal consolidada exportada.',
      time: 'Há 12 min',
      icon: Icons.assessment_outlined,
    ),
    AnalyticsActivityItem(
      title: 'Indicador atualizado',
      description: 'Taxa de conversão recalculada por canal.',
      time: 'Há 45 min',
      icon: Icons.query_stats_outlined,
    ),
    AnalyticsActivityItem(
      title: 'Dashboard sincronizado',
      description: 'KPIs do ecossistema HardyOS atualizados.',
      time: 'Há 1h',
      icon: Icons.sync_outlined,
    ),
    AnalyticsActivityItem(
      title: 'Exportação concluída',
      description: 'Painel executivo exportado em PDF.',
      time: 'Há 2h',
      icon: Icons.file_download_outlined,
    ),
  ];

  static const List<AnalyticsStrategicIndicatorItem> strategicIndicators = [
    AnalyticsStrategicIndicatorItem(
      label: 'Receita Recorrente',
      value: 'R\$ 842k',
      trend: '+12,4%',
      icon: Icons.autorenew_outlined,
    ),
    AnalyticsStrategicIndicatorItem(
      label: 'Retenção de Clientes',
      value: '91,2%',
      trend: '+2,1%',
      icon: Icons.people_outline,
    ),
    AnalyticsStrategicIndicatorItem(
      label: 'Ticket Médio',
      value: 'R\$ 3.480',
      trend: '+5,8%',
      icon: Icons.receipt_long_outlined,
    ),
    AnalyticsStrategicIndicatorItem(
      label: 'Eficiência Operacional',
      value: '92,0%',
      trend: 'Estável',
      icon: Icons.speed_outlined,
    ),
  ];
}
