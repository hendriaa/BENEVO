class DailyCampaignActivity {
  final String day;
  final double terkumpul;
  final double tersalurkan;

  const DailyCampaignActivity({
    required this.day,
    required this.terkumpul,
    required this.tersalurkan,
  });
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
