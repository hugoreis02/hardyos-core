/// Categorias oficiais de módulos do HardyOS (Architecture Charter v1.2 Rev. D).
enum ModuleCategory {
  /// Módulos nativos da plataforma HardyOS.
  core('CORE'),

  /// Aplicativos do ecossistema instaláveis.
  apps('APPS'),

  /// Contratação e gestão de aplicativos.
  marketplace('MARKETPLACE');

  const ModuleCategory(this.label);

  final String label;
}
