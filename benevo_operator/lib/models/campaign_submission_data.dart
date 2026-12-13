import '../widgets/kategori_galang_dana_icon.dart';

/// Item rencana pengeluaran pada Langkah 2 (Rencana Penggalangan Dana).
class CampaignExpensePlanItem {
  final String title;
  final int amount;

  const CampaignExpensePlanItem({
    required this.title,
    required this.amount,
  });
}

/// Item dokumen pendukung yang diunggah pada Langkah 3 (Dokumen).
class CampaignDocumentFile {
  final String fileName;
  final String fileSize;
  final String fileType;
  final String? filePath;

  const CampaignDocumentFile({
    required this.fileName,
    required this.fileSize,
    required this.fileType,
    this.filePath,
  });
}

/// Data lengkap pengajuan kampanye untuk Review, Pengajuan Terkirim, dan Ringkasan Pengajuan.
class CampaignSubmissionData {
  final KategoriGalangDanaItem category;
  final String title;
  final String summaryTitle;
  final String targetAmountFormatted;
  final int targetAmount;
  final String startDate;
  final String endDate;
  final int durationDays;
  final String location;
  final String recipient;
  final String narrative;
  final List<CampaignExpensePlanItem> expensePlans;
  final String? thumbnailName;
  final List<CampaignDocumentFile> documents;
  final int photoCount;
  final String submittedAt;
  final String bankName;
  final String virtualAccountNumber;
  final String accountHolderName;
  final List<String> previewPhotoAssets;

  const CampaignSubmissionData({
    required this.category,
    required this.title,
    required this.summaryTitle,
    required this.targetAmountFormatted,
    required this.targetAmount,
    required this.startDate,
    required this.endDate,
    required this.durationDays,
    required this.location,
    required this.recipient,
    required this.narrative,
    required this.expensePlans,
    required this.thumbnailName,
    required this.documents,
    required this.photoCount,
    required this.submittedAt,
    required this.bankName,
    required this.virtualAccountNumber,
    required this.accountHolderName,
    required this.previewPhotoAssets,
  });

  int get totalExpensePlan =>
      expensePlans.fold<int>(0, (sum, item) => sum + item.amount);

  /// Format angka bulat menjadi pemisah ribuan titik, misal `65000000` -> `65.000.000`.
  static String formatDotNumber(int value) {
    final raw = value.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      final remaining = raw.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(raw[i]);
    }
    return value < 0 ? '-$buffer' : buffer.toString();
  }

  static int parseNominal(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  static int countWords(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  static int computeDurationDays(String start, String end) {
    final startDate = _parseDate(start);
    final endDate = _parseDate(end);
    if (startDate == null || endDate == null) return 20;
    final diff = endDate.difference(startDate).inDays + 1;
    return diff > 0 ? diff : 1;
  }

  static DateTime? _parseDate(String raw) {
    final parts = raw.split('/');
    if (parts.length != 3) return null;
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final y = int.tryParse(parts[2]);
    if (d == null || m == null || y == null) return null;
    return DateTime(y, m, d);
  }
}

/// Preset dummy per kategori agar nama, isi kampanye, rencana dana, dan aset foto menyesuaikan kategori.
class CampaignCategoryPreset {
  final String title;
  final String summaryTitle;
  final int targetAmount;
  final String startDate;
  final String endDate;
  final String location;
  final String recipient;
  final String narrative;
  final List<CampaignExpensePlanItem> expensePlans;
  final List<String> previewPhotoAssets;

  const CampaignCategoryPreset({
    required this.title,
    required this.summaryTitle,
    required this.targetAmount,
    required this.startDate,
    required this.endDate,
    required this.location,
    required this.recipient,
    required this.narrative,
    required this.expensePlans,
    required this.previewPhotoAssets,
  });

  static CampaignCategoryPreset forCategory(KategoriGalangDanaItem category) {
    switch (category.type) {
      case KategoriGalangDanaType.bencanaAlam:
        return const CampaignCategoryPreset(
          title: 'Bantu Korban Banjir Bandang Fontaine',
          summaryTitle: 'Banjir Bandang Fontaine',
          targetAmount: 65000000,
          startDate: '01/10/2026',
          endDate: '20/10/2026',
          location: 'Teyvat, Fontaine',
          recipient: 'Warga Korban Banjir Fontaine',
          narrative:
              'Pada Malam dengan badai gemuruh yang tiada henti, air sungai dan laut meluap, banjir yang cukup besar mengangkat pulau dan menenggelamkan sejumlah kota yang ada di wilayah fontaine, pertindakan pemerintah masih di tinjau kembali, namun masyarakat yang berjumlah tak terhingga masih belum di evakuasi secara skala besar. dengan ada nya bantuan ini, diharapkan dengan sesama kita dapat bahu membahu sesama masyarakat melalui bantuan seperti tempat yang aman, supply makanan yang cukup, serta pengobatan medis.',
          expensePlans: [
            CampaignExpensePlanItem(
              title: 'Logistik dan Sembako',
              amount: 30000000,
            ),
            CampaignExpensePlanItem(
              title: '10 Peralatan Evakuasi Lengkap',
              amount: 20000000,
            ),
            CampaignExpensePlanItem(
              title: 'Tenda Tempat Tinggal sementara',
              amount: 15000000,
            ),
          ],
          previewPhotoAssets: [
            'assets/images/campaigns/s2_banjir.png',
            'assets/images/campaigns/pengecoran_jalan.png',
            'assets/images/campaigns/c2_pohon.png',
            'assets/images/campaigns/c3_panti.png',
          ],
        );

      case KategoriGalangDanaType.bantuanPendidikan:
        return const CampaignCategoryPreset(
          title: 'Beasiswa Anak Desa Pelosok Nusantara',
          summaryTitle: 'Beasiswa Anak Desa Pelosok',
          targetAmount: 50000000,
          startDate: '01/10/2026',
          endDate: '20/10/2026',
          location: 'Kabupaten Sintang, Kalimantan Barat',
          recipient: 'Siswa SD dan SMP Desa Pelosok',
          narrative:
              'Banyak anak di wilayah pelosok harus menempuh jarak jauh dengan perlengkapan sekolah seadanya demi tetap bersekolah. Melalui penggalangan dana Bantuan Pendidikan ini, kami ingin menyalurkan beasiswa pendidikan, seragam, tas, buku pelajaran, serta perbaikan ruang belajar yang layak agar anak-anak dapat meraih cita-cita mereka tanpa terhalang keterbatasan biaya.',
          expensePlans: [
            CampaignExpensePlanItem(
              title: 'Beasiswa dan Biaya Sekolah',
              amount: 25000000,
            ),
            CampaignExpensePlanItem(
              title: 'Paket Seragam dan Buku Pelajaran',
              amount: 15000000,
            ),
            CampaignExpensePlanItem(
              title: 'Perbaikan Fasilitas Ruang Kelas',
              amount: 10000000,
            ),
          ],
          previewPhotoAssets: [
            'assets/images/campaigns/s5_pendidikan.png',
            'assets/images/campaigns/c3_panti.png',
            'assets/images/campaigns/pengecoran_jalan.png',
            'assets/images/campaigns/c2_pohon.png',
          ],
        );

      case KategoriGalangDanaType.difabel:
        return const CampaignCategoryPreset(
          title: 'Bantu Alat Bantu Gerak Saudara Difabel',
          summaryTitle: 'Alat Bantu Gerak Difabel',
          targetAmount: 45000000,
          startDate: '01/10/2026',
          endDate: '20/10/2026',
          location: 'Sleman, DI Yogyakarta',
          recipient: 'Komunitas Penyandang Difabel Mandiri',
          narrative:
              'Keterbatasan akses alat bantu seperti kursi roda, sepatu terapi, dan alat bantu dengar masih menjadi kendala utama bagi saudara difabel untuk beraktivitas secara mandiri. Dengan dukungan para donatur, dana yang terkumpul akan digunakan untuk pengadaan alat bantu yang sesuai kebutuhan medis penerima manfaat.',
          expensePlans: [
            CampaignExpensePlanItem(
              title: 'Pengadaan 20 Kursi Roda',
              amount: 22000000,
            ),
            CampaignExpensePlanItem(
              title: 'Alat Bantu Dengar dan Terapi',
              amount: 15000000,
            ),
            CampaignExpensePlanItem(
              title: 'Pendampingan Fisioterapi Berkala',
              amount: 8000000,
            ),
          ],
          previewPhotoAssets: [
            'assets/images/campaigns/c3_panti.png',
            'assets/images/campaigns/s5_pendidikan.png',
            'assets/images/campaigns/pengecoran_jalan.png',
            'assets/images/campaigns/s2_banjir.png',
          ],
        );

      case KategoriGalangDanaType.infrastrukturUmum:
        return const CampaignCategoryPreset(
          title: 'Pembangunan Jembatan dan Jalan Desa Purukan',
          summaryTitle: 'Pembangunan Jalan Desa Purukan',
          targetAmount: 60000000,
          startDate: '01/10/2026',
          endDate: '20/10/2026',
          location: 'Piayu, Kepulauan Riau',
          recipient: 'Warga Desa Purukan Piayu',
          narrative:
              'Akses jalan dan jembatan penghubung di Desa Purukan mengalami kerusakan berat sehingga menyulitkan warga membawa hasil panen serta anak-anak berangkat ke sekolah. Melalui program Infrastruktur Umum ini, warga bergotong royong memperbaiki jalan dan saluran air bersih demi mobilitas yang aman dan layak.',
          expensePlans: [
            CampaignExpensePlanItem(
              title: 'Material Semen, Pasir, dan Besi',
              amount: 32000000,
            ),
            CampaignExpensePlanItem(
              title: 'Pengerjaan Jembatan Penghubung',
              amount: 18000000,
            ),
            CampaignExpensePlanItem(
              title: 'Instalasi Sarana Air Bersih',
              amount: 10000000,
            ),
          ],
          previewPhotoAssets: [
            'assets/images/campaigns/pengecoran_jalan.png',
            'assets/images/campaigns/s2_banjir.png',
            'assets/images/campaigns/c2_pohon.png',
            'assets/images/campaigns/s5_pendidikan.png',
          ],
        );

      case KategoriGalangDanaType.karyaKreatifDanModalUsaha:
        return const CampaignCategoryPreset(
          title: 'Modal Usaha Mikro Pengrajin Tenun Lokal',
          summaryTitle: 'Modal Usaha Pengrajin Lokal',
          targetAmount: 40000000,
          startDate: '01/10/2026',
          endDate: '20/10/2026',
          location: 'Gianyar, Bali',
          recipient: 'Kelompok Pengrajin Tenun Mandiri',
          narrative:
              'Para pengrajin lokal memiliki karya bernilai tinggi namun terkendala keterbatasan modal bahan baku dan peralatan produksi. Penggalangan dana Karya Kreatif dan Modal Usaha ini ditujukan untuk membantu permodalan alat tenun, pelatihan pemasaran digital, serta pameran produk agar UMKM lokal mampu berdaya secara berkelanjutan.',
          expensePlans: [
            CampaignExpensePlanItem(
              title: 'Pembelian Bahan Baku dan Alat Tenun',
              amount: 20000000,
            ),
            CampaignExpensePlanItem(
              title: 'Pelatihan Inovasi Produk dan Kemasan',
              amount: 12000000,
            ),
            CampaignExpensePlanItem(
              title: 'Pameran Karya dan Promosi UMKM',
              amount: 8000000,
            ),
          ],
          previewPhotoAssets: [
            'assets/images/campaigns/s5_pendidikan.png',
            'assets/images/campaigns/pengecoran_jalan.png',
            'assets/images/campaigns/c3_panti.png',
            'assets/images/campaigns/c2_pohon.png',
          ],
        );

      case KategoriGalangDanaType.kegiatanSosial:
        return const CampaignCategoryPreset(
          title: 'Santunan Pangan Lansia dan Dhuafa Kota',
          summaryTitle: 'Santunan Pangan Lansia Dhuafa',
          targetAmount: 35000000,
          startDate: '01/10/2026',
          endDate: '20/10/2026',
          location: 'Kota Bandung, Jawa Barat',
          recipient: 'Lansia Prasejahtera dan Warga Dhuafa',
          narrative:
              'Banyak lansia sebatang kara yang kesulitan memenuhi kebutuhan makanan bergizi dan pemeriksaan kesehatan dasar setiap bulannya. Melalui kegiatan sosial ini, relawan komunitas akan menyalurkan paket sembako, layanan cek kesehatan gratis, serta dukungan gotong royong warga secara transparan.',
          expensePlans: [
            CampaignExpensePlanItem(
              title: 'Paket Sembako dan Nutrisi Lansia',
              amount: 18000000,
            ),
            CampaignExpensePlanItem(
              title: 'Layanan Kesehatan dan Obat Dasar',
              amount: 10000000,
            ),
            CampaignExpensePlanItem(
              title: 'Operasional Distribusi Relawan',
              amount: 7000000,
            ),
          ],
          previewPhotoAssets: [
            'assets/images/campaigns/c3_panti.png',
            'assets/images/campaigns/s2_banjir.png',
            'assets/images/campaigns/s5_pendidikan.png',
            'assets/images/campaigns/pengecoran_jalan.png',
          ],
        );

      case KategoriGalangDanaType.lingkungan:
        return const CampaignCategoryPreset(
          title: 'Penanaman 250.000 Pohon Hutan Sumatra',
          summaryTitle: 'Penanaman 250.000 Pohon Sumatra',
          targetAmount: 55000000,
          startDate: '01/10/2026',
          endDate: '20/10/2026',
          location: 'Taman Nasional Kerinci, Sumatra',
          recipient: 'Komunitas Konservasi Alam Sumatra',
          narrative:
              'Lahan kritis akibat deforestasi membutuhkan pemulihan segera guna mencegah banjir dan menjaga keseimbangan ekosistem. Dana yang terkumpul melalui kategori Lingkungan akan digunakan untuk pengadaan bibit pohon endemik, pengelolaan sampah terpadu, dan perawatan rutin bersama masyarakat sekitar hutan.',
          expensePlans: [
            CampaignExpensePlanItem(
              title: 'Pengadaan Bibit Pohon Endemik',
              amount: 28000000,
            ),
            CampaignExpensePlanItem(
              title: 'Peralatan Tanam dan Kompos Organik',
              amount: 15000000,
            ),
            CampaignExpensePlanItem(
              title: 'Perawatan dan Pemantauan Lahan',
              amount: 12000000,
            ),
          ],
          previewPhotoAssets: [
            'assets/images/campaigns/c2_pohon.png',
            'assets/images/campaigns/pengecoran_jalan.png',
            'assets/images/campaigns/s2_banjir.png',
            'assets/images/campaigns/s5_pendidikan.png',
          ],
        );

      case KategoriGalangDanaType.tempatIbadah:
        return const CampaignCategoryPreset(
          title: 'Renovasi Atap dan Sarana Tempat Ibadah',
          summaryTitle: 'Renovasi Sarana Tempat Ibadah',
          targetAmount: 70000000,
          startDate: '01/10/2026',
          endDate: '20/10/2026',
          location: 'Kabupaten Garut, Jawa Barat',
          recipient: 'Pengurus dan Jamaah Tempat Ibadah Al-Ikhlas',
          narrative:
              'Kondisi atap tempat ibadah yang bocor serta keterbatasan sarana wudhu dan perlengkapan ibadah membuat aktivitas keagamaan warga terganggu saat musim hujan. Penggalangan dana Tempat Ibadah ini bertujuan merenovasi bangunan utama, memperbaiki instalasi air bersih, dan menyediakan perlengkapan ibadah yang nyaman.',
          expensePlans: [
            CampaignExpensePlanItem(
              title: 'Perbaikan Atap dan Struktur Bangunan',
              amount: 40000000,
            ),
            CampaignExpensePlanItem(
              title: 'Renovasi Tempat Wudhu dan Sanitasi',
              amount: 18000000,
            ),
            CampaignExpensePlanItem(
              title: 'Pengadaan Karpet dan Perlengkapan Ibadah',
              amount: 12000000,
            ),
          ],
          previewPhotoAssets: [
            'assets/images/campaigns/pengecoran_jalan.png',
            'assets/images/campaigns/c3_panti.png',
            'assets/images/campaigns/s5_pendidikan.png',
            'assets/images/campaigns/c2_pohon.png',
          ],
        );

      case KategoriGalangDanaType.pantiAsuhan:
        return const CampaignCategoryPreset(
          title: 'Sumbangan Berkah Panti Asuhan Fathul',
          summaryTitle: 'Panti Asuhan Fathul',
          targetAmount: 50000000,
          startDate: '01/10/2026',
          endDate: '20/10/2026',
          location: 'Kecamatan Sukajadi, Bandung',
          recipient: 'Anak Asuh Panti Asuhan Fathul',
          narrative:
              'Panti Asuhan Fathul mengasuh puluhan anak yatim dan dhuafa yang membutuhkan dukungan pangan harian, perbaikan asrama, serta perlengkapan sekolah. Setiap donasi membantu memastikan kebutuhan logistik dan tumbuh kembang anak-anak panti terpenuhi dengan layak.',
          expensePlans: [
            CampaignExpensePlanItem(
              title: 'Pengadaan Logistik dan Pangan Harian',
              amount: 25000000,
            ),
            CampaignExpensePlanItem(
              title: 'Perbaikan Kamar Tidur Asrama Anak',
              amount: 15000000,
            ),
            CampaignExpensePlanItem(
              title: 'Perlengkapan Sekolah dan Kesehatan',
              amount: 10000000,
            ),
          ],
          previewPhotoAssets: [
            'assets/images/campaigns/c3_panti.png',
            'assets/images/campaigns/s5_pendidikan.png',
            'assets/images/campaigns/c2_pohon.png',
            'assets/images/campaigns/pengecoran_jalan.png',
          ],
        );

      case KategoriGalangDanaType.menolongHewan:
        return const CampaignCategoryPreset(
          title: 'Penyelamatan dan Pengobatan Satwa Terlantar',
          summaryTitle: 'Penyelamatan Satwa Terlantar',
          targetAmount: 30000000,
          startDate: '01/10/2026',
          endDate: '20/10/2026',
          location: 'Bogor, Jawa Barat',
          recipient: 'Shelter Penyelamatan Satwa Peduli',
          narrative:
              'Banyak hewan peliharaan dan satwa terlantar mengalami luka serta kekurangan nutrisi di jalanan. Melalui penggalangan dana Menolong Hewan ini, kami menyediakan perawatan medis dokter hewan, sterilisasi, pakan bergizi, serta kandang karantina yang aman bagi satwa yang diselamatkan.',
          expensePlans: [
            CampaignExpensePlanItem(
              title: 'Biaya Pengobatan dan Vaksinasi Dokter Hewan',
              amount: 15000000,
            ),
            CampaignExpensePlanItem(
              title: 'Pakan Harian dan Vitamin Satwa',
              amount: 9000000,
            ),
            CampaignExpensePlanItem(
              title: 'Perbaikan Kandang Karantina Shelter',
              amount: 6000000,
            ),
          ],
          previewPhotoAssets: [
            'assets/images/campaigns/c2_pohon.png',
            'assets/images/campaigns/c3_panti.png',
            'assets/images/campaigns/s2_banjir.png',
            'assets/images/campaigns/s5_pendidikan.png',
          ],
        );
    }
  }
}
