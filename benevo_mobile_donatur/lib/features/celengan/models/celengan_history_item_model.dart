/// Data model for a single celengan history entry.
class CelenganHistoryItemModel {
  /// Title of the history item, e.g. "Refund Kampanye dihentikan".
  final String title;

  /// Name of the related campaign.
  final String campaignName;

  /// Date string, e.g. "28 Oktober 2026".
  final String date;

  /// Formatted amount string with sign, e.g. "+ Rp 100.000".
  final String amount;

  const CelenganHistoryItemModel({
    required this.title,
    required this.campaignName,
    required this.date,
    required this.amount,
  });
}
