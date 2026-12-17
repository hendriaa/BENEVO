import 'package:flutter/material.dart';
import '../models/notification_item_model.dart';
import '../screens/transaction_success_screen.dart';
import 'inbox_state_views.dart';
import 'refund_notification_row.dart';

class DonationHistoryItem {
  final int? notificationId;
  final String title;
  final String date;
  final String transactionTime;
  final String paymentMethod;
  final String amount;
  final String category;
  final String imagePath;
  final String transactionId;
  final String totalCollected;
  final String donorName;
  final bool isRead;
  final bool isRefund;

  const DonationHistoryItem({
    this.notificationId,
    required this.title,
    required this.date,
    this.transactionTime = '',
    required this.paymentMethod,
    required this.amount,
    this.category = 'Bencana Alam',
    this.imagePath = 'assets/images/campaigns/s2_ntt.png',
    this.transactionId = '#INV-20260927-334458',
    this.totalCollected = 'Rp467.325.098',
    this.donorName = 'Donatur Benevo',
    this.isRead = true,
    this.isRefund = false,
  });

  factory DonationHistoryItem.fromNotification(NotificationItemModel n) {
    final isRefund = n.notificationType == 'donation_refund' ||
        n.notificationType == 'payment_refunded' ||
        n.status == 'refunded';
    final displayDate =
        n.tanggalRingkas.isNotEmpty ? n.tanggalRingkas : n.tanggalFormatted;

    return DonationHistoryItem(
      notificationId: n.notificationId,
      title: n.campaignTitle.isNotEmpty ? n.campaignTitle : n.title,
      date: displayDate,
      transactionTime: n.tanggalFormatted.isNotEmpty ? n.tanggalFormatted : displayDate,
      paymentMethod: n.paymentMethod ?? (isRefund ? 'Celengan Benevo' : 'QRIS'),
      amount: n.nominalFormatted ?? 'Rp 0',
      category: n.campaignCategory,
      imagePath: n.campaignImage,
      transactionId: n.transactionCode,
      totalCollected: n.collectedAmountFormatted,
      donorName: n.donorName,
      isRead: n.isRead,
      isRefund: isRefund,
    );
  }
}

class RiwayatTabView extends StatelessWidget {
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

  const RiwayatTabView({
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

  static const List<DonationHistoryItem> items = [
    DonationHistoryItem(
      title: 'Bantuan Bencana NTT : Sandang, Pangan, Papan',
      date: 'Minggu, 27 September 2026',
      paymentMethod: 'QRIS',
      amount: 'Rp 50.000',
      category: 'Bencana Alam',
      imagePath: 'assets/images/campaigns/s2_ntt.png',
      transactionId: '#INV-20260927-334458',
    ),
    DonationHistoryItem(
      title: 'Celengan Siaga Bencana Indonesia',
      date: 'Rabu, 20 September 2026',
      paymentMethod: 'BCA Transfer',
      amount: 'Rp 150.000',
      category: 'Bencana Alam',
      imagePath: 'assets/images/campaigns/s2_banjir.png',
      transactionId: '#INV-20260920-554433',
    ),
    DonationHistoryItem(
      title: 'Dukung Petani Perempuan Indonesia',
      date: 'Rabu, 20 September 2026',
      paymentMethod: 'Gopay',
      amount: 'Rp 67.000',
      category: 'Sosial & Budaya',
      imagePath: 'assets/images/campaigns/s5_petani.png',
      transactionId: '#INV-20260920-887766',
    ),
    DonationHistoryItem(
      title: 'Bantuan Medis Korban Gempa NTT',
      date: 'Sabtu, 19 September 2026',
      paymentMethod: 'BRI Virtual Account',
      amount: 'Rp 500.000',
      category: 'Medis & Kesehatan',
      imagePath: 'assets/images/campaigns/s2_anak_ntt.png',
      transactionId: '#INV-20260919-990011',
    ),
    DonationHistoryItem(
      title: 'Bangun Jalan Aspal Kampung Durian Runtuh',
      date: 'Senin, 14 September 2026',
      paymentMethod: 'DANA',
      amount: 'Rp 25.000',
      category: 'Infrastruktur',
      imagePath: 'assets/images/campaigns/c1_jalan.png',
      transactionId: '#INV-20260914-443322',
    ),
    DonationHistoryItem(
      title: 'Genggaman Tangan, untuk Operasi Pejuang Kanker',
      date: 'Selasa, 15 September 2026',
      paymentMethod: 'BCA Virtual Account',
      amount: 'Rp 170.000',
      category: 'Medis & Kesehatan',
      imagePath: 'assets/images/campaigns/c1_kanker.png',
      transactionId: '#INV-20260915-776655',
    ),
    DonationHistoryItem(
      title: 'Tanam 250.00 Pohon mu di Sumatra',
      date: 'Jumat, 18 September 2026',
      paymentMethod: 'BCA Virtual Account',
      amount: 'Rp 90.000',
      category: 'Lingkungan',
      imagePath: 'assets/images/campaigns/c2_pohon.png',
      transactionId: '#INV-20260918-123456',
    ),
    DonationHistoryItem(
      title: 'Patungan Untuk Hutan',
      date: 'Kamis, 21 September 2026',
      paymentMethod: 'Mandiri Transfer',
      amount: 'Rp 100.000',
      category: 'Lingkungan',
      imagePath: 'assets/images/campaigns/s2_karhutla.png',
      transactionId: '#INV-20260921-112233',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (useLegacyFixture && apiItems == null) {
      final totalCount = items.length + 1;
      return ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: totalCount,
        separatorBuilder: (_, _) => const Divider(
          height: 1,
          thickness: 1,
          color: Color(0xFFE8E4F0),
        ),
        itemBuilder: (context, index) {
          if (index == 0) {
            return const RefundNotificationRow(
              showKampanyeDihentikanBadge: false,
              showDetailButton: false,
              subtitle: 'Rabu, 28 Oktober 2026 • Celengan Benevo',
            );
          }
          return RiwayatItemRow(item: items[index - 1]);
        },
      );
    }

    final liveList = apiItems ?? const <NotificationItemModel>[];

    return InboxTabStateWrapper(
      isLoading: isLoading,
      isLoadingMore: isLoadingMore,
      hasMorePages: hasMorePages,
      errorMessage: errorMessage,
      isEmpty: liveList.isEmpty,
      emptyMessage: 'Belum ada riwayat donasi pada akun Anda.',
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
          final mapped = DonationHistoryItem.fromNotification(notification);
          if (mapped.isRefund) {
            return RefundNotificationRow(
              showKampanyeDihentikanBadge: false,
              showDetailButton: false,
              campaignName: mapped.title,
              subtitle: '${mapped.date} • ${mapped.paymentMethod}',
              donationAmount: mapped.amount.replaceFirst('+ ', ''),
              refundAmount: mapped.amount.startsWith('+') ? mapped.amount : '+ ${mapped.amount}',
              isRead: mapped.isRead,
              onTap: () => onMarkAsRead?.call(notification.notificationId),
            );
          }

          return RiwayatItemRow(
            item: mapped,
            onTap: () => onMarkAsRead?.call(notification.notificationId),
          );
        },
      ),
    );
  }
}

class RiwayatItemRow extends StatelessWidget {
  final DonationHistoryItem item;
  final VoidCallback? onTap;

  const RiwayatItemRow({
    super.key,
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTime = item.transactionTime.isNotEmpty
        ? item.transactionTime
        : '${item.date}, 14:32 WIB';

    return InkWell(
      onTap: () {
        onTap?.call();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => TransactionSuccessScreen(
              transactionId: item.transactionId,
              campaignTitle: item.title,
              campaignCategory: item.category,
              campaignImage: item.imagePath,
              totalCollected: item.totalCollected,
              transactionTime: effectiveTime,
              paymentMethod: item.paymentMethod,
              donorName: item.donorName,
              donationAmount: item.amount,
            ),
          ),
        );
      },
      child: Container(
        color: item.isRead ? Colors.transparent : const Color(0xFFFAF7FF),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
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
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F1A28),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${item.date} • ${item.paymentMethod}',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF867E96),
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Nominal Donasi',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF53388A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  item.amount,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF26183F),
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
