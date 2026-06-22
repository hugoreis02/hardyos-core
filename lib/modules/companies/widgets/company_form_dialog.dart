import 'package:flutter/material.dart';

import '../../../core/design_system/colors/hardyos_colors.dart';
import '../../../core/design_system/radius/hardyos_radius.dart';
import '../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../core/design_system/typography/hardyos_typography.dart';
import '../../../core/design_system/widgets/hardyos_button.dart';
import '../../../core/design_system/widgets/hardyos_text_field.dart';
import '../../../core/organization/models/organization.dart';
import '../../../core/organization/models/organization_status.dart';
import '../../../core/organization/models/organization_type.dart';

/// Resultado do formulário de organização.
class OrganizationFormResult {
  const OrganizationFormResult({
    required this.type,
    required this.document,
    required this.name,
    this.tradeName,
    required this.status,
  });

  final OrganizationType type;
  final String document;
  final String name;
  final String? tradeName;
  final OrganizationStatus status;
}

/// Alias de compatibilidade.
typedef CompanyFormResult = OrganizationFormResult;

/// Modal de criação e edição de organização (PF ou PJ).
class OrganizationFormDialog extends StatefulWidget {
  const OrganizationFormDialog({
    this.organization,
    super.key,
  });

  final Organization? organization;

  bool get isEditing => organization != null;

  @override
  State<OrganizationFormDialog> createState() => _OrganizationFormDialogState();
}

/// Alias de compatibilidade.
typedef CompanyFormDialog = OrganizationFormDialog;

class _OrganizationFormDialogState extends State<OrganizationFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late OrganizationType _type;
  late OrganizationStatus _status;
  late final TextEditingController _documentController;
  late final TextEditingController _nameController;
  late final TextEditingController _tradeNameController;

  @override
  void initState() {
    super.initState();
    final org = widget.organization;
    _type = org?.type ?? OrganizationType.pj;
    _status = org?.status ?? OrganizationStatus.active;
    _documentController = TextEditingController(text: org?.document ?? '');
    _nameController = TextEditingController(text: org?.name ?? '');
    _tradeNameController = TextEditingController(text: org?.tradeName ?? '');
  }

  @override
  void dispose() {
    _documentController.dispose();
    _nameController.dispose();
    _tradeNameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      OrganizationFormResult(
        type: _type,
        document: _documentController.text.trim(),
        name: _nameController.text.trim(),
        tradeName: _type == OrganizationType.pj &&
                _tradeNameController.text.trim().isNotEmpty
            ? _tradeNameController.text.trim()
            : null,
        status: _status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPf = _type == OrganizationType.pf;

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
                  widget.isEditing
                      ? 'Editar Organização'
                      : 'Nova Organização',
                  style: HardyOsTypography.title.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: HardyOsSpacing.xs),
                Text(
                  'Cadastre Pessoa Física ou Pessoa Jurídica no HardyOS.',
                  style: HardyOsTypography.body.copyWith(
                    color: HardyOsColors.textSecondary,
                  ),
                ),
                const SizedBox(height: HardyOsSpacing.lg),
                _TypeSelector(
                  selected: _type,
                  enabled: !widget.isEditing,
                  onChanged: (type) => setState(() => _type = type),
                ),
                const SizedBox(height: HardyOsSpacing.md),
                HardyOsTextField(
                  controller: _documentController,
                  label: '${_type.documentLabel} *',
                  hint: isPf ? '000.000.000-00' : '00.000.000/0000-00',
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe o ${_type.documentLabel}';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: HardyOsSpacing.md),
                HardyOsTextField(
                  controller: _nameController,
                  label: isPf ? 'Nome Completo *' : 'Razão Social *',
                  hint: isPf ? 'Ex.: João da Silva' : 'Ex.: MIMEG Indústria Ltda',
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return isPf
                          ? 'Informe o nome completo'
                          : 'Informe a razão social';
                    }
                    return null;
                  },
                ),
                if (!isPf) ...[
                  const SizedBox(height: HardyOsSpacing.md),
                  HardyOsTextField(
                    controller: _tradeNameController,
                    label: 'Nome Fantasia',
                    hint: 'Opcional',
                    textInputAction: TextInputAction.next,
                  ),
                ],
                if (widget.isEditing) ...[
                  const SizedBox(height: HardyOsSpacing.md),
                  _StatusSelector(
                    selected: _status,
                    onChanged: (status) => setState(() => _status = status),
                  ),
                ],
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
                        onPressed: _submit,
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

class _TypeSelector extends StatelessWidget {
  const _TypeSelector({
    required this.selected,
    required this.onChanged,
    required this.enabled,
  });

  final OrganizationType selected;
  final ValueChanged<OrganizationType> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: OrganizationType.values.map((type) {
        final isSelected = selected == type;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: type == OrganizationType.pf ? HardyOsSpacing.xs : 0,
              left: type == OrganizationType.pj ? HardyOsSpacing.xs : 0,
            ),
            child: HardyOsButton(
              label: type.shortLabel,
              variant: isSelected
                  ? HardyOsButtonVariant.primary
                  : HardyOsButtonVariant.secondary,
              onPressed: enabled && !isSelected ? () => onChanged(type) : null,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _StatusSelector extends StatelessWidget {
  const _StatusSelector({
    required this.selected,
    required this.onChanged,
  });

  final OrganizationStatus selected;
  final ValueChanged<OrganizationStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status da Organização',
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textSecondary,
          ),
        ),
        const SizedBox(height: HardyOsSpacing.xs),
        Row(
          children: OrganizationStatus.values.map((status) {
            final isSelected = selected == status;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: status == OrganizationStatus.active
                      ? HardyOsSpacing.xs
                      : 0,
                  left: status == OrganizationStatus.inactive
                      ? HardyOsSpacing.xs
                      : 0,
                ),
                child: HardyOsButton(
                  label: status.label,
                  variant: isSelected
                      ? HardyOsButtonVariant.primary
                      : HardyOsButtonVariant.secondary,
                  onPressed:
                      !isSelected ? () => onChanged(status) : null,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
