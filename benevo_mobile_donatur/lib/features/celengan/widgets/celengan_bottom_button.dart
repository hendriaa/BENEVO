import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

/// Outline "Kembali ke Beranda" button pinned at the bottom of CelenganBenevoScreen.
class CelenganBottomButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const CelenganBottomButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: onPressed,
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
    );
  }
}
