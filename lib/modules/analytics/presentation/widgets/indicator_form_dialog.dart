import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_button.dart';
import '../../../../core/design_system/widgets/hardyos_text_field.dart';
import '../../domain/entities/analytics_indicator.dart';
import '../../domain/entities/indicator_unit.dart';
import '../state/analytics_catalog_state.dart';
import 'analytics_sector_dropdown.dart';

/// Resultado do formulário de indicador.
class IndicatorFormResult {
  const IndicatorFormResult({
    required this.name,
    required this.description,
    required this.sectorId,
    required this.unit,
  });

  final String name;
  final String description;
  final String sectorId;
  final IndicatorUnit unit;
}

/// Modal de criação e edição de indicadores.
class IndicatorFormDialog extends StatefulWidget {
  const IndicatorFormDialog({
    required this.catalog,
    this.indicator,
    super.key,
  });

  final AnalyticsCatalogState catalog;
  final AnalyticsIndicator? indicator;

  bool get isEditing => indicator != null;

  @override
  State<IndicatorFormDialog> createState() => _IndicatorFormDialogState();
}

class _IndicatorFormDialogState extends State<IndicatorFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late String? _selectedSectorId;
  late IndicatorUnit _selectedUnit;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.indicator?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.indicator?.description ?? '');
    _selectedSectorId = widget.indicator?.sectorId ??
        (widget.catalog.selectableSectors.isNotEmpty
            ? widget.catalog.selectableSectors.first.id
            : null);
    _selectedUnit = widget.indicator?.unit ?? IndicatorUnit.number;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String? get _effectiveSectorId {
    final sectors = widget.catalog.selectableSectors;
    if (_selectedSectorId != null &&
        sectors.any((sector) => sector.id == _selectedSectorId)) {
      return _selectedSectorId;
    }

    final currentSectorId = widget.indicator?.sectorId;
    if (currentSectorId != null &&
        widget.catalog.corporateSectors
            .any((sector) => sector.id == currentSectorId)) {
      return currentSectorId;
    }

    return sectors.isNotEmpty ? sectors.first.id : null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_effectiveSectorId == null) return;

    Navigator.of(context).pop(
      IndicatorFormResult(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        sectorId: _effectiveSectorId!,
        unit: _selectedUnit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.catalog,
      builder: (context, _) {
        final dataRevision = widget.catalog.revision;

        return Dialog(
          backgroundColor: HardyOsColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: HardyOsRadius.borderMd,
            side: const BorderSide(color: HardyOsColors.border),
          ),
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: HardyOsSpacing.layout * 10),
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
                          ? 'Editar Indicador'
                          : 'Novo Indicador',
                      style: HardyOsTypography.title.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: HardyOsSpacing.xs),
                    Text(
                      widget.isEditing
                          ? 'Atualize as informações do indicador.'
                          : 'Cadastre um indicador vinculado a um setor corporativo.',
                      style: HardyOsTypography.body.copyWith(
                        color: HardyOsColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: HardyOsSpacing.lg),
                    HardyOsTextField(
                      controller: _nameController,
                      label: 'Nome *',
                      hint: 'Ex.: Faturamento',
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Informe o nome do indicador';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: HardyOsSpacing.md),
                    HardyOsTextField(
                      controller: _descriptionController,
                      label: 'Descrição',
                      hint: 'Descreva o indicador',
                      maxLines: 3,
                    ),
                const SizedBox(height: HardyOsSpacing.md),
                AnalyticsSectorDropdown(
                  catalog: widget.catalog,
                  label: 'Setor Corporativo',
                  isRequired: true,
                  forSelection: true,
                  includeInactiveSectorId: widget.indicator?.sectorId,
                  value: _effectiveSectorId,
                  onChanged: (value) =>
                      setState(() => _selectedSectorId = value),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Selecione um setor corporativo';
                    }
                    return null;
                  },
                ),
                    const SizedBox(height: HardyOsSpacing.md),
                    _IndicatorDropdownField<IndicatorUnit>(
                      label: 'Unidade *',
                      dataRevision: dataRevision,
                      value: _selectedUnit,
                      items: IndicatorUnit.values
                          .map(
                            (unit) => DropdownMenuItem<IndicatorUnit>(
                              value: unit,
                              child: Text(unit.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _selectedUnit = value);
                      },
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
      },
    );
  }
}

class _IndicatorDropdownField<T> extends StatelessWidget {
  const _IndicatorDropdownField({
    required this.label,
    required this.dataRevision,
    required this.value,
    required this.items,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final int dataRevision;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final FormFieldValidator<T>? validator;

  String get _itemsSignature =>
      items.map((item) => '${item.value}').join(',');

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: HardyOsTypography.caption.copyWith(
            color: HardyOsColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: HardyOsSpacing.xs),
        DropdownButtonFormField<T>(
          key: ValueKey('$label-$dataRevision-$_itemsSignature-$value'),
          initialValue: value,
          items: items,
          onChanged: onChanged,
          validator: validator,
          dropdownColor: HardyOsColors.surfaceVariant,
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
            focusedBorder: OutlineInputBorder(
              borderRadius: HardyOsRadius.borderSm,
              borderSide: const BorderSide(color: HardyOsColors.highlight),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: HardyOsSpacing.md,
              vertical: HardyOsSpacing.sm,
            ),
          ),
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// Diálogo de confirmação para exclusão de indicador.
class IndicatorDeleteDialog extends StatelessWidget {
  const IndicatorDeleteDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: HardyOsColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: HardyOsRadius.borderMd,
        side: const BorderSide(color: HardyOsColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: HardyOsSpacing.layout * 8),
        child: Padding(
          padding: const EdgeInsets.all(HardyOsSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Excluir indicador',
                style: HardyOsTypography.title.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: HardyOsSpacing.sm),
              Text(
                'Deseja realmente excluir este indicador?',
                style: HardyOsTypography.body.copyWith(
                  color: HardyOsColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: HardyOsSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: HardyOsButton(
                      label: 'Cancelar',
                      variant: HardyOsButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: HardyOsSpacing.sm),
                  Expanded(
                    child: HardyOsButton(
                      label: 'Excluir',
                      icon: Icons.delete_outline,
                      variant: HardyOsButtonVariant.danger,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
