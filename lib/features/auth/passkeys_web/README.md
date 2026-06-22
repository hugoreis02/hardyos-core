# Passkeys Web — Módulo Opcional HardyOS

Passkeys **não faz parte do Core**. Supabase Auth é o sistema oficial.

## Regras

- ❌ Não importar em `main.dart` ou bootstrap global
- ❌ Não carregar `bundle.js` globalmente
- ✅ Ativar apenas via feature flag + chamada explícita na UI

## Feature flag

```bash
flutter run -d chrome --dart-define=HARDYOS_PASSKEYS_ENABLED=true
```

Sem a flag, o módulo usa `NoPasskeysAuthAdapter` (fallback silencioso).

## Integração futura (Marketplace / login)

```dart
import 'package:hardyos_core/features/auth/passkeys_web/passkeys_web.dart';

await PasskeysAuthModule.initializeIfEnabled();
if (await PasskeysAuthModule.adapter.isAvailable()) {
  await PasskeysAuthModule.adapter.authenticate();
}
```

Implementação WebAuthn real deve ficar em `web_passkeys_auth_adapter.dart` — nunca no Core.

## Dependência transitiva Supabase

`supabase_flutter` pode trazer plugins Passkeys no lockfile. HardyOS **não inicializa** nem depende deles no startup.
