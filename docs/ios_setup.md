# iOS Setup

## Flutter Dependency

The Flutter package uses `in_app_purchase`, which bridges StoreKit.

```yaml
dependencies:
  in_app_purchase: ^3.1.7
```

## App Store Connect

1. Create in-app purchases and subscriptions.
2. Use product IDs that match your `BillingCatalog`.
3. Configure subscription groups if you sell subscriptions.
4. Add sandbox testers.
5. Create or copy your App-Specific Shared Secret for receipt validation.

## Backend Verification

The backend sends receipt data to Apple:

```text
POST https://buy.itunes.apple.com/verifyReceipt
```

If Apple returns status `21007`, the receipt is a sandbox receipt and should be retried against:

```text
POST https://sandbox.itunes.apple.com/verifyReceipt
```

## Receipt Notes

- The mobile client should send `PurchaseDetails.verificationData.serverVerificationData`.
- Verify on the server before applying entitlements.
- Store transaction IDs / receipt identifiers to avoid duplicate fulfillment.
