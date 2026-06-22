/// Categorias padronizadas de eventos de negócio.
enum BusinessEventCategory {
  lead('lead'),
  sale('sale'),
  service('service'),
  contract('contract'),
  indicator('indicator'),
  entry('entry'),
  custom('custom');

  const BusinessEventCategory(this.value);

  final String value;
}

/// Módulo de origem do evento de negócio.
enum BusinessModuleSource {
  core('core'),
  analytics('analytics'),
  sales('sales'),
  finance('finance'),
  custom('custom');

  const BusinessModuleSource(this.value);

  final String value;

  static BusinessModuleSource fromValue(String value) => switch (value) {
        'core' => BusinessModuleSource.core,
        'sales' => BusinessModuleSource.sales,
        'finance' => BusinessModuleSource.finance,
        'custom' => BusinessModuleSource.custom,
        _ => BusinessModuleSource.analytics,
      };
}

/// Tipos padronizados de eventos de negócio (Fase 7.3.1).
enum BusinessEventType {
  leadCreated('lead_created', BusinessEventCategory.lead),
  saleCompleted('sale_completed', BusinessEventCategory.sale),
  serviceExecuted('service_executed', BusinessEventCategory.service),
  contractSigned('contract_signed', BusinessEventCategory.contract),
  indicatorCreated('indicator_created', BusinessEventCategory.indicator),
  entryCreated('entry_created', BusinessEventCategory.entry),
  custom('custom', BusinessEventCategory.custom);

  const BusinessEventType(this.eventType, this.category);

  final String eventType;
  final BusinessEventCategory category;

  static BusinessEventType fromEventType(String value) => switch (value) {
        'lead_created' => BusinessEventType.leadCreated,
        'sale_completed' => BusinessEventType.saleCompleted,
        'service_executed' => BusinessEventType.serviceExecuted,
        'contract_signed' => BusinessEventType.contractSigned,
        'indicator_created' => BusinessEventType.indicatorCreated,
        'entry_created' => BusinessEventType.entryCreated,
        _ => BusinessEventType.custom,
      };
}
