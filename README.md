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
flutter run
```

Firebase initialization is still configured in `lib/main.dart`. Provide valid
Firebase platform configuration before running on a new project or device.

## Demo features

- Browse products and add/remove quantities in the shopping cart.
- Submit a demo checkout with delivery contact details and review order history.
- Open **Admin** to add, edit, or remove products, adjust sample user roles and
  account status, and change demo order statuses.
- Product and order screens use responsive layouts; product photography is
  cropped with `BoxFit.cover` rather than stretched.

**Important:** The storefront, cart, checkout and admin panel currently use
in-memory demo data. Changes disappear when the app restarts. Checkout does not
process payments, and the admin panel has no authentication or authorization.
Do not use it to handle real customer or payment data.

## Connecting a backend

The repository does not include the PHP source or a complete API for users,
products, roles, carts, and orders. To make the demo persistent and production
safe, connect the Flutter screens to your PHP API, store passwords using
server-side password hashing, enforce admin authorization on the server, and
create orders using server-validated product prices and quantities. Integrate
online payments through a payment provider's server-side flow; never collect
or store raw card details in this app.

## Tests

```sh
flutter test
```
