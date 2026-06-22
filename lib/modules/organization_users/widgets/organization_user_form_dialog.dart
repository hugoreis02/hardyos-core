import 'package:flutter/material.dart';

import '../../../core/design_system/colors/hardyos_colors.dart';
import '../../../core/design_system/radius/hardyos_radius.dart';
import '../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../core/design_system/typography/hardyos_typography.dart';
import '../../../core/design_system/widgets/hardyos_button.dart';
import '../../../core/design_system/widgets/hardyos_text_field.dart';
import '../../../core/organization/models/corporate_sector.dart';
import '../../../core/organization/models/organization_user.dart';
import '../../../core/organization/models/organization_user_role.dart';
import '../../../core/organization/models/organization_user_status.dart';

/// Resultado do formulário de usuário organizacional.
class OrganizationUserFormResult {
  const OrganizationUserFormResult({
    required this.name,
    required this.email,
    required this.corporateSectorId,
    required this.role,
    required this.status,
  });

  final String name;
  final String email;
  final String corporateSectorId;
  final OrganizationUserRole role;
  final OrganizationUserStatus status;
}

/// Modal de criação e edição de usuário organizacional.
class OrganizationUserFormDialog extends StatefulWidget {
  const OrganizationUserFormDialog({
    required this.sectors,
    this.user,
    super.key,
  });

  final List<CorporateSector> sectors;
  final OrganizationUser? user;

  bool get isEditing => user != null;

  @override
  State<OrganizationUserFormDialog> createState() =>
      _OrganizationUserFormDialogState();
}

class _OrganizationUserFormDialogState
    extends State<OrganizationUserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late String? _selectedSectorId;
  late OrganizationUserRole _role;
  late OrganizationUserStatus _status;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _selectedSectorId = user?.corporateSectorId ??
        (widget.sectors.isNotEmpty ? widget.sectors.first.id : null);
    _role = user?.role ?? OrganizationUserRole.user;
    _status = user?.status ?? OrganizationUserStatus.active;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSectorId == null) return;

    Navigator.of(context).pop(
      OrganizationUserFormResult(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        corporateSectorId: _selectedSectorId!,
        role: _role,
        status: _status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: HardyOsColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: HardyOsRadius.borderMd,
        side: const BorderSide(color: HardyOsColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: HardyOsSpacing.layout * 10),
        child: Padding(
          padding: const EdgeInsets.all(HardyOsSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.isEditing ? 'Editar Usuário' : 'Novo Usuário',
                  style: HardyOsTypography.title.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: HardyOsSpacing.xs),
                Text(
                  'Usuário vinculado à organização e setor corporativo.',
                  style: HardyOsTypography.body.copyWith(
                    color: HardyOsColors.textSecondary,
                  ),
                ),
                const SizedBox(height: HardyOsSpacing.lg),
                HardyOsTextField(
                  controller: _nameController,
                  label: 'Nome *',
                  hint: 'Ex.: Ana Souza',
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe o nome';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: HardyOsSpacing.md),
                HardyOsTextField(
                  controller: _emailController,
                  label: 'E-mail *',
                  hint: 'usuario@empresa.local',
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe o e-mail';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: HardyOsSpacing.md),
                _SectorDropdown(
                  sectors: widget.sectors,
                  selectedSectorId: _selectedSectorId,
                  onChanged: (value) =>
                      setState(() => _selectedSectorId = value),
                ),
                const SizedBox(height: HardyOsSpacing.md),
                _RoleSelector(
                  selected: _role,
                  onChanged: (role) => setState(() => _role = role),
                ),
                const SizedBox(height: HardyOsSpacing.md),
                _StatusSelector(
                  selected: _status,
                  onChanged: (status) => setState(() => _status = status),
                ),
                const SizedBox(height: HardyOsSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: HardyOsButton(
                        label: 'Cancelar',
                        variant: HardyOsButtonVariant.secondary,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: HardyOsSpacing.sm),
                    Expanded(
                      child: HardyOsButton(
                        label: 'Salvar',
                        icon: Icons.check,
                        onPressed:
                            widget.sectors.isEmpty ? null : _submit,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectorDropdown extends StatelessWidget {
  const _SectorDropdown({
    required this.sectors,
    required this.selectedSectorId,
    required this.onChanged,
  });

  final List<CorporateSector> sectors;
  final String? selectedSectorId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Setor Corporativo *',
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textSecondary,
          ),
        ),
        const SizedBox(height: HardyOsSpacing.xs),
        DropdownButtonFormField<String>(
          initialValue: selectedSectorId,
          decoration: InputDecoration(
            filled: true,
            fillColor: HardyOsColors.surfaceVariant,
            border: OutlineInputBorder(
              borderRadius: HardyOsRadius.borderSm,
              borderSide: const BorderSide(color: HardyOsColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: HardyOsRadius.borderSm,
              borderSide: const BorderSide(color: HardyOsColors.border),
            ),
          ),
          dropdownColor: HardyOsColors.surface,
          items: sectors
              .map(
                (sector) => DropdownMenuItem<String>(
                  value: sector.id,
                  child: Text(sector.name),
                ),
              )
              .toList(),
          onChanged: sectors.isEmpty ? null : onChanged,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Selecione um setor corporativo';
            }
            return null;
          },
        ),
      ],
    );
  }
}

class _RoleSelector extends StatelessWidget {
  const _RoleSelector({
    required this.selected,
    required this.onChanged,
  });

  final OrganizationUserRole selected;
  final ValueChanged<OrganizationUserRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Perfil',
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textSecondary,
          ),
        ),
        const SizedBox(height: HardyOsSpacing.xs),
        Row(
          children: OrganizationUserRole.values.map((role) {
            final isSelected = selected == role;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: role != OrganizationUserRole.values.last
                      ? HardyOsSpacing.xs
                      : 0,
                ),
                child: HardyOsButton(
                  label: role.label,
                  variant: isSelected
                      ? HardyOsButtonVariant.primary
                      : HardyOsButtonVariant.secondary,
                  compact: true,
                  onPressed: !isSelected ? () => onChanged(role) : null,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _StatusSelector extends StatelessWidget {
  const _StatusSelector({
    required this.selected,
    required this.onChanged,
  });

  final OrganizationUserStatus selected;
  final ValueChanged<OrganizationUserStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status',
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textSecondary,
          ),
        ),
        const SizedBox(height: HardyOsSpacing.xs),
        Row(
          children: OrganizationUserStatus.values.map((status) {
            final isSelected = selected == status;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: status == OrganizationUserStatus.active
                      ? HardyOsSpacing.xs
                      : 0,
                  left: status == OrganizationUserStatus.inactive
                      ? HardyOsSpacing.xs
                      : 0,
                ),
                child: HardyOsButton(
                  label: status.label,
                  variant: isSelected
                      ? HardyOsButtonVariant.primary
                      : HardyOsButtonVariant.secondary,
                  onPressed: !isSelected ? () => onChanged(status) : null,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
