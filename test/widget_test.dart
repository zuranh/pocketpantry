import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocketpantry/data/pantry_repository.dart';
import 'package:pocketpantry/main.dart';
import 'package:pocketpantry/services/barcode_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved item with an expiry date [days] days from today.
Map<String, dynamic> saved(String id, String name, int days, double price) {
  final now = DateTime.now();
  return {
    'id': id,
    'name': name,
    'expiry': DateTime(now.year, now.month, now.day + days).toIso8601String(),
    'price': price,
    'barcode': '',
  };
}

Future<void> startApp(WidgetTester tester, {List<Map<String, dynamic>>? items}) async {
  SharedPreferences.setMockInitialValues(
    items == null ? {} : {PantryRepository.storageKey: jsonEncode(items)},
  );
  await tester.pumpWidget(PocketPantryApp(
    repository: PantryRepository(),
    barcodeService: BarcodeService(
      client: MockClient((_) async => http.Response(
          '{"product":{"product_name":"Nutella"},"status":1}', 200)),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('empty list shows the message and count 0', (tester) async {
    await startApp(tester);
    expect(find.text('PocketPantry (0)'), findsOneWidget);
    expect(find.text('Your pantry is empty'), findsOneWidget);
  });

  testWidgets('list is sorted by name and shows the three statuses',
      (tester) async {
    await startApp(tester, items: [
      saved('1', 'Yogurt', 10, 2),
      saved('2', 'Cheese', -2, 4.5),
      saved('3', 'Milk', 3, 1.25),
    ]);

    expect(find.text('PocketPantry (3)'), findsOneWidget);
    final cheese = tester.getTopLeft(find.text('Cheese')).dy;
    final milk = tester.getTopLeft(find.text('Milk')).dy;
    final yogurt = tester.getTopLeft(find.text('Yogurt')).dy;
    expect(cheese < milk && milk < yogurt, isTrue);

    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('Soon'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(find.text('2 days ago · 4.50 USD'), findsOneWidget);
    expect(find.text('in 3 days · 1.25 USD'), findsOneWidget);
  });

  testWidgets('saving an empty form shows an error next to each field',
      (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('saveButton')));
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Choose an expiry date'), findsOneWidget);
    expect(find.text('Price is required'), findsOneWidget);
    // Still on the add screen: nothing was saved.
    expect(find.text('Add item'), findsWidgets);
  });

  testWidgets('barcode look up fills the name', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('barcodeField')), '3017624010701');
    await tester.tap(find.byKey(const Key('lookupButton')));
    await tester.pumpAndSettle();

    final name = tester.widget<TextFormField>(find.byKey(const Key('nameField')));
    expect(name.controller!.text, 'Nutella');
  });

  testWidgets('delete asks first: Cancel keeps, Delete removes',
      (tester) async {
    await startApp(tester, items: [saved('1', 'Milk', 3, 1)]);

    await tester.tap(find.text('Milk'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('deleteButton')));
    await tester.pumpAndSettle();
    expect(find.text('Delete Milk?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Milk?'), findsNothing);
    expect(find.text('Item details'), findsOneWidget);

    await tester.tap(find.byKey(const Key('deleteButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.text('Delete')));
    await tester.pumpAndSettle();

    expect(find.text('PocketPantry (0)'), findsOneWidget);
    expect(find.text('Your pantry is empty'), findsOneWidget);

    // The deletion was saved on the "phone".
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(PantryRepository.storageKey), '[]');
  });
}
