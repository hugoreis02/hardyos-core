import '../../domain/entities/organization.dart';
import '../../domain/entities/organization_membership.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/organization_membership_repository.dart';
import '../../domain/repositories/organization_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../infrastructure/auth/auth_credentials.dart';
import '../../infrastructure/auth/auth_datasource.dart';
import '../../infrastructure/observability/hardyos_logger.dart';
import '../../domain/entities/user_status.dart';
import '../../infrastructure/tenant/multi_tenant_integrity.dart';
import '../../infrastructure/tenant/tenant_context_exception.dart';
import 'models/auth_session.dart';

/// Serviço de autenticação do Core HardyOS.
///
/// Fluxo oficial:
/// Supabase Auth → Core User → OrganizationMembership → OrganizationActive
class AuthService {
  AuthService({
    required AuthDatasource authDatasource,
    required UserRepository userRepository,
    required OrganizationMembershipRepository membershipRepository,
    required OrganizationRepository organizationRepository,
  })  : _authDatasource = authDatasource,
        _userRepository = userRepository,
        _membershipRepository = membershipRepository,
        _organizationRepository = organizationRepository;

  final AuthDatasource _authDatasource;
  final UserRepository _userRepository;
  final OrganizationMembershipRepository _membershipRepository;
  final OrganizationRepository _organizationRepository;

  Stream<AuthCredentials?> get authStateChanges =>
      _authDatasource.authStateChanges;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    HardyOsLogger.info('auth.service', 'login', {'email': email});
    final credentials = await _authDatasource.signInWithPassword(
      email: email,
      password: password,
    );
    return _buildSession(credentials);
  }

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credentials = await _authDatasource.signUpWithPassword(
      name: name,
      email: email,
      password: password,
    );
    return _buildSession(credentials);
  }

  Future<AuthSession> getCurrentSession({
    String? preserveActiveOrganizationId,
  }) async {
    final credentials = _authDatasource.currentCredentials;
    if (credentials == null) return AuthSession.unauthenticated();
    return _buildSession(
      credentials,
      preserveActiveOrganizationId: preserveActiveOrganizationId,
    );
  }

  Future<AuthSession> buildSessionFromCredentials(
    AuthCredentials credentials, {
    String? preserveActiveOrganizationId,
  }) {
    return _buildSession(
      credentials,
      preserveActiveOrganizationId: preserveActiveOrganizationId,
    );
  }

  Future<void> logout() => _authDatasource.signOut();

  Future<AuthSession> selectOrganization({
    required AuthSession session,
    required String organizationId,
  }) async {
    final isAllowed = session.availableOrganizations.any(
      (organization) => organization.id == organizationId,
    );
    if (!isAllowed) {
      throw ArgumentError('Organização não disponível para este usuário.');
    }

    return session.copyWith(
      status: AuthSessionStatus.authenticated,
      activeOrganizationId: organizationId,
    );
  }

  Future<AuthSession> _buildSession(
    AuthCredentials credentials, {
    String? preserveActiveOrganizationId,
  }) async {
    final normalizedEmail = credentials.email.trim().toLowerCase();
    final coreUser = await _syncCoreUser(
      authUserId: credentials.authUserId,
      email: normalizedEmail,
      name: credentials.name ?? _nameFromEmail(normalizedEmail),
    );

    if (coreUser.authUserId != null) {
      MultiTenantIntegrity.assertUserAuthLink(
        coreUser,
        operation: 'AuthService._buildSession',
      );
    }

    final memberships =
        await _membershipRepository.listByUserId(coreUser.id);
    final activeMemberships = memberships
        .where((membership) => membership.status == UserStatus.active)
        .toList(growable: false);
    final organizations = await _resolveOrganizations(activeMemberships);

    if (organizations.isEmpty) {
      return AuthSession(
        authUserId: credentials.authUserId,
        coreUser: coreUser,
        memberships: activeMemberships,
        availableOrganizations: organizations,
        status: AuthSessionStatus.noOrganizationAccess,
        accessToken: credentials.accessToken,
      );
    }

    if (organizations.length == 1) {
      return AuthSession(
        authUserId: credentials.authUserId,
        coreUser: coreUser,
        memberships: activeMemberships,
        availableOrganizations: organizations,
        status: AuthSessionStatus.authenticated,
        activeOrganizationId: organizations.first.id,
        accessToken: credentials.accessToken,
      );
    }

    final preserved = preserveActiveOrganizationId;
    if (preserved != null &&
        organizations.any((organization) => organization.id == preserved)) {
      return AuthSession(
        authUserId: credentials.authUserId,
        coreUser: coreUser,
        memberships: activeMemberships,
        availableOrganizations: organizations,
        status: AuthSessionStatus.authenticated,
        activeOrganizationId: preserved,
        accessToken: credentials.accessToken,
      );
    }

    return AuthSession(
      authUserId: credentials.authUserId,
      coreUser: coreUser,
      memberships: activeMemberships,
      availableOrganizations: organizations,
      status: AuthSessionStatus.needsOrganizationSelection,
      accessToken: credentials.accessToken,
    );
  }

  Future<List<Organization>> _resolveOrganizations(
    List<OrganizationMembership> memberships,
  ) async {
    final organizations = <Organization>[];
    final seen = <String>{};

    for (final membership in memberships) {
      final organizationId = membership.organizationId;
      if (seen.contains(organizationId)) continue;

      final organization =
          await _organizationRepository.getById(organizationId);
      if (organization != null) {
        organizations.add(organization);
        seen.add(organizationId);
      }
    }

    return organizations;
  }

  String _nameFromEmail(String email) {
    final local = email.split('@').first;
    return local
        .split(RegExp(r'[._-]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  /// Sincroniza Supabase Auth → Core User (obrigatório para RLS Fase 6.5).
  Future<User> _syncCoreUser({
    required String authUserId,
    required String email,
    required String name,
  }) async {
    final byAuth = await _userRepository.getByAuthUserId(authUserId);
    if (byAuth != null) return byAuth;

    final byEmail = await _userRepository.getByEmail(email);
    if (byEmail != null) {
      if (byEmail.authUserId == null) {
        final linked = await _userRepository.linkAuthUserId(
          userId: byEmail.id,
          authUserId: authUserId,
        );
        if (linked != null) return linked;
      }
      if (byEmail.authUserId == authUserId) return byEmail;

      HardyOsLogger.error(
        'auth.service',
        'Conflito email/auth_user_id no sync Core User',
        {
          'email': email,
          'existingAuthUserId': byEmail.authUserId,
          'incomingAuthUserId': authUserId,
        },
      );
      throw TenantContextException(
        'E-mail já vinculado a outra conta de autenticação.',
      );
    }

    return _userRepository.create(
      name: name,
      email: email,
      authUserId: authUserId,
    );
  }
}
