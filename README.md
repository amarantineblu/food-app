# Appetit

A responsive Flutter food storefront with PHP authentication, a PHP-backed
product catalog, and Paystack checkout.

## Run locally

The default API URL targets XAMPP running on the Android emulator:
`http://10.0.2.2/food_api/api`. Override it for a physical device, web, or a
different server:

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2/food_api/api --dart-define=PAYSTACK_API_BASE_URL=https://your-domain.example/api/payments
```

For a physical phone, use the computer's LAN IP instead of `10.0.2.2`. Use
HTTPS for production; cleartext HTTP is enabled only in Android debug builds.
The Paystack secret key belongs only on the PHP server.

## PHP API contract

The Flutter client expects JSON responses and sends JSON unless the endpoint
uploads a product image. Authenticated endpoints receive
`Authorization: Bearer <access_token>`.

### Authentication

- `POST /login.php` accepts `{"email":"...","password":"..."}`.
- `POST /register.php` accepts `{"name":"...","email":"...","password":"..."}`.
- Both return an access token and the authenticated user. Registration should
  return HTTP 201; login should return HTTP 200.

```json
{
  "access_token": "server-issued-token",
  "user": {
    "email": "customer@example.com",
    "full_name": "A Customer",
    "is_admin": false
  }
}
```

Tokens are stored using platform secure storage and sent to the PHP API for
product changes and payment requests. The server must validate every token and
must enforce admin permissions itself; client-side role checks are only for UI.

### Products

- `GET /products.php` returns `{"products":[...]}`. Each product has `id`, `name`,
  `description`, `category`, `price`, and `image_url`.
- `POST /products.php` creates a product using `multipart/form-data` fields
  `name`, `description`, `category`, and `price`; an optional uploaded image
  uses the `image` field.
- `POST /products.php` updates a product using the same multipart fields, an
  `id` field, and `_method=PUT`; this method override lets PHP parse uploaded
  files normally.
- `DELETE /products.php?id={id}` removes a product.

Create and update return `{"product":{...}}`; delete may return HTTP 204 or a
JSON success response. All mutations must require an authenticated admin.
Store uploaded images outside the public source tree and return a stable
`image_url` that the app can load.

### Paystack

Set `PAYSTACK_API_BASE_URL` to your PHP payment API. The app posts to
`/initialize` and `/verify` with the same bearer token. Initialize accepts the
currency and product IDs/quantities; the PHP server must calculate totals from
its own product database, initialize Paystack, and return the authorization
URL, reference, amount in minor units, and currency. Verify must re-check the
reference directly with Paystack and return the confirmed payment details.

The app only opens checkout from an authenticated route and refuses payment
without an access token. The PHP server must still validate the token and
payment independently. The current order history is in memory; persistent order
creation is not part of this client-side product CRUD contract.

## Project layout

```text
lib/
  app/                         # App composition and routes
  core/network/                # Shared PHP API client
  features/
    auth/data/                 # PHP auth and secure session
    store/application/         # Cart, order, and product catalog state
    store/data/                # PHP product and Paystack services
    store/domain/models/       # Product, cart, and order models
    store/presentation/        # Storefront, checkout, and admin screens
```

## Tests

```sh
flutter analyze
flutter test
```
