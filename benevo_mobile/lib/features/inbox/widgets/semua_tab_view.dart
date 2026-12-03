import 'package:flutter/material.dart';
import '../models/notification_item_model.dart';
import 'inbox_state_views.dart';
import 'kabar_tab_view.dart';
import 'refund_notification_row.dart';
import 'riwayat_tab_view.dart';
import 'status_tab_view.dart';

class SemuaTabView extends StatelessWidget {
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

  const SemuaTabView({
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

  @override
  Widget build(BuildContext context) {
    if (useLegacyFixture && apiItems == null) {
      final rows = <Widget>[
        const RefundNotificationRow(),
        RiwayatItemRow(item: RiwayatTabView.items[0]),
        KabarItemRow(item: KabarTabView.items[0]),
        StatusItemRow(item: StatusTabView.items[1]),
      ];

      return ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: rows.length,
        separatorBuilder: (_, _) => const Divider(
          height: 1,
          thickness: 1,
          color: Color(0xFFE8E4F0),
        ),
        itemBuilder: (_, index) => rows[index],
      );
    }

    final liveList = apiItems ?? const <NotificationItemModel>[];

    return InboxTabStateWrapper(
      isLoading: isLoading,
      isLoadingMore: isLoadingMore,
      hasMorePages: hasMorePages,
      errorMessage: errorMessage,
      isEmpty: liveList.isEmpty,
      emptyMessage: 'Belum ada notifikasi pada akun Anda.',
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
        itemBuilder: (_, index) {
          if (index >= liveList.length) {
            return InboxLoadMoreFooter(
              isLoadingMore: isLoadingMore,
              hasMorePages: hasMorePages,
              onLoadMore: onLoadMore,
            );
          }

          final notification = liveList[index];
          return _buildRowForNotification(notification);
        },
      ),
    );
  }

  Widget _buildRowForNotification(NotificationItemModel n) {
    if (n.notificationType == 'campaign_stopped' ||
        n.notificationType == 'donation_refund') {
      final amountRaw = n.nominalFormatted ?? 'Rp 100.000';
      final refundFormatted = amountRaw.startsWith('+') ? amountRaw : '+ $amountRaw';
      return RefundNotificationRow(
        showKampanyeDihentikanBadge: n.notificationType == 'campaign_stopped',
        showDetailButton: n.notificationType == 'campaign_stopped',
        campaignName: n.campaignTitle.isNotEmpty ? n.campaignTitle : n.title,
        subtitle: n.ringkasan.isNotEmpty
            ? n.ringkasan
            : '${n.tanggalRingkas} • Refund 100% dari kampanye',
        donationAmount: amountRaw.replaceFirst('+ ', ''),
        refundAmount: refundFormatted,
        isRead: n.isRead,
        onTap: () => onMarkAsRead?.call(n.notificationId),
      );
    }

    switch (n.category) {
      case 'kabar':
        return KabarItemRow(
          item: KabarUpdateItem.fromNotification(n),
          onOpenDetail: () => onMarkAsRead?.call(n.notificationId),
        );
      case 'status':
        return StatusItemRow(
          item: DonationStatusItem.fromNotification(n),
          onActionTap: () => onMarkAsRead?.call(n.notificationId),
        );
      case 'riwayat':
      default:
        return RiwayatItemRow(
          item: DonationHistoryItem.fromNotification(n),
          onTap: () => onMarkAsRead?.call(n.notificationId),
        );
    }
  }
}
