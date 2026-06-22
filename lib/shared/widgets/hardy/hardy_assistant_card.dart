import 'package:flutter/material.dart';

import '../../../core/design_system/colors/hardyos_colors.dart';
import '../../../core/design_system/radius/hardyos_radius.dart';
import '../../../core/design_system/shadows/hardyos_shadows.dart';
import '../../../core/design_system/spacing/hardyos_spacing.dart';
import '../../../core/design_system/typography/hardyos_typography.dart';
import '../../../core/design_system/widgets/hardyos_button.dart';
import '../../../core/design_system/widgets/hardyos_card.dart';
import '../../../core/design_system/widgets/hardyos_text_field.dart';
import '../../../modules/dashboard/dashboard_mock_data.dart';

/// Centro de comando operacional do Hardy.
///
/// Interface preparada para integração futura com IA.
class HardyAssistantCard extends StatelessWidget {
  const HardyAssistantCard({super.key});

  @override
  Widget build(BuildContext context) {
    return HardyOsCard(
      shadows: HardyOsShadows.lg,
      padding: const EdgeInsets.all(HardyOsSpacing.xxl),
      backgroundColor: HardyOsColors.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact =
              constraints.maxWidth < HardyOsSpacing.breakpointDesktop / 2;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              isCompact
                  ? const _HardyCommandHeader.vertical()
                  : const _HardyCommandHeader.horizontal(),
              const SizedBox(height: HardyOsSpacing.xl),
              isCompact
                  ? const Column(
                      children: [
                        _HardyNucleusColumn(),
                        SizedBox(height: HardyOsSpacing.lg),
                        _EcosystemMonitoredColumn(),
                      ],
                    )
                  : const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _HardyNucleusColumn()),
                        SizedBox(width: HardyOsSpacing.lg),
                        Expanded(child: _EcosystemMonitoredColumn()),
                      ],
                    ),
              const SizedBox(height: HardyOsSpacing.xl),
              const _HardyCommandArea(),
            ],
          );
        },
      ),
    );
  }
}

class _HardyCommandHeader extends StatelessWidget {
  const _HardyCommandHeader.horizontal() : _isVertical = false;

  const _HardyCommandHeader.vertical() : _isVertical = true;

  final bool _isVertical;

  @override
  Widget build(BuildContext context) {
    if (_isVertical) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _HardyVisual(),
          SizedBox(height: HardyOsSpacing.lg),
          _HardyIntroText(alignCenter: true),
        ],
      );
    }

    return const Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _HardyVisual(),
        SizedBox(width: HardyOsSpacing.xl),
        Expanded(child: _HardyIntroText()),
      ],
    );
  }
}

class _HardyVisual extends StatelessWidget {
  const _HardyVisual();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: HardyOsSpacing.layout * 2 + HardyOsSpacing.sm,
      height: HardyOsSpacing.layout * 2 + HardyOsSpacing.sm,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: HardyOsColors.brandGradient,
        border: Border.all(color: HardyOsColors.border),
        boxShadow: HardyOsShadows.glowPrimary,
      ),
      child: const Icon(
        Icons.hub_outlined,
        color: HardyOsColors.textPrimary,
        size: HardyOsSpacing.section,
      ),
    );
  }
}

class _HardyIntroText extends StatelessWidget {
  const _HardyIntroText({this.alignCenter = false});

  final bool alignCenter;

  @override
  Widget build(BuildContext context) {
    final alignment =
        alignCenter ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = alignCenter ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          'HARDY',
          style: HardyOsTypography.headline.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
          textAlign: textAlign,
        ),
        const SizedBox(height: HardyOsSpacing.xxs),
        Text(
          'Diretor Operacional de IA',
          style: HardyOsTypography.title.copyWith(
            color: HardyOsColors.highlight,
            fontWeight: FontWeight.w600,
          ),
          textAlign: textAlign,
        ),
        const SizedBox(height: HardyOsSpacing.sm),
        Text(
          'O cérebro responsável por monitorar, analisar e orquestrar '
          'todo o ecossistema HardyOS.',
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textSecondary,
            height: 1.6,
          ),
          textAlign: textAlign,
        ),
      ],
    );
  }
}

class _HardyNucleusColumn extends StatelessWidget {
  const _HardyNucleusColumn();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(HardyOsSpacing.lg),
      decoration: BoxDecoration(
        color: HardyOsColors.surfaceVariant,
        borderRadius: HardyOsRadius.borderSm,
        border: Border.all(color: HardyOsColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NÚCLEO HARDY',
            style: HardyOsTypography.caption.copyWith(
              color: HardyOsColors.textDisabled,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: HardyOsSpacing.md),
          const _StatusRow(
            isOnline: true,
            label: 'Online',
          ),
          const SizedBox(height: HardyOsSpacing.lg),
          const _NucleusSectionLabel(label: 'Status Atual'),
          const SizedBox(height: HardyOsSpacing.sm),
          for (var i = 0; i < DashboardMockData.hardyNucleusActivities.length; i++) ...[
            if (i > 0) const SizedBox(height: HardyOsSpacing.xs),
            _NucleusBulletItem(
              label: DashboardMockData.hardyNucleusActivities[i],
            ),
          ],
          const SizedBox(height: HardyOsSpacing.lg),
          const Divider(color: HardyOsColors.divider, height: 1),
          const SizedBox(height: HardyOsSpacing.lg),
          const _NucleusSectionLabel(label: 'Resumo'),
          const SizedBox(height: HardyOsSpacing.sm),
          const _NucleusSummaryRow(
            label: 'Ecossistema',
            value: 'Operacional',
          ),
          const SizedBox(height: HardyOsSpacing.xs),
          const _NucleusSummaryRow(
            label: 'Aplicativos ativos',
            value: '4',
          ),
          const SizedBox(height: HardyOsSpacing.xs),
          const _NucleusSummaryRow(
            label: 'Alertas críticos',
            value: '0',
          ),
          const SizedBox(height: HardyOsSpacing.lg),
          const _NucleusSectionLabel(label: 'Última sincronização'),
          const SizedBox(height: HardyOsSpacing.xs),
          Text(
            'Há poucos segundos',
            style: HardyOsTypography.body.copyWith(
              color: HardyOsColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EcosystemMonitoredColumn extends StatelessWidget {
  const _EcosystemMonitoredColumn();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(HardyOsSpacing.lg),
      decoration: BoxDecoration(
        color: HardyOsColors.surfaceVariant,
        borderRadius: HardyOsRadius.borderSm,
        border: Border.all(color: HardyOsColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'ECOSSISTEMA MONITORADO',
            style: HardyOsTypography.caption.copyWith(
              color: HardyOsColors.textDisabled,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: HardyOsSpacing.lg),
          for (var i = 0; i < DashboardMockData.monitoredApps.length; i++) ...[
            if (i > 0) const SizedBox(height: HardyOsSpacing.sm),
            _MonitoredAppRow(app: DashboardMockData.monitoredApps[i]),
          ],
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.isOnline,
    required this.label,
  });

  final bool isOnline;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color =
        isOnline ? HardyOsColors.success : HardyOsColors.textDisabled;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          width: HardyOsSpacing.sm,
          height: HardyOsSpacing.sm,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: isOnline
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.4),
                      blurRadius: 4,
                    ),
                  ]
                : null,
          ),
        ),
        const SizedBox(width: HardyOsSpacing.xs),
        Text(
          label,
          style: HardyOsTypography.body.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _NucleusSectionLabel extends StatelessWidget {
  const _NucleusSectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: HardyOsTypography.caption.copyWith(
        color: HardyOsColors.textSecondary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _NucleusBulletItem extends StatelessWidget {
  const _NucleusBulletItem({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      '• $label',
      style: HardyOsTypography.body.copyWith(
        color: HardyOsColors.textSecondary,
        height: 1.5,
      ),
    );
  }
}

class _NucleusSummaryRow extends StatelessWidget {
  const _NucleusSummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label:',
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textSecondary,
          ),
        ),
        const SizedBox(width: HardyOsSpacing.xs),
        Text(
          value,
          style: HardyOsTypography.body.copyWith(
            color: HardyOsColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _MonitoredAppRow extends StatelessWidget {
  const _MonitoredAppRow({required this.app});

  final EcosystemMonitoredApp app;

  @override
  Widget build(BuildContext context) {
    final statusLabel = app.isOnline ? 'Online' : 'Não instalado';
    final statusColor =
        app.isOnline ? HardyOsColors.success : HardyOsColors.danger;

    return Row(
      children: [
        Expanded(
          child: Text(
            app.name,
            style: HardyOsTypography.body.copyWith(
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return CustomPaint(
                size: Size(constraints.maxWidth, 1),
                painter: _DotLeaderPainter(
                  color: HardyOsColors.textDisabled.withValues(alpha: 0.4),
                ),
              );
            },
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: HardyOsSpacing.xs + 2,
              height: HardyOsSpacing.xs + 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor,
              ),
            ),
            const SizedBox(width: HardyOsSpacing.xxs),
            Text(
              statusLabel,
              style: HardyOsTypography.caption.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DotLeaderPainter extends CustomPainter {
  const _DotLeaderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    const dotSpacing = 4.0;
    final centerY = size.height / 2;
    var x = 0.0;

    while (x < size.width) {
      canvas.drawCircle(Offset(x, centerY), 0.75, paint);
      x += dotSpacing;
    }
  }

  @override
  bool shouldRepaint(covariant _DotLeaderPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _HardyCommandArea extends StatelessWidget {
  const _HardyCommandArea();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ÁREA DE COMANDO',
          style: HardyOsTypography.caption.copyWith(
            color: HardyOsColors.textDisabled,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: HardyOsSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Expanded(
              child: HardyOsTextField(
                hint: 'O que deseja que o Hardy analise?',
                readOnly: true,
                prefixIcon: Icon(
                  Icons.terminal_outlined,
                  color: HardyOsColors.highlight,
                ),
              ),
            ),
            const SizedBox(width: HardyOsSpacing.sm),
            HardyOsButton(
              label: 'Executar',
              icon: Icons.play_arrow_rounded,
              onPressed: () {},
            ),
          ],
        ),
        const SizedBox(height: HardyOsSpacing.md),
        Wrap(
          spacing: HardyOsSpacing.sm,
          runSpacing: HardyOsSpacing.sm,
          children: DashboardMockData.hardyQuickCommands
              .map((command) => _QuickCommandChip(label: command))
              .toList(),
        ),
      ],
    );
  }
}

class _QuickCommandChip extends StatefulWidget {
  const _QuickCommandChip({required this.label});

  final String label;

  @override
  State<_QuickCommandChip> createState() => _QuickCommandChipState();
}

class _QuickCommandChipState extends State<_QuickCommandChip> {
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
            color: _isHovered ? HardyOsColors.highlight : HardyOsColors.border,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {},
            borderRadius: HardyOsRadius.borderSm,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: HardyOsSpacing.md,
                vertical: HardyOsSpacing.sm,
              ),
              child: Text(
                widget.label,
                style: HardyOsTypography.caption.copyWith(
                  color: _isHovered
                      ? HardyOsColors.highlight
                      : HardyOsColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
