import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../colors/hardyos_colors.dart';

/// Tipografia global do HardyOS baseada na fonte Inter.
///
/// Todos os estilos de texto devem ser referenciados a partir desta classe.
abstract final class HardyOsTypography {
  static const String fontFamily = 'Inter';

  // ── Escala tipográfica ────────────────────────────────────────────────────

  /// Títulos de destaque — hero sections, splash screens.
  static TextStyle get displayLarge => _base(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.5,
      );

  /// Títulos de seção principal.
  static TextStyle get displayMedium => _base(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.25,
      );

  /// Cabeçalhos de página e módulos.
  static TextStyle get headline => _base(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  /// Títulos de cards, listas e componentes.
  static TextStyle get title => _base(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  /// Texto corrido e parágrafos.
  static TextStyle get body => _base(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );

  /// Legendas, metadados e rótulos auxiliares.
  static TextStyle get caption => _base(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        letterSpacing: 0.2,
      );

  // ── Material 3 TextTheme ──────────────────────────────────────────────────

  /// Constrói o [TextTheme] completo para integração com Material 3.
  static TextTheme get textTheme => TextTheme(
        displayLarge: displayLarge,
        displayMedium: displayMedium,
        displaySmall: headline,
        headlineLarge: displayMedium,
        headlineMedium: headline,
        headlineSmall: title,
        titleLarge: title,
        titleMedium: title.copyWith(fontSize: 16),
        titleSmall: title.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
        bodyLarge: body.copyWith(fontSize: 16),
        bodyMedium: body,
        bodySmall: caption,
        labelLarge: body.copyWith(fontWeight: FontWeight.w500),
        labelMedium: caption.copyWith(fontWeight: FontWeight.w500),
        labelSmall: caption.copyWith(fontSize: 11, letterSpacing: 0.4),
      );

  static TextStyle _base({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    double letterSpacing = 0,
    Color color = HardyOsColors.textPrimary,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }
}
