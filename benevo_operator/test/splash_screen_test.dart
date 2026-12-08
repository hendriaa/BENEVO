import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/pages/login_page.dart';
import 'package:benevo_operator/pages/splash_screen.dart';
import 'package:benevo_operator/widgets/benevo_logo.dart';

void main() {
  testWidgets('SplashScreen displays Benevo logo for 10 seconds before navigating to LoginPage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(),
      ),
    );

    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(BenevoLogo), findsOneWidget);
    expect(find.text('Benevo'), findsOneWidget);

    // After 9 seconds, still on SplashScreen
    await tester.pump(const Duration(seconds: 9));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);

    // After 10 full seconds, automatically navigates to LoginPage
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Selamat Datang, Operator'), findsOneWidget);
  });
}
