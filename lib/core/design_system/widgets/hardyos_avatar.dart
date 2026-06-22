import 'package:flutter/material.dart';

import '../colors/hardyos_colors.dart';
import '../radius/hardyos_radius.dart';
import '../shadows/hardyos_shadows.dart';
import '../spacing/hardyos_spacing.dart';
import '../typography/hardyos_typography.dart';

/// Tipo de entidade representada pelo avatar.
enum HardyOsAvatarType { user, hardy, company }

/// Tamanhos disponíveis para o avatar.
enum HardyOsAvatarSize { sm, md, lg }

/// Avatar padronizado do HardyOS.
///
/// Suporta usuários, o agente Hardy e empresas.
class HardyOsAvatar extends StatelessWidget {
  const HardyOsAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.type = HardyOsAvatarType.user,
    this.size = HardyOsAvatarSize.md,
    this.onTap,
  }) : assert(
          imageUrl != null ||
              initials != null ||
              type == HardyOsAvatarType.hardy,
          'Forneça imageUrl, initials ou use o tipo hardy.',
        );

  final String? imageUrl;
  final String? initials;
  final HardyOsAvatarType type;
  final HardyOsAvatarSize size;
  final VoidCallback? onTap;

  double get _dimension => switch (size) {
        HardyOsAvatarSize.sm => HardyOsSpacing.xxl,
        HardyOsAvatarSize.md => HardyOsSpacing.xxxl,
        HardyOsAvatarSize.lg => HardyOsSpacing.section,
      };

  BorderRadius get _borderRadius => switch (type) {
        HardyOsAvatarType.company => HardyOsRadius.borderSm,
        HardyOsAvatarType.user || HardyOsAvatarType.hardy => HardyOsRadius.borderFull,
      };

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: _dimension,
      height: _dimension,
      decoration: BoxDecoration(
        borderRadius: _borderRadius,
        border: _resolveBorder(),
        boxShadow: type == HardyOsAvatarType.hardy ? HardyOsShadows.glowPrimary : HardyOsShadows.none,
        color: _resolveBackgroundColor(),
      ),
      clipBehavior: Clip.antiAlias,
      child: _buildContent(),
    );

    if (onTap == null) return avatar;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: _borderRadius,
        child: avatar,
      ),
    );
  }

  Widget _buildContent() {
    if (imageUrl != null) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        width: _dimension,
        height: _dimension,
        errorBuilder: (_, __, ___) => _buildInitials(),
      );
    }

    return _buildInitials();
  }

  Widget _buildInitials() {
    final text = (initials ?? '').toUpperCase();

    return Center(
      child: type == HardyOsAvatarType.hardy
          ? Icon(
              Icons.smart_toy_outlined,
              size: _dimension * 0.5,
              color: HardyOsColors.primary,
            )
          : Text(
              text,
              style: _resolveTextStyle(),
            ),
    );
  }

  TextStyle _resolveTextStyle() {
    final fontSize = switch (size) {
      HardyOsAvatarSize.sm => HardyOsSpacing.sm,
      HardyOsAvatarSize.md => HardyOsSpacing.md,
      HardyOsAvatarSize.lg => HardyOsSpacing.lg,
    };

    return HardyOsTypography.body.copyWith(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: _resolveForegroundColor(),
    );
  }

  Color _resolveBackgroundColor() {
    return switch (type) {
      HardyOsAvatarType.hardy => HardyOsColors.surfaceHighlight,
      HardyOsAvatarType.company => HardyOsColors.surfaceVariant,
      HardyOsAvatarType.user => HardyOsColors.surfaceVariant,
    };
  }

  Color _resolveForegroundColor() {
    return switch (type) {
      HardyOsAvatarType.hardy => HardyOsColors.primary,
      HardyOsAvatarType.company => HardyOsColors.secondary,
      HardyOsAvatarType.user => HardyOsColors.textPrimary,
    };
  }

  Border? _resolveBorder() {
    return switch (type) {
      HardyOsAvatarType.hardy => Border.all(color: HardyOsColors.primary),
      HardyOsAvatarType.company => Border.all(color: HardyOsColors.border),
      HardyOsAvatarType.user => Border.all(color: HardyOsColors.border),
    };
  }
}
