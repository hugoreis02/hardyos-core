import 'passkeys_auth_adapter.dart';
import 'no_passkeys_auth_adapter.dart';

/// Stub para plataformas não-Web.
PasskeysAuthAdapter createWebPasskeysAuthAdapter() {
  return const NoPasskeysAuthAdapter();
}
