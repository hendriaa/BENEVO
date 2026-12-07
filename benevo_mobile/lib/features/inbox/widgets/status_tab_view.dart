import 'package:flutter/material.dart';
import '../models/notification_item_model.dart';
import '../screens/transaction_success_screen.dart';
import '../screens/transaction_failed_screen.dart';
import '../../donation/screens/payment_screen.dart';
import '../../refund/screens/refund_detail_screen.dart';
import 'inbox_state_views.dart';

enum DonationStatusType {
  success,
  pending,
  failed,
  refund,
}

class DonationStatusItem {
  final int? notificationId;
  final String statusText;
  final DonationStatusType type;
  final String totalDonation;
  final int initialAmount;
  final String method;
  final String recipient;
  final String actionLabel;
  final String transactionId;
  final String campaignCategory;
  final String campaignImage;
  final String totalCollected;
  final String transactionTime;
  final String donorName;
  final String failureReason;
  final bool isRead;

  const DonationStatusItem({
    this.notificationId,
    required this.statusText,
    required this.type,
    required this.totalDonation,
    this.initialAmount = 100000,
    required this.method,
    required this.recipient,
    required this.actionLabel,
    required this.transactionId,
    required this.campaignCategory,
    required this.campaignImage,
    this.totalCollected = 'Rp467.325.098',
    this.transactionTime = '27/09/2026, 14:32 WIB',
    this.donorName = 'Donatur Benevo',
    this.failureReason = 'Transaksi Dibatalkan Oleh Sistem Bank',
    this.isRead = true,
  });

  factory DonationStatusItem.fromNotification(NotificationItemModel n) {
    final DonationStatusType type;
    final String statusText;
    final String actionLabel;

    final rawStatus = (n.status ?? '').toLowerCase();
    if (rawStatus == 'refunded' || n.notificationType == 'payment_refunded') {
      type = DonationStatusType.refund;
      statusText = n.statusLabel.isNotEmpty ? n.statusLabel : 'Refund Donasi Berhasil';
      actionLabel = 'Detail Refund';
    } else if (rawStatus == 'pending' || n.notificationType == 'payment_pending') {
      type = DonationStatusType.pending;
      statusText = n.statusLabel.isNotEmpty ? n.statusLabel : 'Menunggu Pembayaran';
      actionLabel = 'Halaman Pembayaran';
    } else if (rawStatus == 'failed' ||
        rawStatus == 'expired' ||
        rawStatus == 'cancelled' ||
        n.notificationType == 'payment_failed' ||
        n.notificationType == 'payment_expired' ||
        n.notificationType == 'payment_cancelled') {
      type = DonationStatusType.failed;
      statusText = n.statusLabel.isNotEmpty ? n.statusLabel : 'Transaksi Donasi Gagal';
      actionLabel = 'Ulang Transaksi';
    } else {
      type = DonationStatusType.success;
      statusText = n.statusLabel.isNotEmpty ? n.statusLabel : 'Donasi Berhasil disalurkan!';
      actionLabel = 'Rincian Transaksi';
    }

    return DonationStatusItem(
      notificationId: n.notificationId,
      statusText: statusText,
      type: type,
      totalDonation: (n.nominalFormatted ?? 'Rp 0').replaceFirst('+ ', ''),
      initialAmount: (n.nominal ?? 100000).round(),
      method: n.paymentMethod ?? 'QRIS',
      recipient: n.campaignTitle.isNotEmpty ? n.campaignTitle : n.title,
      actionLabel: actionLabel,
      transactionId: n.transactionCode,
      campaignCategory: n.campaignCategory,
      campaignImage: n.campaignImage,
      totalCollected: n.collectedAmountFormatted,
      transactionTime: n.tanggalFormatted,
      donorName: n.donorName,
      failureReason: n.failureReason,
      isRead: n.isRead,
    );
  }
}

class StatusTabView extends StatelessWidget {
  final List<NotificationItemModel>? apiItems;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMorePages;
  final String? errorMessage;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onRetry;
  final VoidCallback? onLoadMore;
  final ValueChanged<int>? onMarkAsRead;
  final bool useLegacyFixture;

  const StatusTabView({
    super.key,
    this.apiItems,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMorePages = false,
    this.errorMessage,
    this.onRefresh,
    this.onRetry,
    this.onLoadMore,
    this.onMarkAsRead,
    this.useLegacyFixture = false,
  });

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
    if (useLegacyFixture && apiItems == null) {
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

    final liveList = apiItems ?? const <NotificationItemModel>[];

    return InboxTabStateWrapper(
      isLoading: isLoading,
      isLoadingMore: isLoadingMore,
      hasMorePages: hasMorePages,
      errorMessage: errorMessage,
      isEmpty: liveList.isEmpty,
      emptyMessage: 'Belum ada status transaksi donasi.',
      onRetry: onRetry,
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: liveList.length + (hasMorePages || isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(
          height: 1,
          thickness: 1,
          color: Color(0xFFE8E4F0),
        ),
        itemBuilder: (context, index) {
          if (index >= liveList.length) {
            return InboxLoadMoreFooter(
              isLoadingMore: isLoadingMore,
              hasMorePages: hasMorePages,
              onLoadMore: onLoadMore,
            );
          }

          final notification = liveList[index];
          return StatusItemRow(
            item: DonationStatusItem.fromNotification(notification),
            onActionTap: () => onMarkAsRead?.call(notification.notificationId),
          );
        },
      ),
    );
  }
}

class StatusItemRow extends StatelessWidget {
  final DonationStatusItem item;
  final VoidCallback? onActionTap;

  const StatusItemRow({
    super.key,
    required this.item,
    this.onActionTap,
  });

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

    return Container(
      color: item.isRead ? Colors.transparent : const Color(0xFFFAF7FF),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (!item.isRead) ...[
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
    onActionTap?.call();

    if (item.type == DonationStatusType.success) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => TransactionSuccessScreen(
            transactionId: item.transactionId,
            campaignTitle: item.recipient,
            campaignCategory: item.campaignCategory,
            campaignImage: item.campaignImage,
            totalCollected: item.totalCollected,
            transactionTime: item.transactionTime,
            paymentMethod: item.method,
            donorName: item.donorName,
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
            totalCollected: item.totalCollected,
            paymentMethod: item.method,
            donorName: item.donorName,
            donationAmount: item.totalDonation,
            failureReason: item.failureReason,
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
          builder: (context) => PaymentScreen(
            campaignTitle: item.recipient,
            initialAmount: item.initialAmount,
          ),
        ),
      );
    }
  }
}
