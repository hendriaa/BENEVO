import 'package:flutter/material.dart';
import '../../refund/widgets/app_top_bar.dart';
import '../models/celengan_history_item_model.dart';
import '../widgets/celengan_balance_card.dart';
import '../widgets/celengan_usage_note.dart';
import '../widgets/celengan_history_list.dart';
import '../widgets/celengan_bottom_button.dart';
import '../../home/screens/dashboard_screen.dart';

/// Screen displaying the user's Celengan Benevo (savings piggy-bank):
///  • Balance card with gradient background
///  • Usage note
///  • History of incoming refunds
///  • "Kembali ke Beranda" button
class CelenganBenevoScreen extends StatelessWidget {
  /// Current celengan balance (formatted string).
  final String balance;

  /// Dummy history data — replace with real data source later.
  static const List<CelenganHistoryItemModel> _dummyHistory = [
    CelenganHistoryItemModel(
      title: 'Refund Kampanye dihentikan',
      campaignName: 'Darurat Karhutla Kalimantan',
      date: '28 Oktober 2026',
      amount: '+ Rp 100.000',
    ),
    CelenganHistoryItemModel(
      title: 'Refund Kampanye dihentikan',
      campaignName: 'Bantuan Pendidikan Anak Pelosok',
      date: '24 September 2026',
      amount: '+ Rp 25.000',
    ),
  ];

  const CelenganBenevoScreen({
    super.key,
    this.balance = 'Rp 125.000',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const AppTopBar(title: 'Celengan Benevo'),
      body: SafeArea(
        child: Column(
          children: [
            // ── Scrollable content ───────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Balance card
                    CelenganBalanceCard(
                      balance: balance,
                      onDonasi: () {
                        // TODO: navigate to donation catalog
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 18),

                    // Usage note
                    const CelenganUsageNote(),
                    const SizedBox(height: 24),

                    // History section
                    const CelenganHistoryList(items: _dummyHistory),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // ── Bottom button (always visible) ───────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: CelenganBottomButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const DashboardScreen(),
                    ),
                    (route) => false,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
