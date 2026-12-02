import 'package:flutter/material.dart';

import '../logic/rules.dart';
import '../models/pantry_item.dart';
import '../services/barcode_service.dart';

/// Add / Edit form. Returns the new or changed item with Navigator.pop,
/// or nothing if the user goes back.
class EditScreen extends StatefulWidget {
  const EditScreen({super.key, this.existing, required this.barcodeService});

  /// null → adding a new item; otherwise → editing this item.
  final PantryItem? existing;
  final BarcodeService barcodeService;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _barcode;
  late final TextEditingController _price;
  DateTime? _expiry;

  bool _submitted = false; // after the first Save, re-check while typing
  bool _lookingUp = false;
  String? _lookupError;
  String? _lookupInfo;

  bool get _adding => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _name = TextEditingController(text: item?.name ?? '');
    _barcode = TextEditingController(text: item?.barcode ?? '');
    _price = TextEditingController(
        text: item == null ? '' : item.price.toStringAsFixed(2));
    _expiry = item?.expiry;
  }

  @override
  void dispose() {
    _name.dispose();
    _barcode.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final today = dateOnly(DateTime.now());
    // When adding, past days cannot be chosen in the picker.
    final first = _adding ? today : DateTime(2000);
    var initial = _expiry ?? today;
    if (initial.isBefore(first)) initial = first;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime(today.year + 10),
    );
    if (picked == null) return;
    setState(() => _expiry = picked);
    field.didChange(picked);
  }

  Future<void> _lookUp() async {
    final code = _barcode.text.trim();
    if (code.isEmpty) {
      setState(() => _lookupError = 'Enter a barcode first');
      return;
    }
    if (!RegExp(r'^\d+$').hasMatch(code)) {
      setState(() => _lookupError = 'A barcode contains digits only');
      return;
    }

    setState(() {
      _lookingUp = true; // shows the progress indicator, disables button
      _lookupError = null;
      _lookupInfo = null;
    });

    final result = await widget.barcodeService.lookup(code);
    if (!mounted) return;

    setState(() {
      _lookingUp = false;
      switch (result) {
        case Found(:final name):
          // Keep the name within the 40-character limit.
          _name.text = name.length > maxNameLength
              ? name.substring(0, maxNameLength)
              : name;
          _lookupInfo = 'Found: $name';
        case NotFound():
          _lookupError = 'Product not found';
        case NoConnection():
          _lookupError = 'No connection, try again';
      }
    });
  }

  void _save() {
    setState(() => _submitted = true);
    // validate() shows the message of every invalid field.
    if (!_formKey.currentState!.validate()) return;

    final item = PantryItem(
      id: widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      expiry: dateOnly(_expiry!),
      price: parsePrice(_price.text),
      barcode: _barcode.text.trim(),
    );
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_adding ? 'Add item' : 'Edit item')),
      body: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ---- Barcode + Look up ----
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('barcodeField'),
                    controller: _barcode,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Barcode (optional)',
                      border: const OutlineInputBorder(),
                      errorText: _lookupError,
                      helperText: _lookupInfo,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    key: const Key('lookupButton'),
                    onPressed: _lookingUp ? null : _lookUp,
                    child: _lookingUp
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Look up'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ---- Name ----
            TextFormField(
              key: const Key('nameField'),
              controller: _name,
              maxLength: maxNameLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Name *',
                border: OutlineInputBorder(),
              ),
              validator: validateName,
            ),
            const SizedBox(height: 8),

            // ---- Expiry date (date picker) ----
            FormField<DateTime>(
              initialValue: _expiry,
              validator: (value) =>
                  validateExpiry(value, DateTime.now(), adding: _adding),
              builder: (field) => InkWell(
                key: const Key('expiryField'),
                onTap: () => _pickDate(field),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Expiry date *',
                    border: const OutlineInputBorder(),
                    suffixIcon: const Icon(Icons.calendar_today),
                    errorText: field.errorText,
                  ),
                  child: Text(
                      _expiry == null ? 'Choose a date' : formatDate(_expiry!)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---- Price (my extra field, Rule C) ----
            TextFormField(
              key: const Key('priceField'),
              controller: _price,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Price *',
                suffixText: currency,
                hintText: '3.50',
                border: OutlineInputBorder(),
              ),
              validator: validatePrice,
            ),
            const SizedBox(height: 24),

            FilledButton.icon(
              key: const Key('saveButton'),
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
