import 'package:flutter/material.dart';

/// Escala de bordas arredondadas global do HardyOS.
///
/// Todos os border radius devem utilizar estas constantes.
/// Nunca utilize valores numéricos diretamente nas telas ou widgets.
abstract final class HardyOsRadius {
  /// 4px — bordas sutis (chips, badges).
  static const double xs = 4;

  /// 8px — bordas compactas (inputs, botões pequenos).
  static const double sm = 8;

  /// 12px — bordas padrão (cards, botões).
  static const double md = 12;

  /// 16px — bordas amplas (modais, painéis).
  static const double lg = 16;

  /// 24px — bordas de destaque (hero cards).
  static const double xl = 24;

  /// Borda totalmente arredondada (pills, avatares).
  static const double full = 999;

  // ── BorderRadius pré-construídos ──────────────────────────────────────────

  static final BorderRadius borderXs = BorderRadius.circular(xs);
  static final BorderRadius borderSm = BorderRadius.circular(sm);
  static final BorderRadius borderMd = BorderRadius.circular(md);
  static final BorderRadius borderLg = BorderRadius.circular(lg);
  static final BorderRadius borderXl = BorderRadius.circular(xl);
  static final BorderRadius borderFull = BorderRadius.circular(full);
}
