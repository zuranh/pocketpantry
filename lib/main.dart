import 'package:flutter/material.dart';

import 'data/pantry_repository.dart';
import 'screens/list_screen.dart';
import 'services/barcode_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(PocketPantryApp(
    repository: PantryRepository(),
    barcodeService: BarcodeService(),
  ));
}

class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({
    super.key,
    required this.repository,
    required this.barcodeService,
  });

  final PantryRepository repository;
  final BarcodeService barcodeService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPantry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: ListScreen(
        repository: repository,
        barcodeService: barcodeService,
      ),
    );
  }
}
