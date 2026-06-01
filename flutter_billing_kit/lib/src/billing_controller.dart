import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'billing_catalog.dart';
import 'billing_events.dart';
import 'purchase_token_store.dart';

typedef BillingUserIdProvider = Future<String> Function();

class BillingController {
  BillingController({
    required this.catalog,
    required this.verifier,
    required this.userIdProvider,
    PurchaseTokenStore? tokenStore,
    InAppPurchase? inAppPurchase,
  }) : tokenStore = tokenStore ?? const SharedPreferencesPurchaseTokenStore(),
       inAppPurchase = inAppPurchase ?? InAppPurchase.instance;

  final BillingCatalog catalog;
  final PurchaseVerifier verifier;
  final BillingUserIdProvider userIdProvider;
  final PurchaseTokenStore tokenStore;
  final InAppPurchase inAppPurchase;

  final StreamController<BillingEvent> _events =
      StreamController<BillingEvent>.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;

  Stream<BillingEvent> get events => _events.stream;

  Future<void> start() async {
    if (_purchaseSubscription != null) return;
    _purchaseSubscription = inAppPurchase.purchaseStream.listen(
      _handlePurchases,
    );
  }

  Future<ProductDetailsResponse> queryProductDetails([
    Set<String>? productIds,
  ]) {
    final ids = productIds ?? catalog.storeProductIds;
    return inAppPurchase.queryProductDetails(ids);
  }

  Future<void> buy(BillingProduct product) async {
    final storeProductId = product.storeProductId;
    if (storeProductId.isEmpty) {
      _events.add(
        BillingEvent(
          type: BillingEventType.productNotFound,
          product: product,
          message: 'Unsupported platform for product ${product.id}',
        ),
      );
      return;
    }

    final response = await inAppPurchase.queryProductDetails({storeProductId});
    if (response.error != null) {
      _events.add(
        BillingEvent(
          type: BillingEventType.purchaseError,
          product: product,
          message: response.error!.message,
        ),
      );
      return;
    }

    if (response.productDetails.isEmpty) {
      _events.add(
        BillingEvent(
          type: BillingEventType.productNotFound,
          product: product,
          message: 'Product not found: $storeProductId',
        ),
      );
      return;
    }

    final details = response.productDetails.first;
    final param = PurchaseParam(productDetails: details);

    if (product.isConsumable) {
      await inAppPurchase.buyConsumable(purchaseParam: param);
    } else {
      await inAppPurchase.buyNonConsumable(purchaseParam: param);
    }
  }

  Future<void> restorePurchases() {
    return inAppPurchase.restorePurchases();
  }

  Future<void> dispose() async {
    await _purchaseSubscription?.cancel();
    _purchaseSubscription = null;
    await _events.close();
  }

  Future<void> _handlePurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      await _handlePurchase(purchase);
    }
  }

  Future<void> _handlePurchase(PurchaseDetails purchase) async {
    final product = catalog.byStoreProductId(purchase.productID);

    if (purchase.status == PurchaseStatus.pending) {
      _events.add(
        BillingEvent(
          type: BillingEventType.purchasePending,
          product: product,
          purchase: purchase,
        ),
      );
      return;
    }

    if (purchase.status == PurchaseStatus.error) {
      _events.add(
        BillingEvent(
          type: BillingEventType.purchaseError,
          product: product,
          purchase: purchase,
          message: purchase.error?.message,
        ),
      );
      await _completeIfNeeded(purchase);
      return;
    }

    if (purchase.status != PurchaseStatus.purchased &&
        purchase.status != PurchaseStatus.restored) {
      return;
    }

    if (product == null) {
      _events.add(
        BillingEvent(
          type: BillingEventType.productNotFound,
          purchase: purchase,
          message: 'Unmapped product id: ${purchase.productID}',
        ),
      );
      await _completeIfNeeded(purchase);
      return;
    }

    final token = purchase.verificationData.serverVerificationData;
    if (token.isEmpty) {
      _events.add(
        BillingEvent(
          type: BillingEventType.purchaseError,
          product: product,
          purchase: purchase,
          message: 'Empty server verification token.',
        ),
      );
      await _completeIfNeeded(purchase);
      return;
    }

    if (await tokenStore.wasSent(token)) {
      _events.add(
        BillingEvent(
          type: BillingEventType.duplicatePurchaseToken,
          product: product,
          purchase: purchase,
        ),
      );
      await _completeIfNeeded(purchase);
      return;
    }

    final request = PurchaseVerificationRequest(
      userId: await userIdProvider(),
      platform: _platform,
      productId: purchase.productID,
      catalogProductId: product.id,
      purchaseToken: token,
      isSubscription: product.isSubscription,
    );

    final result = await verifier.verify(request);
    if (result.ok) {
      await tokenStore.saveLatest(token);
      await tokenStore.markSent(token);
      _events.add(
        BillingEvent(
          type:
              purchase.status == PurchaseStatus.restored
                  ? BillingEventType.purchaseRestored
                  : BillingEventType.purchaseVerified,
          product: product,
          purchase: purchase,
          serverResponse: result.data,
        ),
      );
    } else {
      _events.add(
        BillingEvent(
          type: BillingEventType.purchaseError,
          product: product,
          purchase: purchase,
          message: result.message,
          serverResponse: result.data,
        ),
      );
    }

    await _completeIfNeeded(purchase);
  }

  Future<void> _completeIfNeeded(PurchaseDetails purchase) async {
    if (purchase.pendingCompletePurchase) {
      await inAppPurchase.completePurchase(purchase);
    }
  }

  String get _platform {
    if (kIsWeb) return 'web';
    if (Platform.isIOS) return 'ios';
    if (Platform.isAndroid) return 'android';
    return 'unknown';
  }
}
