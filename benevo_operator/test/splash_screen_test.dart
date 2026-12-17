import 'package:benevo_mobile/features/auth/screens/login_screen.dart';
import 'package:benevo_mobile/features/auth/screens/splash_screen.dart';
import 'package:benevo_mobile/features/auth/widgets/benevo_logo.dart';
import 'package:benevo_operator/utils/operator_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'Shared SplashScreen displays Benevo logo and transitions to Operator LoginScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          nextScreenBuilder: (_) => buildOperatorLoginScreen(),
        ),
      ),
    );

    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(BenevoLogo), findsOneWidget);
    expect(find.text('Benevo'), findsOneWidget);

    // After 3 seconds, still on SplashScreen
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);

    // After 4 full seconds, automatically navigates to LoginScreen
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Selamat Datang, Operator'), findsOneWidget);
  });
}
