# flutter_billing_kit

A small Flutter package that wraps `in_app_purchase` for iOS and Android billing.

It intentionally does not know about your database, entitlement system, or product IDs. You provide:

- A `BillingCatalog`.
- A `userIdProvider`.
- A `PurchaseVerifier` that sends purchase tokens to your server.

## Features

- Subscriptions, consumables, and non-consumables.
- Platform-specific product IDs.
- Product detail lookup.
- Purchase stream handling.
- Duplicate purchase-token guard.
- Server verification hook.
- Purchase completion handling.

## Basic Usage

```dart
final controller = BillingController(
  catalog: catalog,
  userIdProvider: () async => userId,
  verifier: HttpPurchaseVerifier(
    endpoint: Uri.parse('https://api.example.com/billing/purchase'),
  ),
);

await controller.start();
await controller.buy(catalog.byId('plus_monthly')!);
```

Listen to purchase events:

```dart
controller.events.listen((event) {
  switch (event.type) {
    case BillingEventType.purchaseVerified:
      // Unlock entitlement after server verification.
      break;
    case BillingEventType.purchaseError:
      // Show an error.
      break;
    default:
      break;
  }
});
```
