/// Caminhos centralizados dos assets de branding do HardyOS.
///
/// Utilize sempre estas constantes — nunca referencie caminhos de assets
/// diretamente nos widgets ou telas.
abstract final class HardyOsBranding {
  static const String _base = 'assets/branding';

  /// Logo horizontal oficial — sidebar, topbar e áreas amplas.
  static const String logoHorizontal = '$_base/logo_horizontal.png';

  /// Logo principal — alias da horizontal oficial.
  static const String logo = logoHorizontal;

  /// Logo compacta — mobile e contextos reduzidos.
  static const String logoCompact = '$_base/logo_compact.png';

  /// Favicon do ecossistema.
  static const String favicon = '$_base/favicon.png';

  /// Splash screen de inicialização.
  static const String splash = '$_base/splash.png';

  /// Tagline oficial da marca HardyOS.
  static const String tagline = 'Sistema Operacional Inteligente';

  /// Resolve o asset conforme a variante solicitada.
  static String assetFor(HardyOsLogoAsset variant) {
    return switch (variant) {
      HardyOsLogoAsset.horizontal => logoHorizontal,
      HardyOsLogoAsset.compact => logoCompact,
      HardyOsLogoAsset.favicon => favicon,
      HardyOsLogoAsset.splash => splash,
    };
  }

  /// Asset de fallback caso a variante solicitada falhe.
  static String get fallbackAsset => logoHorizontal;
}

/// Variantes de logo suportadas pelo ecossistema HardyOS.
enum HardyOsLogoAsset {
  horizontal,
  compact,
  favicon,
  splash,
}
