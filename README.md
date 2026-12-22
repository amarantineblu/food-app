# Appetit

A responsive Flutter food storefront. Layouts adapt from phones to desktop
screens, product photos use cover-fit containers to preserve their proportions,
and the menu can be filtered and searched.

## Source structure

```text
lib/
  main.dart                         # Firebase bootstrap and app launch
  app/
    app.dart                        # App composition, providers, route table
  core/
    constants/                      # App-wide immutable constants
    theme/                          # Shared Material theme
  features/
    auth/
      data/                         # Auth service and request models
      presentation/pages/           # Login, registration, password recovery
    catalog/
      data/                         # Existing PHP/Firebase catalog integrations
      presentation/pages/
      presentation/widgets/
    onboarding/
      presentation/pages/
      presentation/widgets/
    store/
      application/                  # Store/cart/order state controller
      domain/models/                # Product, user and order models
      presentation/pages/           # Storefront, cart, checkout and admin
      presentation/widgets/
  firebase_options.dart             # Generated Firebase platform options
```

Keep screens and widgets inside their feature. Put shared app setup, theme and
constants in `app/` or `core/`; place feature-specific state and models in that
feature. Prefer `package:app_1/...` imports between features over fragile
relative paths.

## Run

```sh
flutter pub get
flutter run --dart-define=PAYSTACK_API_BASE_URL=https://your-domain.example/api/payments
```

Firebase initialization is still configured in `lib/main.dart`. Provide valid
Firebase platform configuration and enable Email/Password sign-in before
running on a new project or device.

## Install on Android

The Android launcher icon and installed app name are branded as Appetit. To
regenerate the icon after changing its source images:

```sh
dart run flutter_launcher_icons
```

Build an installable debug APK with:

```sh
flutter build apk --debug
```

The APK is written to `build/app/outputs/flutter-apk/app-debug.apk`.

## Demo features

- Browse products and add/remove quantities in the shopping cart.
- Add products to a cart without an account; sign in is required to pay.
- Pay with Paystack and review orders after the PHP API verifies payment.
- Open **Admin** to add, edit, or remove products, adjust sample user roles and
  account status, and change order statuses.
- Product thumbnails preserve the full image with `BoxFit.contain`; hero and
  onboarding backgrounds use `BoxFit.cover` to preserve proportions while
  filling their frames.

**Important:** The storefront, cart, and order history use in-memory demo data;
changes disappear when the app restarts. The admin panel is a demo and must be
protected by server-side authorization before production use.

## Connecting a backend

The Paystack secret key must stay on the PHP server. The app sends requests to
`PAYSTACK_API_BASE_URL/initialize` and `/verify`, authenticated with a Firebase
ID token in the `Authorization: Bearer ...` header.

`POST /initialize` receives:

```json
{
  "currency": "USD",
  "items": [{"product_id": "pasta", "quantity": 2}]
}
```

The PHP server must verify the Firebase ID token, calculate prices from its own
trusted catalog, initialize the Paystack transaction, and return:

```json
{
  "authorization_url": "https://checkout.paystack.com/...",
  "reference": "server-generated-reference",
  "amount_minor": 2900,
  "currency": "USD"
}
```

`POST /verify` receives `{"reference":"server-generated-reference"}`. The PHP
server must verify the Firebase token again, bind the reference to that user,
verify the reference directly with Paystack, and return
`{"paid":true,"reference":"...","amount_minor":2900,"currency":"USD"}` only when
the verified amount and currency match the initialized transaction. The app
creates an order only after this verification succeeds. Never return or embed
the Paystack secret key in the Flutter app, and never trust client-sent prices.

## Tests

```sh
flutter test
```
