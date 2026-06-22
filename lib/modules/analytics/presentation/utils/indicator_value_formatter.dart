import '../../domain/entities/indicator_unit.dart';

/// Formata valores de indicadores conforme a unidade cadastrada.
abstract final class IndicatorValueFormatter {
  static String format(double value, IndicatorUnit unit) {
    return switch (unit) {
      IndicatorUnit.currency => _formatCurrency(value),
      IndicatorUnit.percentage => '${_formatNumber(value)}%',
      IndicatorUnit.hours => '${_formatNumber(value)} h',
      IndicatorUnit.days => '${_formatNumber(value)} dias',
      IndicatorUnit.quantity => _formatNumber(value),
      IndicatorUnit.number => _formatNumber(value),
    };
  }

  static String formatPerformance(double actual, double target) {
    if (target == 0) return '—';
    final performance = (actual / target) * 100;
    return '${_formatNumber(performance)}%';
  }

  static String _formatCurrency(double value) {
    final formatted = value.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );
    return 'R\$ $formatted';
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(1).replaceAll('.', ',');
  }
}
