# EL GATO Coffee

A Flutter specialty coffee shop prototype built with Provider and Supabase.

## Features

- Coffee catalogue, roast filters, search, favorites and grind selection.
- Account-specific cart, simulated checkout, order history and stock updates.
- Catventure Passport, Mystery Meow Box, rewards and birthday perks.
- Freshness information, simulated refill subscriptions and persistent light/dark theme.

Checkout and refill delivery are demonstration workflows; no real payment is collected.

## Run locally

Use a Flutter SDK compatible with the Dart constraint in `pubspec.yaml`.
The Supabase project must already have the catalogue, authentication and the order,
passport and perks database migrations applied. The client uses its publishable key,
not a service-role key. Do not commit private credentials.

```sh
flutter pub get
flutter analyze lib test
flutter test
flutter run -d web-server --web-port=8082
```

The web password-recovery redirect is configured for `http://localhost:8082`.
A supported mobile target can also be selected with `flutter devices` and `flutter run -d DEVICE_ID`.

## Source structure

| Folder | Purpose |
| --- | --- |
| `lib/config` | Supabase client configuration |
| `lib/models` | Typed products, cart entries, orders, rewards and coffee options |
| `lib/providers` | State, account synchronization and local persistence |
| `lib/services` | HTTP and Supabase requests |
| `lib/screens` | Application pages and navigation |
| `lib/widgets` | Reusable UI, freshness information and refill dialog |
| `lib/theme` | Light/dark themes and status colors |
| `lib/utils` | Shared formatting helpers |
| `assets/images` | Product illustrations and brand assets |
| `test` | Automated tests |

The `build/` and `.dart_tool/` directories are generated locally and are not source files.
