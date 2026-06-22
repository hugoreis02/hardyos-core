import 'package:flutter/material.dart';

import '../../../../core/design_system/colors/hardyos_colors.dart';
import '../../../../core/design_system/radius/hardyos_radius.dart';
import '../../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../../core/design_system/typography/hardyos_typography.dart';
import '../../../../core/design_system/widgets/hardyos_button.dart';
import '../../../../core/design_system/widgets/hardyos_section_title.dart';
import '../../../../core/design_system/widgets/hardyos_text_field.dart';
import '../../domain/entities/analytics_indicator_source_type.dart';
import '../../domain/entities/analytics_metric_type.dart';
import '../../domain/entities/analytics_visualization_type.dart';
import '../controllers/analytics_indicator_controller.dart';

/// Tela MVP do construtor de indicadores dinâmicos.
class IndicatorBuilderPage extends StatefulWidget {
  const IndicatorBuilderPage({
    required this.controller,
    super.key,
  });

  final AnalyticsIndicatorController controller;

  @override
  State<IndicatorBuilderPage> createState() => _IndicatorBuilderPageState();
}

class _IndicatorBuilderPageState extends State<IndicatorBuilderPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _eventTypeController = TextEditingController();
  final _fieldController = TextEditingController();
  final _numeratorController = TextEditingController();
  final _denominatorController = TextEditingController();
  final _daysController = TextEditingController(text: '30');
  final _groupByController = TextEditingController();

  AnalyticsIndicatorSourceType _sourceType =
      AnalyticsIndicatorSourceType.analyticsEvents;
  AnalyticsMetricType _metricType = AnalyticsMetricType.count;
  AnalyticsVisualizationType _visualizationType =
      AnalyticsVisualizationType.number;

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _eventTypeController.dispose();
    _fieldController.dispose();
    _numeratorController.dispose();
    _denominatorController.dispose();
    _daysController.dispose();
    _groupByController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await widget.controller.createIndicator(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        sourceType: _sourceType,
        metricType: _metricType,
        groupBy: _groupByController.text.trim().isEmpty
            ? null
            : _groupByController.text.trim(),
        filters: {
          if (_eventTypeController.text.trim().isNotEmpty)
            'event_type': _eventTypeController.text.trim(),
          if (_fieldController.text.trim().isNotEmpty)
            'field': _fieldController.text.trim(),
          if (_numeratorController.text.trim().isNotEmpty)
            'numerator_event_type': _numeratorController.text.trim(),
          if (_denominatorController.text.trim().isNotEmpty)
            'denominator_event_type': _denominatorController.text.trim(),
          'days': int.tryParse(_daysController.text.trim()) ?? 30,
        },
        visualizationType: _visualizationType,
      );

      if (!mounted) return;
      _formKey.currentState!.reset();
      _nameController.clear();
      _descriptionController.clear();
      _eventTypeController.clear();
      _fieldController.clear();
      _numeratorController.clear();
      _denominatorController.clear();
      _groupByController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Indicador dinâmico criado com sucesso.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao criar indicador: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.md,
        vertical: HardyOsSpacing.xl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: HardyOsSpacing.layout * 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HardyOsSectionTitle(
                  title: 'Construtor de Indicadores',
                  subtitle:
                      'Configure indicadores de negócio sem código para a organização ativa.',
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: HardyOsSpacing.xl),
                HardyOsTextField(
                  controller: _nameController,
                  label: 'Nome do indicador',
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Obrigatório' : null,
                ),
                const SizedBox(height: HardyOsSpacing.md),
                HardyOsTextField(
                  controller: _descriptionController,
                  label: 'Descrição',
                  maxLines: 2,
                ),
                const SizedBox(height: HardyOsSpacing.lg),
                _DropdownField<AnalyticsIndicatorSourceType>(
                  label: 'Fonte de dados',
                  value: _sourceType,
                  items: AnalyticsIndicatorSourceType.values,
                  itemLabel: (item) => item.label,
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _sourceType = value);
                  },
                ),
                const SizedBox(height: HardyOsSpacing.md),
                _DropdownField<AnalyticsMetricType>(
                  label: 'Tipo de métrica',
                  value: _metricType,
                  items: AnalyticsMetricType.values,
                  itemLabel: (item) => item.label,
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _metricType = value);
                  },
                ),
                const SizedBox(height: HardyOsSpacing.md),
                _DropdownField<AnalyticsVisualizationType>(
                  label: 'Visualização',
                  value: _visualizationType,
                  items: AnalyticsVisualizationType.values,
                  itemLabel: (item) => item.label,
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _visualizationType = value);
                  },
                ),
                const SizedBox(height: HardyOsSpacing.lg),
                Text(
                  'Filtros',
                  style: HardyOsTypography.title.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: HardyOsSpacing.sm),
                HardyOsTextField(
                  controller: _eventTypeController,
                  label: 'Tipo de evento (opcional)',
                  hint: 'indicator_created',
                ),
                const SizedBox(height: HardyOsSpacing.md),
                HardyOsTextField(
                  controller: _fieldController,
                  label: 'Campo do payload (sum/avg)',
                  hint: 'actualValue',
                ),
                const SizedBox(height: HardyOsSpacing.md),
                HardyOsTextField(
                  controller: _numeratorController,
                  label: 'Numerador (rate)',
                  hint: 'entry_created',
                ),
                const SizedBox(height: HardyOsSpacing.md),
                HardyOsTextField(
                  controller: _denominatorController,
                  label: 'Denominador (rate)',
                  hint: 'indicator_created',
                ),
                const SizedBox(height: HardyOsSpacing.md),
                HardyOsTextField(
                  controller: _daysController,
                  label: 'Período (dias)',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: HardyOsSpacing.md),
                HardyOsTextField(
                  controller: _groupByController,
                  label: 'Agrupar por (event_type ou user_id)',
                ),
                const SizedBox(height: HardyOsSpacing.xl),
                HardyOsButton(
                  label: _isSaving ? 'Salvando...' : 'Criar indicador',
                  icon: Icons.add_chart,
                  onPressed: _isSaving ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: HardyOsTypography.caption.copyWith(
            color: HardyOsColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: HardyOsSpacing.xs),
        DropdownButtonFormField<T>(
          key: ValueKey('$label-$value'),
          initialValue: value,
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
            contentPadding: const EdgeInsets.symmetric(
              horizontal: HardyOsSpacing.md,
              vertical: HardyOsSpacing.sm,
            ),
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(itemLabel(item)),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
