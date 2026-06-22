import 'package:flutter/material.dart';

import '../../core/auth/auth_context.dart';
import '../layout/hardyos_workspace.dart';
import 'login_page.dart';
import 'no_organization_access_page.dart';
import 'organization_selection_page.dart';

/// Controla o fluxo inicial conforme estado da sessão autenticada.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthScope.of(context),
      builder: (context, _) {
        final auth = AuthScope.of(context);

        return switch (auth.status) {
          AuthSessionStatus.unauthenticated => const LoginPage(),
          AuthSessionStatus.noOrganizationAccess =>
            const NoOrganizationAccessPage(),
          AuthSessionStatus.needsOrganizationSelection =>
            const OrganizationSelectionPage(),
          AuthSessionStatus.authenticated => const HardyOsWorkspace(),
        };
      },
    );
  }
}
