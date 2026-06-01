import 'package:shared_preferences/shared_preferences.dart';

abstract class PurchaseTokenStore {
  Future<bool> wasSent(String token);
  Future<void> markSent(String token);
  Future<void> saveLatest(String token);
  Future<String?> latest();
}

class SharedPreferencesPurchaseTokenStore implements PurchaseTokenStore {
  const SharedPreferencesPurchaseTokenStore({
    this.sentPrefix = 'billing_sent_',
    this.latestKey = 'billing_latest_purchase_token',
  });

  final String sentPrefix;
  final String latestKey;

  @override
  Future<String?> latest() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(latestKey);
  }

  @override
  Future<void> markSent(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$sentPrefix$token', true);
  }

  @override
  Future<void> saveLatest(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(latestKey, token);
  }

  @override
  Future<bool> wasSent(String token) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$sentPrefix$token') ?? false;
  }
}
