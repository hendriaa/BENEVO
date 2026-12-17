import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../models/celengan_history_item_model.dart';
import 'celengan_history_item.dart';

/// Section displaying the "Riwayat Celengan" header and all history rows
/// separated by thin dividers.
class CelenganHistoryList extends StatelessWidget {
  final List<CelenganHistoryItemModel> items;

  const CelenganHistoryList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header ─────────────────────────────────────────────────
        const Text(
          'Riwayat Celengan',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),

        // ── History rows ───────────────────────────────────────────────────
        ...List.generate(items.length, (index) {
          return Column(
            children: [
              CelenganHistoryItem(item: items[index]),
              if (index < items.length - 1)
                const Divider(
                  height: 1,
                  thickness: 0.8,
                  color: Color(0xFFE0D8F0),
                ),
            ],
          );
        }),
      ],
    );
  }
}
