import 'package:flutter/material.dart';

/// Escala de sombras global do HardyOS.
///
/// Todas as elevações visuais devem utilizar estas constantes.
abstract final class HardyOsShadows {
  static const Color _shadowColor = Color(0x33000000);
  static const Color _shadowElevated = Color(0x40000000);
  static const Color _glowSubtle = Color(0x1A1976D2);
  static const Color _glowBrand = Color(0x1242A5F5);

  /// Sem sombra — elementos planos.
  static const List<BoxShadow> none = [];

  /// Elevação baixa — cards em repouso.
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: _shadowColor,
      blurRadius: 6,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: _shadowElevated,
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  /// Elevação média — cards em hover, dropdowns.
  static const List<BoxShadow> md = [
    BoxShadow(
      color: _shadowColor,
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: _glowSubtle,
      blurRadius: 20,
      offset: Offset(0, 0),
    ),
  ];

  /// Elevação alta — hero cards e painéis de destaque.
  static const List<BoxShadow> lg = [
    BoxShadow(
      color: _shadowColor,
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
    BoxShadow(
      color: _glowSubtle,
      blurRadius: 28,
      spreadRadius: -4,
      offset: Offset(0, 0),
    ),
  ];

  /// Elevação máxima — overlays e dialogs.
  static const List<BoxShadow> xl = [
    BoxShadow(
      color: Color(0x4D000000),
      blurRadius: 32,
      offset: Offset(0, 12),
    ),
    BoxShadow(
      color: _glowBrand,
      blurRadius: 40,
      spreadRadius: -8,
      offset: Offset(0, 0),
    ),
  ];

  /// Brilho primário sutil — CTAs e elementos de destaque.
  static const List<BoxShadow> glowPrimary = [
    BoxShadow(
      color: _glowSubtle,
      blurRadius: 16,
      spreadRadius: 0,
      offset: Offset(0, 0),
    ),
  ];

  /// Brilho secundário — elementos interativos.
  static const List<BoxShadow> glowSecondary = [
    BoxShadow(
      color: _glowBrand,
      blurRadius: 12,
      offset: Offset(0, 0),
    ),
  ];

  /// Sombra estrutural — topbar e chrome.
  static const List<BoxShadow> chrome = [
    BoxShadow(
      color: _shadowElevated,
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];
}
