import 'package:flutter/material.dart';

import '../../core/application/auth/auth_session_context.dart';
import '../../core/application/core_persistence_bootstrap.dart';
import '../../core/application/organization_active_context.dart';
import '../../core/modules/module_registry.dart';
import 'analytics_page.dart';
import 'application/analytics_indicator_service.dart';
import 'application/analytics_query_service.dart';
import 'application/analytics_service.dart';
import 'application/core_business_event_service.dart';
import 'data/repositories/analytics_indicator_repository_impl.dart';
import 'data/repositories/analytics_query_repository_impl.dart';
import 'data/repositories/analytics_repository_impl.dart';
import 'data/repositories/core_business_event_repository_impl.dart';
import 'domain/repositories/analytics_repository.dart';

/// Ponto de entrada e metadados do aplicativo Hardy Analytics.
abstract final class AnalyticsModule {
  static const String id = 'analytics';

  static const String name = 'Hardy Analytics';

  static const String description =
      'Plataforma de indicadores, dashboards e inteligência operacional.';

  static const IconData icon = Icons.insights_outlined;

  /// Referência ao registro central do ecossistema HardyOS.
  static const registryEntry = ModuleRegistry.analytics;

  static CoreBusinessEventService createBusinessEventService({
    required OrganizationActiveContext activeContext,
    required AuthSessionContext authSession,
    AnalyticsRepository? analyticsRepository,
  }) {
    final sharedAnalyticsRepository = analyticsRepository ??
        AnalyticsRepositoryImpl(
          useSupabase: CorePersistenceBootstrap.usesSupabase,
          organizationIdProvider: () => activeContext.organizationId,
        );

    final coreRepository = CoreBusinessEventRepositoryImpl(
      useSupabase: CorePersistenceBootstrap.usesSupabase,
    );

    return CoreBusinessEventService(
      repository: coreRepository,
      analyticsRepository: sharedAnalyticsRepository,
      activeContext: activeContext,
      authSession: authSession,
      useSupabase: CorePersistenceBootstrap.usesSupabase,
    );
  }

  static AnalyticsIndicatorService createIndicatorService({
    required OrganizationActiveContext activeContext,
    required AuthSessionContext authSession,
  }) {
    final repository = AnalyticsIndicatorRepositoryImpl(
      useSupabase: CorePersistenceBootstrap.usesSupabase,
    );

    return AnalyticsIndicatorService(
      repository: repository,
      activeContext: activeContext,
      authSession: authSession,
    );
  }

  static AnalyticsQueryService createQueryService({
    required OrganizationActiveContext activeContext,
  }) {
    final queryRepository = AnalyticsQueryRepositoryImpl(
      useSupabase: CorePersistenceBootstrap.usesSupabase,
    );

    return AnalyticsQueryService(
      repository: queryRepository,
      activeContext: activeContext,
    );
  }

  static AnalyticsService createService({
    required OrganizationActiveContext activeContext,
    required AuthSessionContext authSession,
  }) {
    final repository = AnalyticsRepositoryImpl(
      useSupabase: CorePersistenceBootstrap.usesSupabase,
      organizationIdProvider: () => activeContext.organizationId,
    );

    final businessEventService = createBusinessEventService(
      activeContext: activeContext,
      authSession: authSession,
      analyticsRepository: repository,
    );

    return AnalyticsService(
      repository: repository,
      businessEventService: businessEventService,
      activeContext: activeContext,
      authSession: authSession,
    );
  }

  /// Compatibilidade interna — preferir [createService].
  static AnalyticsRepository createRepository({
    required OrganizationActiveContext activeContext,
    required AuthSessionContext authSession,
  }) {
    return createService(
      activeContext: activeContext,
      authSession: authSession,
    ).repository;
  }

  /// Página raiz do aplicativo Hardy Analytics.
  static Widget buildPage() => const AnalyticsPage();
}
