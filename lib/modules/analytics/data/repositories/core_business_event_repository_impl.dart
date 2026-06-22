import '../../domain/entities/core_business_event.dart';
import '../../domain/repositories/core_business_event_repository.dart';
import '../datasources/core_business_event_supabase_datasource.dart';
import '../models/core_business_event_model.dart';

class CoreBusinessEventRepositoryImpl implements CoreBusinessEventRepository {
  CoreBusinessEventRepositoryImpl({
    required bool useSupabase,
    CoreBusinessEventSupabaseDatasource? supabaseDatasource,
  })  : _useSupabase = useSupabase,
        _supabaseDatasource =
            supabaseDatasource ?? CoreBusinessEventSupabaseDatasource();

  final bool _useSupabase;
  final CoreBusinessEventSupabaseDatasource _supabaseDatasource;

  @override
  Future<CoreBusinessEvent> createEvent({
    required String organizationId,
    required String userId,
    required CoreBusinessEvent event,
  }) async {
    _requireSupabase('createEvent');
    final saved = await _supabaseDatasource.insert(
      organizationId: organizationId,
      userId: userId,
      model: CoreBusinessEventModel.fromEntity(event),
    );
    return saved.toEntity();
  }

  @override
  Future<List<CoreBusinessEvent>> getEventsByOrganization(
    String organizationId,
  ) async {
    if (!_useSupabase || organizationId.isEmpty) return const [];

    final models =
        await _supabaseDatasource.fetchByOrganization(organizationId);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<CoreBusinessEvent>> getEventsByType(
    String organizationId,
    String eventType,
  ) async {
    if (!_useSupabase || organizationId.isEmpty) return const [];

    final models = await _supabaseDatasource.fetchByType(
      organizationId,
      eventType,
    );
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<CoreBusinessEvent>> getEventsByEntity(
    String organizationId, {
    required String relatedEntityType,
    required String relatedEntityId,
  }) async {
    if (!_useSupabase || organizationId.isEmpty) return const [];

    final models = await _supabaseDatasource.fetchByEntity(
      organizationId,
      relatedEntityType: relatedEntityType,
      relatedEntityId: relatedEntityId,
    );
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  void _requireSupabase(String operation) {
    if (!_useSupabase) {
      throw StateError('Supabase não configurado ($operation).');
    }
  }
}
