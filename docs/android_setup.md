# Android Setup

## Flutter Dependency

The Flutter package uses `in_app_purchase`, which includes the Android billing client integration.

```yaml
dependencies:
  in_app_purchase: ^3.1.7
```

## Android Permission

Add Google Play Billing permission to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="com.android.vending.BILLING" />
```

## Google Play Console

1. Create in-app products and subscriptions.
2. Use product IDs that match your `BillingCatalog`.
3. Add license testers for sandbox purchases.
4. Create a service account with Android Publisher API access.
5. Download the service account JSON and set it on the backend as `GOOGLE_APPLICATION_CREDENTIALS`.

## Backend Verification

The backend calls:

```text
GET https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{packageName}/purchases/{products|subscriptions}/{productId}/tokens/{token}
```

Use:

- `products` for consumable / non-consumable products.
- `subscriptions` for subscription products.

## Idempotency

Always store fulfilled purchase tokens or order IDs. Mobile clients can replay purchase updates after app restart.
