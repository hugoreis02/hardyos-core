import '../../domain/entities/organization_membership.dart';

import '../../domain/entities/user_role.dart';

import '../../domain/entities/user_status.dart';

import '../../domain/repositories/organization_membership_repository.dart';

import '../datasources/user_mock_datasource.dart';

import '../datasources/user_supabase_datasource.dart';

import '../models/organization_membership_model.dart';

import '../observability/core_audit_action.dart';

import '../observability/repository_observability.dart';

import '../tenant/membership_integrity.dart';

import '../tenant/multi_tenant_integrity.dart';

import '../tenant/tenant_query_guard.dart';



class OrganizationMembershipRepositoryImpl

    implements OrganizationMembershipRepository {

  OrganizationMembershipRepositoryImpl({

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

  Future<List<OrganizationMembership>> listByUserId(String userId) async {

    TenantQueryGuard.logGlobalRead(

      operation: 'OrganizationMembershipRepository.listByUserId',

      metadata: {'userId': userId},

    );



    RepositoryObservability.logQuery(

      repository: 'membership',

      operation: 'listByUserId',

      metadata: {'userId': userId},

    );



    final models = _useSupabase

        ? await _supabaseDatasource.fetchMembershipsByUserId(userId)

        : await _mockDatasource.fetchMembershipsByUserId(userId);

    return models.map((model) => model.toEntity()).toList(growable: false);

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

      operation: 'OrganizationMembershipRepository.linkToOrganization',

    );



    MembershipIntegrity.assertPersistableFields(

      userId: userId,

      organizationId: scopedId,

      corporateSectorId: corporateSectorId,

      operation: 'OrganizationMembershipRepository.linkToOrganization',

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

      operation: 'OrganizationMembershipRepository.linkToOrganization',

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

      operation: 'OrganizationMembershipRepository.updateMembership',

    );



    MultiTenantIntegrity.assertMembershipOrganization(

      organizationId: scopedId,

      membershipOrganizationId: membership.organizationId,

      operation: 'OrganizationMembershipRepository.updateMembership',

    );



    MembershipIntegrity.assertPersistableMembership(

      membership,

      operation: 'OrganizationMembershipRepository.updateMembership',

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


