import '../../../../infrastructure/supabase/supabase.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/entities/user_status.dart';
import '../models/organization_membership_model.dart';
import '../models/user_model.dart';
import 'user_mock_datasource.dart';

/// Fonte Supabase para usuários e vínculos organizacionais do Core.
class UserSupabaseDatasource {
  UserSupabaseDatasource({HardyOsSupabaseClient? client})
      : _client = client ?? HardyOsSupabaseClient.instance;

  final HardyOsSupabaseClient _client;

  static const _usersTable = 'users';
  static const _membershipsTable = 'organization_memberships';

  Future<UserModel> insertUser({
    required String name,
    required String email,
    String? authUserId,
  }) async {
    final response = await _client
        .from(_usersTable)
        .insert({
          'name': name.trim(),
          'email': email.trim(),
          if (authUserId != null) 'auth_user_id': authUserId,
        })
        .select()
        .single();

    return UserModel.fromJson(Map<String, dynamic>.from(response as Map));
  }

  Future<UserModel?> fetchUserByAuthUserId(String authUserId) async {
    final response = await _client
        .from(_usersTable)
        .select()
        .eq('auth_user_id', authUserId)
        .maybeSingle();

    if (response == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(response as Map));
  }

  Future<UserModel?> linkAuthUserId({
    required String userId,
    required String authUserId,
  }) async {
    final response = await _client
        .from(_usersTable)
        .update({'auth_user_id': authUserId})
        .eq('id', userId)
        .select()
        .maybeSingle();

    if (response == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(response as Map));
  }

  Future<UserModel?> fetchUserByEmail(String email) async {
    final response = await _client
        .from(_usersTable)
        .select()
        .eq('email', email.trim())
        .maybeSingle();

    if (response == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(response as Map));
  }

  Future<List<OrganizationMembershipModel>> fetchMembershipsByUserId(
    String userId,
  ) async {
    final response = await _client
        .from(_membershipsTable)
        .select()
        .eq('user_id', userId);

    final rows = List<Map<String, dynamic>>.from(response as List);
    return rows
        .map(OrganizationMembershipModel.fromJson)
        .toList(growable: false);
  }

  Future<UserModel?> fetchUserById({
    required String organizationId,
    required String id,
  }) async {
    final membershipResponse = await _client
        .from(_membershipsTable)
        .select()
        .eq('organization_id', organizationId)
        .eq('user_id', id)
        .maybeSingle();

    if (membershipResponse == null) return null;

    final userResponse = await _client
        .from(_usersTable)
        .select()
        .eq('id', id)
        .maybeSingle();

    if (userResponse == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(userResponse as Map));
  }

  Future<List<OrganizationMemberRecord>> fetchByOrganization(
    String organizationId,
  ) async {
    final response = await _client
        .from(_membershipsTable)
        .select('*, users(*)')
        .eq('organization_id', organizationId);

    final rows = List<Map<String, dynamic>>.from(response as List);
    final records = <OrganizationMemberRecord>[];

    for (final row in rows) {
      final userJson = Map<String, dynamic>.from(row['users'] as Map);
      records.add(
        OrganizationMemberRecord(
          user: UserModel.fromJson(userJson),
          membership: OrganizationMembershipModel.fromJson(row),
        ),
      );
    }

    return records;
  }

  Future<UserModel?> updateUser({
    required String organizationId,
    required UserModel user,
  }) async {
    final membership = await _client
        .from(_membershipsTable)
        .select('id')
        .eq('organization_id', organizationId)
        .eq('user_id', user.id)
        .maybeSingle();

    if (membership == null) return null;

    final response = await _client
        .from(_usersTable)
        .update(user.toUpdateJson())
        .eq('id', user.id)
        .select()
        .maybeSingle();

    if (response == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(response as Map));
  }

  Future<OrganizationMembershipModel> insertMembership({
    required String userId,
    required String organizationId,
    required String corporateSectorId,
    UserRole role = UserRole.user,
    UserStatus status = UserStatus.active,
  }) async {
    final response = await _client
        .from(_membershipsTable)
        .insert({
          'user_id': userId,
          'organization_id': organizationId,
          'corporate_sector_id': corporateSectorId,
          'role': role.value,
          'status': status.value,
        })
        .select()
        .single();

    return OrganizationMembershipModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<OrganizationMembershipModel?> updateMembership({
    required String organizationId,
    required OrganizationMembershipModel membership,
  }) async {
    final response = await _client
        .from(_membershipsTable)
        .update(membership.toUpdateJson())
        .eq('organization_id', organizationId)
        .eq('id', membership.id)
        .select()
        .maybeSingle();

    if (response == null) return null;
    return OrganizationMembershipModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }
}
