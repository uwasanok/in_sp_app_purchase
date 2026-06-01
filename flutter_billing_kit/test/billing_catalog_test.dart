import 'package:flutter_billing_kit/flutter_billing_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('finds products by logical and store product ids', () {
    final product = BillingProduct(
      id: 'plus',
      title: 'Plus',
      description: 'Subscription',
      type: BillingProductType.subscription,
      iosProductId: 'ios.plus',
      androidProductId: 'android.plus',
    );
    final catalog = BillingCatalog([product]);

    expect(catalog.byId('plus'), same(product));
    expect(catalog.byStoreProductId('ios.plus'), same(product));
    expect(catalog.byStoreProductId('android.plus'), same(product));
  });

  test('rejects duplicate logical ids', () {
    expect(
      () => BillingCatalog([
        const BillingProduct(
          id: 'same',
          title: 'A',
          description: 'A',
          type: BillingProductType.consumable,
          iosProductId: 'ios.a',
          androidProductId: 'android.a',
        ),
        const BillingProduct(
          id: 'same',
          title: 'B',
          description: 'B',
          type: BillingProductType.consumable,
          iosProductId: 'ios.b',
          androidProductId: 'android.b',
        ),
      ]),
      throwsArgumentError,
    );
  });
}
