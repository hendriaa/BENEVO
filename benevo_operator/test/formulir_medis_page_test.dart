import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/pages/formulir_medis_page.dart';
import 'package:benevo_operator/pages/pengajuan_galang_dana_page.dart';
import 'package:benevo_operator/pages/pengajuan_medis_terkirim_page.dart';
import 'package:benevo_operator/pages/ringkasan_pengajuan_medis_page.dart';

void main() {
  testWidgets(
    'Medical flow: dialog -> 5-step FormulirMedisPage -> PengajuanMedisTerkirimPage -> RingkasanPengajuanMedisPage',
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

        // Tap Card 1 -> requirements dialog appears
        await tester.tap(find.byKey(const ValueKey('medical_fundraiser_button')));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Pastikan kamu orang yang berhak membuat galang dana dengan memiliki rincian persyaratan dokumen berikut :',
          ),
          findsOneWidget,
        );
        expect(find.text('Mengerti'), findsOneWidget);

        // Tap Mengerti -> opens FormulirMedisPage
        await tester.tap(
          find.byKey(const ValueKey('medical_dialog_mengerti_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(FormulirMedisPage), findsOneWidget);
        expect(find.text('Orang sakit / Keperluan Medis'), findsOneWidget);
        expect(find.text('Tujuan Penggalangan Dana*'), findsNothing);
        expect(find.text('Bantu Operasi Jantung Adik Vasya'), findsOneWidget);

        // Step 1 -> Step 2 (Pasien)
        await tester.tap(find.byKey(const ValueKey('med_next_button')));
        await tester.pumpAndSettle();

        expect(find.text('Vasya Melissa Sasha'), findsOneWidget);
        expect(find.text('Rumah Sakit Pelita Kencana'), findsOneWidget);
        expect(find.text('Balita / Anak'), findsOneWidget);
        expect(find.text('Dewasa'), findsOneWidget);

        // Step 2 -> Step 3 (Rencana)
        await tester.tap(find.byKey(const ValueKey('med_next_button')));
        await tester.pumpAndSettle();

        expect(
          find.text('Operasi corrective jantung terbuka'),
          findsOneWidget,
        );
        expect(find.text('BCA (VA)'), findsOneWidget);
        expect(find.text('3901 2345 6789 0123'), findsOneWidget);
        expect(find.text('Nursini'), findsOneWidget);

        // Step 3 -> Step 4 (Dokumen)
        await tester.tap(find.byKey(const ValueKey('med_next_button')));
        await tester.pumpAndSettle();

        expect(find.text('Dokumen wajib'), findsOneWidget);
        expect(find.text('2 dari 3 wajib'), findsOneWidget);
        expect(find.text('surat_diagnosis.pdf'), findsOneWidget);
        expect(find.text('rincian_biaya_rumah_sakit.pdf'), findsOneWidget);

        // Step 4 -> Step 5 (Review)
        await tester.tap(find.byKey(const ValueKey('med_next_button')));
        await tester.pumpAndSettle();

        expect(
          find.text('Semua Data Wajib terisi dengan lengkap!'),
          findsOneWidget,
        );
        expect(find.text('Medis'), findsOneWidget);
        expect(find.text('Vasya Melissa Sasha / 2 tahun'), findsOneWidget);
        expect(find.text('Tetralogy Of Fallot (TOF)'), findsOneWidget);

        // Submit -> PengajuanMedisTerkirimPage
        await tester.tap(find.byKey(const ValueKey('med_review_submit_button')));
        await tester.pumpAndSettle();

        expect(find.byType(PengajuanMedisTerkirimPage), findsOneWidget);
        expect(find.text('Pengajuan Terkirim'), findsOneWidget);

        // Open Ringkasan Pengajuan
        await tester.tap(
          find.byKey(const ValueKey('med_lihat_ringkasan_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RingkasanPengajuanMedisPage), findsOneWidget);
        expect(find.text('Ringkasan Pengajuan'), findsOneWidget);
        expect(find.text('Balita & Anak Sakit'), findsOneWidget);
        expect(find.text('Data Pasien'), findsOneWidget);
        expect(find.text('kartu_BPJS.jpg'), findsOneWidget);

        // Tap Kembali -> returns to PengajuanMedisTerkirimPage
        final kembaliBtn = find.byKey(
          const ValueKey('med_ringkasan_kembali_button'),
        );
        await tester.ensureVisible(kembaliBtn);
        await tester.tap(kembaliBtn);
        await tester.pumpAndSettle();

        expect(find.byType(RingkasanPengajuanMedisPage), findsNothing);
        expect(find.byType(PengajuanMedisTerkirimPage), findsOneWidget);
      } finally {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      }
    },
  );
}
