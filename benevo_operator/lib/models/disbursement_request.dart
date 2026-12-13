class SupportingDocument {
  final String fileName;
  final String fileSize;
  final String fileType;
  final String? filePath;

  const SupportingDocument({
    required this.fileName,
    required this.fileSize,
    required this.fileType,
    this.filePath,
  });

  factory SupportingDocument.fromJson(Map<String, dynamic> json) {
    return SupportingDocument(
      fileName: (json['file_name'] as String?) ?? 'dokumen',
      fileSize: (json['file_size'] as String?) ?? '-',
      fileType: (json['file_type'] as String?) ?? 'PDF',
      filePath: json['file_path'] as String?,
    );
  }
}

class DisbursementRequest {
  final int? payoutId;
  final String campaignTitle;
  final double amount;
  final String bankName;
  final String accountNumber;
  final String ownerName;
  final String purpose;
  final String updateNews;
  final List<SupportingDocument> documents;
  final String submittedAt;
  final String status;
  final String statusLabel;

  const DisbursementRequest({
    this.payoutId,
    required this.campaignTitle,
    required this.amount,
    required this.bankName,
    required this.accountNumber,
    required this.ownerName,
    required this.purpose,
    required this.updateNews,
    required this.documents,
    required this.submittedAt,
    this.status = 'pending',
    this.statusLabel = 'menunggu verifikasi',
  });

  factory DisbursementRequest.fromJson(Map<String, dynamic> json) {
    final docsRaw = (json['documents'] as List<dynamic>?) ?? [];
    return DisbursementRequest(
      payoutId: (json['payout_id'] as num?)?.toInt(),
      campaignTitle: (json['campaign_title'] as String?) ?? '-',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      bankName: (json['bank_name'] as String?) ?? '-',
      accountNumber: (json['account_number'] as String?) ?? '-',
      ownerName: (json['owner_name'] as String?) ?? '-',
      purpose: (json['purpose'] as String?) ?? '-',
      updateNews: (json['update_news'] as String?) ?? '',
      documents: docsRaw
          .whereType<Map<String, dynamic>>()
          .map(SupportingDocument.fromJson)
          .toList(),
      submittedAt: (json['submitted_at'] as String?) ?? '-',
      status: (json['status'] as String?) ?? 'pending',
      statusLabel: (json['status_label'] as String?) ?? 'menunggu verifikasi',
    );
  }
}
