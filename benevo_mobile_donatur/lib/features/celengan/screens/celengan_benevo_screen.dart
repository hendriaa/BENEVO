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
    this.balance = 'Rp 0',
  });

  @override
  State<CelenganBenevoScreen> createState() => _CelenganBenevoScreenState();
}

class _CelenganBenevoScreenState extends State<CelenganBenevoScreen> {
  late String _balanceText;
  List<CelenganHistoryItemModel> _historyItems = const [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _balanceText = widget.balance;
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
    setState(() => _errorMessage = null);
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
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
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
                    if (_errorMessage != null)
                      Center(
                        child: Column(
                          children: [
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.redAccent),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: _loadCelenganFromApi,
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      )
                    else if (_historyItems.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Text('Belum ada riwayat Celengan.'),
                        ),
                      )
                    else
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
