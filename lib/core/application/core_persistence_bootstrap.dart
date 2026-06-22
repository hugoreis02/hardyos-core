import '../../infrastructure/supabase/supabase.dart';
import '../domain/repositories/corporate_sector_repository.dart';
import '../domain/repositories/organization_membership_repository.dart';
import '../domain/repositories/organization_repository.dart';
import '../domain/repositories/user_repository.dart';
import '../infrastructure/auth/auth_datasource.dart';
import '../infrastructure/auth/mock_auth_datasource.dart';
import '../infrastructure/auth/supabase_auth_datasource.dart';
import '../infrastructure/repositories/corporate_sector_repository_impl.dart';
import '../infrastructure/repositories/organization_membership_repository_impl.dart';
import '../infrastructure/repositories/organization_repository_impl.dart';
import '../infrastructure/repositories/user_repository_impl.dart';
import 'auth/auth_service.dart';
import 'core_production_bootstrap.dart';

/// Bootstrap de persistência do Core HardyOS.
abstract final class CorePersistenceBootstrap {
  static OrganizationRepository? _organizationRepository;
  static CorporateSectorRepository? _corporateSectorRepository;
  static UserRepository? _userRepository;
  static OrganizationMembershipRepository? _membershipRepository;
  static AuthDatasource? _authDatasource;
  static AuthService? _authService;

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static bool get usesSupabase => SupabaseConfig.isConfigured;

  static OrganizationRepository get organizationRepository {
    _ensureInitialized();
    return _organizationRepository!;
  }

  static CorporateSectorRepository get corporateSectorRepository {
    _ensureInitialized();
    return _corporateSectorRepository!;
  }

  static UserRepository get userRepository {
    _ensureInitialized();
    return _userRepository!;
  }

  static OrganizationMembershipRepository get membershipRepository {
    _ensureInitialized();
    return _membershipRepository!;
  }

  static AuthDatasource get authDatasource {
    _ensureInitialized();
    return _authDatasource!;
  }

  static AuthService get authService {
    _ensureInitialized();
    return _authService!;
  }

  static Future<void> initialize() async {
    if (_initialized) return;

    if (SupabaseConfig.isConfigured) {
      await HardyOsSupabaseClient.instance.initialize();
    }

    _organizationRepository = OrganizationRepositoryImpl(
      useSupabase: SupabaseConfig.isConfigured,
    );
    _corporateSectorRepository = CorporateSectorRepositoryImpl(
      useSupabase: SupabaseConfig.isConfigured,
    );
    _userRepository = UserRepositoryImpl(
      useSupabase: SupabaseConfig.isConfigured,
    );
    _membershipRepository = OrganizationMembershipRepositoryImpl(
      useSupabase: SupabaseConfig.isConfigured,
    );
    _authDatasource = SupabaseConfig.isConfigured
        ? SupabaseAuthDatasource()
        : MockAuthDatasource();
    _authService = AuthService(
      authDatasource: _authDatasource!,
      userRepository: _userRepository!,
      membershipRepository: _membershipRepository!,
      organizationRepository: _organizationRepository!,
    );

    await CoreProductionBootstrap.initialize(
      useSupabase: SupabaseConfig.isConfigured,
    );

    _initialized = true;
  }

  static void _ensureInitialized() {
    if (!_initialized) {
      throw StateError(
        'CorePersistenceBootstrap não inicializado. '
        'Chame CorePersistenceBootstrap.initialize() no bootstrap.',
      );
    }
  }
}
