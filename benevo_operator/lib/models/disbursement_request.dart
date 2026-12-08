class SupportingDocument {
  final String fileName;
  final String fileSize;
  final String fileType;

  const SupportingDocument({
    required this.fileName,
    required this.fileSize,
    required this.fileType,
  });
}

class DisbursementRequest {
  final String campaignTitle;
  final double amount;
  final String bankName;
  final String accountNumber;
  final String ownerName;
  final String purpose;
  final String updateNews;
  final List<SupportingDocument> documents;
  final String submittedAt;

  const DisbursementRequest({
    required this.campaignTitle,
    required this.amount,
    required this.bankName,
    required this.accountNumber,
    required this.ownerName,
    required this.purpose,
    required this.updateNews,
    required this.documents,
    required this.submittedAt,
  });
}
