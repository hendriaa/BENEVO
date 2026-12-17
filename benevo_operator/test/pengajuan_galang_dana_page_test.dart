import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/pages/dashboard_page.dart';
import 'package:benevo_operator/pages/formulir_pengajuan_kampanye_page.dart';
import 'package:benevo_operator/pages/manajemen_kampanye_page.dart';
import 'package:benevo_operator/pages/pengajuan_galang_dana_page.dart';
import 'package:benevo_operator/pages/pengajuan_terkirim_page.dart';
import 'package:benevo_operator/pages/pilih_kategori_galang_dana_page.dart';
import 'package:benevo_operator/pages/ringkasan_pengajuan_page.dart';
import 'package:benevo_operator/widgets/operator_bottom_nav_bar.dart';

void main() {
  testWidgets(
    'PengajuanGalangDanaPage renders exact UI and navigates to PilihKategoriGalangDanaPage',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      try {
        await tester.pumpWidget(
          const MaterialApp(
            home: PengajuanGalangDanaPage(operatorName: 'Operator Benevo'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Pengajuan Menggalang Dana'), findsOneWidget);
        expect(find.text('Hai Orang Baik!'), findsOneWidget);
        expect(
          find.text('Kamu ingin menggalang dana untuk apa nih'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Galang dana bantuan untuk orang sakit dan keperluan medis',
          ),
          findsOneWidget,
        );
        expect(
          find.text('khusus biaya pengobatan atau perawatan penyakit tertentu.'),
          findsOneWidget,
        );
        expect(
          find.text('Galang Dana untuk jenis bantuan lainnya'),
          findsOneWidget,
        );
        expect(
          find.text(
            'serupa dengan jenis bantuan, bencana alam, pendidikan, kemanusiaan, dsb.',
          ),
          findsOneWidget,
        );
        expect(find.text('Buat galang dana'), findsNWidgets(2));
        expect(find.byType(OperatorBottomNavBar), findsOneWidget);

        // Tap Card 2 button -> navigates to PilihKategoriGalangDanaPage
        await tester.tap(find.byKey(const ValueKey('other_fundraiser_button')));
        await tester.pumpAndSettle();

        expect(find.byType(PilihKategoriGalangDanaPage), findsOneWidget);
        expect(find.text('Pilih Kategori galang dana'), findsOneWidget);

        // Verify all 10 categories
        expect(find.text('Bantuan Pendidikan'), findsOneWidget);
        expect(find.text('Bencana Alam'), findsOneWidget);
        expect(find.text('Difabel'), findsOneWidget);
        expect(find.text('Infrastruktur Umum'), findsOneWidget);
        expect(find.text('Karya Kreatif dan Modal Usaha'), findsOneWidget);
        expect(find.text('Kegiatan Sosial'), findsOneWidget);
        expect(find.text('Lingkungan'), findsOneWidget);
        expect(find.text('Tempat Ibadah'), findsOneWidget);
        expect(find.text('Panti Asuhan'), findsOneWidget);
        expect(find.text('Menolong Hewan'), findsOneWidget);

        // Tap Bantuan Pendidikan -> bottom sheet opens with exact text
        await tester.tap(find.byKey(const ValueKey('category_row_0')));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Galang dana bantuan untuk bidang pendidikan, seperti beasiswa, biaya operasional pendidikan, dan pembangunan sekolah.',
          ),
          findsOneWidget,
        );
        expect(find.text('Pilih kategori galang dana ini'), findsOneWidget);
        expect(find.text('Pilih kategori lain'), findsOneWidget);

        // Tap Pilih kategori lain -> closes bottom sheet
        await tester
            .tap(find.byKey(const ValueKey('pilih_kategori_lain_button')));
        await tester.pumpAndSettle();
        expect(find.text('Pilih kategori galang dana ini'), findsNothing);

        // Tap Bencana Alam -> bottom sheet opens
        await tester.tap(find.byKey(const ValueKey('category_row_1')));
        await tester.pumpAndSettle();
        expect(
          find.text('Galang dana untuk penanganan bencana alam di Indonesia.'),
          findsOneWidget,
        );
        await tester
            .tap(find.byKey(const ValueKey('pilih_kategori_lain_button')));
        await tester.pumpAndSettle();

        // Tap Difabel -> bottom sheet opens and Pilih kategori galang dana ini opens form
        await tester.tap(find.byKey(const ValueKey('category_row_2')));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Galang dana untuk penyediaan alat bantu bagi difabel (cth. penyediaan kursi roda, sepatu terapi, dan alat bantu dengar).',
          ),
          findsOneWidget,
        );
        await tester
            .tap(find.byKey(const ValueKey('pilih_kategori_ini_button')));
        await tester.pumpAndSettle();
        expect(find.byType(FormulirPengajuanKampanyePage), findsOneWidget);
        expect(find.text('Difabel'), findsOneWidget);

        // Back arrow returns from form to PilihKategoriGalangDanaPage
        await tester.tap(find.byKey(const ValueKey('form_back_button')));
        await tester.pumpAndSettle();
        expect(find.byType(PilihKategoriGalangDanaPage), findsOneWidget);

        // Back arrow returns to PengajuanGalangDanaPage
        await tester
            .tap(find.byKey(const ValueKey('pilih_kategori_back_button')));
        await tester.pumpAndSettle();
        expect(find.byType(PengajuanGalangDanaPage), findsOneWidget);

        // Bottom navbar tab 0 navigates to DashboardPage
        await tester.tap(find.byKey(const ValueKey('operator_nav_tab_0')));
        await tester.pumpAndSettle();
        expect(find.byType(DashboardPage), findsOneWidget);
      } finally {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      }
    },
  );

  testWidgets(
    'Tapping + Buat Kampanye on ManajemenKampanyePage opens PengajuanGalangDanaPage and back returns',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ManajemenKampanyePage(operatorName: 'Operator Benevo'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ManajemenKampanyePage), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('create_campaign_button')));
      await tester.pumpAndSettle();

      expect(find.byType(PengajuanGalangDanaPage), findsOneWidget);
      expect(find.text('Pengajuan Menggalang Dana'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('pengajuan_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(PengajuanGalangDanaPage), findsNothing);
      expect(find.byType(ManajemenKampanyePage), findsOneWidget);
    },
  );

  testWidgets(
    'PilihKategoriGalangDanaPage shows exact modal info for all 10 categories',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      try {
        await tester.pumpWidget(
          const MaterialApp(
            home: PilihKategoriGalangDanaPage(operatorName: 'Operator Benevo'),
          ),
        );
        await tester.pumpAndSettle();

        final expectedModals = <(String, String)>[
          (
            'Bantuan Pendidikan',
            'Galang dana bantuan untuk bidang pendidikan, seperti beasiswa, biaya operasional pendidikan, dan pembangunan sekolah.',
          ),
          (
            'Bencana Alam',
            'Galang dana untuk penanganan bencana alam di Indonesia.',
          ),
          (
            'Difabel',
            'Galang dana untuk penyediaan alat bantu bagi difabel (cth. penyediaan kursi roda, sepatu terapi, dan alat bantu dengar).',
          ),
          (
            'Infrastruktur umum',
            'Galang dana untuk pembangunan infrastruktur (cth. rumah penduduk kurang layak, jembatan, gapura) dan utilitas publik, seperti pengadaan air dan listrik.',
          ),
          (
            'Karya Kreatif dan Modal Usaha',
            'Galang dana yang berkaitan dengan kewirausahaan, kreativitas, inovasi produk, apresiasi karya dan pameran.',
          ),
          (
            'Kegiatan Sosial',
            'Galang dana bantuan kegiatan sosial kepada orang yang membutuhkan (cth. bantuan sosial untuk lansia, kegiatan sosial komunitas dan Gotong royong)',
          ),
          (
            'Lingkungan',
            'Galang dana untuk pelestarian alam dan lingkungan, seperti reforestasi dan manajemen sampah (bukan galang dana bantuan untuk hewan).',
          ),
          (
            'Tempat Ibadah',
            'Galang dana untuk pembangunan, kegiatan, dan bantuan dalam setiap keagamaan yang ada di Indonesia, ataupun di luar negara.',
          ),
          (
            'Panti Asuhan',
            'Galang dana bantuan untuk lembaga panti asuhan, seperti pengadaan logistik dan pembangunan rumah panti asuhan.',
          ),
          (
            'Menolong Hewan',
            'Galang dana untuk pengobatan hewan peliharaan, aksi keselamatan satwa, konservasi hewan langka, atau bantuan kebun binatang.',
          ),
        ];

        for (int i = 0; i < expectedModals.length; i++) {
          final (title, desc) = expectedModals[i];
          await tester.tap(find.byKey(ValueKey('category_row_$i')));
          await tester.pumpAndSettle();

          expect(find.text(title), findsAtLeastNWidgets(1));
          expect(find.text(desc), findsOneWidget);
          expect(find.text('Pilih kategori galang dana ini'), findsOneWidget);
          expect(find.text('Pilih kategori lain'), findsOneWidget);

          await tester.tap(
            find.byKey(const ValueKey('pilih_kategori_lain_button')),
          );
          await tester.pumpAndSettle();
        }
      } finally {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      }
    },
  );

  testWidgets(
    'Bencana Alam 4-step form flows to PengajuanTerkirimPage and RingkasanPengajuanPage',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      try {
        await tester.pumpWidget(
          const MaterialApp(
            home: PilihKategoriGalangDanaPage(operatorName: 'Operator Benevo'),
          ),
        );
        await tester.pumpAndSettle();

        // Select Bencana Alam
        await tester.tap(find.byKey(const ValueKey('category_row_1')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('pilih_kategori_ini_button')));
        await tester.pumpAndSettle();

        expect(find.byType(FormulirPengajuanKampanyePage), findsOneWidget);
        expect(find.text('Bencana Alam'), findsOneWidget);
        expect(find.text('Bantu Korban Banjir Bandang Fontaine'), findsOneWidget);
        expect(find.text('Rp 65.000.000'), findsOneWidget);

        // Step 1 -> Step 2 (Rencana)
        await tester.tap(find.byKey(const ValueKey('form_next_button')));
        await tester.pumpAndSettle();

        expect(find.text('Logistik dan Sembako'), findsOneWidget);
        expect(find.text('10 Peralatan Evakuasi Lengkap'), findsOneWidget);
        expect(find.text('Tenda Tempat Tinggal sementara'), findsOneWidget);

        // Step 2 -> Step 3 (Dokumen)
        await tester.tap(find.byKey(const ValueKey('form_next_button')));
        await tester.pumpAndSettle();

        expect(find.text('Dokumen wajib'), findsOneWidget);
        expect(find.text('2 dari 2 wajib'), findsOneWidget);
        expect(find.text('thumbnail_kampanye.jpg'), findsOneWidget);
        expect(find.text('timestamp_lokasi.png'), findsOneWidget);
        expect(find.text('rencana_penggunaan_biaya.pdf'), findsOneWidget);

        // Step 3 -> Step 4 (Review)
        await tester.tap(find.byKey(const ValueKey('form_next_button')));
        await tester.pumpAndSettle();

        expect(
          find.text('Semua Data Wajib terisi dengan lengkap!'),
          findsOneWidget,
        );
        expect(find.text('Banjir Bandang Fontaine'), findsOneWidget);
        expect(find.text('20 hari'), findsOneWidget);
        expect(find.text('Teyvat, Fontaine'), findsOneWidget);
        expect(find.text('2 file valid'), findsOneWidget);
        expect(find.text('5 foto Valid'), findsOneWidget);

        // Submit -> PengajuanTerkirimPage
        await tester.tap(find.byKey(const ValueKey('review_submit_button')));
        await tester.pumpAndSettle();

        expect(find.byType(PengajuanTerkirimPage), findsOneWidget);
        expect(find.text('Pengajuan Terkirim'), findsOneWidget);
        expect(find.text('Pengajuan Berhasil\nterkirim'), findsOneWidget);

        // Open Ringkasan Pengajuan
        await tester.tap(find.byKey(const ValueKey('lihat_ringkasan_button')));
        await tester.pumpAndSettle();

        expect(find.byType(RingkasanPengajuanPage), findsOneWidget);
        expect(find.text('Ringkasan Pengajuan'), findsOneWidget);
        expect(find.text('Menunggu kurasi'), findsOneWidget);
        expect(find.text('Bencana Alam'), findsOneWidget);
        expect(find.text('Vinka Fatma'), findsOneWidget);

        // Kembali ke status pops back to PengajuanTerkirimPage
        final backBtn = find.byKey(const ValueKey('kembali_ke_status_button'));
        await tester.ensureVisible(backBtn);
        await tester.tap(backBtn);
        await tester.pumpAndSettle();

        expect(find.byType(RingkasanPengajuanPage), findsNothing);
        expect(find.byType(PengajuanTerkirimPage), findsOneWidget);
      } finally {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      }
    },
  );

  testWidgets(
    'Tempat Ibadah category adapts AppBar, content, Review, and Ringkasan dynamically',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      try {
        await tester.pumpWidget(
          const MaterialApp(
            home: PilihKategoriGalangDanaPage(operatorName: 'Operator Benevo'),
          ),
        );
        await tester.pumpAndSettle();

        // Select Tempat Ibadah (index 7)
        await tester.tap(find.byKey(const ValueKey('category_row_7')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('pilih_kategori_ini_button')));
        await tester.pumpAndSettle();

        expect(find.text('Tempat Ibadah'), findsOneWidget);
        expect(
          find.text('Renovasi Atap dan Sarana Tempat Ibadah'),
          findsOneWidget,
        );
        expect(find.text('Rp 70.000.000'), findsOneWidget);

        // Jump through Steps 1 -> 4
        await tester.tap(find.byKey(const ValueKey('form_next_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('form_next_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('form_next_button')));
        await tester.pumpAndSettle();

        expect(find.text('Tempat Ibadah'), findsNWidgets(2));
        expect(find.text('Renovasi Sarana Tempat Ibadah'), findsOneWidget);
        expect(find.text('Rp 70.000.000'), findsOneWidget);
      } finally {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      }
    },
  );
}
