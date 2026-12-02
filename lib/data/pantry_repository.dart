import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pantry_item.dart';

/// Keeps the list of items in memory and saves it on the phone with
/// shared_preferences (as one JSON string), so the items are still there
/// after the app is closed and opened again.
class PantryRepository {
  static const String storageKey = 'pantry_items';

  final List<PantryItem> _items = [];

  List<PantryItem> get items => List.unmodifiable(_items);

  PantryItem? findById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Reads the saved items. Called once when the app starts.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    _items.clear();
    if (raw == null) return;
    final list = jsonDecode(raw) as List<dynamic>;
    _items.addAll(
        list.map((e) => PantryItem.fromJson(e as Map<String, dynamic>)));
  }

  Future<void> add(PantryItem item) async {
    _items.add(item);
    await _save();
  }

  Future<void> update(PantryItem item) async {
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index == -1) return;
    _items[index] = item;
    await _save();
  }

  Future<void> delete(String id) async {
    _items.removeWhere((e) => e.id == id);
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(_items.map((e) => e.toJson()).toList());
    await prefs.setString(storageKey, json);
  }
}
