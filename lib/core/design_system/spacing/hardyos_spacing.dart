/// Escala de espaçamento global do HardyOS.
///
/// Todos os paddings, margins e gaps devem utilizar estas constantes.
/// Nunca utilize valores numéricos diretamente nas telas ou widgets.
abstract final class HardyOsSpacing {
  /// 4px — micro espaçamento interno.
  static const double xxs = 4;

  /// 8px — espaçamento compacto.
  static const double xs = 8;

  /// 12px — espaçamento entre elementos relacionados.
  static const double sm = 12;

  /// 16px — espaçamento padrão.
  static const double md = 16;

  /// 20px — espaçamento intermediário.
  static const double lg = 20;

  /// 24px — espaçamento entre seções.
  static const double xl = 24;

  /// 32px — espaçamento entre blocos.
  static const double xxl = 32;

  /// 40px — espaçamento amplo.
  static const double xxxl = 40;

  /// 48px — espaçamento de seção principal.
  static const double section = 48;

  /// 64px — espaçamento de layout macro.
  static const double layout = 64;

  // ── Dimensões de layout ───────────────────────────────────────────────────

  /// Largura da sidebar expandida em desktop.
  static const double sidebarWidthExpanded = 280;

  /// Largura da sidebar recolhida em desktop.
  static const double sidebarWidthCollapsed = 80;

  /// Largura da sidebar em desktop (estado expandido).
  static const double sidebarWidth = sidebarWidthExpanded;

  /// Duração da transição retrátil da sidebar.
  static const Duration sidebarTransitionDuration =
      Duration(milliseconds: 300);

  /// Altura da barra superior.
  static const double topbarHeight = layout;

  /// Breakpoint mínimo para layout desktop.
  static const double breakpointDesktop = layout * 16;

  // ── Dimensões de branding ─────────────────────────────────────────────────

  /// Altura da logo horizontal na sidebar.
  static const double logoHeightSidebar = section + xl;

  /// Altura da logo compacta na topbar mobile.
  static const double logoHeightCompact = xxxl;

  /// Altura da logo na splash screen.
  static const double logoHeightSplash = layout * 3;
}
