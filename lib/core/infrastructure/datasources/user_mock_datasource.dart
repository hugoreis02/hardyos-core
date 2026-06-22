import '../../domain/entities/organization_membership.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/entities/user_status.dart';
import '../models/organization_membership_model.dart';
import '../models/user_model.dart';

class OrganizationMemberRecord {
  const OrganizationMemberRecord({
    required this.user,
    required this.membership,
  });

  final UserModel user;
  final OrganizationMembershipModel membership;

  OrganizationMember toEntity() {
    return OrganizationMember(
      user: user.toEntity(),
      membership: membership.toEntity(),
    );
  }
}

/// Fonte mock em memória para usuários e vínculos organizacionais.
class UserMockDatasource {
  UserMockDatasource({
    Map<String, UserModel>? users,
    Map<String, List<OrganizationMembershipModel>>? membershipsByOrganization,
  })  : _users = Map<String, UserModel>.from(users ?? _defaultUsers),
        _membershipsByOrganization = {
          for (final entry
              in (membershipsByOrganization ?? _defaultMemberships).entries)
            entry.key: List<OrganizationMembershipModel>.from(entry.value),
        };

  static final Map<String, UserModel> _defaultUsers = {
    'user-mimeg-001': UserModel(
      id: 'user-mimeg-001',
      name: 'Ana Souza',
      email: 'ana.souza@mimeg.local',
      createdAt: DateTime(2025, 1, 20),
    ),
    'user-mimeg-002': UserModel(
      id: 'user-mimeg-002',
      name: 'Bruno Lima',
      email: 'bruno.lima@mimeg.local',
      createdAt: DateTime(2025, 1, 22),
    ),
    'user-mimeg-003': UserModel(
      id: 'user-mimeg-003',
      name: 'Carla Mendes',
      email: 'carla.mendes@mimeg.local',
      createdAt: DateTime(2025, 2, 3),
    ),
    'user-mimeg-004': UserModel(
      id: 'user-mimeg-004',
      name: 'Diego Alves',
      email: 'diego.alves@mimeg.local',
      createdAt: DateTime(2025, 2, 8),
    ),
    'user-mimeg-005': UserModel(
      id: 'user-mimeg-005',
      name: 'Elena Rocha',
      email: 'elena.rocha@mimeg.local',
      createdAt: DateTime(2025, 2, 10),
    ),
    'user-mimeg-006': UserModel(
      id: 'user-mimeg-006',
      name: 'Felipe Costa',
      email: 'felipe.costa@mimeg.local',
      createdAt: DateTime(2025, 2, 12),
    ),
    'user-mimeg-007': UserModel(
      id: 'user-mimeg-007',
      name: 'Gabriela Nunes',
      email: 'gabriela.nunes@mimeg.local',
      createdAt: DateTime(2025, 2, 15),
    ),
    'user-hardytech-001': UserModel(
      id: 'user-hardytech-001',
      name: 'Henrique Dias',
      email: 'henrique.dias@hardytech.local',
      createdAt: DateTime(2025, 1, 25),
    ),
    'user-hardytech-002': UserModel(
      id: 'user-hardytech-002',
      name: 'Isabela Martins',
      email: 'isabela.martins@hardytech.local',
      createdAt: DateTime(2025, 2, 1),
    ),
    'user-hardytech-003': UserModel(
      id: 'user-hardytech-003',
      name: 'João Pedro',
      email: 'joao.pedro@hardytech.local',
      createdAt: DateTime(2025, 2, 6),
    ),
    'user-hardytech-004': UserModel(
      id: 'user-hardytech-004',
      name: 'Karina Vieira',
      email: 'karina.vieira@hardytech.local',
      createdAt: DateTime(2025, 2, 9),
    ),
    'user-hardytech-005': UserModel(
      id: 'user-hardytech-005',
      name: 'Lucas Ferreira',
      email: 'lucas.ferreira@hardytech.local',
      createdAt: DateTime(2025, 2, 14),
    ),
  };

  static final Map<String, List<OrganizationMembershipModel>>
      _defaultMemberships = {
    'org-mimeg': [
      OrganizationMembershipModel(
        id: 'membership-mimeg-001',
        userId: 'user-mimeg-001',
        organizationId: 'org-mimeg',
        corporateSectorId: 'sector-mimeg-comercial',
        role: UserRole.admin,
        status: UserStatus.active,
        createdAt: DateTime(2025, 1, 20),
      ),
      OrganizationMembershipModel(
        id: 'membership-mimeg-002',
        userId: 'user-mimeg-002',
        organizationId: 'org-mimeg',
        corporateSectorId: 'sector-mimeg-comercial',
        role: UserRole.user,
        status: UserStatus.active,
        createdAt: DateTime(2025, 1, 22),
      ),
      OrganizationMembershipModel(
        id: 'membership-mimeg-003',
        userId: 'user-mimeg-003',
        organizationId: 'org-mimeg',
        corporateSectorId: 'sector-mimeg-financeiro',
        role: UserRole.user,
        status: UserStatus.active,
        createdAt: DateTime(2025, 2, 3),
      ),
      OrganizationMembershipModel(
        id: 'membership-mimeg-004',
        userId: 'user-mimeg-004',
        organizationId: 'org-mimeg',
        corporateSectorId: 'sector-mimeg-financeiro',
        role: UserRole.user,
        status: UserStatus.inactive,
        createdAt: DateTime(2025, 2, 8),
      ),
      OrganizationMembershipModel(
        id: 'membership-mimeg-005',
        userId: 'user-mimeg-005',
        organizationId: 'org-mimeg',
        corporateSectorId: 'sector-mimeg-operacoes',
        role: UserRole.master,
        status: UserStatus.active,
        createdAt: DateTime(2025, 2, 10),
      ),
      OrganizationMembershipModel(
        id: 'membership-mimeg-006',
        userId: 'user-mimeg-006',
        organizationId: 'org-mimeg',
        corporateSectorId: 'sector-mimeg-operacoes',
        role: UserRole.user,
        status: UserStatus.active,
        createdAt: DateTime(2025, 2, 12),
      ),
      OrganizationMembershipModel(
        id: 'membership-mimeg-007',
        userId: 'user-mimeg-007',
        organizationId: 'org-mimeg',
        corporateSectorId: 'sector-mimeg-comercial',
        role: UserRole.user,
        status: UserStatus.active,
        createdAt: DateTime(2025, 2, 15),
      ),
    ],
    'org-hardytech': [
      OrganizationMembershipModel(
        id: 'membership-mimeg-001-dual',
        userId: 'user-mimeg-001',
        organizationId: 'org-hardytech',
        corporateSectorId: 'sector-hardytech-engenharia',
        role: UserRole.user,
        status: UserStatus.active,
        createdAt: DateTime(2025, 3, 1),
      ),
      OrganizationMembershipModel(
        id: 'membership-hardytech-001',
        userId: 'user-hardytech-001',
        organizationId: 'org-hardytech',
        corporateSectorId: 'sector-hardytech-engenharia',
        role: UserRole.admin,
        status: UserStatus.active,
        createdAt: DateTime(2025, 1, 25),
      ),
      OrganizationMembershipModel(
        id: 'membership-hardytech-002',
        userId: 'user-hardytech-002',
        organizationId: 'org-hardytech',
        corporateSectorId: 'sector-hardytech-engenharia',
        role: UserRole.user,
        status: UserStatus.active,
        createdAt: DateTime(2025, 2, 1),
      ),
      OrganizationMembershipModel(
        id: 'membership-hardytech-003',
        userId: 'user-hardytech-003',
        organizationId: 'org-hardytech',
        corporateSectorId: 'sector-hardytech-engenharia',
        role: UserRole.user,
        status: UserStatus.active,
        createdAt: DateTime(2025, 2, 6),
      ),
      OrganizationMembershipModel(
        id: 'membership-hardytech-004',
        userId: 'user-hardytech-004',
        organizationId: 'org-hardytech',
        corporateSectorId: 'sector-hardytech-suporte',
        role: UserRole.user,
        status: UserStatus.inactive,
        createdAt: DateTime(2025, 2, 9),
      ),
      OrganizationMembershipModel(
        id: 'membership-hardytech-005',
        userId: 'user-hardytech-005',
        organizationId: 'org-hardytech',
        corporateSectorId: 'sector-hardytech-suporte',
        role: UserRole.user,
        status: UserStatus.active,
        createdAt: DateTime(2025, 2, 14),
      ),
    ],
  };

  final Map<String, UserModel> _users;
  Map<String, List<OrganizationMembershipModel>> _membershipsByOrganization;

  Future<UserModel> insertUser({
    required String name,
    required String email,
    String? authUserId,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final model = UserModel(
      id: 'user_$timestamp',
      name: name.trim(),
      email: email.trim(),
      createdAt: DateTime.now(),
      authUserId: authUserId,
    );
    _users[model.id] = model;
    return model;
  }

  Future<UserModel?> fetchUserByAuthUserId(String authUserId) async {
    for (final user in _users.values) {
      if (user.authUserId == authUserId) return user;
    }
    return null;
  }

  Future<UserModel?> linkAuthUserId({
    required String userId,
    required String authUserId,
  }) async {
    final current = _users[userId];
    if (current == null) return null;
    final updated = UserModel(
      id: current.id,
      name: current.name,
      email: current.email,
      createdAt: current.createdAt,
      authUserId: authUserId,
    );
    _users[userId] = updated;
    return updated;
  }

  Future<UserModel?> fetchUserByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    for (final user in _users.values) {
      if (user.email.trim().toLowerCase() == normalized) {
        return user;
      }
    }
    return null;
  }

  Future<List<OrganizationMembershipModel>> fetchMembershipsByUserId(
    String userId,
  ) async {
    final memberships = <OrganizationMembershipModel>[];
    for (final organizationMemberships in _membershipsByOrganization.values) {
      for (final membership in organizationMemberships) {
        if (membership.userId == userId) {
          memberships.add(membership);
        }
      }
    }
    return memberships;
  }

  Future<UserModel?> fetchUserById({
    required String organizationId,
    required String id,
  }) async {
    final membership = await _findMembershipByUserId(
      organizationId: organizationId,
      userId: id,
    );
    if (membership == null) return null;
    return _users[id];
  }

  Future<List<OrganizationMemberRecord>> fetchByOrganization(
    String organizationId,
  ) async {
    final memberships =
        _membershipsByOrganization[organizationId] ?? const [];
    final records = <OrganizationMemberRecord>[];

    for (final membership in memberships) {
      final user = _users[membership.userId];
      if (user == null) continue;
      records.add(
        OrganizationMemberRecord(user: user, membership: membership),
      );
    }

    return records;
  }

  Future<UserModel?> updateUser({
    required String organizationId,
    required UserModel user,
  }) async {
    final membership = await _findMembershipByUserId(
      organizationId: organizationId,
      userId: user.id,
    );
    if (membership == null) return null;
    _users[user.id] = user;
    return user;
  }

  Future<OrganizationMembershipModel> insertMembership({
    required String userId,
    required String organizationId,
    required String corporateSectorId,
    UserRole role = UserRole.user,
    UserStatus status = UserStatus.active,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final model = OrganizationMembershipModel(
      id: 'membership_$timestamp',
      userId: userId,
      organizationId: organizationId,
      corporateSectorId: corporateSectorId,
      role: role,
      status: status,
      createdAt: DateTime.now(),
    );

    final current = List<OrganizationMembershipModel>.from(
      _membershipsByOrganization[organizationId] ?? const [],
    );
    current.add(model);
    _membershipsByOrganization = {
      ..._membershipsByOrganization,
      organizationId: current,
    };
    return model;
  }

  Future<OrganizationMembershipModel?> updateMembership({
    required String organizationId,
    required OrganizationMembershipModel membership,
  }) async {
    final memberships = _membershipsByOrganization[organizationId];
    if (memberships == null) return null;

    final index =
        memberships.indexWhere((item) => item.id == membership.id);
    if (index == -1) return null;

    final updated = List<OrganizationMembershipModel>.from(memberships);
    updated[index] = membership;
    _membershipsByOrganization = {
      ..._membershipsByOrganization,
      organizationId: updated,
    };
    return membership;
  }

  Future<OrganizationMembershipModel?> _findMembershipByUserId({
    required String organizationId,
    required String userId,
  }) async {
    final memberships =
        _membershipsByOrganization[organizationId] ?? const [];
    for (final membership in memberships) {
      if (membership.userId == userId) return membership;
    }
    return null;
  }
}
