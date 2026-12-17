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

  String get statusLabel => isSuccess ? 'Berhasil' : 'Gagal';
}
