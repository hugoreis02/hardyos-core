import 'package:flutter/foundation.dart';

import 'no_passkeys_auth_adapter.dart';
import 'passkeys_auth_adapter.dart';
import 'passkeys_auth_config.dart';

import 'web_passkeys_auth_adapter_stub.dart'
    if (dart.library.html) 'web_passkeys_auth_adapter.dart';

/// Factory condicional — Web usa stub local; demais plataformas usam fallback.
PasskeysAuthAdapter createPasskeysAuthAdapter() {
  if (!PasskeysAuthConfig.isFeatureEnabled) {
    return const NoPasskeysAuthAdapter();
  }

  if (kIsWeb) {
    return createWebPasskeysAuthAdapter();
  }

  return const NoPasskeysAuthAdapter();
}
