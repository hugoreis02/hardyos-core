import '../application/auth/auth_service.dart';
import '../application/organization_active_context.dart';
import '../infrastructure/auth/auth_datasource.dart';

/// Referências de runtime para observabilidade (somente leitura).
class ObservabilityRuntimeContext {
  const ObservabilityRuntimeContext({
    required this.authService,
    required this.authDatasource,
    required this.activeContext,
  });

  final AuthService authService;
  final AuthDatasource authDatasource;
  final OrganizationActiveContext activeContext;
}
