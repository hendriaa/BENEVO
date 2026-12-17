import 'package:flutter/material.dart';

/// Large golden coin badge displaying "Rp" text, used in the refund detail page.
class RefundCoinBadge extends StatelessWidget {
  const RefundCoinBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFF5C842),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF5C842).withValues(alpha: 0.35),
            blurRadius: 18,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'Rp',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: Color(0xFF8B6914),
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
