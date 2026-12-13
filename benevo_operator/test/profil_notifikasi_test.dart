import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/pages/dashboard_page.dart';
import 'package:benevo_mobile/features/auth/screens/login_screen.dart';
import 'package:benevo_operator/pages/profil_page.dart';

void main() {
  testWidgets(
    'ProfilPage renders Operator #025 and Log Out navigates to LoginPage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ProfilPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Profil'), findsOneWidget);
      expect(find.text('Operator #025'), findsOneWidget);
      expect(find.text('Log Out'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('operator_logout_button')));
      await tester.pumpAndSettle();

      expect(find.text('Yakin Anda mau Keluar dari\nAplikasi?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('operator_logout_confirm_button')));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Notification bell opens Notifikasi popover with 4 items and Tandai sudah dibaca works',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DashboardPage(operatorName: 'Operator #025'),
        ),
      );
      await tester.pumpAndSettle();

      await tester
          .tap(find.byKey(const ValueKey('operator_notification_button')));
      await tester.pumpAndSettle();

      expect(find.text('Notifikasi'), findsOneWidget);
      expect(find.text('3 baru'), findsOneWidget);
      expect(find.text('Kampanye dibekukan'), findsOneWidget);
      expect(find.text('Kampanye dilaporkan'), findsOneWidget);
      expect(find.text('Pencairan Kampanye disetujui'), findsNWidgets(2));
      expect(find.text('Tandai sudah dibaca'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('mark_all_read_button')));
      await tester.pumpAndSettle();

      expect(find.text('0 baru'), findsOneWidget);
    },
  );
}
