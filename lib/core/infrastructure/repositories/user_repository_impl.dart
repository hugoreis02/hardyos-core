import '../../domain/entities/organization_membership.dart';

import '../../domain/entities/user.dart';

import '../../domain/entities/user_role.dart';

import '../../domain/entities/user_status.dart';

import '../../domain/repositories/user_repository.dart';

import '../datasources/user_mock_datasource.dart';

import '../datasources/user_supabase_datasource.dart';

import '../models/organization_membership_model.dart';

import '../models/user_model.dart';

import '../observability/core_audit_action.dart';

import '../observability/repository_observability.dart';

import '../tenant/membership_integrity.dart';

import '../tenant/multi_tenant_integrity.dart';

import '../tenant/tenant_query_guard.dart';



class UserRepositoryImpl implements UserRepository {

  UserRepositoryImpl({

    required bool useSupabase,

    UserSupabaseDatasource? supabaseDatasource,

    UserMockDatasource? mockDatasource,

  })  : _useSupabase = useSupabase,

        _supabaseDatasource = supabaseDatasource ?? UserSupabaseDatasource(),

        _mockDatasource = mockDatasource ?? UserMockDatasource();



  final bool _useSupabase;

  final UserSupabaseDatasource _supabaseDatasource;

  final UserMockDatasource _mockDatasource;



  @override

  Future<User> create({

    required String name,

    required String email,

    String? authUserId,

  }) async {

    RepositoryObservability.logQuery(

      repository: 'user',

      operation: 'create',

      metadata: {'email': email},

    );



    final model = _useSupabase

        ? await _supabaseDatasource.insertUser(

            name: name,

            email: email,

            authUserId: authUserId,

          )

        : await _mockDatasource.insertUser(

            name: name,

            email: email,

            authUserId: authUserId,

          );



    final entity = model.toEntity();

    if (authUserId != null) {

      MultiTenantIntegrity.assertUserAuthLink(

        entity.copyWith(authUserId: authUserId),

        operation: 'UserRepository.create',

      );

    }



    await RepositoryObservability.audit(

      action: CoreAuditActionType.userCreated,

      entity: CoreAuditEntityType.user,

      entityId: entity.id,

      metadata: {'email': entity.email},

    );

    return entity;

  }



  @override

  Future<User?> getByAuthUserId(String authUserId) async {

    TenantQueryGuard.logGlobalRead(

      operation: 'UserRepository.getByAuthUserId',

    );



    final model = _useSupabase

        ? await _supabaseDatasource.fetchUserByAuthUserId(authUserId)

        : await _mockDatasource.fetchUserByAuthUserId(authUserId);

    return model?.toEntity();

  }



  @override

  Future<User?> linkAuthUserId({

    required String userId,

    required String authUserId,

  }) async {

    TenantQueryGuard.logGlobalRead(

      operation: 'UserRepository.linkAuthUserId',

      metadata: {'userId': userId},

    );



    final model = _useSupabase

        ? await _supabaseDatasource.linkAuthUserId(

            userId: userId,

            authUserId: authUserId,

          )

        : await _mockDatasource.linkAuthUserId(

            userId: userId,

            authUserId: authUserId,

          );



    if (model != null) {

      await RepositoryObservability.audit(

        action: CoreAuditActionType.userAuthLinked,

        entity: CoreAuditEntityType.user,

        entityId: userId,

        metadata: {'authUserId': authUserId},

      );

    }



    return model?.toEntity();

  }



  @override

  Future<User?> getByEmail(String email) async {

    TenantQueryGuard.logGlobalRead(

      operation: 'UserRepository.getByEmail',

      metadata: {'email': email},

    );



    final model = _useSupabase

        ? await _supabaseDatasource.fetchUserByEmail(email)

        : await _mockDatasource.fetchUserByEmail(email);

    return model?.toEntity();

  }



  @override

  Future<User?> getById({

    required String organizationId,

    required String id,

  }) async {

    final scopedId = RepositoryObservability.scopedOrganizationId(

      organizationId,

      operation: 'UserRepository.getById',

    );



    final model = _useSupabase

        ? await _supabaseDatasource.fetchUserById(

            organizationId: scopedId,

            id: id,

          )

        : await _mockDatasource.fetchUserById(

            organizationId: scopedId,

            id: id,

          );

    return model?.toEntity();

  }



  @override

  Future<List<OrganizationMember>> listByOrganization(

    String organizationId,

  ) async {

    final scopedId = RepositoryObservability.scopedOrganizationId(

      organizationId,

      operation: 'UserRepository.listByOrganization',

    );



    RepositoryObservability.logQuery(

      repository: 'user',

      operation: 'listByOrganization',

      metadata: {'organizationId': scopedId},

    );



    final records = _useSupabase

        ? await _supabaseDatasource.fetchByOrganization(scopedId)

        : await _mockDatasource.fetchByOrganization(scopedId);

    return records.map((record) => record.toEntity()).toList(growable: false);

  }



  @override

  Future<User?> update({

    required String organizationId,

    required User user,

  }) async {

    final scopedId = RepositoryObservability.scopedOrganizationId(

      organizationId,

      operation: 'UserRepository.update',

    );



    final model = _useSupabase

        ? await _supabaseDatasource.updateUser(

            organizationId: scopedId,

            user: UserModel.fromEntity(user),

          )

        : await _mockDatasource.updateUser(

            organizationId: scopedId,

            user: UserModel.fromEntity(user),

          );



    if (model != null) {

      await RepositoryObservability.audit(

        action: CoreAuditActionType.userUpdated,

        entity: CoreAuditEntityType.user,

        organizationId: scopedId,

        entityId: user.id,

      );

    }



    return model?.toEntity();

  }



  @override

  Future<OrganizationMembership> linkToOrganization({

    required String userId,

    required String organizationId,

    required String corporateSectorId,

    UserRole role = UserRole.user,

    UserStatus status = UserStatus.active,

  }) async {

    final scopedId = RepositoryObservability.scopedOrganizationId(

      organizationId,

      operation: 'UserRepository.linkToOrganization',

    );



    MembershipIntegrity.assertPersistableFields(

      userId: userId,

      organizationId: scopedId,

      corporateSectorId: corporateSectorId,

      operation: 'UserRepository.linkToOrganization',

    );



    final model = _useSupabase

        ? await _supabaseDatasource.insertMembership(

            userId: userId,

            organizationId: scopedId,

            corporateSectorId: corporateSectorId,

            role: role,

            status: status,

          )

        : await _mockDatasource.insertMembership(

            userId: userId,

            organizationId: scopedId,

            corporateSectorId: corporateSectorId,

            role: role,

            status: status,

          );



    final entity = model.toEntity();

    MultiTenantIntegrity.assertMembershipOrganization(

      organizationId: scopedId,

      membershipOrganizationId: entity.organizationId,

      operation: 'UserRepository.linkToOrganization',

    );



    await RepositoryObservability.audit(

      action: CoreAuditActionType.membershipLinked,

      entity: CoreAuditEntityType.membership,

      organizationId: scopedId,

      entityId: entity.id,

      metadata: {'userId': userId},

    );

    return entity;

  }



  @override

  Future<OrganizationMembership?> updateMembership({

    required String organizationId,

    required OrganizationMembership membership,

  }) async {

    final scopedId = RepositoryObservability.scopedOrganizationId(

      organizationId,

      operation: 'UserRepository.updateMembership',

    );



    MultiTenantIntegrity.assertMembershipOrganization(

      organizationId: scopedId,

      membershipOrganizationId: membership.organizationId,

      operation: 'UserRepository.updateMembership',

    );



    MembershipIntegrity.assertPersistableMembership(

      membership,

      operation: 'UserRepository.updateMembership',

    );



    final model = _useSupabase

        ? await _supabaseDatasource.updateMembership(

            organizationId: scopedId,

            membership: OrganizationMembershipModel.fromEntity(membership),

          )

        : await _mockDatasource.updateMembership(

            organizationId: scopedId,

            membership: OrganizationMembershipModel.fromEntity(membership),

          );



    if (model != null) {

      await RepositoryObservability.audit(

        action: CoreAuditActionType.membershipUpdated,

        entity: CoreAuditEntityType.membership,

        organizationId: scopedId,

        entityId: membership.id,

      );

    }



    return model?.toEntity();

  }

}


