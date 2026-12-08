import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/main.dart';
import 'package:benevo_operator/pages/login_page.dart';
import 'package:benevo_operator/pages/splash_screen.dart';

void main() {
  testWidgets('BenevoOperatorApp stays on SplashScreen for 10 seconds then transitions to LoginPage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BenevoOperatorApp());
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 9));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Selamat Datang, Operator'), findsOneWidget);
  });
}
