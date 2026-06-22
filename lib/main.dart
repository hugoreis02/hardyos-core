import 'package:flutter/material.dart';

import 'core/application/core_persistence_bootstrap.dart';
import 'core/application/core_production_bootstrap.dart';
import 'core/application/ecosystem_observability_bootstrap.dart';
import 'core/application/observability_runtime_context.dart';
import 'core/application/organization_active_context.dart';
import 'core/auth/auth_context.dart';
import 'core/design_system/theme/hardyos_theme.dart';
import 'core/modules/module_context.dart';
import 'core/organization/company_context.dart';
import 'core/organization/organization_context.dart';
import 'shared/auth/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CorePersistenceBootstrap.initialize();
  runApp(const HardyOsApp());
}

class HardyOsApp extends StatefulWidget {
  const HardyOsApp({super.key});

  @override
  State<HardyOsApp> createState() => _HardyOsAppState();
}

class _HardyOsAppState extends State<HardyOsApp> {
  late final OrganizationActiveContext _activeContext;
  late final CompanyContext _companyContext;
  late final AuthSessionContext _authSessionContext;
  late final OrganizationContext _organizationContext;
  late final ModuleContext _moduleContext;

  @override
  void initState() {
    super.initState();
    _activeContext = OrganizationActiveContext();
    CoreProductionBootstrap.bindActiveContext(_activeContext);
    _companyContext = CompanyContext(
      organizationRepository: CorePersistenceBootstrap.organizationRepository,
      activeContext: _activeContext,
    );
    _authSessionContext = AuthSessionContext(
      authService: CorePersistenceBootstrap.authService,
      activeContext: _activeContext,
      companyContext: _companyContext,
    );
    _companyContext.bindOrganizationSelection(
      _authSessionContext.selectOrganization,
    );
    _organizationContext = OrganizationContext(
      companyContext: _companyContext,
      corporateSectorRepository:
          CorePersistenceBootstrap.corporateSectorRepository,
      userRepository: CorePersistenceBootstrap.userRepository,
      activeContext: _activeContext,
    );
    _moduleContext = ModuleContext();
    EcosystemObservabilityBootstrap.bindRuntime(
      ObservabilityRuntimeContext(
        authService: CorePersistenceBootstrap.authService,
        authDatasource: CorePersistenceBootstrap.authDatasource,
        activeContext: _activeContext,
      ),
    );
    EcosystemObservabilityBootstrap.recordSystemStart();
    _authSessionContext.initialize();
  }

  @override
  void dispose() {
    EcosystemObservabilityBootstrap.dispose();
    _authSessionContext.dispose();
    _activeContext.dispose();
    _companyContext.dispose();
    _organizationContext.dispose();
    _moduleContext.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      authContext: _authSessionContext,
      child: CompanyScope(
        companyContext: _companyContext,
        child: OrganizationScope(
          organizationContext: _organizationContext,
          child: ModuleScope(
            moduleContext: _moduleContext,
            child: MaterialApp(
              title: 'HardyOS',
              debugShowCheckedModeBanner: false,
              theme: HardyOsTheme.dark,
              home: const AuthGate(),
            ),
          ),
        ),
      ),
    );
  }
}
