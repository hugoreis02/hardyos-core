import 'package:flutter/material.dart';

import '../../../core/design_system/colors/hardyos_colors.dart';
import '../../../core/design_system/radius/hardyos_radius.dart';
import '../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../core/design_system/typography/hardyos_typography.dart';
import '../../../core/design_system/widgets/hardyos_button.dart';
import '../../../core/design_system/widgets/hardyos_text_field.dart';
import '../../../core/organization/models/corporate_sector.dart';
import '../../../core/organization/models/corporate_sector_status.dart';

/// Resultado do formulário de setor corporativo.
class CorporateSectorFormResult {
  const CorporateSectorFormResult({
    required this.name,
    required this.status,
  });

  final String name;
  final CorporateSectorStatus status;
}

/// Modal de criação e edição de setor corporativo.
class CorporateSectorFormDialog extends StatefulWidget {
  const CorporateSectorFormDialog({
    this.sector,
    super.key,
  });

  final CorporateSector? sector;

  bool get isEditing => sector != null;

  @override
  State<CorporateSectorFormDialog> createState() =>
      _CorporateSectorFormDialogState();
}

class _CorporateSectorFormDialogState extends State<CorporateSectorFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late CorporateSectorStatus _status;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.sector?.name ?? '');
    _status = widget.sector?.status ?? CorporateSectorStatus.active;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      CorporateSectorFormResult(
        name: _nameController.text.trim(),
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
                  widget.isEditing
                      ? 'Editar Setor Corporativo'
                      : 'Novo Setor Corporativo',
                  style: HardyOsTypography.title.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: HardyOsSpacing.xs),
                Text(
                  'Estrutura organizacional vinculada à organização selecionada.',
                  style: HardyOsTypography.body.copyWith(
                    color: HardyOsColors.textSecondary,
                  ),
                ),
                const SizedBox(height: HardyOsSpacing.lg),
                HardyOsTextField(
                  controller: _nameController,
                  label: 'Nome do Setor *',
                  hint: 'Ex.: Comercial',
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe o nome do setor';
                    }
                    return null;
                  },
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

class _StatusSelector extends StatelessWidget {
  const _StatusSelector({
    required this.selected,
    required this.onChanged,
  });

  final CorporateSectorStatus selected;
  final ValueChanged<CorporateSectorStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status do Setor',
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textSecondary,
          ),
        ),
        const SizedBox(height: HardyOsSpacing.xs),
        Row(
          children: CorporateSectorStatus.values.map((status) {
            final isSelected = selected == status;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: status == CorporateSectorStatus.active
                      ? HardyOsSpacing.xs
                      : 0,
                  left: status == CorporateSectorStatus.inactive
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
