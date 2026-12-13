enum ExpenseStatusType {
  menunggu,
  disetujui,
  ditolak,
}

extension ExpenseStatusTypeX on ExpenseStatusType {
  String get label {
    switch (this) {
      case ExpenseStatusType.menunggu:
        return 'Menunggu';
      case ExpenseStatusType.disetujui:
        return 'Disetujui';
      case ExpenseStatusType.ditolak:
        return 'Ditolak';
    }
  }

  static ExpenseStatusType fromApi(String? raw) {
    switch ((raw ?? '').toLowerCase()) {
      case 'disetujui':
      case 'success':
        return ExpenseStatusType.disetujui;
      case 'ditolak':
      case 'failed':
      case 'cancelled':
        return ExpenseStatusType.ditolak;
      case 'menunggu':
      case 'pending':
      case 'processing':
      default:
        return ExpenseStatusType.menunggu;
    }
  }
}

class ExpenseRecordItem {
  final int id;
  final String date;
  final String time;
  final String disbursementMethod;
  final String campaignTitle;
  final String description;
  final ExpenseStatusType status;
  final double amount;
  final bool isRealized;

  const ExpenseRecordItem({
    required this.id,
    required this.date,
    required this.time,
    required this.disbursementMethod,
    required this.campaignTitle,
    required this.description,
    required this.status,
    this.amount = 0,
    this.isRealized = false,
  });

  factory ExpenseRecordItem.fromJson(Map<String, dynamic> json) {
    return ExpenseRecordItem(
      id: (json['payout_id'] as num?)?.toInt() ?? 0,
      date: (json['date'] as String?) ?? '-',
      time: (json['time'] as String?) ?? '-',
      disbursementMethod: (json['disbursement_method'] as String?) ?? '-',
      campaignTitle: (json['campaign_title'] as String?) ?? '-',
      description: (json['description'] as String?) ?? '-',
      status: ExpenseStatusTypeX.fromApi(json['status'] as String?),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      isRealized: (json['is_realized'] as bool?) ?? false,
    );
  }
}
