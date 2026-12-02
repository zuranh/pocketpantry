import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocketpantry/services/barcode_service.dart';

void main() {
  test('builds the Open Food Facts URL', () {
    expect(
      BarcodeService.urlFor('3017624010701').toString(),
      'https://world.openfoodfacts.org/api/v2/product/3017624010701.json'
      '?fields=product_name',
    );
  });

  test('found → returns product_name', () async {
    final service = BarcodeService(
      client: MockClient((_) async => http.Response(
          '{"code":"3017624010701","product":{"product_name":"Nutella"},'
          '"status":1,"status_verbose":"product found"}',
          200)),
    );
    final result = await service.lookup('3017624010701');
    expect(result, isA<Found>());
    expect((result as Found).name, 'Nutella');
  });

  test('status 0 → not found', () async {
    final service = BarcodeService(
      client: MockClient((_) async => http.Response(
          '{"code":"123","status":0,"status_verbose":"product not found"}',
          404)),
    );
    expect(await service.lookup('123'), isA<NotFound>());
  });

  test('product without a name → not found', () async {
    final service = BarcodeService(
      client: MockClient((_) async =>
          http.Response('{"product":{},"status":1}', 200)),
    );
    expect(await service.lookup('123'), isA<NotFound>());
  });

  test('no internet → no connection', () async {
    final service = BarcodeService(
      client: MockClient((_) async =>
          throw const SocketException('Failed host lookup')),
    );
    expect(await service.lookup('123'), isA<NoConnection>());
  });

  test('server error → no connection', () async {
    final service = BarcodeService(
      client: MockClient((_) async => http.Response('oops', 500)),
    );
    expect(await service.lookup('123'), isA<NoConnection>());
  });
}
