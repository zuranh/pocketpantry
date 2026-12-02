import 'package:flutter/material.dart';

import '../data/pantry_repository.dart';
import '../logic/rules.dart';
import '../models/pantry_item.dart';
import '../services/barcode_service.dart';
import '../widgets/status_chip.dart';
import 'detail_screen.dart';
import 'edit_screen.dart';

/// Main screen: the sorted list of items.
class ListScreen extends StatefulWidget {
  const ListScreen({
    super.key,
    required this.repository,
    required this.barcodeService,
  });

  final PantryRepository repository;
  final BarcodeService barcodeService;

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    // Read the saved items once when the screen opens.
    widget.repository.load().then((_) {
      if (mounted) setState(() => _loading = false);
    });
  }

  Future<void> _openAdd() async {
    final item = await Navigator.of(context).push<PantryItem>(
      MaterialPageRoute(
        builder: (_) => EditScreen(barcodeService: widget.barcodeService),
      ),
    );
    if (item == null) return; // the user went back without saving
    await widget.repository.add(item);
    if (mounted) setState(() {});
  }

  Future<void> _openDetail(PantryItem item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          itemId: item.id,
          repository: widget.repository,
          barcodeService: widget.barcodeService,
        ),
      ),
    );
    // The item may have been edited or deleted: rebuild the list.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final items = sortItems(widget.repository.items, today);

    return Scaffold(
      appBar: AppBar(title: Text('PocketPantry (${items.length})')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const Center(
                  child: Text('Your pantry is empty',
                      style: TextStyle(fontSize: 18)),
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final days = daysLeft(item.expiry, today);
                    return ListTile(
                      key: ValueKey(item.id),
                      title: Text(item.name),
                      subtitle: Text(
                          '${daysText(days)} · ${formatPrice(item.price)}'),
                      trailing: StatusChip(status: statusFor(days)),
                      onTap: () => _openDetail(item),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading ? null : _openAdd,
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }
}
