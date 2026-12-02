import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// The three possible results of a barcode lookup.
sealed class LookupResult {
  const LookupResult();
}

class Found extends LookupResult {
  const Found(this.name);
  final String name;
}

/// Open Food Facts answered, but has no product (status 0 or no name).
class NotFound extends LookupResult {
  const NotFound();
}

/// No internet, timeout, or the request failed.
class NoConnection extends LookupResult {
  const NoConnection();
}

/// Looks up a product name on Open Food Facts.
class BarcodeService {
  /// The client can be replaced by a fake one in the tests.
  BarcodeService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static Uri urlFor(String barcode) => Uri.parse(
      'https://world.openfoodfacts.org/api/v2/product/$barcode.json'
      '?fields=product_name');

  Future<LookupResult> lookup(String barcode) async {
    final http.Response response;
    try {
      response = await _client.get(
        urlFor(barcode),
        // Open Food Facts asks apps to identify themselves.
        headers: {'User-Agent': 'PocketPantry/1.0 (GIN528 student project)'},
      ).timeout(const Duration(seconds: 10));
    } catch (_) {
      // SocketException (no internet), TimeoutException, ClientException...
      return const NoConnection();
    }

    // Open Food Facts answers 404 with {"status":0} for an unknown barcode.
    if (response.statusCode != 200 && response.statusCode != 404) {
      return const NoConnection();
    }

    try {
      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) return const NotFound();
      final product = body['product'];
      final name =
          product is Map<String, dynamic> ? product['product_name'] : null;
      if (body['status'] == 0 || name is! String || name.trim().isEmpty) {
        return const NotFound();
      }
      return Found(name.trim());
    } on FormatException {
      // The answer was not JSON.
      return response.statusCode == 404
          ? const NotFound()
          : const NoConnection();
    }
  }
}
