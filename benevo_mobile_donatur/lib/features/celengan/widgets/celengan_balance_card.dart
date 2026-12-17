import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

/// Purple gradient balance card displayed at the top of the Celengan screen.
/// Shows the current balance, a subtitle, and a "Donasi Sekarang" button.
class CelenganBalanceCard extends StatelessWidget {
  final String balance;
  final String subtitle;
  final VoidCallback? onDonasi;

  const CelenganBalanceCard({
    super.key,
    this.balance = 'Rp 125.000',
    this.subtitle = 'Berasal dari refund kampanye yang dihentikan',
    this.onDonasi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF7B4FB5),
            Color(0xFF53388A),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF53388A).withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── "Saldo Celengan" label ─────────────────────────────────────
          const Text(
            'Saldo Celengan',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),

          // ── Coin icon + balance ────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // small coin badge
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF5C842),
                ),
                child: const Center(
                  child: Text(
                    'Rp',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF8B6914),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                balance,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // ── Subtitle ───────────────────────────────────────────────────
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 18),

          // ── Donasi Sekarang button ─────────────────────────────────────
          SizedBox(
            height: 42,
            child: OutlinedButton(
              onPressed: onDonasi,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              child: const Text(
                'Donasi Sekarang',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
