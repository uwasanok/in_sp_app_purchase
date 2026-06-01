# Flask Billing Verification Example

This is a minimal server example for verifying iOS and Android purchase tokens.

It does not include app-specific database logic. After a purchase is verified, write the returned entitlement to your own database.

## Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## Environment

```bash
export IOS_SHARED_SECRET='your-apple-shared-secret'
export ANDROID_PACKAGE_NAME='com.example.app'
export GOOGLE_APPLICATION_CREDENTIALS='/path/to/google-service-account.json'
export PRODUCTS_PATH='./products.example.json'
```

## Run

```bash
python app.py
```

## Request

```bash
curl -X POST http://127.0.0.1:5056/billing/purchase \
  -H 'Content-Type: application/json' \
  -d '{
    "userId": "user_123",
    "platform": "ios",
    "productId": "com.example.app.ios.sub_plus",
    "purchaseToken": "APPLE_RECEIPT_DATA"
  }'
```

## Notes

- Apple receipts are sent to production first. If Apple returns `21007`, the sample retries sandbox.
- Google verification uses the Android Publisher API and `GOOGLE_APPLICATION_CREDENTIALS`.
- You should store purchase tokens or transaction IDs to reject duplicate fulfillment.
- For production, add authentication, rate limiting, logging, and idempotency keys.
