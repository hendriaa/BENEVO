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
}

class ExpenseRecordItem {
  final int id;
  final String date;
  final String time;
  final String disbursementMethod;
  final String campaignTitle;
  final String description;
  final ExpenseStatusType status;

  const ExpenseRecordItem({
    required this.id,
    required this.date,
    required this.time,
    required this.disbursementMethod,
    required this.campaignTitle,
    required this.description,
    required this.status,
  });
}
