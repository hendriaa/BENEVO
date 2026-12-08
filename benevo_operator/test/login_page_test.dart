import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/pages/dashboard_page.dart';
import 'package:benevo_operator/pages/login_page.dart';

void main() {
  testWidgets('LoginPage displays screenshot fields and validates empty input', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginPage(),
      ),
    );

    expect(find.text('Selamat Datang, Operator'), findsOneWidget);
    expect(
      find.text('Kelola kampanye dan pantau donasi dengan mudah.'),
      findsOneWidget,
    );
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('masukkan nama anda'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Masukkan Kata Sandi...'), findsOneWidget);
    expect(find.text('Simpan Informasi akun'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('operator_login_button')));
    await tester.pumpAndSettle();

    expect(find.text('Username tidak boleh kosong'), findsOneWidget);
    expect(find.text('Kata sandi tidak boleh kosong'), findsOneWidget);
  });

  testWidgets('LoginPage navigates to DashboardPage when form is valid', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginPage(),
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Operator Benevo');
    await tester.enterText(fields.at(1), 'Benevo123!');
    await tester.tap(find.byKey(const ValueKey('operator_login_button')));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Kampanye Aktif'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('12.000.000'), findsOneWidget);
  });
}
