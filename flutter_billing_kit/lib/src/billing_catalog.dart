import 'dart:io';

enum BillingProductType { subscription, consumable, nonConsumable }

class BillingProduct {
  const BillingProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.iosProductId,
    required this.androidProductId,
    this.metadata = const {},
  });

  final String id;
  final String title;
  final String description;
  final BillingProductType type;
  final String iosProductId;
  final String androidProductId;
  final Map<String, Object?> metadata;

  String get storeProductId {
    if (Platform.isIOS) return iosProductId;
    if (Platform.isAndroid) return androidProductId;
    return '';
  }

  bool get isSubscription => type == BillingProductType.subscription;
  bool get isConsumable => type == BillingProductType.consumable;
}

class BillingCatalog {
  BillingCatalog(List<BillingProduct> products)
    : products = List.unmodifiable(products) {
    final ids = <String>{};
    for (final product in products) {
      if (!ids.add(product.id)) {
        throw ArgumentError('Duplicate billing product id: ${product.id}');
      }
    }
  }

  final List<BillingProduct> products;

  BillingProduct? byId(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  BillingProduct? byStoreProductId(String storeProductId) {
    for (final product in products) {
      if (product.iosProductId == storeProductId ||
          product.androidProductId == storeProductId) {
        return product;
      }
    }
    return null;
  }

  Set<String> get storeProductIds {
    return products
        .map((product) => product.storeProductId)
        .where((id) => id.isNotEmpty)
        .toSet();
  }
}
