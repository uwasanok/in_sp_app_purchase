import 'package:flutter/material.dart';
import 'package:flutter_billing_kit/flutter_billing_kit.dart';

void main() {
  runApp(const BillingExampleApp());
}

final demoCatalog = BillingCatalog(const [
  BillingProduct(
    id: 'plus_monthly',
    title: 'Plus Monthly',
    description: 'Example monthly subscription',
    type: BillingProductType.subscription,
    iosProductId: 'com.example.app.ios.sub_plus',
    androidProductId: 'com.example.app.android.sub_plus',
  ),
  BillingProduct(
    id: 'points_small',
    title: 'Small Points Pack',
    description: 'Example consumable points pack',
    type: BillingProductType.consumable,
    iosProductId: 'com.example.app.ios.points_small',
    androidProductId: 'com.example.app.android.points_small',
  ),
]);

class BillingExampleApp extends StatefulWidget {
  const BillingExampleApp({super.key});

  @override
  State<BillingExampleApp> createState() => _BillingExampleAppState();
}

class _BillingExampleAppState extends State<BillingExampleApp> {
  late final BillingController controller;
  final events = <String>[];

  @override
  void initState() {
    super.initState();
    controller = BillingController(
      catalog: demoCatalog,
      userIdProvider: () async => 'demo-user-id',
      verifier: HttpPurchaseVerifier(
        endpoint: Uri.parse('http://127.0.0.1:5056/billing/purchase'),
      ),
    );
    controller.events.listen((event) {
      setState(() {
        events.insert(
          0,
          '${event.type.name}: ${event.product?.id ?? event.message ?? ''}',
        );
      });
    });
    controller.start();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Billing Kit Example')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final product in demoCatalog.products)
              Card(
                child: ListTile(
                  title: Text(product.title),
                  subtitle: Text(product.description),
                  trailing: ElevatedButton(
                    onPressed: () => controller.buy(product),
                    child: const Text('Buy'),
                  ),
                ),
              ),
            const Divider(),
            const Text('Events'),
            for (final event in events) Text(event),
          ],
        ),
      ),
    );
  }
}
