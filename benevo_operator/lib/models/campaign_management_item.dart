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

  static CampaignStatusType fromApi(String? raw) {
    switch ((raw ?? '').toLowerCase()) {
      case 'aktif':
      case 'active':
        return CampaignStatusType.aktif;
      case 'dibekukan':
      case 'frozen':
      case 'cancelled':
      case 'rejected':
        return CampaignStatusType.dibekukan;
      case 'selesai':
      case 'completed':
        return CampaignStatusType.selesai;
      case 'menunggu':
      case 'pending':
      case 'draft':
      default:
        return CampaignStatusType.menunggu;
    }
  }
}

class CampaignManagementItem {
  final int id;
  final String title;
  final CampaignStatusType status;
  final double collectedAmount;
  final double targetAmount;
  final double? availableBalance;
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
    this.availableBalance,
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

  factory CampaignManagementItem.fromJson(Map<String, dynamic> json) {
    final categoryName = (json['category_name'] as String?) ?? 'Lainnya';
    return CampaignManagementItem(
      id: (json['campaign_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      status: CampaignStatusTypeX.fromApi(
        (json['status_key'] as String?) ?? (json['status'] as String?),
      ),
      collectedAmount: (json['collected_amount'] as num?)?.toDouble() ?? 0,
      targetAmount: (json['target_amount'] as num?)?.toDouble() ?? 0,
      availableBalance: (json['available_balance'] as num?)?.toDouble(),
      progressPercent: (json['progress_percent'] as num?)?.toInt() ?? 0,
      category: categoryName,
      categoryBadge: categoryName,
      remainingDays: (json['remaining_days'] as num?)?.toInt() ?? 0,
      canDisburse: (json['can_disburse'] as bool?) ?? false,
      thumbnailAsset: (json['cover_image_url'] as String?) ??
          'assets/images/campaigns/s2_banjir.png',
      location: (json['location'] as String?) ?? 'Indonesia',
      description: (json['description'] as String?) ?? '',
      startDate: (json['start_date'] as String?) ?? '01/01/2026',
      endDate: (json['end_date'] as String?) ?? '31/12/2026',
    );
  }

  double get effectiveDisburseAmount => availableBalance ?? collectedAmount;

  double get progressFraction => (progressPercent.clamp(0, 100)) / 100.0;
}
