class DailyCampaignActivity {
  final String day;
  final double terkumpul;
  final double tersalurkan;

  const DailyCampaignActivity({
    required this.day,
    required this.terkumpul,
    required this.tersalurkan,
  });

  factory DailyCampaignActivity.fromJson(Map<String, dynamic> json) {
    return DailyCampaignActivity(
      day: (json['day'] as String?) ?? '',
      terkumpul: (json['terkumpul'] as num?)?.toDouble() ?? 0,
      tersalurkan: (json['tersalurkan'] as num?)?.toDouble() ?? 0,
    );
  }
}

class OperatorCampaignItem {
  final int campaignId;
  final String title;
  final String status;
  final double targetAmount;
  final double collectedAmount;
  final int progressPercent;
  final int remainingDays;

  const OperatorCampaignItem({
    required this.campaignId,
    required this.title,
    required this.status,
    required this.targetAmount,
    required this.collectedAmount,
    required this.progressPercent,
    required this.remainingDays,
  });

  factory OperatorCampaignItem.fromJson(Map<String, dynamic> json) {
    return OperatorCampaignItem(
      campaignId: (json['campaign_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      status: (json['status_label'] as String?) ??
          (json['status'] as String?) ??
          'Menunggu',
      targetAmount: (json['target_amount'] as num?)?.toDouble() ?? 0,
      collectedAmount: (json['collected_amount'] as num?)?.toDouble() ?? 0,
      progressPercent: (json['progress_percent'] as num?)?.toInt() ?? 0,
      remainingDays: (json['remaining_days'] as num?)?.toInt() ?? 0,
    );
  }

  double get progressFraction => (progressPercent.clamp(0, 100)) / 100.0;
}

class OperatorDashboardData {
  final String operatorName;
  final String operatorEmail;
  final int activeCampaignsCount;
  final double totalCollectedAmount;
  final int unreadNotificationsCount;
  final List<DailyCampaignActivity> weeklyActivity;
  final List<OperatorCampaignItem> myCampaigns;

  const OperatorDashboardData({
    required this.operatorName,
    required this.operatorEmail,
    required this.activeCampaignsCount,
    required this.totalCollectedAmount,
    required this.unreadNotificationsCount,
    required this.weeklyActivity,
    required this.myCampaigns,
  });

  factory OperatorDashboardData.fromJson(Map<String, dynamic> json) {
    final operator = (json['operator'] as Map<String, dynamic>?) ?? {};
    final weeklyRaw = (json['weekly_activity'] as List<dynamic>?) ?? [];
    final campaignsRaw = (json['my_campaigns'] as List<dynamic>?) ?? [];

    return OperatorDashboardData(
      operatorName: (operator['name'] as String?) ?? 'Operator Benevo',
      operatorEmail: (operator['email'] as String?) ?? '',
      activeCampaignsCount:
          (json['active_campaigns_count'] as num?)?.toInt() ?? 0,
      totalCollectedAmount:
          (json['total_collected_amount'] as num?)?.toDouble() ?? 0,
      unreadNotificationsCount:
          (json['unread_notifications_count'] as num?)?.toInt() ?? 0,
      weeklyActivity: weeklyRaw
          .whereType<Map<String, dynamic>>()
          .map(DailyCampaignActivity.fromJson)
          .toList(),
      myCampaigns: campaignsRaw
          .whereType<Map<String, dynamic>>()
          .map(OperatorCampaignItem.fromJson)
          .toList(),
    );
  }

  static String formatDotNumber(num amount) {
    final intValue = amount.round();
    final raw = intValue.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      final positionFromRight = raw.length - i;
      if (i > 0 && positionFromRight % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(raw[i]);
    }
    return intValue < 0 ? '-${buffer.toString()}' : buffer.toString();
  }
}
