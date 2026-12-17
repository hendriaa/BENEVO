class NotificationItemModel {
  final int notificationId;
  final int userId;
  final String category;
  final String notificationType;
  final String? tanggal;
  final String tanggalFormatted;
  final String tanggalRingkas;
  final String title;
  final String message;
  final String ringkasan;
  final String detailStory;
  final double? nominal;
  final String? nominalFormatted;
  final String? paymentMethod;
  final String? status;
  final String statusLabel;
  final bool isRead;
  final String? readAt;
  final String campaignTitle;
  final String campaignCategory;
  final String campaignImage;
  final String collectedAmountFormatted;
  final String transactionCode;
  final String donorName;
  final String failureReason;

  const NotificationItemModel({
    required this.notificationId,
    required this.userId,
    required this.category,
    required this.notificationType,
    required this.tanggal,
    required this.tanggalFormatted,
    required this.tanggalRingkas,
    required this.title,
    required this.message,
    required this.ringkasan,
    required this.detailStory,
    required this.nominal,
    required this.nominalFormatted,
    required this.paymentMethod,
    required this.status,
    required this.statusLabel,
    required this.isRead,
    required this.readAt,
    required this.campaignTitle,
    required this.campaignCategory,
    required this.campaignImage,
    required this.collectedAmountFormatted,
    required this.transactionCode,
    required this.donorName,
    required this.failureReason,
  });

  NotificationItemModel copyWith({
    bool? isRead,
    String? readAt,
  }) {
    return NotificationItemModel(
      notificationId: notificationId,
      userId: userId,
      category: category,
      notificationType: notificationType,
      tanggal: tanggal,
      tanggalFormatted: tanggalFormatted,
      tanggalRingkas: tanggalRingkas,
      title: title,
      message: message,
      ringkasan: ringkasan,
      detailStory: detailStory,
      nominal: nominal,
      nominalFormatted: nominalFormatted,
      paymentMethod: paymentMethod,
      status: status,
      statusLabel: statusLabel,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      campaignTitle: campaignTitle,
      campaignCategory: campaignCategory,
      campaignImage: campaignImage,
      collectedAmountFormatted: collectedAmountFormatted,
      transactionCode: transactionCode,
      donorName: donorName,
      failureReason: failureReason,
    );
  }

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) {
    final campaign = json['campaign'] as Map<String, dynamic>?;
    final donation = json['donation'] as Map<String, dynamic>?;
    final payment = json['payment'] as Map<String, dynamic>?;

    final collectedRaw = (campaign?['collected_amount'] as num?)?.toDouble() ?? 0.0;
    final rawMessage = (json['deskripsi'] ?? json['message'] ?? '') as String;

    String failureReason = 'Transaksi Dibatalkan Oleh Sistem Bank';
    final reasonMarker = 'Alasan: ';
    final markerIdx = rawMessage.indexOf(reasonMarker);
    if (markerIdx != -1) {
      failureReason = rawMessage.substring(markerIdx + reasonMarker.length).trim();
    }

    return NotificationItemModel(
      notificationId: (json['notification_id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      category: (json['category'] as String?) ?? 'riwayat',
      notificationType: (json['notification_type'] as String?) ?? '',
      tanggal: json['tanggal'] as String?,
      tanggalFormatted: (json['tanggal_formatted'] as String?) ?? '',
      tanggalRingkas: (json['tanggal_ringkas'] as String?) ?? '',
      title: (json['judul'] ?? json['title'] ?? '') as String,
      message: rawMessage,
      ringkasan: (json['ringkasan'] as String?) ?? rawMessage,
      detailStory: (json['detail_story'] as String?) ?? rawMessage,
      nominal: (json['nominal'] as num?)?.toDouble(),
      nominalFormatted: json['nominal_formatted'] as String?,
      paymentMethod: (json['metode_pembayaran'] ?? payment?['payment_method']) as String?,
      status: json['status'] as String?,
      statusLabel: (json['status_label'] as String?) ?? '',
      isRead: (json['is_read'] as bool?) ?? false,
      readAt: json['read_at'] as String?,
      campaignTitle: (campaign?['title'] as String?) ?? (json['judul'] as String? ?? 'Kampanye Benevo'),
      campaignCategory: (campaign?['category_name'] as String?) ?? 'Sosial',
      campaignImage: (campaign?['cover_image_url'] as String?) ?? 'assets/images/campaigns/s2_ntt.png',
      collectedAmountFormatted: _formatRupiah(collectedRaw),
      transactionCode: (donation?['transaction_code'] ?? payment?['provider_transaction_id'] ?? '#BNV-TRX') as String,
      donorName: (donation?['donor_name'] as String?) ?? 'Donatur Benevo',
      failureReason: failureReason,
    );
  }

  static String _formatRupiah(double value) {
    final intVal = value.round();
    final str = intVal.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final reverseIndex = str.length - i;
      buffer.write(str[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp$buffer';
  }
}

class NotificationPageResult {
  final List<NotificationItemModel> items;
  final int unreadCount;
  final Map<String, int> unreadByCategory;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool hasMorePages;

  const NotificationPageResult({
    required this.items,
    required this.unreadCount,
    required this.unreadByCategory,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.hasMorePages,
  });

  factory NotificationPageResult.fromJson(Map<String, dynamic> json) {
    final rawList = (json['data'] as List<dynamic>?) ?? [];
    final pagination = (json['pagination'] as Map<String, dynamic>?) ?? {};
    final unreadMapRaw = (json['unread_by_category'] as Map<String, dynamic>?) ?? {};

    return NotificationPageResult(
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(NotificationItemModel.fromJson)
          .toList(),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      unreadByCategory: unreadMapRaw.map(
        (key, value) => MapEntry(key, (value as num?)?.toInt() ?? 0),
      ),
      currentPage: (pagination['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (pagination['last_page'] as num?)?.toInt() ?? 1,
      total: (pagination['total'] as num?)?.toInt() ?? rawList.length,
      hasMorePages: (pagination['has_more_pages'] as bool?) ?? false,
    );
  }
}
