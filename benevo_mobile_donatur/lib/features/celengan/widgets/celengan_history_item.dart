import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../models/celengan_history_item_model.dart';

/// A single row in the Celengan history list.
/// Shows title (bold purple), campaign name (light purple),
/// date (grey), and amount (green) with a small coin icon.
class CelenganHistoryItem extends StatelessWidget {
  final CelenganHistoryItemModel item;

  const CelenganHistoryItem({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Left: text info ──────────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.campaignName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.primaryLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.date,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFFA8A3B8),
                  ),
                ),
              ],
            ),
          ),

          // ── Right: coin icon + amount ────────────────────────────────────
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // small coin
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF5C842),
                ),
                child: const Center(
                  child: Text(
                    'Rp',
                    style: TextStyle(
                      fontSize: 7,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF8B6914),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                item.amount,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E9E4A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
