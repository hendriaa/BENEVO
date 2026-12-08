import 'campaign_submission_data.dart';

/// Data lengkap pengajuan kampanye kategori Bantuan Orang Sakit / Keperluan Medis.
class MedicalSubmissionData {
  final String categoryLabel;
  final String summaryCategoryBadge;
  final String title;
  final String targetAmountFormatted;
  final int targetAmount;
  final String startDate;
  final String endDate;
  final int durationDays;
  final String location;
  final String patientName;
  final String patientAgeLabel;
  final String hospitalName;
  final String shortDiagnosis;
  final String summaryDiagnosis;
  final String patientType;
  final String story;
  final List<String> patientPhotoAssets;
  final List<CampaignExpensePlanItem> expensePlans;
  final String bankMethod;
  final String accountNumber;
  final String accountHolderName;
  final String? thumbnailName;
  final List<CampaignDocumentFile> documents;
  final bool hasDiagnosisDoc;
  final bool hasHospitalCostDoc;
  final bool hasAdditionalDoc;
  final String submittedAt;

  const MedicalSubmissionData({
    required this.categoryLabel,
    required this.summaryCategoryBadge,
    required this.title,
    required this.targetAmountFormatted,
    required this.targetAmount,
    required this.startDate,
    required this.endDate,
    required this.durationDays,
    required this.location,
    required this.patientName,
    required this.patientAgeLabel,
    required this.hospitalName,
    required this.shortDiagnosis,
    required this.summaryDiagnosis,
    required this.patientType,
    required this.story,
    required this.patientPhotoAssets,
    required this.expensePlans,
    required this.bankMethod,
    required this.accountNumber,
    required this.accountHolderName,
    required this.thumbnailName,
    required this.documents,
    required this.hasDiagnosisDoc,
    required this.hasHospitalCostDoc,
    required this.hasAdditionalDoc,
    required this.submittedAt,
  });

  int get totalExpensePlan =>
      expensePlans.fold<int>(0, (sum, item) => sum + item.amount);

  static const MedicalSubmissionData dummyPreset = MedicalSubmissionData(
    categoryLabel: 'Medis',
    summaryCategoryBadge: 'Balita & Anak Sakit',
    title: 'Bantu Operasi Jantung Adik Vasya',
    targetAmountFormatted: 'Rp 85.000.000',
    targetAmount: 85000000,
    startDate: '25 Oktober 2026',
    endDate: '30 Oktober 2026',
    durationDays: 5,
    location: 'Kepulauan Riau, Tanjung Pinang',
    patientName: 'Vasya Melissa Sasha',
    patientAgeLabel: '2 tahun',
    hospitalName: 'Rumah Sakit Pelita Kencana',
    shortDiagnosis:
        'Tetralogy of Fallot (kelainan jantung bawaan), perlu operasi jantung terbuka dan perawatan ICU anak',
    summaryDiagnosis: 'Tetralogy Of Fallot (TOF)',
    patientType: 'Balita / Anak',
    story:
        'Halo, Orang Baik. Perkenalkan, Vasya Melissa Sasha, putri kami yang didiagnosis Tetralogy of Fallot, kelainan jantung bawaan yang membuat tubuhnya mudah biru dan lemas. Dokter di RS Pelita Kencana menyatakan Vasya harus segera menjalani operasi jantung terbuka dan perawatan intensif di ICU anak.\n\n'
        'Kami keluarga sederhana, dan penghasilan kami belum cukup untuk menutup biaya operasi, perawatan ICU 7 hari, obat, serta nutrisi khusus setelah operasi. Total kebutuhan sebesar Rp85.000.000, sesuai rincian dari rumah sakit.\n\n'
        'Seluruh dana yang terkumpul akan dipakai untuk pengobatan Vasya, dan kami akan melaporkan penggunaannya secara terbuka. Bantuan sekecil apa pun sangat berarti bagi kesembuhan Vasya. Terima kasih atas kebaikan Anda.',
    patientPhotoAssets: [
      'assets/images/campaigns/c3_panti.png',
      'assets/images/campaigns/s5_pendidikan.png',
    ],
    expensePlans: [
      CampaignExpensePlanItem(
        title: 'Operasi corrective jantung terbuka',
        amount: 45000000,
      ),
      CampaignExpensePlanItem(
        title: 'Perawatan ICU anak 7 hari',
        amount: 20000000,
      ),
      CampaignExpensePlanItem(
        title: 'Obat dan alat medis habis pakai',
        amount: 8000000,
      ),
      CampaignExpensePlanItem(
        title: 'Pemeriksaan penunjang',
        amount: 5000000,
      ),
      CampaignExpensePlanItem(
        title: 'Nutrisi khusus dan kontrol pasca operasi',
        amount: 4000000,
      ),
      CampaignExpensePlanItem(
        title: 'Transportasi dan akomodasi keluarga selama perawatan',
        amount: 15000000,
      ),
    ],
    bankMethod: 'BCA (VA)',
    accountNumber: '3901 2345 6789 0123',
    accountHolderName: 'Nursini',
    thumbnailName: 'thumbnail_kampanye.jpg',
    documents: [
      CampaignDocumentFile(
        fileName: 'surat_diagnosis.pdf',
        fileSize: '1.2 MB',
        fileType: 'PDF',
      ),
      CampaignDocumentFile(
        fileName: 'rincian_biaya_rumah_sakit.pdf',
        fileSize: '2 MB',
        fileType: 'PDF',
      ),
    ],
    hasDiagnosisDoc: true,
    hasHospitalCostDoc: true,
    hasAdditionalDoc: false,
    submittedAt: '30 September 2026, 18:38',
  );
}
