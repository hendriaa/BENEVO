enum CampaignStatusType {
  menunggu,
  aktif,
  dibekukan,
  selesai,
}

extension CampaignStatusTypeX on CampaignStatusType {
  String get label {
    switch (this) {
      case CampaignStatusType.menunggu:
        return 'Menunggu';
      case CampaignStatusType.aktif:
        return 'Aktif';
      case CampaignStatusType.dibekukan:
        return 'Dibekukan';
      case CampaignStatusType.selesai:
        return 'Selesai';
    }
  }

  String get badgeText {
    switch (this) {
      case CampaignStatusType.menunggu:
        return 'Menunggu';
      case CampaignStatusType.aktif:
        return 'Aktif';
      case CampaignStatusType.dibekukan:
        return 'dibekukan';
      case CampaignStatusType.selesai:
        return 'selesai';
    }
  }
}

class CampaignManagementItem {
  final int id;
  final String title;
  final CampaignStatusType status;
  final double collectedAmount;
  final double targetAmount;
  final int progressPercent;
  final String category;
  final String categoryBadge;
  final int remainingDays;
  final bool canDisburse;
  final String thumbnailAsset;
  final String location;
  final String description;
  final String startDate;
  final String endDate;
  final String? initialCounterLabel;

  const CampaignManagementItem({
    required this.id,
    required this.title,
    required this.status,
    required this.collectedAmount,
    required this.targetAmount,
    required this.progressPercent,
    required this.category,
    required this.categoryBadge,
    required this.remainingDays,
    this.canDisburse = false,
    required this.thumbnailAsset,
    required this.location,
    required this.description,
    required this.startDate,
    required this.endDate,
    this.initialCounterLabel,
  });

  double get progressFraction => (progressPercent.clamp(0, 100)) / 100.0;
}
