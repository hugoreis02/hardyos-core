import 'package:flutter/material.dart';

import '../application/organization_active_context.dart';
import '../domain/entities/corporate_sector.dart';
import '../domain/entities/corporate_sector_status.dart';
import '../domain/entities/organization.dart';
import '../domain/entities/organization_membership.dart';
import '../domain/entities/user.dart';
import '../domain/repositories/corporate_sector_repository.dart';
import '../domain/repositories/user_repository.dart';
import '../infrastructure/mappers/organization_user_mapper.dart';
import 'company_context.dart';
import 'models/organization_user.dart';
import 'models/organization_user_role.dart';
import 'models/organization_user_status.dart';

/// Escopo organizacional do HardyOS — fonte oficial de setores e usuários.
class OrganizationContext extends ChangeNotifier {
  OrganizationContext({
    required CompanyContext companyContext,
    required CorporateSectorRepository corporateSectorRepository,
    required UserRepository userRepository,
    required OrganizationActiveContext activeContext,
  })  : _companyContext = companyContext,
        _corporateSectorRepository = corporateSectorRepository,
        _userRepository = userRepository,
        _activeContext = activeContext {
    _companyContext.addListener(_onCompanyChanged);
    _activeContext.addListener(_onActiveOrganizationChanged);
    _reloadAllOrganizations();
  }

  final CompanyContext _companyContext;
  final CorporateSectorRepository _corporateSectorRepository;
  final UserRepository _userRepository;
  final OrganizationActiveContext _activeContext;

  Map<String, List<CorporateSector>> _sectorsByOrganization = {};
  Map<String, List<OrganizationUser>> _usersByOrganization = {};
  bool _isLoading = true;

  bool get isLoading => _isLoading;

  Organization? get selectedOrganization =>
      _companyContext.selectedOrganization;

  Organization? get activeCompany => selectedOrganization;

  List<CorporateSector> get corporateSectors {
    final organizationId = _activeContext.activeOrganizationId;
    if (organizationId == null) return const [];
    return sectorsForOrganization(organizationId);
  }

  List<OrganizationUser> get organizationUsers {
    final organizationId = _activeContext.activeOrganizationId;
    if (organizationId == null) return const [];
    return usersForOrganization(organizationId);
  }

  List<CorporateSector> sectorsForOrganization(String organizationId) {
    return List.unmodifiable(
      _sectorsByOrganization[organizationId] ?? const [],
    );
  }

  List<OrganizationUser> usersForOrganization(String organizationId) {
    return List.unmodifiable(
      _usersByOrganization[organizationId] ?? const [],
    );
  }

  int sectorCountForOrganization(String organizationId) {
    return _sectorsByOrganization[organizationId]?.length ?? 0;
  }

  int userCountForOrganization(String organizationId) {
    return _usersByOrganization[organizationId]?.length ?? 0;
  }

  CorporateSector? findCorporateSector(String sectorId) {
    for (final sectors in _sectorsByOrganization.values) {
      for (final sector in sectors) {
        if (sector.id == sectorId) return sector;
      }
    }
    return null;
  }

  String? sectorNameForUser(OrganizationUser user) {
    return findCorporateSector(user.corporateSectorId)?.name;
  }

  void addCorporateSector({
    required String organizationId,
    required String name,
    CorporateSectorStatus status = CorporateSectorStatus.active,
  }) {
    _createCorporateSector(
      organizationId: organizationId,
      name: name,
      status: status,
    );
  }

  Future<void> _createCorporateSector({
    required String organizationId,
    required String name,
    CorporateSectorStatus status = CorporateSectorStatus.active,
  }) async {
    final sector = await _corporateSectorRepository.create(
      organizationId: organizationId,
      name: name,
      status: status,
    );

    final current = List<CorporateSector>.from(
      _sectorsByOrganization[organizationId] ?? const [],
    );
    current.add(sector);
    _sectorsByOrganization = {
      ..._sectorsByOrganization,
      organizationId: current,
    };
    notifyListeners();
  }

  void updateCorporateSector(CorporateSector sector) {
    _persistCorporateSectorUpdate(sector);
  }

  Future<void> _persistCorporateSectorUpdate(CorporateSector sector) async {
    final updated = await _corporateSectorRepository.update(sector);
    if (updated == null) return;

    final sectors = _sectorsByOrganization[updated.organizationId];
    if (sectors == null) return;

    final index = sectors.indexWhere((item) => item.id == updated.id);
    if (index == -1) return;

    final next = List<CorporateSector>.from(sectors);
    next[index] = updated;
    _sectorsByOrganization = {
      ..._sectorsByOrganization,
      updated.organizationId: next,
    };
    notifyListeners();
  }

  void setCorporateSectorStatus(
    String sectorId,
    CorporateSectorStatus status,
  ) {
    final sector = findCorporateSector(sectorId);
    if (sector == null) return;
    updateCorporateSector(sector.copyWith(status: status));
  }

  void addOrganizationUser({
    required String organizationId,
    required String corporateSectorId,
    required String name,
    required String email,
    OrganizationUserRole role = OrganizationUserRole.user,
    OrganizationUserStatus status = OrganizationUserStatus.active,
  }) {
    _createOrganizationUser(
      organizationId: organizationId,
      corporateSectorId: corporateSectorId,
      name: name,
      email: email,
      role: role,
      status: status,
    );
  }

  Future<void> _createOrganizationUser({
    required String organizationId,
    required String corporateSectorId,
    required String name,
    required String email,
    OrganizationUserRole role = OrganizationUserRole.user,
    OrganizationUserStatus status = OrganizationUserStatus.active,
  }) async {
    if (!_sectorBelongsToOrganization(organizationId, corporateSectorId)) {
      return;
    }

    final user = await _userRepository.create(name: name, email: email);
    await _userRepository.linkToOrganization(
      userId: user.id,
      organizationId: organizationId,
      corporateSectorId: corporateSectorId,
      role: OrganizationUserMapper.toDomainRole(role),
      status: OrganizationUserMapper.toDomainStatus(status),
    );

    await _reloadOrganization(organizationId);
  }

  void updateOrganizationUser(OrganizationUser user) {
    _persistOrganizationUserUpdate(user);
  }

  Future<void> _persistOrganizationUserUpdate(OrganizationUser user) async {
    if (!_sectorBelongsToOrganization(
      user.organizationId,
      user.corporateSectorId,
    )) {
      return;
    }

    final members =
        await _userRepository.listByOrganization(user.organizationId);
    OrganizationMember? member;
    for (final item in members) {
      if (item.id == user.id) {
        member = item;
        break;
      }
    }
    if (member == null) return;

    await _userRepository.update(
      organizationId: user.organizationId,
      user: User(
        id: user.id,
        name: user.name,
        email: user.email,
        createdAt: member.createdAt,
      ),
    );

    await _userRepository.updateMembership(
      organizationId: user.organizationId,
      membership: member.membership.copyWith(
        corporateSectorId: user.corporateSectorId,
        role: OrganizationUserMapper.toDomainRole(user.role),
        status: OrganizationUserMapper.toDomainStatus(user.status),
      ),
    );

    await _reloadOrganization(user.organizationId);
  }

  void setOrganizationUserStatus(
    String userId,
    OrganizationUserStatus status,
  ) {
    for (final users in _usersByOrganization.values) {
      for (final user in users) {
        if (user.id == userId) {
          updateOrganizationUser(user.copyWith(status: status));
          return;
        }
      }
    }
  }

  bool _sectorBelongsToOrganization(
    String organizationId,
    String corporateSectorId,
  ) {
    final sectors = _sectorsByOrganization[organizationId] ?? const [];
    return sectors.any((sector) => sector.id == corporateSectorId);
  }

  Future<void> _reloadOrganization(String organizationId) async {
    final sectors =
        await _corporateSectorRepository.listByOrganization(organizationId);
    final members = await _userRepository.listByOrganization(organizationId);

    _sectorsByOrganization = {
      ..._sectorsByOrganization,
      organizationId: sectors,
    };
    _usersByOrganization = {
      ..._usersByOrganization,
      organizationId: OrganizationUserMapper.fromMembers(members),
    };
    notifyListeners();
  }

  Future<void> _reloadAllOrganizations() async {
    _isLoading = true;
    notifyListeners();

    final sectorsMap = <String, List<CorporateSector>>{};
    final usersMap = <String, List<OrganizationUser>>{};

    for (final organization in _companyContext.organizations) {
      final organizationId = organization.id;
      sectorsMap[organizationId] =
          await _corporateSectorRepository.listByOrganization(organizationId);
      final members =
          await _userRepository.listByOrganization(organizationId);
      usersMap[organizationId] = OrganizationUserMapper.fromMembers(members);
    }

    _sectorsByOrganization = sectorsMap;
    _usersByOrganization = usersMap;
    _isLoading = false;
    notifyListeners();
  }

  void _onCompanyChanged() => _reloadAllOrganizations();

  void _onActiveOrganizationChanged() => notifyListeners();

  @override
  void dispose() {
    _companyContext.removeListener(_onCompanyChanged);
    _activeContext.removeListener(_onActiveOrganizationChanged);
    super.dispose();
  }
}

class OrganizationScope extends InheritedNotifier<OrganizationContext> {
  const OrganizationScope({
    required OrganizationContext organizationContext,
    required super.child,
    super.key,
  }) : super(notifier: organizationContext);

  static OrganizationContext of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<OrganizationScope>();
    assert(
      scope != null,
      'OrganizationScope não encontrado na árvore de widgets.',
    );
    return scope!.notifier!;
  }

  static OrganizationContext read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<OrganizationScope>();
    assert(
      scope != null,
      'OrganizationScope não encontrado na árvore de widgets.',
    );
    return scope!.notifier!;
  }
}
