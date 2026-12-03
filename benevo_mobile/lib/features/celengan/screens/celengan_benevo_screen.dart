import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/donation_service.dart';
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
///  • History of incoming refunds / debit usage
///  • "Kembali ke Beranda" button
class CelenganBenevoScreen extends StatefulWidget {
  /// Optional initial balance override (formatted string).
  final String balance;

  const CelenganBenevoScreen({
    super.key,
    this.balance = 'Rp 125.000',
  });

  @override
  State<CelenganBenevoScreen> createState() => _CelenganBenevoScreenState();
}

class _CelenganBenevoScreenState extends State<CelenganBenevoScreen> {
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

  late String _balanceText;
  late List<CelenganHistoryItemModel> _historyItems;

  @override
  void initState() {
    super.initState();
    _balanceText = widget.balance;
    _historyItems = _dummyHistory;
    if (AuthService.instance.isLoggedIn) {
      _loadCelenganFromApi();
    }
  }

  String _formatNumber(int amount) {
    return amount.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  Future<void> _loadCelenganFromApi() async {
    try {
      final summary = await DonationService.instance.getCelengan();
      if (!mounted) return;
      setState(() {
        _balanceText = 'Rp ${_formatNumber(summary.balance)}';
        _historyItems = summary.transactions.map((tx) {
          final isDebit = tx.type.toLowerCase() == 'debit';
          return CelenganHistoryItemModel(
            title: isDebit ? 'Penggunaan Saldo Celengan' : 'Dana Masuk Celengan',
            campaignName: tx.description ?? (tx.donationId != null ? 'Donasi #${tx.donationId}' : 'Celengan Benevo'),
            date: tx.createdAt ?? '-',
            amount: '${isDebit ? '-' : '+'} Rp ${_formatNumber(tx.amount)}',
          );
        }).toList();
      });
    } catch (_) {
      // Fallback ke data awal jika offline/test
    }
  }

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
                      balance: _balanceText,
                      onDonasi: () {
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 18),

                    // Usage note
                    const CelenganUsageNote(),
                    const SizedBox(height: 24),

                    // History section
                    CelenganHistoryList(items: _historyItems),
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
