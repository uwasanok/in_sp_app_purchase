# iOS Android Billing Kit

Flutter apps that sell subscriptions or consumable/point-style products often need the same three pieces:

- A cross-platform purchase client for iOS and Android.
- A server endpoint that verifies Apple / Google purchase tokens.
- A small entitlement layer that applies the purchased plan inside your app.

This repository extracts those pieces from a production Flutter app into a reusable OSS-friendly starter kit.

## Structure

```text
ios_android_billing/
  flutter_billing_kit/      # Reusable Flutter package built on in_app_purchase
  server_flask_example/     # Flask purchase verification endpoint example
  docs/                     # Store setup and integration notes
```

## What Is Included

- Product catalog model for subscriptions and one-time products.
- Platform-specific product ID resolver.
- Purchase stream listener.
- Product detail lookup.
- Purchase start helpers.
- Duplicate token guard.
- Server verification callback.
- iOS receipt verification sample.
- Android Play Developer API verification sample.

## What Is Not Included

- Your real product IDs.
- Your Apple shared secret.
- Your Google service account JSON.
- Your app-specific entitlement storage.
- Firestore-specific update logic.

Those belong in the app or backend that consumes this kit.

## Flutter Quick Start

Add the package by path while developing:

```yaml
dependencies:
  flutter_billing_kit:
    path: ../ios_android_billing/flutter_billing_kit
```

Create your product catalog:

```dart
final catalog = BillingCatalog([
  BillingProduct(
    id: 'plus_monthly',
    title: 'Plus',
    description: 'Monthly subscription',
    type: BillingProductType.subscription,
    iosProductId: 'com.example.app.ios.sub_plus',
    androidProductId: 'com.example.app.android.sub_plus',
  ),
  BillingProduct(
    id: 'points_small',
    title: 'Small points pack',
    description: '500 points',
    type: BillingProductType.consumable,
    iosProductId: 'com.example.app.ios.points_small',
    androidProductId: 'com.example.app.android.points_small',
  ),
]);
```

Initialize the controller:

```dart
final controller = BillingController(
  catalog: catalog,
  userIdProvider: () async => currentUserId,
  verifier: HttpPurchaseVerifier(
    endpoint: Uri.parse('https://your-api.example.com/billing/purchase'),
  ),
);

await controller.start();
```

Start a purchase:

```dart
await controller.buy(catalog.byId('plus_monthly')!);
```

Dispose when the owning screen/app scope ends:

```dart
await controller.dispose();
```

## Server Quick Start

```bash
cd server_flask_example
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

export IOS_SHARED_SECRET='apple-shared-secret'
export ANDROID_PACKAGE_NAME='com.example.app'
export GOOGLE_APPLICATION_CREDENTIALS='/path/to/google-service-account.json'

python app.py
```

POST purchase data:

```json
{
  "userId": "user_123",
  "productId": "com.example.app.ios.sub_plus",
  "purchaseToken": "...",
  "platform": "ios"
}
```

The server verifies the token and returns normalized purchase information. You can then apply entitlements in your own database.

## License

MIT
