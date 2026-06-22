import 'package:flutter/material.dart';

import '../colors/hardyos_colors.dart';
import '../radius/hardyos_radius.dart';
import '../shadows/hardyos_shadows.dart';
import '../spacing/hardyos_spacing.dart';

/// Card base do HardyOS com estilo visual padronizado.
///
/// Utiliza cores, radius e sombras do Design System.
/// Suporta hover sutil em elementos interativos.
class HardyOsCard extends StatefulWidget {
  const HardyOsCard({
    required this.child,
    super.key,
    this.padding,
    this.margin,
    this.shadows = HardyOsShadows.sm,
    this.hoverShadows = HardyOsShadows.md,
    this.backgroundColor = HardyOsColors.surface,
    this.hoverBackgroundColor = HardyOsColors.surfaceHighlight,
    this.radius = HardyOsRadius.md,
    this.onTap,
    this.enableHover = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final List<BoxShadow> shadows;
  final List<BoxShadow> hoverShadows;
  final Color backgroundColor;
  final Color hoverBackgroundColor;
  final double radius;
  final VoidCallback? onTap;
  final bool enableHover;

  @override
  State<HardyOsCard> createState() => _HardyOsCardState();
}

class _HardyOsCardState extends State<HardyOsCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(widget.radius);
    final isInteractive = widget.onTap != null || widget.enableHover;
    final showHover = _isHovered && isInteractive;

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      width: double.infinity,
      padding: widget.padding ?? const EdgeInsets.all(HardyOsSpacing.md),
      decoration: BoxDecoration(
        color: showHover ? widget.hoverBackgroundColor : widget.backgroundColor,
        borderRadius: borderRadius,
        border: Border.fromBorderSide(
          BorderSide(
            color: showHover ? HardyOsColors.highlight : HardyOsColors.border,
          ),
        ),
        boxShadow: showHover ? widget.hoverShadows : widget.shadows,
      ),
      child: widget.child,
    );

    final interactiveContent = MouseRegion(
      onEnter: isInteractive ? (_) => setState(() => _isHovered = true) : null,
      onExit: isInteractive ? (_) => setState(() => _isHovered = false) : null,
      child: content,
    );

    if (widget.onTap == null) {
      return Padding(
        padding: widget.margin ?? EdgeInsets.zero,
        child: interactiveContent,
      );
    }

    return Padding(
      padding: widget.margin ?? EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: borderRadius,
          splashColor: HardyOsColors.primary.withValues(alpha: 0.06),
          highlightColor: HardyOsColors.primary.withValues(alpha: 0.03),
          child: interactiveContent,
        ),
      ),
    );
  }
}
