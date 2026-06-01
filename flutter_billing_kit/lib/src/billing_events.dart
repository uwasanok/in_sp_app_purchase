import 'package:in_app_purchase/in_app_purchase.dart';

import 'billing_catalog.dart';

enum BillingEventType {
  purchaseVerified,
  purchaseRestored,
  purchasePending,
  purchaseError,
  productNotFound,
  duplicatePurchaseToken,
}

class BillingEvent {
  const BillingEvent({
    required this.type,
    this.product,
    this.purchase,
    this.message,
    this.serverResponse,
  });

  final BillingEventType type;
  final BillingProduct? product;
  final PurchaseDetails? purchase;
  final String? message;
  final Map<String, Object?>? serverResponse;
}

class PurchaseVerificationRequest {
  const PurchaseVerificationRequest({
    required this.userId,
    required this.platform,
    required this.productId,
    required this.catalogProductId,
    required this.purchaseToken,
    required this.isSubscription,
  });

  final String userId;
  final String platform;
  final String productId;
  final String catalogProductId;
  final String purchaseToken;
  final bool isSubscription;

  Map<String, Object?> toJson() {
    return {
      'userId': userId,
      'platform': platform,
      'productId': productId,
      'catalogProductId': catalogProductId,
      'purchaseToken': purchaseToken,
      'isSubscription': isSubscription,
    };
  }
}

class PurchaseVerificationResult {
  const PurchaseVerificationResult({
    required this.ok,
    this.message,
    this.data = const {},
  });

  final bool ok;
  final String? message;
  final Map<String, Object?> data;
}

abstract class PurchaseVerifier {
  Future<PurchaseVerificationResult> verify(
    PurchaseVerificationRequest request,
  );
}
