import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/refund_coin_badge.dart';
import '../widgets/refund_notice_banner.dart';
import '../widgets/refund_summary_table.dart';
import '../widgets/refund_info_note.dart';
import '../widgets/refund_action_buttons.dart';
import '../../celengan/screens/celengan_benevo_screen.dart';
import '../../home/screens/dashboard_screen.dart';

/// Screen that shows the detail of a successful donation refund.
/// Displayed when a campaign is stopped and the user's donation is returned
/// to their Celengan (savings piggy bank).
class RefundDetailScreen extends StatelessWidget {
  /// The name of the stopped campaign.
  final String campaignName;

  /// The original donation amount (formatted string), e.g. "Rp 100.000".
  final String donationAmount;

  /// The amount returned to celengan (formatted string), e.g. "+ Rp 100.000".
  final String refundAmount;

  const RefundDetailScreen({
    super.key,
    this.campaignName = 'Darurat Karhutla Kalimantan',
    this.donationAmount = 'Rp 100.000',
    this.refundAmount = '+ Rp 100.000',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const AppTopBar(title: 'Detail Refund Donasi'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Coin badge ──────────────────────────────────────────────
              const RefundCoinBadge(),
              const SizedBox(height: 20),

              // ── Success title ────────────────────────────────────────────
              const Text(
                'Refund Donasi anda berhasil!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 20),

              // ── Warning banner ───────────────────────────────────────────
              RefundNoticeBanner(campaignName: campaignName),
              const SizedBox(height: 28),

              // ── Summary table ────────────────────────────────────────────
              RefundSummaryTable(
                campaignName: campaignName,
                donationAmount: donationAmount,
                refundAmount: refundAmount,
              ),
              const SizedBox(height: 20),

              // ── Info note ────────────────────────────────────────────────
              const RefundInfoNote(),
              const SizedBox(height: 40),

              // ── Action buttons ───────────────────────────────────────────
              RefundActionButtons(
                onLihatCelengan: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CelenganBenevoScreen(),
                    ),
                  );
                },
                onKembaliKeBeranda: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const DashboardScreen(),
                    ),
                    (route) => false,
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
