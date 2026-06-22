import 'package:flutter/material.dart';

/// Paleta de cores global do HardyOS.
///
/// Harmonizada com a identidade visual oficial da marca.
/// Todas as cores devem ser referenciadas a partir desta classe.
abstract final class HardyOsColors {
  // ── Base ──────────────────────────────────────────────────────────────────

  /// Fundo principal — preto profundo da marca.
  static const Color background = Color(0xFF000000);

  /// Superfície da sidebar e chrome estrutural.
  static const Color sidebar = Color(0xFF0A0E17);

  /// Superfícies elevadas — cards e painéis principais.
  static const Color surface = Color(0xFF0F1629);

  /// Superfícies secundárias — inputs, chips e camadas internas.
  static const Color surfaceVariant = Color(0xFF141E33);

  /// Estado hover e superfícies interativas.
  static const Color surfaceHighlight = Color(0xFF1A2744);

  // ── Brand (extraída da logo oficial) ─────────────────────────────────────

  /// Azul profundo do gradiente da marca.
  static const Color brandDeep = Color(0xFF1565C0);

  /// Azul claro do gradiente da marca.
  static const Color brandLight = Color(0xFF42A5F5);

  /// Cor primária da marca HardyOS.
  static const Color primary = Color(0xFF1976D2);

  /// Cor de destaque — tom intermediário do gradiente.
  static const Color highlight = brandLight;

  /// Cor de acento — destaque "OS" da logo.
  static const Color accent = Color(0xFF2196F3);

  /// Cor secundária — alias de destaque para compatibilidade.
  static const Color secondary = highlight;

  // ── Semânticas ───────────────────────────────────────────────────────────

  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);

  // ── Texto ─────────────────────────────────────────────────────────────────

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0AEC0);
  static const Color textDisabled = Color(0xFF64748B);

  // ── Utilitários ───────────────────────────────────────────────────────────

  static const Color divider = Color(0xFF1E293B);
  static const Color border = Color(0xFF2A3F5F);
  static const Color overlay = Color(0xCC000000);

  /// Gradiente principal da marca HardyOS.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brandLight, brandDeep],
  );

  /// Cor de contraste sobre [primary].
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Cor de contraste sobre [secondary].
  static const Color onSecondary = Color(0xFFFFFFFF);

  /// Cor de contraste sobre [surface].
  static const Color onSurface = textPrimary;

  /// Cor de contraste sobre [background].
  static const Color onBackground = textPrimary;
}
