import 'package:flutter/material.dart';

import '../application/auth/auth_session_context.dart';

export '../application/auth/auth_session_context.dart';
export '../application/auth/models/auth_session.dart';
export '../domain/entities/user.dart';

/// Alias de compatibilidade — preferir [AuthSessionContext].
typedef AuthContext = AuthSessionContext;

/// Disponibiliza o [AuthSessionContext] para a árvore de widgets.
class AuthScope extends InheritedNotifier<AuthSessionContext> {
  const AuthScope({
    required AuthSessionContext authContext,
    required super.child,
    super.key,
  }) : super(notifier: authContext);

  static AuthSessionContext of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope não encontrado na árvore de widgets.');
    return scope!.notifier!;
  }

  static AuthSessionContext read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope não encontrado na árvore de widgets.');
    return scope!.notifier!;
  }
}
