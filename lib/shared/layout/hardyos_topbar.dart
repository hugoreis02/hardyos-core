import 'package:flutter/material.dart';

import '../../core/auth/auth_context.dart';
import '../../core/branding/hardyos_branding.dart';
import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/radius/hardyos_radius.dart';
import '../../core/design_system/shadows/hardyos_shadows.dart';
import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/typography/hardyos_typography.dart';
import '../../core/design_system/widgets/hardyos_avatar.dart';
import '../../core/design_system/widgets/hardyos_text_field.dart';
import '../../core/organization/widgets/active_company_selector.dart';
import '../widgets/branding/hardyos_logo.dart';
import 'hardyos_module_selector.dart';

/// Barra superior do HardyOS.
///
/// Contém pesquisa global, notificações e perfil do usuário.
class HardyOsTopbar extends StatelessWidget {
  const HardyOsTopbar({
    super.key,
    this.showMenuButton = false,
    this.onMenuTap,
  });

  final bool showMenuButton;
  final VoidCallback? onMenuTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: HardyOsSpacing.topbarHeight,
      decoration: const BoxDecoration(
        color: HardyOsColors.sidebar,
        border: Border(
          bottom: BorderSide(color: HardyOsColors.border),
        ),
        boxShadow: HardyOsShadows.chrome,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: HardyOsSpacing.lg),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact =
                  constraints.maxWidth < HardyOsSpacing.breakpointDesktop;

              return Row(
                children: [
                  if (showMenuButton) ...[
                    _TopbarIconButton(
                      icon: Icons.menu,
                      onTap: onMenuTap,
                    ),
                    const SizedBox(width: HardyOsSpacing.sm),
                    const HardyOsLogo(
                      variant: HardyOsLogoAsset.compact,
                      height: HardyOsSpacing.logoHeightCompact,
                    ),
                    const SizedBox(width: HardyOsSpacing.md),
                  ],
                  HardyOsModuleSelector(showLabel: !isCompact),
                  const SizedBox(width: HardyOsSpacing.md),
                  Flexible(
                    child: ActiveCompanySelector(showLabel: !isCompact),
                  ),
                  const SizedBox(width: HardyOsSpacing.md),
                  Expanded(
                    child: isCompact
                        ? const _CompactSearchButton()
                        : const _GlobalSearchField(),
                  ),
                  const SizedBox(width: HardyOsSpacing.md),
                  _TopbarIconButton(
                    icon: Icons.notifications_outlined,
                    onTap: () {},
                  ),
                  const SizedBox(width: HardyOsSpacing.sm),
                  const _UserProfileArea(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GlobalSearchField extends StatelessWidget {
  const _GlobalSearchField();

  @override
  Widget build(BuildContext context) {
    return const HardyOsTextField(
      hint: 'Pesquisar no HardyOS...',
      readOnly: true,
      prefixIcon: Icon(
        Icons.search,
        color: HardyOsColors.textSecondary,
      ),
    );
  }
}

class _CompactSearchButton extends StatelessWidget {
  const _CompactSearchButton();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: _TopbarIconButton(
        icon: Icons.search,
        onTap: () {},
      ),
    );
  }
}

class _TopbarIconButton extends StatefulWidget {
  const _TopbarIconButton({
    required this.icon,
    this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  State<_TopbarIconButton> createState() => _TopbarIconButtonState();
}

class _TopbarIconButtonState extends State<_TopbarIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: _isHovered
              ? HardyOsColors.surfaceHighlight
              : HardyOsColors.surfaceVariant,
          borderRadius: HardyOsRadius.borderSm,
          border: Border.all(
            color: _isHovered ? HardyOsColors.border : HardyOsColors.divider,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: HardyOsRadius.borderSm,
            child: SizedBox(
              width: HardyOsSpacing.xxxl,
              height: HardyOsSpacing.xxxl,
              child: Icon(
                widget.icon,
                size: HardyOsSpacing.lg,
                color: _isHovered
                    ? HardyOsColors.textPrimary
                    : HardyOsColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UserProfileArea extends StatelessWidget {
  const _UserProfileArea();

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'US';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthScope.of(context),
      builder: (context, _) {
        final user = AuthScope.of(context).coreUser;
        final displayName = user?.name ?? 'Usuário';
        final initials = _initials(displayName);

        return _UserProfileTile(
          displayName: displayName,
          initials: initials,
        );
      },
    );
  }
}

class _UserProfileTile extends StatefulWidget {
  const _UserProfileTile({
    required this.displayName,
    required this.initials,
  });

  final String displayName;
  final String initials;

  @override
  State<_UserProfileTile> createState() => _UserProfileTileState();
}

class _UserProfileTileState extends State<_UserProfileTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: _isHovered
              ? HardyOsColors.surfaceHighlight
              : HardyOsColors.surfaceVariant,
          borderRadius: HardyOsRadius.borderSm,
          border: Border.all(
            color: _isHovered ? HardyOsColors.border : HardyOsColors.divider,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: PopupMenuButton<String>(
            tooltip: 'Conta',
            offset: const Offset(0, HardyOsSpacing.xl),
            shape: RoundedRectangleBorder(
              borderRadius: HardyOsRadius.borderSm,
            ),
            onSelected: (value) {
              if (value == 'logout') {
                AuthScope.read(context).logout();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18),
                    SizedBox(width: HardyOsSpacing.sm),
                    Text('Sair'),
                  ],
                ),
              ),
            ],
            child: InkWell(
              onTap: null,
              borderRadius: HardyOsRadius.borderSm,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: HardyOsSpacing.sm,
                  vertical: HardyOsSpacing.xs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HardyOsAvatar(
                      initials: widget.initials,
                      size: HardyOsAvatarSize.sm,
                    ),
                    const SizedBox(width: HardyOsSpacing.sm),
                    Text(
                      widget.displayName,
                      style: HardyOsTypography.caption.copyWith(
                        color: HardyOsColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: HardyOsSpacing.xxs),
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: HardyOsSpacing.lg,
                      color: _isHovered
                          ? HardyOsColors.textPrimary
                          : HardyOsColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
