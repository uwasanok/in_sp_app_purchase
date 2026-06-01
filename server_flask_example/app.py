import json
import os
from pathlib import Path

import requests
from flask import Flask, jsonify, request
from google.auth.transport.requests import Request
from google.oauth2 import service_account


BASE_DIR = Path(__file__).resolve().parent
PRODUCTS_PATH = Path(os.getenv("PRODUCTS_PATH", BASE_DIR / "products.example.json"))
IOS_SHARED_SECRET = os.getenv("IOS_SHARED_SECRET", "")
ANDROID_PACKAGE_NAME = os.getenv("ANDROID_PACKAGE_NAME", "com.example.app")
GOOGLE_SCOPES = ["https://www.googleapis.com/auth/androidpublisher"]

app = Flask(__name__)


def load_products():
    with PRODUCTS_PATH.open(encoding="utf-8") as f:
        return json.load(f)


def product_kind(product):
    if product.get("type") == "subscription":
        return "subscriptions"
    return "products"


@app.post("/billing/purchase")
def purchase():
    data = request.get_json(force=True) or {}
    required = ["userId", "platform", "productId", "purchaseToken"]
    missing = [key for key in required if not data.get(key)]
    if missing:
        return jsonify({"error": f"missing required fields: {', '.join(missing)}"}), 400

    products = load_products()
    product = products.get(data["productId"])
    if not product:
        return jsonify({"error": f"unknown productId: {data['productId']}"}), 400

    platform = data["platform"]
    if platform == "ios":
        verification = verify_apple(data["purchaseToken"])
    elif platform == "android":
        verification = verify_google(
            product_id=data["productId"],
            purchase_token=data["purchaseToken"],
            kind=product_kind(product),
        )
    else:
        return jsonify({"error": f"unsupported platform: {platform}"}), 400

    if not verification["ok"]:
        return jsonify({"error": "purchase verification failed", "verification": verification}), 400

    # Replace this with your own database write.
    entitlement = {
        "userId": data["userId"],
        "productId": data["productId"],
        "platform": platform,
        "productType": product["type"],
        "productName": product.get("name"),
        "entitlements": product.get("entitlements", {}),
        "verification": verification,
    }

    return jsonify({"status": "success", "entitlement": entitlement}), 200


def verify_apple(receipt_data):
    payload = {
        "receipt-data": receipt_data,
        "password": IOS_SHARED_SECRET,
        "exclude-old-transactions": True,
    }

    result = post_apple_receipt("https://buy.itunes.apple.com/verifyReceipt", payload)
    if result and result.get("status") == 21007:
        result = post_apple_receipt("https://sandbox.itunes.apple.com/verifyReceipt", payload)

    return {
        "ok": bool(result and result.get("status") == 0),
        "provider": "apple",
        "rawStatus": result.get("status") if result else None,
    }


def post_apple_receipt(endpoint, payload):
    try:
        response = requests.post(endpoint, json=payload, timeout=10)
        response.raise_for_status()
        return response.json()
    except Exception as exc:
        return {"status": None, "error": str(exc)}


def verify_google(product_id, purchase_token, kind):
    credentials_path = os.getenv("GOOGLE_APPLICATION_CREDENTIALS")
    if not credentials_path:
        return {"ok": False, "provider": "google", "error": "GOOGLE_APPLICATION_CREDENTIALS is not set"}

    try:
        credentials = service_account.Credentials.from_service_account_file(
            credentials_path,
            scopes=GOOGLE_SCOPES,
        )
        credentials.refresh(Request())
    except Exception as exc:
        return {"ok": False, "provider": "google", "error": f"google auth failed: {exc}"}

    url = (
        "https://androidpublisher.googleapis.com/androidpublisher/v3/applications/"
        f"{ANDROID_PACKAGE_NAME}/purchases/{kind}/{product_id}/tokens/{purchase_token}"
    )
    headers = {"Authorization": f"Bearer {credentials.token}", "Accept": "application/json"}

    try:
        response = requests.get(url, headers=headers, timeout=10)
        if response.status_code != 200:
            return {
                "ok": False,
                "provider": "google",
                "statusCode": response.status_code,
                "body": response.text,
            }
        result = response.json()
    except Exception as exc:
        return {"ok": False, "provider": "google", "error": str(exc)}

    if kind == "subscriptions":
        ok = "expiryTimeMillis" in result or result.get("paymentState") in (1, 2)
    else:
        ok = result.get("purchaseState") == 0

    return {"ok": ok, "provider": "google", "raw": result}


@app.get("/health")
def health():
    return jsonify({"ok": True}), 200


if __name__ == "__main__":
    port = int(os.getenv("PORT", "5056"))
    app.run(host="127.0.0.1", port=port, debug=True)
