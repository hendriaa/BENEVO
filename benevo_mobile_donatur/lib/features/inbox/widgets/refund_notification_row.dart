import 'package:flutter/material.dart';
import '../../celengan/screens/celengan_benevo_screen.dart';
import '../../refund/screens/refund_detail_screen.dart';

/// Shared notification row for stopped-campaign refund entries shown in
/// Semua, Riwayat, and Kabar tabs.
class RefundNotificationRow extends StatelessWidget {
  final bool showKampanyeDihentikanBadge;
  final bool showDetailButton;
  final String subtitle;
  final String campaignName;
  final String donationAmount;
  final String refundAmount;
  final bool isRead;
  final VoidCallback? onTap;

  const RefundNotificationRow({
    super.key,
    this.showKampanyeDihentikanBadge = true,
    this.showDetailButton = true,
    this.subtitle = 'Rabu, 28 Oktober 2026 • Refund 100% dari kampanye',
    this.campaignName = 'Darurat Karhutla Kalimantan',
    this.donationAmount = 'Rp 100.000',
    this.refundAmount = '+ Rp 100.000',
    this.isRead = true,
    this.onTap,
  });

  void _openRefundDetail(BuildContext context) {
    onTap?.call();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RefundDetailScreen(
          campaignName: campaignName,
          donationAmount: donationAmount,
          refundAmount: refundAmount,
        ),
      ),
    );
  }

  void _openCelengan(BuildContext context) {
    onTap?.call();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CelenganBenevoScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _openRefundDetail(context),
      child: Container(
        color: isRead ? Colors.transparent : const Color(0xFFFAF7FF),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (!isRead) ...[
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF53388A),
                    ),
                  ),
                ],
                Expanded(
                  child: Text(
                    campaignName,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F1A28),
                    ),
                  ),
                ),
                if (showKampanyeDihentikanBadge) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDECEC),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      'Kampanye dihentikan',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFD32F2F),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF867E96),
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 10),
            if (showDetailButton)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        refundAmount,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF26183F),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 24,
                        child: ElevatedButton(
                          onPressed: () => _openRefundDetail(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF53388A),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Detail',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.open_in_new_rounded, size: 11),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => _openCelengan(context),
                    child: const Row(
                      children: [
                        _SmallRpCoinBadge(),
                        SizedBox(width: 5),
                        Text(
                          'Masuk ke Celengan',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF7A6F8B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Refund Donasi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF53388A),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _openCelengan(context),
                    child: Row(
                      children: [
                        const _SmallRpCoinBadge(),
                        const SizedBox(width: 5),
                        Text(
                          refundAmount,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF26183F),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _SmallRpCoinBadge extends StatelessWidget {
  const _SmallRpCoinBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 17,
      height: 17,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFF6C744),
      ),
      child: const Center(
        child: Text(
          'Rp',
          style: TextStyle(
            fontSize: 6.5,
            fontWeight: FontWeight.w900,
            color: Color(0xFF8B6914),
          ),
        ),
      ),
    );
  }
}
