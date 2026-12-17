# EL GATO Coffee

A Flutter specialty coffee shop prototype created for a university mobile application development project. The visual identity combines retro pixel art, cats, and a warm coffee-shop palette. Prices are in Kazakhstani tenge (KZT).

## Features

- Ten coffee products retrieved from a live Supabase REST API, with roast filters, debounced search, favorites, front/back images and zoom.
- Guest browsing, account-specific persistent cart and favorites, sign-up, sign-in, profile and password recovery.
- Simulated checkout, server-side stock validation, order history, receipt confirmation, delivery fees and a 10% charity allocation from the discounted merchandise subtotal.
- Mystery Meow Box with roast and grind preferences, surprise coffees and Passport stamps revealed after receipt.
- Catventure Passport, milestone rewards, annual birthday-month reward, coffee freshness information and simulated automatic refill subscriptions.
- Light/dark themes, responsive layouts and nested tab navigation.

## Technology and source structure

| Folder | Responsibility |
| --- | --- |
| `lib/config` | Public Supabase configuration |
| `lib/models` | Typed product, cart, order, reward and refill data |
| `lib/services` | REST, authentication, RPC, secure storage and incoming links |
| `lib/providers` | Provider/ChangeNotifier shared state |
| `lib/screens` | Application pages |
| `lib/widgets` | Reusable UI components |
| `lib/theme`, `lib/utils` | Design tokens, validation and calculations |
| `test` | Unit and widget tests |

Flutter/Dart, Provider, HTTP, Supabase/PostgreSQL, SharedPreferences, flutter_secure_storage and app_links. SharedPreferences stores non-sensitive settings, favorites and cart; the Supabase session and PKCE verifiers use protected storage. On web, secure storage requires localhost or HTTPS and does not provide the same protection against malicious same-origin scripts as native storage.

## Run locally

Use a Flutter SDK compatible with the locked dependency versions and Dart SDK constraint in `pubspec.yaml`. Install Android Studio/SDK for Android, or Xcode on macOS for iOS.

```sh
flutter pub get
flutter analyze lib test
flutter test
flutter run -d web-server --web-port=8082
```

For Android or iOS, choose a device listed by `flutter devices` and run `flutter run -d <device-id>`. Android API 24 or newer is required. Generate native icons and splash resources with:

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

The project is configured for its existing Supabase backend. To use another backend, replace the project URL and **publishable** key in `lib/config/supabase_config.dart` and provision the equivalent products, orders, order items, Passport, rewards, refill tables, policies and RPCs. Never use a secret or service-role key in a mobile/web client. A public client key is intentionally used with server-side RLS. The backend schema is not created by Flutter; database migrations were applied separately during development.

For password recovery add the exact web development origin and `com.example.elgatocoffee://auth/reset` to the Supabase Authentication redirect allowlist. Use the same device/browser origin that initiated the reset (PKCE). Native links use the custom scheme `narxoz://store/product/3`; web preview supports `http://localhost:8082/?product=3`. For Android use `adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/3" com.example.el_gato_coffee` with the installed app. The app waits for live catalogue data before opening a product. Invalid product IDs are not treated as purchases.

## Testing and limitations

Run `flutter test` for the automated checks. These cover isolated logic and selected widgets, not every live database interaction. A complete checkout, reward, account isolation and device lifecycle test is still needed after updates. Native encryption, deep links, recovery emails, and generated branding should be verified on the target device.

This is an educational prototype, not a commercial shop. Payments, delivery confirmations, charity allocations and automatic refill delivery are simulated. No actual card details are collected. Refill orders are triggered manually, not by a scheduled payment service. Roast dates marked as demo are illustrative. Product data and user records should not be treated as production data. Do not commit personal customer data or signing credentials.
