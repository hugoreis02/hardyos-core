import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../colors/hardyos_colors.dart';
import '../radius/hardyos_radius.dart';
import '../spacing/hardyos_spacing.dart';
import '../typography/hardyos_typography.dart';

/// Tema global do HardyOS — Dark Theme com Material 3.
///
/// Utilize [HardyOsTheme.dark] como theme do MaterialApp.
/// Todas as customizações visuais derivam das constantes do Design System.
abstract final class HardyOsTheme {
  /// Tema escuro padrão do ecossistema HardyOS.
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: HardyOsTypography.fontFamily,
        scaffoldBackgroundColor: HardyOsColors.background,
        colorScheme: _colorScheme,
        textTheme: HardyOsTypography.textTheme,
        appBarTheme: _appBarTheme,
        cardTheme: _cardTheme,
        elevatedButtonTheme: _elevatedButtonTheme,
        outlinedButtonTheme: _outlinedButtonTheme,
        textButtonTheme: _textButtonTheme,
        inputDecorationTheme: _inputDecorationTheme,
        dividerTheme: _dividerTheme,
        iconTheme: _iconTheme,
        snackBarTheme: _snackBarTheme,
        dialogTheme: _dialogTheme,
        bottomSheetTheme: _bottomSheetTheme,
        chipTheme: _chipTheme,
        tooltipTheme: _tooltipTheme,
        progressIndicatorTheme: _progressIndicatorTheme,
        switchTheme: _switchTheme,
        checkboxTheme: _checkboxTheme,
        radioTheme: _radioTheme,
        sliderTheme: _sliderTheme,
        tabBarTheme: _tabBarTheme,
        navigationBarTheme: _navigationBarTheme,
        navigationRailTheme: _navigationRailTheme,
        drawerTheme: _drawerTheme,
        listTileTheme: _listTileTheme,
        floatingActionButtonTheme: _fabTheme,
        popupMenuTheme: _popupMenuTheme,
        scrollbarTheme: _scrollbarTheme,
      );

  // ── ColorScheme ───────────────────────────────────────────────────────────

  static const ColorScheme _colorScheme = ColorScheme.dark(
    brightness: Brightness.dark,
    primary: HardyOsColors.primary,
    onPrimary: HardyOsColors.onPrimary,
    primaryContainer: HardyOsColors.surfaceHighlight,
    onPrimaryContainer: HardyOsColors.textPrimary,
    secondary: HardyOsColors.secondary,
    onSecondary: HardyOsColors.onSecondary,
    secondaryContainer: HardyOsColors.surfaceVariant,
    onSecondaryContainer: HardyOsColors.textPrimary,
    surface: HardyOsColors.surface,
    onSurface: HardyOsColors.onSurface,
    surfaceContainerHighest: HardyOsColors.surfaceHighlight,
    onSurfaceVariant: HardyOsColors.textSecondary,
    error: HardyOsColors.danger,
    onError: HardyOsColors.textPrimary,
    outline: HardyOsColors.border,
    outlineVariant: HardyOsColors.divider,
    shadow: Colors.black,
    scrim: HardyOsColors.overlay,
  );

  // ── Component Themes ──────────────────────────────────────────────────────

  static final AppBarTheme _appBarTheme = AppBarTheme(
    elevation: 0,
    scrolledUnderElevation: 0,
    backgroundColor: HardyOsColors.sidebar,
    foregroundColor: HardyOsColors.textPrimary,
    surfaceTintColor: Colors.transparent,
    centerTitle: false,
    titleTextStyle: HardyOsTypography.title,
    systemOverlayStyle: SystemUiOverlayStyle.light,
  );

  static final CardThemeData _cardTheme = CardThemeData(
    elevation: 0,
    color: HardyOsColors.surface,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: HardyOsRadius.borderMd,
      side: const BorderSide(color: HardyOsColors.border, width: 1),
    ),
    margin: const EdgeInsets.all(HardyOsSpacing.sm),
  );

  static final ElevatedButtonThemeData _elevatedButtonTheme =
      ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: HardyOsColors.primary,
      foregroundColor: HardyOsColors.onPrimary,
      elevation: 0,
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.xl,
        vertical: HardyOsSpacing.sm,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: HardyOsRadius.borderSm,
      ),
      textStyle: HardyOsTypography.body.copyWith(
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  static final OutlinedButtonThemeData _outlinedButtonTheme =
      OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: HardyOsColors.primary,
      side: const BorderSide(color: HardyOsColors.primary),
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.xl,
        vertical: HardyOsSpacing.sm,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: HardyOsRadius.borderSm,
      ),
      textStyle: HardyOsTypography.body.copyWith(
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  static final TextButtonThemeData _textButtonTheme = TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: HardyOsColors.primary,
      padding: const EdgeInsets.symmetric(
        horizontal: HardyOsSpacing.md,
        vertical: HardyOsSpacing.xs,
      ),
      textStyle: HardyOsTypography.body.copyWith(
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  static final InputDecorationTheme _inputDecorationTheme =
      InputDecorationTheme(
    filled: true,
    fillColor: HardyOsColors.surfaceVariant,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: HardyOsSpacing.md,
      vertical: HardyOsSpacing.sm,
    ),
    border: OutlineInputBorder(
      borderRadius: HardyOsRadius.borderSm,
      borderSide: const BorderSide(color: HardyOsColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: HardyOsRadius.borderSm,
      borderSide: const BorderSide(color: HardyOsColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: HardyOsRadius.borderSm,
      borderSide: const BorderSide(color: HardyOsColors.primary, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: HardyOsRadius.borderSm,
      borderSide: const BorderSide(color: HardyOsColors.danger),
    ),
    labelStyle: HardyOsTypography.body.copyWith(
      color: HardyOsColors.textSecondary,
    ),
    hintStyle: HardyOsTypography.body.copyWith(
      color: HardyOsColors.textDisabled,
    ),
    errorStyle: HardyOsTypography.caption.copyWith(
      color: HardyOsColors.danger,
    ),
  );

  static const DividerThemeData _dividerTheme = DividerThemeData(
    color: HardyOsColors.divider,
    thickness: 1,
    space: HardyOsSpacing.md,
  );

  static const IconThemeData _iconTheme = IconThemeData(
    color: HardyOsColors.textSecondary,
    size: 24,
  );

  static final SnackBarThemeData _snackBarTheme = SnackBarThemeData(
    backgroundColor: HardyOsColors.surfaceHighlight,
    contentTextStyle: HardyOsTypography.body,
    shape: RoundedRectangleBorder(
      borderRadius: HardyOsRadius.borderSm,
    ),
    behavior: SnackBarBehavior.floating,
  );

  static final DialogThemeData _dialogTheme = DialogThemeData(
    backgroundColor: HardyOsColors.surface,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: HardyOsRadius.borderLg,
    ),
    titleTextStyle: HardyOsTypography.title,
    contentTextStyle: HardyOsTypography.body.copyWith(
      color: HardyOsColors.textSecondary,
    ),
  );

  static const BottomSheetThemeData _bottomSheetTheme = BottomSheetThemeData(
    backgroundColor: HardyOsColors.surface,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(HardyOsRadius.lg),
      ),
    ),
  );

  static final ChipThemeData _chipTheme = ChipThemeData(
    backgroundColor: HardyOsColors.surfaceVariant,
    selectedColor: HardyOsColors.surfaceHighlight,
    labelStyle: HardyOsTypography.caption,
    side: const BorderSide(color: HardyOsColors.border),
    shape: RoundedRectangleBorder(
      borderRadius: HardyOsRadius.borderFull,
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: HardyOsSpacing.sm,
      vertical: HardyOsSpacing.xxs,
    ),
  );

  static final TooltipThemeData _tooltipTheme = TooltipThemeData(
    decoration: BoxDecoration(
      color: HardyOsColors.surfaceHighlight,
      borderRadius: HardyOsRadius.borderSm,
    ),
    textStyle: HardyOsTypography.caption,
  );

  static const ProgressIndicatorThemeData _progressIndicatorTheme =
      ProgressIndicatorThemeData(
    color: HardyOsColors.primary,
    linearTrackColor: HardyOsColors.surfaceVariant,
    circularTrackColor: HardyOsColors.surfaceVariant,
  );

  static final SwitchThemeData _switchTheme = SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return HardyOsColors.primary;
      }
      return HardyOsColors.textSecondary;
    }),
    trackColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return HardyOsColors.primary.withValues(alpha: 0.3);
      }
      return HardyOsColors.surfaceVariant;
    }),
  );

  static final CheckboxThemeData _checkboxTheme = CheckboxThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return HardyOsColors.primary;
      }
      return Colors.transparent;
    }),
    checkColor: WidgetStateProperty.all(HardyOsColors.onPrimary),
    side: const BorderSide(color: HardyOsColors.border, width: 1.5),
    shape: RoundedRectangleBorder(
      borderRadius: HardyOsRadius.borderXs,
    ),
  );

  static final RadioThemeData _radioTheme = RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return HardyOsColors.primary;
      }
      return HardyOsColors.textSecondary;
    }),
  );

  static final SliderThemeData _sliderTheme = SliderThemeData(
    activeTrackColor: HardyOsColors.primary,
    inactiveTrackColor: HardyOsColors.surfaceVariant,
    thumbColor: HardyOsColors.primary,
    overlayColor: HardyOsColors.primary.withValues(alpha: 0.12),
  );

  static final TabBarThemeData _tabBarTheme = TabBarThemeData(
    labelColor: HardyOsColors.primary,
    unselectedLabelColor: HardyOsColors.textSecondary,
    labelStyle: HardyOsTypography.body.copyWith(fontWeight: FontWeight.w600),
    unselectedLabelStyle: HardyOsTypography.body,
    indicatorColor: HardyOsColors.primary,
    dividerColor: HardyOsColors.divider,
  );

  static final NavigationBarThemeData _navigationBarTheme =
      NavigationBarThemeData(
    backgroundColor: HardyOsColors.sidebar,
    indicatorColor: HardyOsColors.surfaceHighlight,
    labelTextStyle: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return HardyOsTypography.caption.copyWith(
          color: HardyOsColors.primary,
          fontWeight: FontWeight.w600,
        );
      }
      return HardyOsTypography.caption.copyWith(
        color: HardyOsColors.textSecondary,
      );
    }),
    iconTheme: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const IconThemeData(color: HardyOsColors.primary);
      }
      return const IconThemeData(color: HardyOsColors.textSecondary);
    }),
  );

  static final NavigationRailThemeData _navigationRailTheme =
      NavigationRailThemeData(
    backgroundColor: HardyOsColors.sidebar,
    indicatorColor: HardyOsColors.surfaceHighlight,
    selectedIconTheme: const IconThemeData(color: HardyOsColors.primary),
    unselectedIconTheme:
        const IconThemeData(color: HardyOsColors.textSecondary),
    selectedLabelTextStyle: HardyOsTypography.caption.copyWith(
      color: HardyOsColors.primary,
      fontWeight: FontWeight.w600,
    ),
    unselectedLabelTextStyle: HardyOsTypography.caption.copyWith(
      color: HardyOsColors.textSecondary,
    ),
  );

  static const DrawerThemeData _drawerTheme = DrawerThemeData(
    backgroundColor: HardyOsColors.sidebar,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.horizontal(
        right: Radius.circular(HardyOsRadius.lg),
      ),
    ),
  );

  static final ListTileThemeData _listTileTheme = ListTileThemeData(
    contentPadding: const EdgeInsets.symmetric(
      horizontal: HardyOsSpacing.md,
      vertical: HardyOsSpacing.xxs,
    ),
    titleTextStyle: HardyOsTypography.body,
    subtitleTextStyle: HardyOsTypography.caption.copyWith(
      color: HardyOsColors.textSecondary,
    ),
    iconColor: HardyOsColors.textSecondary,
  );

  static final FloatingActionButtonThemeData _fabTheme =
      FloatingActionButtonThemeData(
    backgroundColor: HardyOsColors.primary,
    foregroundColor: HardyOsColors.onPrimary,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: HardyOsRadius.borderMd,
    ),
  );

  static final PopupMenuThemeData _popupMenuTheme = PopupMenuThemeData(
    color: HardyOsColors.surface,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: HardyOsRadius.borderSm,
    ),
    textStyle: HardyOsTypography.body,
  );

  static final ScrollbarThemeData _scrollbarTheme = ScrollbarThemeData(
    thumbColor: WidgetStateProperty.all(
      HardyOsColors.border,
    ),
    radius: const Radius.circular(HardyOsRadius.full),
    thickness: WidgetStateProperty.all(HardyOsSpacing.xs),
  );
}
