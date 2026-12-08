import '../models/campaign_management_item.dart';
import '../models/expense_record_item.dart';
import '../models/fund_income_item.dart';
import '../models/operator_dashboard_data.dart';

class OperatorDummyData {
  static OperatorDashboardData dashboard({String? operatorName}) {
    final displayName =
        (operatorName != null && operatorName.trim().isNotEmpty)
            ? operatorName.trim()
            : 'Operator Benevo';

    return OperatorDashboardData(
      operatorName: displayName,
      operatorEmail: 'operator@benevo.id',
      activeCampaignsCount: 5,
      totalCollectedAmount: 12000000,
      unreadNotificationsCount: 2,
      weeklyActivity: const [
        DailyCampaignActivity(
          day: 'Senin',
          terkumpul: 3600000,
          tersalurkan: 1200000,
        ),
        DailyCampaignActivity(
          day: 'Selasa',
          terkumpul: 2000000,
          tersalurkan: 2500000,
        ),
        DailyCampaignActivity(
          day: 'Rabu',
          terkumpul: 700000,
          tersalurkan: 1700000,
        ),
        DailyCampaignActivity(
          day: 'Kamis',
          terkumpul: 2300000,
          tersalurkan: 1650000,
        ),
        DailyCampaignActivity(
          day: 'Jumat',
          terkumpul: 400000,
          tersalurkan: 1850000,
        ),
        DailyCampaignActivity(
          day: 'Sabtu',
          terkumpul: 1700000,
          tersalurkan: 2000000,
        ),
        DailyCampaignActivity(
          day: 'Minggu',
          terkumpul: 1100000,
          tersalurkan: 1850000,
        ),
      ],
      myCampaigns: const [
        OperatorCampaignItem(
          campaignId: 1,
          title: 'Bantu Korban Banjir Bandang Fontaine',
          status: 'Aktif',
          targetAmount: 65000000,
          collectedAmount: 39000000,
          progressPercent: 60,
          remainingDays: 4,
        ),
        OperatorCampaignItem(
          campaignId: 2,
          title: 'Sumbangan Berkah Panti Asuhan Fathul',
          status: 'Aktif',
          targetAmount: 50000000,
          collectedAmount: 43500000,
          progressPercent: 87,
          remainingDays: 4,
        ),
        OperatorCampaignItem(
          campaignId: 3,
          title: 'Pengecoran jalan desa purukan',
          status: 'Aktif',
          targetAmount: 30000000,
          collectedAmount: 29100000,
          progressPercent: 97,
          remainingDays: 2,
        ),
      ],
    );
  }

  static const List<String> campaignCategories = [
    'Bencana Alam',
    'Balita dan Anak Sakit',
    'Bantuan dan Medis',
    'Bantuan Pendidikan',
    'Lingkungan',
    'Kegiatan Sosial',
    'Infrastruktur Umum',
    'Karya Kreatif dan modal usaha',
    'Panti Asuhan',
    'Tempat Ibadah',
    'Menolong Hewan',
    'Difabel',
  ];

  static const List<CampaignStatusType> campaignStatuses = [
    CampaignStatusType.menunggu,
    CampaignStatusType.aktif,
    CampaignStatusType.dibekukan,
    CampaignStatusType.selesai,
  ];

  static const List<CampaignManagementItem> managedCampaigns = [
    CampaignManagementItem(
      id: 1,
      title: 'Beasiswa untuk anak-anak desa pelosok',
      status: CampaignStatusType.menunggu,
      collectedAmount: 0,
      targetAmount: 90000000,
      progressPercent: 0,
      category: 'Bantuan Pendidikan',
      categoryBadge: 'Bantuan pendidikan',
      remainingDays: 30,
      thumbnailAsset: 'assets/images/campaigns/s5_pendidikan.png',
      location: 'Kabupaten Sintang, Kalimantan Barat',
      description:
          'Program beasiswa pendidikan ini ditujukan untuk membantu anak-anak di desa pelosok agar tetap dapat melanjutkan sekolah dengan layak.\n'
          'Dana yang terkumpul akan disalurkan untuk perlengkapan sekolah, seragam, buku pelajaran, serta bantuan biaya pendidikan bulanan secara transparan kepada para donatur.',
      startDate: '01/11/2026',
      endDate: '01/12/2026',
    ),
    CampaignManagementItem(
      id: 2,
      title: 'Bantu Korban Banjir Bandang Fontaine',
      status: CampaignStatusType.aktif,
      collectedAmount: 40000000,
      targetAmount: 65000000,
      progressPercent: 60,
      category: 'Bencana Alam',
      categoryBadge: 'Bencana Alam',
      remainingDays: 4,
      thumbnailAsset: 'assets/images/campaigns/s2_banjir.png',
      location: 'Kecamatan Fontaine, Jawa Barat',
      description:
          'Banjir bandang melanda permukiman warga dan memutus akses kebutuhan pokok masyarakat terdampak.\n'
          'Dana bantuan akan segera digunakan untuk penyediaan sembako, air bersih, perlengkapan bayi, obat-obatan darurat, serta dapur umum di posko pengungsian.',
      startDate: '10/09/2026',
      endDate: '15/10/2026',
    ),
    CampaignManagementItem(
      id: 3,
      title: 'Sumbangan Berkah Panti Asuhan Fathul',
      status: CampaignStatusType.aktif,
      collectedAmount: 43500000,
      targetAmount: 65000000,
      progressPercent: 64,
      category: 'Panti Asuhan',
      categoryBadge: 'Panti Asuhan',
      remainingDays: 4,
      thumbnailAsset: 'assets/images/campaigns/c3_panti.png',
      location: 'Kecamatan Sukajadi, Bandung',
      description:
          'Panti Asuhan Fathul mengasuh puluhan anak yatim dan dhuafa yang membutuhkan dukungan pangan bergizi, pakaian layak, serta perlengkapan belajar.\n'
          'Setiap donasi Anda membantu memenuhi kebutuhan harian serta menciptakan lingkungan tumbuh kembang yang aman dan nyaman bagi anak-anak panti.',
      startDate: '15/09/2026',
      endDate: '20/10/2026',
    ),
    CampaignManagementItem(
      id: 4,
      title: 'Pengecoran Jalan Desa Purukan',
      status: CampaignStatusType.selesai,
      collectedAmount: 30000000,
      targetAmount: 30000000,
      progressPercent: 100,
      category: 'Infrastruktur Umum',
      categoryBadge: 'Infrastruktur umum',
      remainingDays: 6,
      canDisburse: true,
      thumbnailAsset: 'assets/images/campaigns/pengecoran_jalan.png',
      location: 'Piayu, Kepulauan Riau',
      description:
          'Jalan utama Desa Purukan, Piayu, Kepulauan Riau, adalah jalur yang dilewati warga setiap hari untuk bekerja, berbelanja, dan mengantar anak ke sekolah. Kondisinya yang rusak membuat perjalanan sulit, terutama saat hujan ketika jalan berubah menjadi becek dan licin.\n'
          'Warga bersama-sama bergotong royong untuk melakukan pengecoran jalan agar permukaannya rata, kuat, dan tahan lama. Namun, biaya material seperti semen, pasir, dan kerikil belum mencukupi.\n'
          'Melalui kampanye ini, kami mengajak Anda ikut membantu mewujudkan jalan desa yang layak. Dana yang terkumpul akan digunakan untuk pembelian material dan kebutuhan pengerjaan. Seluruh penggunaan dana akan dicatat dan dilaporkan secara transparan kepada para donatur.\n'
          'Setiap donasi, sekecil apa pun, membawa warga Purukan selangkah lebih dekat ke akses jalan yang aman dan nyaman.',
      startDate: '01/10/2026',
      endDate: '30/10/2026',
      initialCounterLabel: '234/1000',
    ),
    CampaignManagementItem(
      id: 5,
      title: 'Penanaman 250.000 pohon di Sumatra',
      status: CampaignStatusType.dibekukan,
      collectedAmount: 43500000,
      targetAmount: 50000000,
      progressPercent: 91,
      category: 'Lingkungan',
      categoryBadge: 'Lingkungan',
      remainingDays: 10,
      thumbnailAsset: 'assets/images/campaigns/c2_pohon.png',
      location: 'Taman Nasional Kerinci, Sumatra',
      description:
          'Gerakan penghijauan ini bertujuan memulihkan kawasan hutan kritis di Sumatra melalui penanaman bibit pohon endemik bersama relawan dan masyarakat setempat.\n'
          'Dana yang terkumpul dialokasikan untuk pengadaan bibit, alat berkebun, serta perawatan berkala agar tingkat keberhasilan tumbuh pohon tetap tinggi.',
      startDate: '01/09/2026',
      endDate: '30/10/2026',
    ),
  ];

  static const List<String> incomeCampaignOptions = [
    'Bantu Korban Banjir Bandang Fontaine',
    'Sumbangan Berkah Panti Asuhan Fathul',
    'Pengecoran Jalan Desa Purukan',
    'Beasiswa untuk anak-anak pelosok',
    'Penanaman 250.000 pohon di sumatra',
  ];

  static const List<String> paymentMethodOptions = [
    'QRIS',
    'GoPay',
    'ShopeePay',
    'DANA',
    'OVO',
    'BCA (VA)',
    'Mandiri (VA)',
    'BNI (VA)',
  ];

  static const List<FundIncomeItem> fundIncomes = [
    FundIncomeItem(
      id: 1,
      nominal: 100000,
      donorName: 'Hasiani',
      campaignTitle: 'Bantu Korban Banjir Bandang Fontaine',
      campaignFilterKey: 'Bantu Korban Banjir Bandang Fontaine',
      paymentMethod: 'QRIS',
      isSuccess: true,
    ),
    FundIncomeItem(
      id: 2,
      nominal: 150000,
      donorName: 'Anggun',
      campaignTitle: 'Sumbangan Berkah Panti Asuhan Fathul',
      campaignFilterKey: 'Sumbangan Berkah Panti Asuhan Fathul',
      paymentMethod: 'Gopay',
      isSuccess: true,
    ),
    FundIncomeItem(
      id: 3,
      nominal: 80000,
      donorName: 'dewardi',
      campaignTitle: 'Pengecoran Jalan desa purukan',
      campaignFilterKey: 'Pengecoran Jalan Desa Purukan',
      paymentMethod: 'Dana',
      isSuccess: false,
    ),
    FundIncomeItem(
      id: 4,
      nominal: 500000,
      donorName: 'agatha',
      campaignTitle: 'Beasiswa untuk anak-anak pelosok',
      campaignFilterKey: 'Beasiswa untuk anak-anak pelosok',
      paymentMethod: 'ShopeePay',
      isSuccess: false,
    ),
    FundIncomeItem(
      id: 5,
      nominal: 250000,
      donorName: 'Putri',
      campaignTitle: 'Penanaman 250.000 pohon di sumatra',
      campaignFilterKey: 'Penanaman 250.000 pohon di sumatra',
      paymentMethod: 'QRIS',
      isSuccess: true,
    ),
    FundIncomeItem(
      id: 6,
      nominal: 430000,
      donorName: 'Defiya',
      campaignTitle: 'Beasiswa untuk anak-anak pelosok',
      campaignFilterKey: 'Beasiswa untuk anak-anak pelosok',
      paymentMethod: 'Seabank',
      isSuccess: true,
    ),
    FundIncomeItem(
      id: 7,
      nominal: 15000,
      donorName: 'Fhara',
      campaignTitle: 'Pengecoran Jalan desa purukan',
      campaignFilterKey: 'Pengecoran Jalan Desa Purukan',
      paymentMethod: 'Gopay',
      isSuccess: false,
    ),
    FundIncomeItem(
      id: 8,
      nominal: 25000,
      donorName: 'Rasya',
      campaignTitle: 'Penanaman 250.000 pohon di sumatra',
      campaignFilterKey: 'Penanaman 250.000 pohon di sumatra',
      paymentMethod: 'GoPay',
      isSuccess: true,
    ),
    FundIncomeItem(
      id: 9,
      nominal: 75000,
      donorName: 'Headina',
      campaignTitle: 'Sumbangan Berkah Panti Asuhan Fathul',
      campaignFilterKey: 'Sumbangan Berkah Panti Asuhan Fathul',
      paymentMethod: 'GoPay',
      isSuccess: true,
    ),
    FundIncomeItem(
      id: 10,
      nominal: 300000,
      donorName: 'Khayra',
      campaignTitle: 'Bantu Korban Banjir Bandang Fontaine',
      campaignFilterKey: 'Bantu Korban Banjir Bandang Fontaine',
      paymentMethod: 'Seabank',
      isSuccess: true,
    ),
  ];

  static const List<ExpenseRecordItem> expenseRecords = [
    ExpenseRecordItem(
      id: 1,
      date: '12 Sep 2026',
      time: '09:30',
      disbursementMethod: 'BCA (VA)',
      campaignTitle: 'Bantu Korban Banjir Bandang Fontaine',
      description: 'Sembako, Air Bersih, Peralatan Masak',
      status: ExpenseStatusType.menunggu,
    ),
    ExpenseRecordItem(
      id: 2,
      date: '21 Sep 2026',
      time: '10:05',
      disbursementMethod: 'BNI (VA)',
      campaignTitle: 'Sumbangan Berkah Panti Asuhan Fathul',
      description: 'Sembako dan Pakaian Layak',
      status: ExpenseStatusType.disetujui,
    ),
    ExpenseRecordItem(
      id: 3,
      date: '01 Okt 2026',
      time: '12:57',
      disbursementMethod: 'Mandiri',
      campaignTitle: 'Penanaman 250.000 pohon di sumatra',
      description: 'Alat berkebun dan Bibit Pohon',
      status: ExpenseStatusType.disetujui,
    ),
    ExpenseRecordItem(
      id: 4,
      date: '11 Okt 2026',
      time: '08:42',
      disbursementMethod: 'Mandiri',
      campaignTitle: 'Pengecoran Jalan Desa Purukan',
      description: 'Semen, Pasir dan Peralatan Berat',
      status: ExpenseStatusType.disetujui,
    ),
    ExpenseRecordItem(
      id: 5,
      date: '18 Okt 2026',
      time: '13:40',
      disbursementMethod: 'BCA (VA)',
      campaignTitle: 'Beasiswa untuk anak-anak pelosok',
      description: 'Uang Tunai, Fasilitas Sekolah dan Alat Tulis',
      status: ExpenseStatusType.ditolak,
    ),
  ];
}
