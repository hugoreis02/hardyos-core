import 'package:flutter/material.dart';

import '../colors/hardyos_colors.dart';
import '../radius/hardyos_radius.dart';
import '../shadows/hardyos_shadows.dart';
import '../spacing/hardyos_spacing.dart';
import '../typography/hardyos_typography.dart';

/// Variantes visuais do [HardyOsButton].
enum HardyOsButtonVariant { primary, secondary, danger }

/// Botão padronizado do HardyOS com variantes e estados.
class HardyOsButton extends StatefulWidget {
  const HardyOsButton({
    required this.label,
    super.key,
    this.onPressed,
    this.variant = HardyOsButtonVariant.primary,
    this.isLoading = false,
    this.isExpanded = false,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final HardyOsButtonVariant variant;
  final bool isLoading;
  final bool isExpanded;
  final IconData? icon;
  final bool compact;

  bool get _isDisabled => isLoading || onPressed == null;

  @override
  State<HardyOsButton> createState() => _HardyOsButtonState();
}

class _HardyOsButtonState extends State<HardyOsButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle();
    final child = _buildChild(style.foregroundColor);

    final verticalPadding =
        widget.compact ? HardyOsSpacing.sm : HardyOsSpacing.md;
    final horizontalPadding =
        widget.compact ? HardyOsSpacing.lg : HardyOsSpacing.xl;

    final button = MouseRegion(
      onEnter: widget._isDisabled
          ? null
          : (_) => setState(() => _isHovered = true),
      onExit: widget._isDisabled
          ? null
          : (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: HardyOsRadius.borderSm,
          border: style.border,
          boxShadow: _isHovered && !widget._isDisabled
              ? style.hoverShadows
              : style.shadows,
        ),
        child: Material(
          color: _isHovered && !widget._isDisabled
              ? style.hoverBackgroundColor
              : style.backgroundColor,
          borderRadius: HardyOsRadius.borderSm,
          child: InkWell(
            onTap: widget._isDisabled ? null : widget.onPressed,
            borderRadius: HardyOsRadius.borderSm,
            splashColor: style.foregroundColor.withValues(alpha: 0.08),
            highlightColor: style.foregroundColor.withValues(alpha: 0.04),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );

    if (widget.isExpanded) {
      return SizedBox(width: double.infinity, child: button);
    }

    return button;
  }

  Widget _buildChild(Color foregroundColor) {
    if (widget.isLoading) {
      return SizedBox(
        height: HardyOsSpacing.md,
        width: HardyOsSpacing.md,
        child: CircularProgressIndicator(
          strokeWidth: HardyOsSpacing.xxs,
          color: foregroundColor,
        ),
      );
    }

    final text = Text(
      widget.label,
      style: HardyOsTypography.body.copyWith(
        fontWeight: FontWeight.w600,
        color: foregroundColor,
      ),
      textAlign: TextAlign.center,
    );

    if (widget.icon == null) return Center(child: text);

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(widget.icon, size: HardyOsSpacing.lg, color: foregroundColor),
        const SizedBox(width: HardyOsSpacing.sm),
        Flexible(child: text),
      ],
    );
  }

  _ButtonStyle _resolveStyle() {
    if (widget._isDisabled) {
      return const _ButtonStyle(
        backgroundColor: HardyOsColors.surfaceVariant,
        hoverBackgroundColor: HardyOsColors.surfaceVariant,
        foregroundColor: HardyOsColors.textDisabled,
        border: Border.fromBorderSide(
          BorderSide(color: HardyOsColors.divider),
        ),
      );
    }

    return switch (widget.variant) {
      HardyOsButtonVariant.primary => const _ButtonStyle(
          backgroundColor: HardyOsColors.primary,
          hoverBackgroundColor: HardyOsColors.highlight,
          foregroundColor: HardyOsColors.onPrimary,
          shadows: HardyOsShadows.glowPrimary,
          hoverShadows: HardyOsShadows.md,
        ),
      HardyOsButtonVariant.secondary => const _ButtonStyle(
          backgroundColor: HardyOsColors.surfaceVariant,
          hoverBackgroundColor: HardyOsColors.surfaceHighlight,
          foregroundColor: HardyOsColors.textPrimary,
          border: Border.fromBorderSide(
            BorderSide(color: HardyOsColors.border),
          ),
          hoverShadows: HardyOsShadows.sm,
        ),
      HardyOsButtonVariant.danger => const _ButtonStyle(
          backgroundColor: HardyOsColors.danger,
          hoverBackgroundColor: HardyOsColors.danger,
          foregroundColor: HardyOsColors.textPrimary,
        ),
    };
  }
}

class _ButtonStyle {
  const _ButtonStyle({
    required this.backgroundColor,
    required this.hoverBackgroundColor,
    required this.foregroundColor,
    this.border,
    this.shadows = HardyOsShadows.none,
    this.hoverShadows = HardyOsShadows.none,
  });

  final Color backgroundColor;
  final Color hoverBackgroundColor;
  final Color foregroundColor;
  final BoxBorder? border;
  final List<BoxShadow> shadows;
  final List<BoxShadow> hoverShadows;
}
