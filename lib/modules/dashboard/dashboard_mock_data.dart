import 'package:flutter/material.dart';

import '../../core/modules/module_registry.dart';
import '../../core/modules/module_status.dart';

/// Métrica mockada exibida no dashboard executivo.
class DashboardMetric {
  const DashboardMetric({
    required this.title,
    required this.value,
    this.variation,
    this.icon,
  });

  final String title;
  final String value;
  final double? variation;
  final IconData? icon;
}

/// Atividade recente mockada exibida no dashboard executivo.
class DashboardActivity {
  const DashboardActivity({
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
  });

  final String title;
  final String description;
  final String time;
  final IconData icon;
}

/// Insight operacional mockado exibido no centro de comando Hardy.
class DashboardInsight {
  const DashboardInsight({
    required this.message,
    required this.icon,
    required this.tone,
  });

  final String message;
  final IconData icon;
  final DashboardInsightTone tone;
}

/// Tom visual do insight operacional.
enum DashboardInsightTone { neutral, positive, alert }

/// Snapshot de inteligência operacional do Hardy.
class HardyIntelligenceSnapshot {
  const HardyIntelligenceSnapshot({
    required this.alerts,
    required this.recommendations,
    required this.automations,
  });

  final int alerts;
  final int recommendations;
  final int automations;
}

/// Ação estratégica mockada do Hardy Assistant por módulo.
class HardyQuickAction {
  const HardyQuickAction({
    required this.label,
    required this.icon,
    required this.description,
  });

  final String label;
  final IconData icon;
  final String description;
}

/// Aplicativo monitorado no ecossistema HardyOS.
class EcosystemMonitoredApp {
  const EcosystemMonitoredApp({
    required this.name,
    required this.isOnline,
  });

  final String name;
  final bool isOnline;
}

/// Indicador rápido mockado do módulo atual.
class ModuleQuickIndicator {
  const ModuleQuickIndicator({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;
}

/// Dados mockados do dashboard por módulo.
abstract final class DashboardMockData {
  /// Itens de atividade do núcleo Hardy.
  static const List<String> hardyNucleusActivities = [
    'Monitorando ecossistema',
    'Analisando indicadores',
    'Processando automações',
    'Verificando integrações',
    'Atualizando métricas',
  ];

  /// Aplicativos monitorados pelo Hardy — derivado do Module Registry.
  static List<EcosystemMonitoredApp> get monitoredApps =>
      ModuleRegistry.ecosystemMonitoredModules
          .map(
            (module) => EcosystemMonitoredApp(
              name: module.name,
              isOnline: module.status == ModuleStatus.active,
            ),
          )
          .toList(growable: false);

  /// Botões rápidos da área de comando do Hardy.
  static List<String> get hardyQuickCommands => [
        'Ecossistema',
        ...ModuleRegistry.ecosystemMonitoredModules.map((module) => module.name),
      ];

  static List<DashboardMetric> metricsFor(String moduleId) {
    return _metrics[moduleId] ?? _metrics[ModuleRegistry.central.id]!;
  }

  static List<DashboardActivity> activitiesFor(String moduleId) {
    return _activities[moduleId] ?? _activities[ModuleRegistry.central.id]!;
  }

  static DashboardInsight insightFor(String moduleId) {
    return _insights[moduleId] ?? _insights[ModuleRegistry.central.id]!;
  }

  static HardyIntelligenceSnapshot intelligenceFor(String moduleId) {
    return _intelligence[moduleId] ??
        _intelligence[ModuleRegistry.central.id]!;
  }

  static List<HardyQuickAction> quickActionsFor(String moduleId) {
    return _quickActions[moduleId] ?? _defaultQuickActions;
  }

  static const List<HardyQuickAction> _defaultQuickActions = [
    HardyQuickAction(
      label: 'Abrir Central',
      icon: Icons.space_dashboard_outlined,
      description: 'Acessar o centro de comando',
    ),
    HardyQuickAction(
      label: 'Consultar Indicadores',
      icon: Icons.insights_outlined,
      description: 'Explorar KPIs do ecossistema',
    ),
    HardyQuickAction(
      label: 'Gerenciar Organizações',
      icon: Icons.business_outlined,
      description: 'Visualizar PF e PJ cadastradas',
    ),
    HardyQuickAction(
      label: 'Explorar Marketplace',
      icon: Icons.storefront_outlined,
      description: 'Contratar aplicativos do HardyOS',
    ),
  ];

  static const Map<String, HardyIntelligenceSnapshot> _intelligence = {
    'central': HardyIntelligenceSnapshot(
      alerts: 0,
      recommendations: 2,
      automations: 1,
    ),
    'empresas': HardyIntelligenceSnapshot(
      alerts: 0,
      recommendations: 1,
      automations: 0,
    ),
    'setores_corporativos': HardyIntelligenceSnapshot(
      alerts: 0,
      recommendations: 1,
      automations: 0,
    ),
    'usuarios': HardyIntelligenceSnapshot(
      alerts: 0,
      recommendations: 1,
      automations: 0,
    ),
    'analytics': HardyIntelligenceSnapshot(
      alerts: 0,
      recommendations: 3,
      automations: 2,
    ),
    'marketplace': HardyIntelligenceSnapshot(
      alerts: 0,
      recommendations: 1,
      automations: 0,
    ),
  };

  static List<ModuleQuickIndicator> quickIndicatorsFor(String moduleId) {
    return _quickIndicators[moduleId] ??
        _quickIndicators[ModuleRegistry.central.id]!;
  }

  static const Map<String, DashboardInsight> _insights = {
    'central': DashboardInsight(
      message: 'Ecossistema HardyOS operando dentro dos parâmetros.',
      icon: Icons.check_circle_outline,
      tone: DashboardInsightTone.neutral,
    ),
    'empresas': DashboardInsight(
      message: 'Organizações PF e PJ prontas para evolução estrutural.',
      icon: Icons.business_outlined,
      tone: DashboardInsightTone.positive,
    ),
    'setores_corporativos': DashboardInsight(
      message: 'Estrutura organizacional vinculada às organizações.',
      icon: Icons.account_tree_outlined,
      tone: DashboardInsightTone.positive,
    ),
    'usuarios': DashboardInsight(
      message: 'Hierarquia organizacional completa com usuários vinculados.',
      icon: Icons.group_outlined,
      tone: DashboardInsightTone.positive,
    ),
    'analytics': DashboardInsight(
      message: '3 oportunidades identificadas nos indicadores de conversão.',
      icon: Icons.lightbulb_outline,
      tone: DashboardInsightTone.positive,
    ),
    'marketplace': DashboardInsight(
      message: 'Novos aplicativos estarão disponíveis em breve.',
      icon: Icons.storefront_outlined,
      tone: DashboardInsightTone.neutral,
    ),
  };

  static const Map<String, List<ModuleQuickIndicator>> _quickIndicators = {
    'central': [
      ModuleQuickIndicator(
        label: 'Módulos',
        value: '6',
        icon: Icons.apps_outlined,
      ),
      ModuleQuickIndicator(
        label: 'Organizações',
        value: '2',
        icon: Icons.business_outlined,
      ),
      ModuleQuickIndicator(
        label: 'Apps Ativos',
        value: '2',
        icon: Icons.insights_outlined,
      ),
    ],
    'empresas': [
      ModuleQuickIndicator(
        label: 'Organizações',
        value: '2',
        icon: Icons.business_outlined,
      ),
      ModuleQuickIndicator(
        label: 'Setores Corp.',
        value: '5',
        icon: Icons.account_tree_outlined,
      ),
      ModuleQuickIndicator(
        label: 'Usuários',
        value: '12',
        icon: Icons.group_outlined,
      ),
    ],
    'usuarios': [
      ModuleQuickIndicator(
        label: 'Usuários',
        value: '12',
        icon: Icons.group_outlined,
      ),
      ModuleQuickIndicator(
        label: 'Ativos',
        value: '10',
        icon: Icons.check_circle_outline,
      ),
      ModuleQuickIndicator(
        label: 'Organizações',
        value: '2',
        icon: Icons.business_outlined,
      ),
    ],
    'setores_corporativos': [
      ModuleQuickIndicator(
        label: 'Setores',
        value: '5',
        icon: Icons.account_tree_outlined,
      ),
      ModuleQuickIndicator(
        label: 'Ativos',
        value: '4',
        icon: Icons.check_circle_outline,
      ),
      ModuleQuickIndicator(
        label: 'Organizações',
        value: '2',
        icon: Icons.business_outlined,
      ),
    ],
    'analytics': [
      ModuleQuickIndicator(
        label: 'Consultas',
        value: '1.284',
        icon: Icons.query_stats_outlined,
      ),
      ModuleQuickIndicator(
        label: 'Relatórios',
        value: '86',
        icon: Icons.assessment_outlined,
      ),
      ModuleQuickIndicator(
        label: 'Fontes',
        value: '14',
        icon: Icons.hub_outlined,
      ),
    ],
    'marketplace': [
      ModuleQuickIndicator(
        label: 'Disponíveis',
        value: '0',
        icon: Icons.storefront_outlined,
      ),
      ModuleQuickIndicator(
        label: 'Contratados',
        value: '1',
        icon: Icons.insights_outlined,
      ),
      ModuleQuickIndicator(
        label: 'Em breve',
        value: '—',
        icon: Icons.schedule_outlined,
      ),
    ],
  };

  static const Map<String, List<HardyQuickAction>> _quickActions = {
    'analytics': [
      HardyQuickAction(
        label: 'Consultar Indicadores',
        icon: Icons.insights_outlined,
        description: 'Explorar KPIs do Hardy Analytics',
      ),
      HardyQuickAction(
        label: 'Criar Relatório',
        icon: Icons.assessment_outlined,
        description: 'Gerar análise executiva',
      ),
    ],
  };

  static const Map<String, List<DashboardMetric>> _metrics = {
    'central': [
      DashboardMetric(
        title: 'Módulos Visíveis',
        value: '5',
        variation: 0,
        icon: Icons.apps_outlined,
      ),
      DashboardMetric(
        title: 'Organizações',
        value: '2',
        variation: 0,
        icon: Icons.business_outlined,
      ),
      DashboardMetric(
        title: 'Apps Ativos',
        value: '2',
        variation: 0,
        icon: Icons.insights_outlined,
      ),
      DashboardMetric(
        title: 'Automações',
        value: '1',
        variation: 0,
        icon: Icons.bolt_outlined,
      ),
    ],
    'empresas': [
      DashboardMetric(
        title: 'Organizações',
        value: '2',
        variation: 0,
        icon: Icons.business_outlined,
      ),
      DashboardMetric(
        title: 'Pessoa Jurídica',
        value: '2',
        variation: 0,
        icon: Icons.corporate_fare_outlined,
      ),
      DashboardMetric(
        title: 'Setores Corporativos',
        value: '5',
        variation: 0,
        icon: Icons.account_tree_outlined,
      ),
      DashboardMetric(
        title: 'Usuários',
        value: '12',
        variation: 0,
        icon: Icons.group_outlined,
      ),
    ],
    'usuarios': [
      DashboardMetric(
        title: 'Usuários Cadastrados',
        value: '12',
        variation: 0,
        icon: Icons.group_outlined,
      ),
      DashboardMetric(
        title: 'Usuários Ativos',
        value: '10',
        variation: 0,
        icon: Icons.check_circle_outline,
      ),
      DashboardMetric(
        title: 'Organizações',
        value: '2',
        variation: 0,
        icon: Icons.business_outlined,
      ),
      DashboardMetric(
        title: 'Setores Vinculados',
        value: '5',
        variation: 0,
        icon: Icons.account_tree_outlined,
      ),
    ],
    'setores_corporativos': [
      DashboardMetric(
        title: 'Setores Cadastrados',
        value: '5',
        variation: 0,
        icon: Icons.account_tree_outlined,
      ),
      DashboardMetric(
        title: 'Setores Ativos',
        value: '4',
        variation: 0,
        icon: Icons.check_circle_outline,
      ),
      DashboardMetric(
        title: 'Organizações',
        value: '2',
        variation: 0,
        icon: Icons.business_outlined,
      ),
      DashboardMetric(
        title: 'Usuários',
        value: '12',
        variation: 0,
        icon: Icons.group_outlined,
      ),
    ],
    'analytics': [
      DashboardMetric(
        title: 'Consultas Executadas',
        value: '1.284',
        variation: 18.4,
        icon: Icons.query_stats_outlined,
      ),
      DashboardMetric(
        title: 'Relatórios Gerados',
        value: '86',
        variation: 12.1,
        icon: Icons.assessment_outlined,
      ),
      DashboardMetric(
        title: 'Fontes Conectadas',
        value: '14',
        variation: 5.0,
        icon: Icons.hub_outlined,
      ),
      DashboardMetric(
        title: 'Exportações',
        value: '312',
        variation: 9.7,
        icon: Icons.file_download_outlined,
      ),
    ],
    'marketplace': [
      DashboardMetric(
        title: 'Apps Disponíveis',
        value: '0',
        variation: 0,
        icon: Icons.storefront_outlined,
      ),
      DashboardMetric(
        title: 'Contratados',
        value: '1',
        variation: 0,
        icon: Icons.insights_outlined,
      ),
      DashboardMetric(
        title: 'Em Desenvolvimento',
        value: '1',
        variation: 0,
        icon: Icons.construction_outlined,
      ),
      DashboardMetric(
        title: 'Atualizações',
        value: '0',
        variation: 0,
        icon: Icons.system_update_outlined,
      ),
    ],
  };

  static const Map<String, List<DashboardActivity>> _activities = {
    'central': [
      DashboardActivity(
        title: 'Ecossistema sincronizado',
        description: 'Launcher e Central Operacional alinhados.',
        time: 'Agora',
        icon: Icons.sync_outlined,
      ),
      DashboardActivity(
        title: 'Módulos verificados',
        description: 'Catálogo oficial do Module Registry.',
        time: 'Há 15 min',
        icon: Icons.apps_outlined,
      ),
      DashboardActivity(
        title: 'Organizações disponíveis',
        description: 'PF e PJ prontas para gestão visual.',
        time: 'Há 1h',
        icon: Icons.business_outlined,
      ),
      DashboardActivity(
        title: 'Hardy Analytics ativo',
        description: 'Indicadores operacionais em execução.',
        time: 'Há 2h',
        icon: Icons.insights_outlined,
      ),
    ],
    'empresas': [
      DashboardActivity(
        title: 'MIMEG cadastrada',
        description: 'Pessoa Jurídica com unidade principal.',
        time: 'Há 30 min',
        icon: Icons.business_outlined,
      ),
      DashboardActivity(
        title: 'Hardytech cadastrada',
        description: 'Pessoa Jurídica com unidade principal.',
        time: 'Há 1h',
        icon: Icons.business_outlined,
      ),
      DashboardActivity(
        title: 'Setores corporativos ativos',
        description: 'Estrutura organizacional vinculada às organizações.',
        time: 'Ativo',
        icon: Icons.account_tree_outlined,
      ),
      DashboardActivity(
        title: 'Usuários organizacionais',
        description: '12 usuários vinculados a setores corporativos.',
        time: 'Ativo',
        icon: Icons.group_outlined,
      ),
    ],
    'usuarios': [
      DashboardActivity(
        title: 'MIMEG — 7 usuários',
        description: 'Vinculados aos setores Comercial, Financeiro e Operações.',
        time: 'Ativo',
        icon: Icons.group_outlined,
      ),
      DashboardActivity(
        title: 'Hardytech — 5 usuários',
        description: 'Vinculados aos setores Engenharia e Suporte.',
        time: 'Ativo',
        icon: Icons.group_outlined,
      ),
      DashboardActivity(
        title: 'Perfis informativos',
        description: 'Master, Admin e Usuário sem regras de permissão.',
        time: 'Agora',
        icon: Icons.badge_outlined,
      ),
      DashboardActivity(
        title: 'Filtro por organização',
        description: 'Listagem reativa à organização selecionada.',
        time: 'Agora',
        icon: Icons.filter_alt_outlined,
      ),
    ],
    'setores_corporativos': [
      DashboardActivity(
        title: 'MIMEG — 3 setores',
        description: 'Comercial, Financeiro e Operações.',
        time: 'Ativo',
        icon: Icons.account_tree_outlined,
      ),
      DashboardActivity(
        title: 'Hardytech — 2 setores',
        description: 'Engenharia e Suporte.',
        time: 'Ativo',
        icon: Icons.account_tree_outlined,
      ),
      DashboardActivity(
        title: 'Filtro por organização',
        description: 'Listagem reativa à organização selecionada.',
        time: 'Agora',
        icon: Icons.filter_alt_outlined,
      ),
      DashboardActivity(
        title: 'Usuários vinculados',
        description: '12 usuários organizacionais cadastrados.',
        time: 'Ativo',
        icon: Icons.group_outlined,
      ),
    ],
    'analytics': [
      DashboardActivity(
        title: 'Relatório de vendas gerado',
        description: 'Análise mensal consolidada exportada.',
        time: 'Há 12 min',
        icon: Icons.assessment_outlined,
      ),
      DashboardActivity(
        title: 'Nova fonte conectada',
        description: 'Planilha Google Sheets sincronizada.',
        time: 'Há 45 min',
        icon: Icons.hub_outlined,
      ),
      DashboardActivity(
        title: 'Consulta executada',
        description: 'KPIs de conversão por canal.',
        time: 'Há 1h',
        icon: Icons.query_stats_outlined,
      ),
      DashboardActivity(
        title: 'Exportação concluída',
        description: 'Dashboard exportado em PDF.',
        time: 'Há 2h',
        icon: Icons.file_download_outlined,
      ),
    ],
    'marketplace': [
      DashboardActivity(
        title: 'Marketplace em construção',
        description: 'Contratação de apps em desenvolvimento.',
        time: 'Em breve',
        icon: Icons.storefront_outlined,
      ),
      DashboardActivity(
        title: 'Hardy Analytics contratado',
        description: 'Aplicativo ativo no ecossistema.',
        time: 'Ativo',
        icon: Icons.insights_outlined,
      ),
      DashboardActivity(
        title: 'Catálogo futuro',
        description: 'Novos apps serão exibidos aqui.',
        time: 'Planejado',
        icon: Icons.apps_outlined,
      ),
      DashboardActivity(
        title: 'Integração preparada',
        description: 'Base visual pronta para expansão.',
        time: 'Há 1d',
        icon: Icons.extension_outlined,
      ),
    ],
  };
}
