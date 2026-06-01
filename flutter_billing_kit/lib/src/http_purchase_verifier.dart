import 'dart:convert';

import 'package:http/http.dart' as http;

import 'billing_events.dart';

typedef UserIdProvider = Future<String> Function();
typedef HeadersProvider = Future<Map<String, String>> Function();

class HttpPurchaseVerifier implements PurchaseVerifier {
  const HttpPurchaseVerifier({
    required this.endpoint,
    this.headersProvider,
    this.client,
  });

  final Uri endpoint;
  final HeadersProvider? headersProvider;
  final http.Client? client;

  @override
  Future<PurchaseVerificationResult> verify(
    PurchaseVerificationRequest request,
  ) async {
    final effectiveClient = client ?? http.Client();
    final ownsClient = client == null;

    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (headersProvider != null) ...await headersProvider!(),
      };

      final response = await effectiveClient.post(
        endpoint,
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      final decoded = _decode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return PurchaseVerificationResult(ok: true, data: decoded);
      }

      return PurchaseVerificationResult(
        ok: false,
        message: decoded['error']?.toString() ?? 'HTTP ${response.statusCode}',
        data: decoded,
      );
    } finally {
      if (ownsClient) effectiveClient.close();
    }
  }

  static Map<String, Object?> _decode(String body) {
    if (body.isEmpty) return {};
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    return {'raw': decoded};
  }
}
