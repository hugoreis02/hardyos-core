import '../../domain/entities/corporate_sector.dart';

import '../../domain/entities/corporate_sector_status.dart';

import '../../domain/repositories/corporate_sector_repository.dart';

import '../datasources/corporate_sector_mock_datasource.dart';

import '../datasources/corporate_sector_supabase_datasource.dart';

import '../models/corporate_sector_model.dart';

import '../observability/core_audit_action.dart';

import '../observability/repository_observability.dart';



class CorporateSectorRepositoryImpl implements CorporateSectorRepository {

  CorporateSectorRepositoryImpl({

    required bool useSupabase,

    CorporateSectorSupabaseDatasource? supabaseDatasource,

    CorporateSectorMockDatasource? mockDatasource,

  })  : _useSupabase = useSupabase,

        _supabaseDatasource =

            supabaseDatasource ?? CorporateSectorSupabaseDatasource(),

        _mockDatasource = mockDatasource ?? CorporateSectorMockDatasource();



  final bool _useSupabase;

  final CorporateSectorSupabaseDatasource _supabaseDatasource;

  final CorporateSectorMockDatasource _mockDatasource;



  @override

  Future<CorporateSector> create({

    required String organizationId,

    required String name,

    CorporateSectorStatus status = CorporateSectorStatus.active,

  }) async {

    final scopedId = RepositoryObservability.scopedOrganizationId(

      organizationId,

      operation: 'CorporateSectorRepository.create',

    );



    RepositoryObservability.logQuery(

      repository: 'corporate_sector',

      operation: 'create',

      metadata: {'organizationId': scopedId},

    );



    final model = _useSupabase

        ? await _supabaseDatasource.insert(

            organizationId: scopedId,

            name: name,

            status: status,

          )

        : await _mockDatasource.insert(

            organizationId: scopedId,

            name: name,

            status: status,

          );



    final entity = model.toEntity();

    await RepositoryObservability.audit(

      action: CoreAuditActionType.sectorCreated,

      entity: CoreAuditEntityType.corporateSector,

      organizationId: scopedId,

      entityId: entity.id,

      metadata: {'name': entity.name},

    );

    return entity;

  }



  @override

  Future<CorporateSector?> getById({

    required String organizationId,

    required String id,

  }) async {

    final scopedId = RepositoryObservability.scopedOrganizationId(

      organizationId,

      operation: 'CorporateSectorRepository.getById',

    );



    final model = _useSupabase

        ? await _supabaseDatasource.fetchById(

            organizationId: scopedId,

            id: id,

          )

        : await _mockDatasource.fetchById(

            organizationId: scopedId,

            id: id,

          );

    return model?.toEntity();

  }



  @override

  Future<List<CorporateSector>> listByOrganization(

    String organizationId,

  ) async {

    final scopedId = RepositoryObservability.scopedOrganizationId(

      organizationId,

      operation: 'CorporateSectorRepository.listByOrganization',

    );



    RepositoryObservability.logQuery(

      repository: 'corporate_sector',

      operation: 'listByOrganization',

      metadata: {'organizationId': scopedId},

    );



    final models = _useSupabase

        ? await _supabaseDatasource.fetchByOrganization(scopedId)

        : await _mockDatasource.fetchByOrganization(scopedId);

    return models.map((model) => model.toEntity()).toList(growable: false);

  }



  @override

  Future<CorporateSector?> update(CorporateSector sector) async {

    final scopedId = RepositoryObservability.scopedOrganizationId(

      sector.organizationId,

      operation: 'CorporateSectorRepository.update',

    );



    final model = _useSupabase

        ? await _supabaseDatasource.update(

            CorporateSectorModel.fromEntity(sector),

          )

        : await _mockDatasource.update(

            CorporateSectorModel.fromEntity(sector),

          );



    if (model != null) {

      await RepositoryObservability.audit(

        action: CoreAuditActionType.sectorUpdated,

        entity: CoreAuditEntityType.corporateSector,

        organizationId: scopedId,

        entityId: sector.id,

      );

    }



    return model?.toEntity();

  }

}


