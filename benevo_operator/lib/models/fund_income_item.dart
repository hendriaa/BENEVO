class FundIncomeItem {
  final int id;
  final double nominal;
  final String donorName;
  final String campaignTitle;
  final String campaignFilterKey;
  final String paymentMethod;
  final bool isSuccess;

  const FundIncomeItem({
    required this.id,
    required this.nominal,
    required this.donorName,
    required this.campaignTitle,
    required this.campaignFilterKey,
    required this.paymentMethod,
    required this.isSuccess,
  });

  factory FundIncomeItem.fromJson(Map<String, dynamic> json) {
    final title = (json['campaign_title'] as String?) ?? '-';
    return FundIncomeItem(
      id: (json['donation_id'] as num?)?.toInt() ?? 0,
      nominal: (json['nominal'] as num?)?.toDouble() ?? 0,
      donorName: (json['donor_name'] as String?) ?? 'Donatur',
      campaignTitle: title,
      campaignFilterKey: title,
      paymentMethod: (json['payment_method'] as String?) ?? '-',
      isSuccess: (json['is_success'] as bool?) ?? false,
    );
  }

  String get statusLabel => isSuccess ? 'Berhasil' : 'Gagal';
}
