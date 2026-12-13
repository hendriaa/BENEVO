import 'package:benevo_mobile/features/auth/screens/login_screen.dart';
import 'package:benevo_mobile/features/auth/screens/splash_screen.dart';
import 'package:benevo_operator/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'BenevoOperatorApp stays on SplashScreen then transitions to Operator LoginScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BenevoOperatorApp());
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Selamat Datang, Operator'), findsOneWidget);
  });
}
