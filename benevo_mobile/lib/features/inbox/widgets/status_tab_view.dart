import 'package:flutter/material.dart';
import '../screens/transaction_success_screen.dart';
import '../screens/transaction_failed_screen.dart';
import '../../donation/screens/payment_screen.dart';
import '../../refund/screens/refund_detail_screen.dart';

enum DonationStatusType {
  success,
  pending,
  failed,
  refund,
}

class DonationStatusItem {
  final String statusText;
  final DonationStatusType type;
  final String totalDonation;
  final String method;
  final String recipient;
  final String actionLabel;
  final String transactionId;
  final String campaignCategory;
  final String campaignImage;

  const DonationStatusItem({
    required this.statusText,
    required this.type,
    required this.totalDonation,
    required this.method,
    required this.recipient,
    required this.actionLabel,
    required this.transactionId,
    required this.campaignCategory,
    required this.campaignImage,
  });
}

class StatusTabView extends StatelessWidget {
  const StatusTabView({super.key});

  static const List<DonationStatusItem> items = [
    DonationStatusItem(
      statusText: 'Donasi Berhasil disalurkan!',
      type: DonationStatusType.success,
      totalDonation: 'Rp50.000',
      method: 'QRIS',
      recipient: 'Bantuan Bencana NTT : Sandang, Pangan, Papan',
      actionLabel: 'Rincian Transaksi',
      transactionId: '#BNV-20260921-334456',
      campaignCategory: 'Bencana Alam',
      campaignImage: 'assets/images/campaigns/s2_ntt.png',
    ),
    DonationStatusItem(
      statusText: 'Donasi Berhasil disalurkan!',
      type: DonationStatusType.success,
      totalDonation: 'Rp100.000',
      method: 'Mandiri Transfer',
      recipient: 'Patungan Untuk Hutan',
      actionLabel: 'Rincian Transaksi',
      transactionId: '#INV-20260921-112233',
      campaignCategory: 'Lingkungan',
      campaignImage: 'assets/images/campaigns/s2_karhutla.png',
    ),
    DonationStatusItem(
      statusText: 'Menunggu Pembayaran',
      type: DonationStatusType.pending,
      totalDonation: 'Rp100.000',
      method: 'Mandiri Transfer',
      recipient: 'Patungan Untuk Hutan',
      actionLabel: 'Halaman Pembayaran',
      transactionId: '#INV-20260921-998877-PENDING',
      campaignCategory: 'Lingkungan',
      campaignImage: 'assets/images/campaigns/s2_karhutla.png',
    ),
    DonationStatusItem(
      statusText: 'Transaksi Donasi Gagal',
      type: DonationStatusType.failed,
      totalDonation: 'Rp100.000',
      method: 'BCA Virtual Account',
      recipient: 'Patungan Untuk Hutan',
      actionLabel: 'Ulang Transaksi',
      transactionId: '#BNV-20260921-334456-EXPIRED',
      campaignCategory: 'Bencana Alam',
      campaignImage: 'assets/images/campaigns/s2_karhutla.png',
    ),
    DonationStatusItem(
      statusText: 'Refund Donasi Berhasil',
      type: DonationStatusType.refund,
      totalDonation: 'Rp 100.000',
      method: 'Celengan Benevo',
      recipient: 'Darurat Karhutla Kalimantan',
      actionLabel: 'Detail Refund',
      transactionId: '#BNV-20261028-REFUND1',
      campaignCategory: 'Bencana Alam',
      campaignImage: 'assets/images/campaigns/s2_karhutla.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFE8E4F0),
      ),
      itemBuilder: (context, index) => StatusItemRow(item: items[index]),
    );
  }
}

class StatusItemRow extends StatelessWidget {
  final DonationStatusItem item;

  const StatusItemRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final Color statusColor;
    final Color buttonColor;

    switch (item.type) {
      case DonationStatusType.success:
        statusColor = const Color(0xFF4CAF50);
        buttonColor = const Color(0xFF53388A);
        break;
      case DonationStatusType.pending:
        statusColor = const Color(0xFFEAB308);
        buttonColor = const Color(0xFF7B61B8);
        break;
      case DonationStatusType.failed:
        statusColor = const Color(0xFFEF4444);
        buttonColor = const Color(0xFF6B539F);
        break;
      case DonationStatusType.refund:
        statusColor = const Color(0xFF53388A);
        buttonColor = const Color(0xFF53388A);
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with status title followed by colored dot
          Row(
            children: [
              Text(
                item.statusText,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F1A28),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          _buildInfoRow('Total Donasi', item.totalDonation),
          const SizedBox(height: 4),
          _buildInfoRow('Metode Pembayaran', item.method),
          const SizedBox(height: 4),
          _buildInfoRow('Penerima Kampanye', item.recipient),
          const SizedBox(height: 6),

          if (item.type == DonationStatusType.failed)
            SizedBox(
              height: 27,
              child: ElevatedButton(
                onPressed: () => _handleAction(context, item),
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                child: Text(
                  item.actionLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 124,
                  child: Text(
                    'Rincian Transaksi',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF757185),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Text(
                  ': ',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF757185),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(
                  height: 26,
                  child: ElevatedButton(
                    onPressed: () => _handleAction(context, item),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    child: Text(
                      item.actionLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 124,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF757185),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Text(
          ': ',
          style: TextStyle(
            fontSize: 11.5,
            color: Color(0xFF757185),
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF26183F),
            ),
          ),
        ),
      ],
    );
  }

  void _handleAction(BuildContext context, DonationStatusItem item) {
    if (item.type == DonationStatusType.success) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => TransactionSuccessScreen(
            transactionId: item.transactionId,
            campaignTitle: item.recipient,
            campaignCategory: item.campaignCategory,
            campaignImage: item.campaignImage,
            totalCollected: 'Rp467.325.098',
            transactionTime: '27/09/2026, 14:32 WIB',
            paymentMethod: item.method,
            donorName: 'Hanzel Canary',
            donationAmount: item.totalDonation,
          ),
        ),
      );
    } else if (item.type == DonationStatusType.failed) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => TransactionFailedScreen(
            transactionId: item.transactionId,
            campaignTitle: item.recipient,
            campaignCategory: item.campaignCategory,
            campaignImage: item.campaignImage,
            totalCollected: 'Rp127.321.984',
            paymentMethod: item.method,
            donorName: 'Hanzel Canary',
            donationAmount: item.totalDonation,
            failureReason: 'Transaksi Dibatalkan Oleh Sistem Bank',
          ),
        ),
      );
    } else if (item.type == DonationStatusType.refund) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => RefundDetailScreen(
            campaignName: item.recipient,
            donationAmount: item.totalDonation,
            refundAmount: '+ ${item.totalDonation}',
          ),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const PaymentScreen(
            campaignTitle: 'Patungan Untuk Hutan',
            initialAmount: 100000,
          ),
        ),
      );
    }
  }
}
