import 'package:flutter/material.dart';

/// Grupos de navegação interna do Hardy Analytics.
enum AnalyticsNavGroup {
  general('Geral'),
  intelligence('Inteligência'),
  structure('Estrutura'),
  operation('Operação'),
  management('Gerenciamento');

  const AnalyticsNavGroup(this.label);

  final String label;
}

/// Itens de navegação interna do Hardy Analytics.
enum AnalyticsNavItem {
  dashboard(
    label: 'Dashboard',
    icon: Icons.space_dashboard_outlined,
    group: AnalyticsNavGroup.general,
  ),
  dynamicDashboard(
    label: 'Dashboard Dinâmico',
    icon: Icons.auto_graph_outlined,
    group: AnalyticsNavGroup.intelligence,
  ),
  indicatorBuilder(
    label: 'Construtor de Indicadores',
    icon: Icons.add_chart_outlined,
    group: AnalyticsNavGroup.intelligence,
  ),
  sectors(
    label: 'Setores Corporativos',
    icon: Icons.account_tree_outlined,
    group: AnalyticsNavGroup.structure,
  ),
  indicators(
    label: 'Indicadores',
    icon: Icons.query_stats_outlined,
    group: AnalyticsNavGroup.structure,
  ),
  entries(
    label: 'Lançamentos',
    icon: Icons.post_add_outlined,
    group: AnalyticsNavGroup.operation,
  ),
  reports(
    label: 'Relatórios',
    icon: Icons.assessment_outlined,
    group: AnalyticsNavGroup.management,
  ),
  settings(
    label: 'Configurações',
    icon: Icons.settings_outlined,
    group: AnalyticsNavGroup.management,
  );

  const AnalyticsNavItem({
    required this.label,
    required this.icon,
    required this.group,
  });

  final String label;
  final IconData icon;
  final AnalyticsNavGroup group;

  static List<AnalyticsNavGroup> get orderedGroups => [
        AnalyticsNavGroup.general,
        AnalyticsNavGroup.intelligence,
        AnalyticsNavGroup.structure,
        AnalyticsNavGroup.operation,
        AnalyticsNavGroup.management,
      ];

  static List<AnalyticsNavItem> itemsForGroup(AnalyticsNavGroup group) {
    return AnalyticsNavItem.values
        .where((item) => item.group == group)
        .toList();
  }
}
