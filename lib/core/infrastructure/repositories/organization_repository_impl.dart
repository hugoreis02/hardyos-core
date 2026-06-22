import '../../domain/entities/organization.dart';

import '../../domain/entities/organization_status.dart';

import '../../domain/entities/organization_type.dart';

import '../../domain/repositories/organization_repository.dart';

import '../datasources/organization_mock_datasource.dart';

import '../datasources/organization_supabase_datasource.dart';

import '../models/organization_model.dart';

import '../observability/core_audit_action.dart';

import '../observability/repository_observability.dart';

import '../tenant/tenant_query_guard.dart';



class OrganizationRepositoryImpl implements OrganizationRepository {

  OrganizationRepositoryImpl({

    required bool useSupabase,

    OrganizationSupabaseDatasource? supabaseDatasource,

    OrganizationMockDatasource? mockDatasource,

  })  : _useSupabase = useSupabase,

        _supabaseDatasource =

            supabaseDatasource ?? OrganizationSupabaseDatasource(),

        _mockDatasource = mockDatasource ?? OrganizationMockDatasource();



  final bool _useSupabase;

  final OrganizationSupabaseDatasource _supabaseDatasource;

  final OrganizationMockDatasource _mockDatasource;



  @override

  Future<Organization> create({

    required OrganizationType type,

    required String document,

    required String name,

    String? tradeName,

    OrganizationStatus status = OrganizationStatus.active,

  }) async {

    RepositoryObservability.logQuery(

      repository: 'organization',

      operation: 'create',

    );



    final model = _useSupabase

        ? await _supabaseDatasource.insert(

            type: type,

            document: document,

            name: name,

            tradeName: tradeName,

            status: status,

          )

        : await _mockDatasource.insert(

            type: type,

            document: document,

            name: name,

            tradeName: tradeName,

            status: status,

          );



    final entity = model.toEntity();

    await RepositoryObservability.audit(

      action: CoreAuditActionType.organizationCreated,

      entity: CoreAuditEntityType.organization,

      organizationId: entity.id,

      entityId: entity.id,

      metadata: {'name': entity.name},

    );

    return entity;

  }



  @override

  Future<Organization?> getById(String id) async {

    TenantQueryGuard.logGlobalRead(

      operation: 'OrganizationRepository.getById',

      metadata: {'organizationId': id},

    );



    final model = _useSupabase

        ? await _supabaseDatasource.fetchById(id)

        : await _mockDatasource.fetchById(id);

    return model?.toEntity();

  }



  @override

  Future<List<Organization>> listByOrganization(String organizationId) async {

    final scopedId = RepositoryObservability.scopedOrganizationId(

      organizationId,

      operation: 'OrganizationRepository.listByOrganization',

    );



    RepositoryObservability.logQuery(

      repository: 'organization',

      operation: 'listByOrganization',

      metadata: {'organizationId': scopedId},

    );



    if (_useSupabase) {

      final models =

          await _supabaseDatasource.fetchByOrganizationId(scopedId);

      return models.map((model) => model.toEntity()).toList(growable: false);

    }



    final model = await _mockDatasource.fetchById(scopedId);

    if (model == null) return const [];

    return [model.toEntity()];

  }



  @override

  Future<List<Organization>> listAll() async {

    TenantQueryGuard.logGlobalRead(

      operation: 'OrganizationRepository.listAll',

    );



    final models = _useSupabase

        ? await _supabaseDatasource.fetchAll()

        : await _mockDatasource.fetchAll();

    return models.map((model) => model.toEntity()).toList(growable: false);

  }



  @override

  Future<Organization?> update(Organization organization) async {

    RepositoryObservability.scopedOrganizationId(

      organization.id,

      operation: 'OrganizationRepository.update',

    );



    RepositoryObservability.logQuery(

      repository: 'organization',

      operation: 'update',

      metadata: {'organizationId': organization.id},

    );



    final model = _useSupabase

        ? await _supabaseDatasource.update(

            OrganizationModel.fromEntity(organization),

          )

        : await _mockDatasource.update(

            OrganizationModel.fromEntity(organization),

          );



    if (model != null) {

      await RepositoryObservability.audit(

        action: CoreAuditActionType.organizationUpdated,

        entity: CoreAuditEntityType.organization,

        organizationId: organization.id,

        entityId: organization.id,

      );

    }



    return model?.toEntity();

  }

}


