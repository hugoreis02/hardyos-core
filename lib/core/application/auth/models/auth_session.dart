import '../../../domain/entities/organization.dart';
import '../../../domain/entities/organization_membership.dart';
import '../../../domain/entities/user.dart';

/// Estado da sessão autenticada do HardyOS.
enum AuthSessionStatus {
  unauthenticated,
  authenticated,
  needsOrganizationSelection,
  noOrganizationAccess,
}

/// Sessão global do usuário autenticado no ecossistema HardyOS.
class AuthSession {
  AuthSession({
    required this.authUserId,
    required this.coreUser,
    required this.memberships,
    required this.availableOrganizations,
    required this.status,
    this.activeOrganizationId,
    this.accessToken,
  });

  AuthSession.unauthenticated()
      : authUserId = '',
        coreUser = _emptyUser,
        memberships = const [],
        availableOrganizations = const [],
        status = AuthSessionStatus.unauthenticated,
        activeOrganizationId = null,
        accessToken = null;

  static final User _emptyUser = User(
    id: '',
    name: '',
    email: '',
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
  );

  final String authUserId;
  final User coreUser;
  final List<OrganizationMembership> memberships;
  final List<Organization> availableOrganizations;
  final AuthSessionStatus status;
  final String? activeOrganizationId;
  final String? accessToken;

  bool get isAuthenticated => status != AuthSessionStatus.unauthenticated;

  bool get hasOrganizationAccess =>
      status == AuthSessionStatus.authenticated ||
      status == AuthSessionStatus.needsOrganizationSelection;

  AuthSession copyWith({
    String? authUserId,
    User? coreUser,
    List<OrganizationMembership>? memberships,
    List<Organization>? availableOrganizations,
    AuthSessionStatus? status,
    String? activeOrganizationId,
    String? accessToken,
    bool clearActiveOrganization = false,
  }) {
    return AuthSession(
      authUserId: authUserId ?? this.authUserId,
      coreUser: coreUser ?? this.coreUser,
      memberships: memberships ?? this.memberships,
      availableOrganizations:
          availableOrganizations ?? this.availableOrganizations,
      status: status ?? this.status,
      activeOrganizationId: clearActiveOrganization
          ? null
          : (activeOrganizationId ?? this.activeOrganizationId),
      accessToken: accessToken ?? this.accessToken,
    );
  }
}
