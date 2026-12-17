import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:benevo_mobile/features/auth/screens/login_screen.dart';
import 'package:benevo_mobile/features/operator_registration/screens/operator_mode_dashboard_screen.dart';
import 'package:benevo_mobile/features/operator_registration/screens/operator_mode_intro_screen.dart';
import 'package:benevo_mobile/features/operator_registration/screens/operator_registration_approved_screen.dart';
import 'package:benevo_mobile/features/operator_registration/screens/operator_registration_form_screen.dart';
import 'package:benevo_mobile/features/operator_registration/screens/operator_registration_intro_screen.dart';
import 'package:benevo_mobile/features/operator_registration/screens/operator_registration_pending_screen.dart';
import 'package:benevo_mobile/features/operator_registration/screens/operator_registration_rejected_screen.dart';
import 'package:benevo_mobile/features/operator_registration/services/operator_registration_service.dart';

void _loginAsDonatur() {
  AuthSession.instance.setSession(
    token: 'test-token',
    userId: 1,
    userName: 'Hanzel Canary',
    userEmail: 'hanzel@example.com',
    userRole: 'donatur',
  );
}

void main() {
  setUp(() {
    OperatorRegistrationService.instance.clear();
    AuthSession.instance.clear();
  });

  testWidgets('OperatorRegistrationIntroScreen renders and navigates to form',
      (WidgetTester tester) async {
    _loginAsDonatur();

    await tester.pumpWidget(
      const MaterialApp(
        home: OperatorRegistrationIntroScreen(),
      ),
    );

    expect(find.text('Daftar menjadi Operator'), findsOneWidget);
    expect(
      find.text('Buat dan Salurkan Donasi\ndari Kampanye mu!'),
      findsOneWidget,
    );
    expect(
      find.text('Jadi lah operator yang amanah dan bermanfaat'),
      findsOneWidget,
    );
    expect(find.text('Daftar Sekarang'), findsOneWidget);

    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.byType(OperatorRegistrationFormScreen), findsOneWidget);
    expect(find.text('Syarat Menjadi Operator'), findsOneWidget);
    expect(find.text('Kirim Pendaftaran'), findsOneWidget);
  });

  testWidgets('OperatorRegistrationFormScreen submits and shows Pending screen',
      (WidgetTester tester) async {
    _loginAsDonatur();

    await tester.pumpWidget(
      const MaterialApp(
        home: OperatorRegistrationFormScreen(),
      ),
    );

    // Fill Nama Lengkap, NIK, No. Handphone
    final textFields = find.byType(TextField);
    await tester.enterText(textFields.at(0), 'Hanzel Canary');
    await tester.enterText(textFields.at(1), '2171012345678901');
    await tester.enterText(textFields.at(2), '6281234567890');

    // Upload KTP
    await tester.ensureVisible(find.text('Unggah').first);
    await tester.tap(find.text('Unggah').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih dari Galeri'));
    await tester.pumpAndSettle();

    // Upload Kartu Keluarga
    await tester.ensureVisible(find.text('Unggah').first);
    await tester.tap(find.text('Unggah').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih dari Galeri'));
    await tester.pumpAndSettle();

    // Agree to policy checkbox
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    // Submit form
    await tester.ensureVisible(find.text('Kirim Pendaftaran'));
    await tester.tap(find.text('Kirim Pendaftaran'));
    await tester.pumpAndSettle();

    expect(find.byType(OperatorRegistrationPendingScreen), findsOneWidget);
    expect(find.text('Menunggu Tinjauan Admin'), findsOneWidget);
    expect(find.text('Pendaftaran Terkirim'), findsOneWidget);
    expect(find.text('Ditinjau Admin'), findsOneWidget);
    expect(find.text('Disetujui, akun operator aktif'), findsOneWidget);
    expect(find.text('Kembali ke Beranda'), findsOneWidget);
  });

  testWidgets('OperatorRegistrationRejectedScreen renders and Daftar Ulang opens form',
      (WidgetTester tester) async {
    _loginAsDonatur();
    OperatorRegistrationService.instance.rejectRegistration();

    await tester.pumpWidget(
      const MaterialApp(
        home: OperatorRegistrationRejectedScreen(),
      ),
    );

    expect(find.text('Pendaftaran Ditolak'), findsOneWidget);
    expect(find.text('Alasan Penolakan'), findsOneWidget);
    expect(find.text('Daftar Ulang'), findsOneWidget);
    expect(find.text('Kembali ke Beranda'), findsOneWidget);

    await tester.tap(find.text('Daftar Ulang'));
    await tester.pumpAndSettle();

    expect(find.byType(OperatorRegistrationFormScreen), findsOneWidget);
  });

  testWidgets('OperatorRegistrationApprovedScreen navigates to OperatorModeDashboard',
      (WidgetTester tester) async {
    OperatorRegistrationService.instance.approveRegistration();

    await tester.pumpWidget(
      const MaterialApp(
        home: OperatorRegistrationApprovedScreen(),
      ),
    );

    expect(find.text('Pendaftaran Disetujui'), findsOneWidget);
    expect(find.text('Masuk sebagai Operator'), findsOneWidget);
    expect(find.text('Kembali ke Beranda'), findsOneWidget);

    await tester.tap(find.text('Masuk sebagai Operator'));
    await tester.pumpAndSettle();

    expect(find.byType(OperatorModeDashboardScreen), findsOneWidget);
    expect(find.text('Mode Operator'), findsOneWidget);
  });

  testWidgets('OperatorModeIntroScreen enters OperatorModeDashboardScreen',
      (WidgetTester tester) async {
    OperatorRegistrationService.instance.approveRegistration();

    await tester.pumpWidget(
      const MaterialApp(
        home: OperatorModeIntroScreen(),
      ),
    );

    expect(find.text('Mode Operator'), findsOneWidget);
    expect(find.text('Masuk Sebagai Operator'), findsOneWidget);

    await tester.tap(find.text('Masuk Sebagai Operator'));
    await tester.pumpAndSettle();

    expect(find.byType(OperatorModeDashboardScreen), findsOneWidget);
  });

  testWidgets(
      'Anonymous user on OperatorRegistrationIntroScreen sees login notice and navigation works',
      (WidgetTester tester) async {
    var backedHome = false;

    await tester.pumpWidget(
      MaterialApp(
        home: OperatorRegistrationIntroScreen(
          isAnonymous: true,
          onBackToHome: () => backedHome = true,
        ),
      ),
    );

    expect(
      find.text(
        'Silakan login terlebih dahulu untuk mendaftar menjadi Operator.',
      ),
      findsOneWidget,
    );
    expect(find.text('Masuk Sekarang'), findsOneWidget);
    expect(find.text('Daftar Sekarang'), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pump();
    expect(backedHome, isTrue);

    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets(
      'Anonymous or logged-out user on OperatorRegistrationFormScreen cannot see form',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: OperatorRegistrationFormScreen(isAnonymous: true),
      ),
    );

    expect(
      find.text(
        'Silakan login terlebih dahulu untuk mendaftar menjadi Operator.',
      ),
      findsOneWidget,
    );
    expect(find.text('Masuk Sekarang'), findsOneWidget);
    expect(find.text('Syarat Menjadi Operator'), findsNothing);
    expect(find.text('Kirim Pendaftaran'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  test('OperatorRegistrationService blocks submission when not logged in', () {
    final submitted = OperatorRegistrationService.instance.submitRegistration(
      fullName: 'Anon User',
      nik: '1234567890123456',
      phoneNumber: '6281234567890',
      ktpFileName: 'ktp.jpg',
      kkFileName: 'kk.jpg',
    );

    expect(submitted, isFalse);
    expect(
      OperatorRegistrationService.instance.status,
      OperatorRegistrationStatus.notRegistered,
    );
  });
}
