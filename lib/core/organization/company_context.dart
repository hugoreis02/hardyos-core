import 'package:flutter/material.dart';

import '../application/organization_active_context.dart';
import '../domain/entities/organization.dart';
import '../domain/entities/organization_status.dart';
import '../domain/entities/organization_type.dart';
import '../domain/repositories/organization_repository.dart';
import '../infrastructure/observability/hardyos_logger.dart';
import '../infrastructure/tenant/session_organization_registry.dart';

/// Estado global de organizações do HardyOS.
class CompanyContext extends ChangeNotifier {
  CompanyContext({
    required OrganizationRepository organizationRepository,
    required OrganizationActiveContext activeContext,
  })  : _organizationRepository = organizationRepository,
        _activeContext = activeContext {
    _activeContext.addListener(_onActiveOrganizationChanged);
  }

  final OrganizationRepository _organizationRepository;
  final OrganizationActiveContext _activeContext;
  Future<void> Function(String organizationId)? _organizationSelectionHandler;

  List<Organization> _organizations = const [];
  bool _isLoading = true;

  bool get isLoading => _isLoading;

  List<Organization> get organizations => List.unmodifiable(_organizations);

  List<Organization> get companies => organizations;

  String? get selectedOrganizationId => _activeContext.activeOrganizationId;

  String? get activeCompanyId => selectedOrganizationId;

  Organization? get selectedOrganization {
    final organizationId = selectedOrganizationId;
    if (organizationId == null) return null;
    for (final organization in _organizations) {
      if (organization.id == organizationId) return organization;
    }
    return null;
  }

  Organization? get activeCompany => selectedOrganization;

  OrganizationActiveContext get activeContext => _activeContext;

  bool isSelected(String organizationId) =>
      selectedOrganizationId == organizationId;

  bool isActive(String organizationId) => isSelected(organizationId);

  void bindOrganizationSelection(
    Future<void> Function(String organizationId) handler,
  ) {
    _organizationSelectionHandler = handler;
  }

  void setSelectedOrganization(String organizationId) {
    if (!_organizations.any((org) => org.id == organizationId)) return;

    final handler = _organizationSelectionHandler;
    if (handler != null) {
      handler(organizationId);
      return;
    }

    HardyOsLogger.warn(
      'context.company',
      'Seleção de organização sem handler Auth — fallback direto',
      {'organizationId': organizationId},
    );
    _activeContext.setActiveOrganization(organizationId);
  }

  void setActiveCompany(String organizationId) =>
      setSelectedOrganization(organizationId);

  void applySessionOrganizations(List<Organization> organizations) {
    _organizations = List<Organization>.from(organizations);
    _isLoading = false;
    notifyListeners();
  }

  void clearSessionOrganizations() {
    _organizations = const [];
    _isLoading = false;
    notifyListeners();
  }

  void addOrganization({
    required OrganizationType type,
    required String document,
    required String name,
    String? tradeName,
    OrganizationStatus status = OrganizationStatus.active,
  }) {
    _createOrganization(
      type: type,
      document: document,
      name: name,
      tradeName: tradeName,
      status: status,
    );
  }

  void addCompany({
    required String name,
    String? tradeName,
  }) {
    addOrganization(
      type: OrganizationType.pj,
      document: '00.000.000/0000-00',
      name: name,
      tradeName: tradeName,
    );
  }

  Future<void> _createOrganization({
    required OrganizationType type,
    required String document,
    required String name,
    String? tradeName,
    OrganizationStatus status = OrganizationStatus.active,
  }) async {
    final organization = await _organizationRepository.create(
      type: type,
      document: document,
      name: name,
      tradeName: tradeName,
      status: status,
    );

    _organizations = [..._organizations, organization];
    SessionOrganizationRegistry.registerOrganization(organization.id);

    if (_organizations.length == 1 || selectedOrganizationId == null) {
      final handler = _organizationSelectionHandler;
      if (handler != null) {
        await handler(organization.id);
      } else {
        _activeContext.setActiveOrganization(organization.id);
      }
    }

    notifyListeners();
  }

  void updateOrganization(Organization organization) {
    _persistOrganizationUpdate(organization);
  }

  Future<void> _persistOrganizationUpdate(Organization organization) async {
    final updated = await _organizationRepository.update(organization);
    if (updated == null) return;

    final index = _organizations.indexWhere((org) => org.id == updated.id);
    if (index == -1) return;

    final next = [..._organizations];
    next[index] = updated;
    _organizations = next;
    notifyListeners();
  }

  Future<void> refresh() => _loadOrganizations();

  Future<void> _loadOrganizations() async {
    _isLoading = true;
    notifyListeners();

    _organizations = await _organizationRepository.listAll();

    if (_organizations.isNotEmpty &&
        _activeContext.activeOrganizationId == null) {
      _activeContext.setActiveOrganization(_organizations.first.id);
    }

    _isLoading = false;
    notifyListeners();
  }

  void _onActiveOrganizationChanged() => notifyListeners();

  @override
  void dispose() {
    _activeContext.removeListener(_onActiveOrganizationChanged);
    super.dispose();
  }
}

class CompanyScope extends InheritedNotifier<CompanyContext> {
  const CompanyScope({
    required CompanyContext companyContext,
    required super.child,
    super.key,
  }) : super(notifier: companyContext);

  static CompanyContext of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CompanyScope>();
    assert(scope != null, 'CompanyScope não encontrado na árvore de widgets.');
    return scope!.notifier!;
  }

  static CompanyContext read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<CompanyScope>();
    assert(scope != null, 'CompanyScope não encontrado na árvore de widgets.');
    return scope!.notifier!;
  }
}
