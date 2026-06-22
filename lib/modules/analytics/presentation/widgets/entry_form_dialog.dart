import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_button.dart';
import '../../../../core/design_system/widgets/hardyos_text_field.dart';
import '../../domain/entities/analytics_indicator_entry.dart';
import '../state/analytics_catalog_state.dart';
import 'analytics_indicator_dropdown.dart';
import 'analytics_sector_dropdown.dart';

/// Resultado do formulário de lançamento.
class EntryFormResult {
  const EntryFormResult({
    required this.indicatorId,
    required this.period,
    required this.actualValue,
    this.targetValue,
    this.notes,
  });

  final String indicatorId;
  final String period;
  final double actualValue;
  final double? targetValue;
  final String? notes;
}

/// Modal de criação e edição de lançamentos.
class EntryFormDialog extends StatefulWidget {
  const EntryFormDialog({
    required this.catalog,
    this.entry,
    this.initialSectorId,
    this.initialIndicatorId,
    super.key,
  });

  final AnalyticsCatalogState catalog;
  final AnalyticsIndicatorEntry? entry;
  final String? initialSectorId;
  final String? initialIndicatorId;

  bool get isEditing => entry != null;

  @override
  State<EntryFormDialog> createState() => _EntryFormDialogState();
}

class _EntryFormDialogState extends State<EntryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _periodController;
  late final TextEditingController _actualController;
  late final TextEditingController _targetController;
  late final TextEditingController _notesController;
  late String? _selectedSectorId;
  late String? _selectedIndicatorId;

  @override
  void initState() {
    super.initState();
    _periodController =
        TextEditingController(text: widget.entry?.period ?? '');
    _actualController = TextEditingController(
      text: widget.entry?.actualValue.toString() ?? '',
    );
    _targetController = TextEditingController(
      text: widget.entry?.targetValue?.toString() ?? '',
    );
    _notesController = TextEditingController(text: widget.entry?.notes ?? '');

    if (widget.entry != null) {
      final linkedIndicator = widget.catalog.indicatorFor(widget.entry!.indicatorId);
      _selectedSectorId = linkedIndicator?.sectorId;
      _selectedIndicatorId = widget.entry!.indicatorId;
    } else {
      _selectedSectorId = widget.initialSectorId ??
          (widget.catalog.sectors.isNotEmpty
              ? widget.catalog.sectors.first.id
              : null);
      _selectedIndicatorId = widget.initialIndicatorId;
    }
  }

  @override
  void dispose() {
    _periodController.dispose();
    _actualController.dispose();
    _targetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? get _effectiveSectorId {
    final sectors = widget.catalog.sectors;
    if (_selectedSectorId != null &&
        sectors.any((sector) => sector.id == _selectedSectorId)) {
      return _selectedSectorId;
    }
    return sectors.isNotEmpty ? sectors.first.id : null;
  }

  String? get _effectiveIndicatorId {
    final indicators = widget.catalog.indicatorsForSector(_effectiveSectorId);
    if (_selectedIndicatorId != null &&
        indicators.any((indicator) => indicator.id == _selectedIndicatorId)) {
      return _selectedIndicatorId;
    }
    return indicators.isNotEmpty ? indicators.first.id : null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final sectorId = _effectiveSectorId;
    final indicatorId = _effectiveIndicatorId;
    if (sectorId == null || indicatorId == null) return;

    final targetText = _targetController.text.trim();
    final targetValue = targetText.isEmpty
        ? null
        : double.tryParse(targetText.replaceAll(',', '.'));

    Navigator.of(context).pop(
      EntryFormResult(
        indicatorId: indicatorId,
        period: _periodController.text.trim(),
        actualValue:
            double.parse(_actualController.text.trim().replaceAll(',', '.')),
        targetValue: targetValue,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.catalog,
      builder: (context, _) {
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
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget.isEditing
                            ? 'Editar Lançamento'
                            : 'Novo Lançamento',
                        style: HardyOsTypography.title.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: HardyOsSpacing.xs),
                      Text(
                        'Registre o valor histórico de um indicador cadastrado.',
                        style: HardyOsTypography.body.copyWith(
                          color: HardyOsColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: HardyOsSpacing.lg),
                      AnalyticsSectorDropdown(
                        catalog: widget.catalog,
                        label: 'Setor',
                        isRequired: true,
                        value: _effectiveSectorId,
                        onChanged: (value) {
                          setState(() {
                            _selectedSectorId = value;
                            _selectedIndicatorId = null;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Selecione um setor';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: HardyOsSpacing.md),
                      AnalyticsIndicatorDropdown(
                        catalog: widget.catalog,
                        sectorId: _effectiveSectorId,
                        label: 'Indicador',
                        isRequired: true,
                        value: _effectiveIndicatorId,
                        onChanged: (value) =>
                            setState(() => _selectedIndicatorId = value),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Selecione um indicador';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: HardyOsSpacing.md),
                      HardyOsTextField(
                        controller: _periodController,
                        label: 'Competência *',
                        hint: 'Ex.: Jan/2026',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Informe a competência';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: HardyOsSpacing.md),
                      HardyOsTextField(
                        controller: _actualController,
                        label: 'Valor Realizado *',
                        hint: '0',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9.,]'),
                          ),
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Informe o valor realizado';
                          }
                          final parsed = double.tryParse(
                            value.trim().replaceAll(',', '.'),
                          );
                          if (parsed == null) {
                            return 'Informe um valor numérico válido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: HardyOsSpacing.md),
                      HardyOsTextField(
                        controller: _targetController,
                        label: 'Meta',
                        hint: 'Opcional',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9.,]'),
                          ),
                        ],
                      ),
                      const SizedBox(height: HardyOsSpacing.md),
                      HardyOsTextField(
                        controller: _notesController,
                        label: 'Observação',
                        hint: 'Opcional',
                        maxLines: 3,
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
          ),
        );
      },
    );
  }
}

/// Diálogo de confirmação para exclusão de lançamento.
class EntryDeleteDialog extends StatelessWidget {
  const EntryDeleteDialog({super.key});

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
                'Excluir lançamento',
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
