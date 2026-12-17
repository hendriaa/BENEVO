import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:benevo_mobile/features/home/screens/dashboard_screen.dart';
import 'package:benevo_mobile/features/profile/screens/edit_profile_screen.dart';
import 'package:benevo_mobile/features/home/widgets/benevo_bottom_nav_bar.dart';

void main() {
  setUp(() {
    AuthSession.instance.clear();
  });

  testWidgets('Renders Informasi Akun in Anonymous state',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(isAnonymous: true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BenevoProfileIcon));
    await tester.pumpAndSettle();

    expect(find.text('Informasi Akun'), findsOneWidget);
    expect(find.text('Anonymous #03'), findsOneWidget);
    expect(find.text('Edit Profil'), findsNothing);
    expect(find.text('Switch ke Akun Operator'), findsNothing);
    expect(find.text('Log Out'), findsOneWidget);

    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();

    expect(find.text('Yakin Anda mau Keluar dari\nAplikasi?'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Yakin Anda mau Keluar dari\nAplikasi?'), findsNothing);
  });

  testWidgets('Renders Informasi Akun in Logged-In state and opens Ubah Profil',
      (WidgetTester tester) async {
    AuthSession.instance.setSession(
      token: 'test-token',
      userId: 1,
      userName: 'Hanzel Canary',
      userEmail: 'hanzel@example.com',
      userRole: 'donatur',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(userName: 'Hanzel Canary', isAnonymous: false),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BenevoProfileIcon));
    await tester.pumpAndSettle();

    expect(find.text('Informasi Akun'), findsOneWidget);
    expect(find.text('Hanzel Canary'), findsOneWidget);
    expect(find.text('@hn.zell_'), findsOneWidget);
    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('Switch ke Akun Operator'), findsNothing);
    expect(find.text('Log Out'), findsOneWidget);

    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();

    expect(find.byType(EditProfileScreen), findsOneWidget);
    expect(find.text('Ubah Profil'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);

    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Informasi Akun'), findsOneWidget);
  });
}
