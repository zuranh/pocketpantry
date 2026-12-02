import 'package:flutter/material.dart';

import '../logic/rules.dart';

/// Colored label: Expired in red, Soon in orange, OK in green.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final ItemStatus status;

  static Color colorFor(ItemStatus status) => switch (status) {
        ItemStatus.expired => Colors.red.shade700,
        ItemStatus.soon => Colors.orange.shade800,
        ItemStatus.ok => Colors.green.shade700,
      };

  @override
  Widget build(BuildContext context) {
    final color = colorFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        statusLabel(status),
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}
