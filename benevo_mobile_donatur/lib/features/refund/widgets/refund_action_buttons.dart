import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

/// Two action buttons at the bottom of the refund detail screen:
///  1. Filled purple  → "Lihat Celengan"
///  2. Outline purple → "Kembali ke Beranda"
class RefundActionButtons extends StatelessWidget {
  final VoidCallback? onLihatCelengan;
  final VoidCallback? onKembaliKeBeranda;

  const RefundActionButtons({
    super.key,
    this.onLihatCelengan,
    this.onKembaliKeBeranda,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // --- Primary: filled purple ---
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: onLihatCelengan,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Lihat Celengan',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // --- Secondary: outline purple ---
        SizedBox(
          height: 50,
          child: OutlinedButton(
            onPressed: onKembaliKeBeranda,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Kembali ke Beranda',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
