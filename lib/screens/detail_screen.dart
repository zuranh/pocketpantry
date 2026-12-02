import 'package:flutter/material.dart';

import '../data/pantry_repository.dart';
import '../logic/rules.dart';
import '../models/pantry_item.dart';
import '../services/barcode_service.dart';
import '../widgets/status_chip.dart';
import 'edit_screen.dart';

/// Shows all the fields of one item, with Edit and Delete buttons.
class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.itemId,
    required this.repository,
    required this.barcodeService,
  });

  final String itemId;
  final PantryRepository repository;
  final BarcodeService barcodeService;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Future<void> _edit(PantryItem item) async {
    final changed = await Navigator.of(context).push<PantryItem>(
      MaterialPageRoute(
        builder: (_) => EditScreen(
          existing: item,
          barcodeService: widget.barcodeService,
        ),
      ),
    );
    if (changed == null) return;
    await widget.repository.update(changed);
    if (mounted) setState(() {}); // show the new values
  }

  Future<void> _delete(PantryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    // Only "Delete" removes the item; Cancel or tapping outside does not.
    if (confirmed != true) return;
    await widget.repository.delete(item.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.repository.findById(widget.itemId);
    if (item == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final days = daysLeft(item.expiry, DateTime.now());
    final status = statusFor(days);

    return Scaffold(
      appBar: AppBar(title: const Text('Item details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(item.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: StatusChip(status: status),
          ),
          const SizedBox(height: 8),
          _Field(label: 'Expiry date', value: formatDate(item.expiry)),
          _Field(label: 'Days left', value: daysText(days)),
          _Field(label: 'Price', value: formatPrice(item.price)),
          _Field(
            label: 'Barcode',
            value: item.barcode.isEmpty ? '—' : item.barcode,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: const Key('editButton'),
                  onPressed: () => _edit(item),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('deleteButton'),
                  onPressed: () => _delete(item),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: Theme.of(context).textTheme.labelLarge),
      subtitle: Text(value, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}
