#  Extraction Notes

An original production app mixed billing logic with:

- UI labels and plan descriptions.
- Firebase user IDs.
- Firestore subscription history reads.
- Flask endpoint URLs.
- App-specific point and subscription entitlement writes.
- -specific product IDs.

The OSS extraction separates those concerns:

## Flutter Package

`flutter_billing_kit` owns:

- Purchase stream subscription.
- Product lookup.
- Purchase start.
- Duplicate local token guard.
- Sending purchase tokens to a provided verifier.
- Completing purchases after handling.

The consuming app owns:

- Current user ID.
- Product catalog values.
- UI.
- Auth headers.
- Entitlement display.

## Server Example

`server_flask_example` owns:

- Apple receipt verification.
- Google Play Developer API verification.
- Product catalog lookup from JSON.

The consuming backend owns:

- Authentication.
- User database writes.
- Entitlement application.
- Duplicate token / transaction protection.
- Refund, cancellation, and server notification handling.

##  Mapping Example

Example products can be represented as:

```dart
BillingProduct(
  id: 'plan_plus',
  title: 'Plus',
  description: 'Monthly subscription',
  type: BillingProductType.subscription,
  iosProductId: 'your.ios.plus.product.id',
  androidProductId: 'your.android.plus.product.id',
  metadata: {
    'postLimit': 60,
    'replyLimit': 30,
  },
)
```

Point packs can be represented as consumables:

```dart
BillingProduct(
  id: 'points_small',
  title: 'Small points pack',
  description: '500 points',
  type: BillingProductType.consumable,
  iosProductId: 'your.ios.points.small',
  androidProductId: 'your.android.points.small',
  metadata: {'points': 500},
)
```
