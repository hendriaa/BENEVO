import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/pages/dashboard_page.dart';
import 'package:benevo_operator/utils/operator_navigation.dart';

void main() {
  testWidgets(
      'Operator LoginScreen displays screenshot fields and validates empty input',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: buildOperatorLoginScreen(),
      ),
    );

    expect(find.text('Selamat Datang, Operator'), findsOneWidget);
    expect(
      find.text('Kelola kampanye dan pantau donasi dengan mudah.'),
      findsOneWidget,
    );
    expect(find.text('Donatur'), findsOneWidget);
    expect(find.text('Operator'), findsOneWidget);
    expect(find.text('Email atau Nomor Handphone'), findsOneWidget);
    expect(find.text('Masukkan Email...'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
    expect(find.text('Masukkan Kata Sandi...'), findsOneWidget);
    expect(find.text('Simpan Informasi akun'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Lanjutkan sebagai anonim'), findsNothing);
    expect(find.text('Daftar Sekarang'), findsNothing);

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(
      find.text('Email atau nomor handphone tidak boleh kosong'),
      findsOneWidget,
    );
    expect(find.text('Kata sandi tidak boleh kosong'), findsOneWidget);
  });

  testWidgets('Operator LoginScreen navigates to DashboardPage when form is valid',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: buildOperatorLoginScreen(),
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'operator@benevo.id');
    await tester.enterText(fields.at(1), 'Benevo123!');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Kampanye Aktif'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('12.000.000'), findsOneWidget);
  });
}
