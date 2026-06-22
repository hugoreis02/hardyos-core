import 'package:flutter/material.dart';

import '../../../core/auth/auth_context.dart';
import '../../../core/organization/company_context.dart';
import '../../../core/organization/organization_context.dart';
import 'analytics_module.dart';
import 'presentation/coordinators/analytics_data_coordinator.dart';
import 'presentation/controllers/analytics_indicator_controller.dart';
import 'presentation/controllers/analytics_controller.dart';
import 'presentation/controllers/entries_controller.dart';
import 'presentation/controllers/indicators_controller.dart';
import 'presentation/models/analytics_nav_item.dart';
import 'presentation/pages/dynamic_analytics_dashboard_page.dart';
import 'presentation/pages/indicator_builder_page.dart';
import 'presentation/pages/analytics_home_page.dart';
import 'presentation/pages/analytics_placeholder_page.dart';
import 'presentation/pages/corporate_sectors_overview_page.dart';
import 'presentation/pages/entries_page.dart';
import 'presentation/pages/indicators_page.dart';
import 'presentation/state/analytics_catalog_state.dart';
import 'presentation/widgets/analytics_module_layout.dart';
import '../../shared/layout/hardyos_shell.dart';

/// Conteúdo do Hardy Analytics para a área de trabalho do HardyOS.
class AnalyticsWorkspaceContent extends StatefulWidget {
  const AnalyticsWorkspaceContent({super.key});

  @override
  State<AnalyticsWorkspaceContent> createState() =>
      _AnalyticsWorkspaceContentState();
}

class _AnalyticsWorkspaceContentState extends State<AnalyticsWorkspaceContent> {
  AnalyticsCatalogState? _catalog;
  AnalyticsController? _dashboardController;
  AnalyticsIndicatorController? _dynamicIndicatorController;
  IndicatorsController? _indicatorsController;
  EntriesController? _entriesController;
  AnalyticsNavItem _selectedNavItem = AnalyticsNavItem.dashboard;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureInitialized();
  }

  void _ensureInitialized() {
    if (_catalog != null) return;

    final organizationContext = OrganizationScope.of(context);
    final activeContext = CompanyScope.read(context).activeContext;
    final service = AnalyticsModule.createService(
      activeContext: activeContext,
      authSession: AuthScope.read(context),
    );
    final queryService = AnalyticsModule.createQueryService(
      activeContext: activeContext,
    );
    final indicatorService = AnalyticsModule.createIndicatorService(
      activeContext: activeContext,
      authSession: AuthScope.read(context),
    );
    final catalog = AnalyticsCatalogState(service, organizationContext);
    final dashboardController = AnalyticsController(
      catalog: catalog,
      queryService: queryService,
    );
    final dynamicIndicatorController = AnalyticsIndicatorController(
      indicatorService: indicatorService,
      queryService: queryService,
    );
    final indicatorsController = IndicatorsController(
      service: service,
      catalog: catalog,
    );
    final entriesController = EntriesController(
      service: service,
      catalog: catalog,
    );
    final dataCoordinator = AnalyticsDataCoordinator(catalog: catalog);

    indicatorsController.configureMutationSync(
      dataCoordinator.syncAfterIndicatorMutation,
    );
    entriesController.configureMutationSync(
      dataCoordinator.syncAfterEntryMutation,
    );

    _catalog = catalog;
    _dashboardController = dashboardController;
    _dynamicIndicatorController = dynamicIndicatorController;
    _indicatorsController = indicatorsController;
    _entriesController = entriesController;

    Future.microtask(_loadInitialData);
  }

  Future<void> _loadInitialData() async {
    await _catalog?.loadAll();
    await Future.wait([
      _dashboardController?.load() ?? Future.value(),
      _dynamicIndicatorController?.load() ?? Future.value(),
    ]);
  }

  @override
  void dispose() {
    _dashboardController?.dispose();
    _dynamicIndicatorController?.dispose();
    _indicatorsController?.dispose();
    _entriesController?.dispose();
    _catalog?.dispose();
    super.dispose();
  }

  void _onNavItemSelected(AnalyticsNavItem item) {
    if (_selectedNavItem == item) return;
    if (item != AnalyticsNavItem.indicators) {
      _indicatorsController?.clearSectorFilter();
    }
    setState(() => _selectedNavItem = item);
    if (item == AnalyticsNavItem.dynamicDashboard ||
        item == AnalyticsNavItem.indicatorBuilder) {
      _dynamicIndicatorController?.load();
    }
  }

  void _navigateToIndicatorsWithSector(String sectorId) {
    _indicatorsController?.setFilterSector(sectorId);
    setState(() => _selectedNavItem = AnalyticsNavItem.indicators);
  }

  Widget _buildContent() {
    final catalog = _catalog!;
    final dashboardController = _dashboardController!;
    final indicatorsController = _indicatorsController!;
    final entriesController = _entriesController!;

    final dynamicIndicatorController = _dynamicIndicatorController!;

    return switch (_selectedNavItem) {
      AnalyticsNavItem.dashboard => AnalyticsHomePage(
          controller: dashboardController,
          onSectorSelected: _navigateToIndicatorsWithSector,
        ),
      AnalyticsNavItem.dynamicDashboard => DynamicAnalyticsDashboardPage(
          controller: dynamicIndicatorController,
        ),
      AnalyticsNavItem.indicatorBuilder => IndicatorBuilderPage(
          controller: dynamicIndicatorController,
        ),
      AnalyticsNavItem.sectors =>
        CorporateSectorsOverviewPage(catalog: catalog),
      AnalyticsNavItem.indicators =>
        IndicatorsPage(controller: indicatorsController),
      AnalyticsNavItem.entries =>
        EntriesPage(controller: entriesController),
      AnalyticsNavItem.reports => const AnalyticsPlaceholderPage(
          title: 'Relatórios',
          subtitle: 'Relatórios analíticos do ecossistema.',
          icon: Icons.assessment_outlined,
        ),
      AnalyticsNavItem.settings => const AnalyticsPlaceholderPage(
          title: 'Configurações',
          subtitle: 'Preferências do Hardy Analytics.',
          icon: Icons.settings_outlined,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    _ensureInitialized();

    return AnalyticsModuleLayout(
      selectedItem: _selectedNavItem,
      onItemSelected: _onNavItemSelected,
      catalog: _catalog!,
      child: _buildContent(),
    );
  }
}

/// Página raiz do aplicativo Hardy Analytics.
class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const HardyOsShell(
      child: AnalyticsWorkspaceContent(),
    );
  }
}
