import 'package:flutter/material.dart';

import '../../core/auth/auth_context.dart';
import '../../core/design_system/colors/hardyos_colors.dart';
import '../../core/design_system/spacing/hardyos_spacing.dart';
import '../../core/design_system/typography/hardyos_typography.dart';
import '../../core/design_system/widgets/hardyos_button.dart';
import '../../core/design_system/widgets/hardyos_text_field.dart';
import 'login_page.dart';

/// Tela de criação de conta integrada ao Supabase Auth e Core User.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;

    await AuthScope.read(context).register(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (AuthScope.of(context).isAuthenticated) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthScope.of(context),
      builder: (context, _) {
        final auth = AuthScope.of(context);

        return Scaffold(
          backgroundColor: HardyOsColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: auth.isLoading ? null : () => Navigator.of(context).pop(),
            ),
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(HardyOsSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: HardyOsSpacing.layout * 10,
                ),
                child: HardyOsAuthCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Criar Conta',
                          style: HardyOsTypography.title.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: HardyOsSpacing.xs),
                        Text(
                          'Conta de autenticação sincronizada automaticamente ao Core User.',
                          style: HardyOsTypography.body.copyWith(
                            color: HardyOsColors.textSecondary,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: HardyOsSpacing.xl),
                        HardyOsTextField(
                          controller: _nameController,
                          label: 'Nome Completo',
                          hint: 'Seu nome',
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe o nome completo';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: HardyOsSpacing.md),
                        HardyOsTextField(
                          controller: _emailController,
                          label: 'E-mail',
                          hint: 'seu@email.com',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe o e-mail';
                            }
                            if (!value.contains('@')) {
                              return 'Informe um e-mail válido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: HardyOsSpacing.md),
                        HardyOsTextField(
                          controller: _passwordController,
                          label: 'Senha',
                          hint: '••••••••',
                          obscureText: true,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Informe a senha';
                            }
                            if (value.length < 4) {
                              return 'A senha deve ter ao menos 4 caracteres';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: HardyOsSpacing.md),
                        HardyOsTextField(
                          controller: _confirmPasswordController,
                          label: 'Confirmar Senha',
                          hint: '••••••••',
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _createAccount(),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Confirme a senha';
                            }
                            if (value != _passwordController.text) {
                              return 'As senhas não coincidem';
                            }
                            return null;
                          },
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
                          label: auth.isLoading ? 'Criando...' : 'Criar Conta',
                          icon: Icons.check,
                          isExpanded: true,
                          onPressed: auth.isLoading ? null : _createAccount,
                        ),
                      ],
                    ),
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
