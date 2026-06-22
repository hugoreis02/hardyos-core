import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/organization.dart';
import '../../domain/entities/user.dart';
import '../../infrastructure/auth/auth_credentials.dart';
import '../../infrastructure/observability/core_audit_context.dart';
import '../../infrastructure/observability/hardyos_logger.dart';
import '../../infrastructure/tenant/context_synchronization_guard.dart';
import '../../infrastructure/tenant/session_organization_registry.dart';
import '../../organization/company_context.dart';
import '../organization_active_context.dart';
import 'auth_service.dart';
import 'models/auth_session.dart';

/// Estado global de sessão autenticada do HardyOS.
class AuthSessionContext extends ChangeNotifier {
  AuthSessionContext({
    required AuthService authService,
    required OrganizationActiveContext activeContext,
    required CompanyContext companyContext,
  })  : _authService = authService,
        _activeContext = activeContext,
        _companyContext = companyContext;

  final AuthService _authService;
  final OrganizationActiveContext _activeContext;
  final CompanyContext _companyContext;

  AuthSession _session = AuthSession.unauthenticated();
  StreamSubscription<AuthCredentials?>? _authSubscription;
  bool _isLoading = false;
  String? _lastError;

  AuthSession get session => _session;

  User? get coreUser => _session.isAuthenticated ? _session.coreUser : null;

  AuthSessionStatus get status => _session.status;

  bool get isAuthenticated => _session.isAuthenticated;

  bool get canAccessWorkspace =>
      _session.status == AuthSessionStatus.authenticated;

  bool get isLoading => _isLoading;

  String? get lastError => _lastError;

  List<Organization> get availableOrganizations =>
      _session.availableOrganizations;

  OrganizationActiveContext get activeContext => _activeContext;

  Future<void> initialize() async {
    _authSubscription ??=
        _authService.authStateChanges.listen(_handleAuthStateChange);

    final current = await _authService.getCurrentSession();
    if (current.isAuthenticated) {
      await _applySession(current);
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    HardyOsLogger.info('auth.session', 'login.start', {'email': email});
    await _runAuthAction(() async {
      final session = await _authService.login(
        email: email,
        password: password,
      );
      await _applySession(session);
    });
    HardyOsLogger.info('auth.session', 'login.end', {'status': _session.status.name});
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _runAuthAction(() async {
      final session = await _authService.register(
        name: name,
        email: email,
        password: password,
      );
      await _applySession(session);
    });
  }

  Future<void> selectOrganization(String organizationId) async {
    await _runAuthAction(() async {
      final updated = await _authService.selectOrganization(
        session: _session,
        organizationId: organizationId,
      );
      await _applySession(updated);
    });
  }

  Future<void> logout() async {
    _lastError = null;
    HardyOsLogger.info('auth.session', 'logout.start');
    await _authService.logout();
    await _clearSession();
    HardyOsLogger.info('auth.session', 'logout.end');
  }

  void handleAuthStateChanges() {
    // Compatibilidade com requisito da fase — stream ativo via [initialize].
  }

  AuthSession getCurrentSession() => _session;

  Future<void> _runAuthAction(Future<void> Function() action) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    try {
      await action();
    } catch (error) {
      _lastError = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _handleAuthStateChange(AuthCredentials? credentials) async {
    if (credentials == null) {
      await _clearSession();
      return;
    }

    final preserved = _session.isAuthenticated
        ? _session.activeOrganizationId
        : null;
    final session = await _authService.buildSessionFromCredentials(
      credentials,
      preserveActiveOrganizationId: preserved,
    );
    await _applySession(session);
  }

  Future<void> _applySession(AuthSession session) async {
    _session = session;

    SessionOrganizationRegistry.setAllowedOrganizations(
      session.availableOrganizations.map((organization) => organization.id),
    );
    CoreAuditContext.setActorUserId(
      session.isAuthenticated ? session.coreUser.id : null,
    );

    if (session.hasOrganizationAccess) {
      _companyContext.applySessionOrganizations(session.availableOrganizations);
    } else {
      _companyContext.clearSessionOrganizations();
    }

    if (session.activeOrganizationId != null) {
      _activeContext.setActiveOrganization(session.activeOrganizationId!);
    } else {
      _activeContext.clearActiveOrganization();
    }

    ContextSynchronizationGuard.verifyAfterSessionApply(
      session: session,
      activeContext: _activeContext,
    );

    notifyListeners();
  }

  Future<void> _clearSession() async {
    _session = AuthSession.unauthenticated();
    SessionOrganizationRegistry.clear();
    CoreAuditContext.setActorUserId(null);
    _activeContext.clearActiveOrganization();
    _companyContext.clearSessionOrganizations();
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
