import 'package:flutter/material.dart';

import '../../core/auth/auth_context.dart';
import '../../core/branding/hardyos_branding.dart';
import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/typography/hardyos_typography.dart';
import '../../core/design_system/widgets/hardyos_button.dart';
import '../../core/design_system/widgets/hardyos_text_field.dart';
import 'register_page.dart';

/// Tela de login do HardyOS integrada ao Supabase Auth e Core User.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController(
    text: 'ana.souza@mimeg.local',
  );
  final _passwordController = TextEditingController(text: 'hardyos');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    await AuthScope.read(context).login(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _openRegister() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const RegisterPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthScope.of(context),
      builder: (context, _) {
        final auth = AuthScope.of(context);

        return Scaffold(
          backgroundColor: HardyOsColors.background,
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(HardyOsSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: HardyOsSpacing.layout * 10,
                ),
                child: HardyOsAuthCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Image.asset(
                          HardyOsBranding.logoHorizontal,
                          height: HardyOsSpacing.layout * 2.5,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Text(
                            'HardyOS',
                            style: HardyOsTypography.title.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: HardyOsSpacing.sm),
                      Text(
                        HardyOsBranding.tagline,
                        style: HardyOsTypography.body.copyWith(
                          color: HardyOsColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: HardyOsSpacing.xxl),
                      Text(
                        'Entrar no HardyOS',
                        style: HardyOsTypography.title.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: HardyOsSpacing.xs),
                      Text(
                        'Autenticação integrada ao Core User do ecossistema.',
                        style: HardyOsTypography.body.copyWith(
                          color: HardyOsColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: HardyOsSpacing.xl),
                      HardyOsTextField(
                        controller: _emailController,
                        label: 'E-mail',
                        hint: 'seu@email.com',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: HardyOsSpacing.md),
                      HardyOsTextField(
                        controller: _passwordController,
                        label: 'Senha',
                        hint: '••••••••',
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _signIn(),
                      ),
                      if (auth.lastError != null) ...[
                        const SizedBox(height: HardyOsSpacing.md),
                        Text(
                          auth.lastError!,
                          style: HardyOsTypography.caption.copyWith(
                            color: const Color(0xFFEF4444),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: HardyOsSpacing.xl),
                      HardyOsButton(
                        label: auth.isLoading ? 'Entrando...' : 'Entrar',
                        icon: Icons.login,
                        isExpanded: true,
                        onPressed: auth.isLoading ? null : _signIn,
                      ),
                      const SizedBox(height: HardyOsSpacing.sm),
                      HardyOsButton(
                        label: 'Criar Conta',
                        icon: Icons.person_add_outlined,
                        variant: HardyOsButtonVariant.secondary,
                        isExpanded: true,
                        onPressed: auth.isLoading ? null : _openRegister,
                      ),
                      const SizedBox(height: HardyOsSpacing.md),
                      Text(
                        'Demo mock: ana.souza@mimeg.local / hardyos',
                        style: HardyOsTypography.caption.copyWith(
                          color: HardyOsColors.textDisabled,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Card compartilhado das telas de autenticação.
class HardyOsAuthCard extends StatelessWidget {
  const HardyOsAuthCard({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(HardyOsSpacing.xxl),
      decoration: BoxDecoration(
        color: HardyOsColors.surface,
        borderRadius: BorderRadius.circular(HardyOsSpacing.md),
        border: Border.all(color: HardyOsColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}
