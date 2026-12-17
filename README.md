# EL GATO Coffee

![EL GATO Coffee banner](assets/images/banners/el_gato_banner.png)

A Flutter specialty coffee shop application developed for a university mobile application development final project. EL GATO combines an online coffee catalogue with retro pixel-art packaging, cat-themed rewards and personalized shopping. All prices are in Kazakhstani tenge (KZT).

## Features

- Live catalogue of ten specialty coffees and the Mystery Meow Box, retrieved from Supabase.
- Debounced search, roast filters, favorites, front/back packaging gallery and image zoom.
- Guest browsing, registration, login, profile editing and password recovery.
- Persistent account-specific cart and favorites, checkout, order history and stock validation.
- Responsive mobile and desktop layouts, light/dark themes and four main navigation tabs: Home, Favorites, Cart and Profile.

### Seven special features

| Feature | Implementation |
| --- | --- |
| Catventure Passport | Collect ten coffee-origin stamps through purchases; unlock milestone rewards at 1, 3, 5 and 10 stamps. |
| Mystery Meow Box | A 12,900 KZT surprise bundle with three different coffees, roast and grind preferences, and optional priority for uncollected origins. Coffee selections and corresponding stamps are revealed after receipt confirmation. |
| Automatic refill | Configure coffee, quantity, grind, delivery details and a 2-, 4- or 8-week interval; pause, resume, cancel or simulate a delivery. |
| Coffee freshness tracker | Displays days since roasting and the resting, peak, fresh or past-peak category. |
| Grind customization | Choose whole beans, coarse, medium or fine grind. |
| Cat charity | Allocates 10% of the discounted merchandise subtotal to the demonstration charity initiative, at no additional cost to the customer. |
| Birthday reward | One free drip coffee box per year during the customer's birthday month. |

## Technology stack

| Technology | Purpose |
| --- | --- |
| Flutter / Dart | Cross-platform application and responsive UI |
| Provider / ChangeNotifier | Shared application state and reactive UI |
| HTTP | Asynchronous product retrieval through Supabase REST API |
| Supabase / PostgreSQL | Authentication, catalogue, orders, stock, rewards and subscriptions |
| SharedPreferences | Persistent theme, cart and favorites |
| flutter_secure_storage | Protected authentication session and PKCE verifier storage |
| app_links | Incoming native product deep links |
| flutter_launcher_icons / flutter_native_splash | Custom application icon and splash screen |

## Architecture

```text
lib/
├── config/       # Public backend configuration
├── models/       # Typed product, cart, order, stamp and perk models
├── providers/    # Shared state and business operations
├── screens/      # Application pages and navigation
├── services/     # REST requests, authentication, RPCs, storage and links
├── theme/        # Colors, typography and responsive layout rules
├── utils/        # Validation, pricing, filtering and other helpers
├── widgets/      # Reusable UI components
└── main.dart     # Initialization and provider registration
assets/images/    # Packaging, branding, banners and perk illustrations
test/             # Unit and widget tests
```

The UI observes shared providers using `context.watch` and invokes operations through provider methods. Services handle communication with Supabase; typed models convert JSON responses into Dart objects. The catalogue supports loading, success and error states with retry. Cart and favorite changes are reflected across screens, and the theme is restored before the application starts.

### Backend and security

The catalogue is retrieved through the Supabase REST API. Authentication and database operations use the Supabase Flutter client. PostgreSQL RPCs validate order prices, available stock and reward eligibility on the server. Row-level security restricts access to account-specific records. Checkout uses request identifiers to reduce duplicate orders during retries.

The client uses a public publishable key, not a service-role or secret key. Non-sensitive local preferences are stored separately from authentication sessions. Session tokens and PKCE verifiers use protected storage; passwords are not stored by the application. Web storage requires localhost or HTTPS and does not provide the same protection as native secure storage.

## Run locally

Requirements: Flutter SDK compatible with `pubspec.yaml` (Dart ^3.10.0), Git and an internet connection. Android testing requires the Android SDK; iOS builds require macOS and Xcode.

```sh
git clone https://github.com/AccBaw/el-gato-coffee.git
cd el-gato-coffee
flutter pub get
flutter run -d web-server --web-port=8082
```

Open http://localhost:8082 in a browser.

For a native device:

```sh
flutter devices
flutter run -d <device-id>
```

The project is configured for its existing Supabase backend. A different backend requires updating `lib/config/supabase_config.dart` with its URL and publishable key, and provisioning equivalent tables, RLS policies, views and RPCs. Database migrations were applied separately during development; cloning this repository alone does not provision a new database.

For password recovery, configure the appropriate web origin and `com.example.elgatocoffee://auth/reset` in the Supabase Authentication redirect allowlist. Open the recovery link on the device/browser that initiated the request.

### Deep linking and branding

- Native product link: `narxoz://store/product/3`
- Web product preview: `http://localhost:8082/?product=3`

The application waits for catalogue data before navigating to the requested product. On Android, the native link can be tested with the installed app using:

```sh
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/3" com.example.el_gato_coffee
```

To regenerate branding resources:

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Testing

```sh
dart format lib test
flutter analyze
flutter test
```

Latest recorded automated result: **28 tests passed**. Tests cover selected pricing, validation, catalogue filtering, responsive layouts, rewards, order errors, deep-link parsing and secure storage behavior. Automated tests do not replace live backend or native device verification.

| Verification | Status |
| --- | --- |
| Automated tests | 28 passed in the latest recorded run |
| Desktop web layout and core shopping flows | Manually tested |
| Light/dark theme and responsive desktop UI | Manually tested |
| Native mobile layout, restart persistence, deep links and branding | Pending device verification |

## Project scope and limitations

EL GATO is an educational prototype, not a commercial store. Payments, deliveries, charity allocations and refill deliveries are simulated. No actual card details are collected. Refill deliveries are manually triggered for demonstration rather than scheduled by a payment service. Roast dates marked as demo are illustrative. Native device behavior and recovery email delivery require separate verification. Do not commit signing credentials or personal customer data.
