import 'package:flutter/material.dart';

import '../module_status.dart';

/// Bolinha de status exibida ao lado dos itens do App Launcher.
class ModuleStatusIndicator extends StatelessWidget {
  const ModuleStatusIndicator({
    required this.status,
    this.size = 8,
    super.key,
  });

  final ModuleStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: status.label,
      waitDuration: const Duration(milliseconds: 400),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: status.indicatorColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: status.indicatorColor.withValues(alpha: 0.45),
              blurRadius: 4,
              spreadRadius: 0.5,
            ),
          ],
        ),
      ),
    );
  }
}
