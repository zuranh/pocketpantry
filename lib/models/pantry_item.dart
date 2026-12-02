/// One food item in the pantry.
///
/// [price] is my extra field (Rule C: digit sum 27, 27 % 3 = 0 → Price).
class PantryItem {
  const PantryItem({
    required this.id,
    required this.name,
    required this.expiry,
    required this.price,
    this.barcode = '',
  });

  /// Unique id, used to find the item when editing or deleting.
  final String id;
  final String name;

  /// Expiry date. Only the year, month and day are used.
  final DateTime expiry;

  /// Price in USD, always >= 0.
  final double price;

  /// Optional barcode ('' when there is none).
  final String barcode;

  /// Converts the item to a map so it can be saved as JSON.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiry': DateTime(expiry.year, expiry.month, expiry.day)
            .toIso8601String(),
        'price': price,
        'barcode': barcode,
      };

  /// Builds an item back from a saved JSON map.
  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        expiry: DateTime.parse(json['expiry'] as String),
        price: (json['price'] as num).toDouble(),
        barcode: (json['barcode'] as String?) ?? '',
      );
}
