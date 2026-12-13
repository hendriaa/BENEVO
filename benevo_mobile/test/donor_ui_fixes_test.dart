import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_mobile/features/auth/screens/login_screen.dart';
import 'package:benevo_mobile/features/donation/screens/campaign_detail_screen.dart';
import 'package:benevo_mobile/features/home/screens/dashboard_screen.dart';
import 'package:benevo_mobile/features/inbox/screens/transaction_failed_screen.dart';
import 'package:benevo_mobile/features/inbox/screens/transaction_success_screen.dart';

void main() {
  testWidgets('LoginScreen shows Donatur/Operator toggle and toggles cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    expect(find.text('Donatur'), findsOneWidget);
    expect(find.text('Operator'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Lanjutkan sebagai anonim'), findsOneWidget);
    expect(find.text('Daftar Sekarang'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('role_toggle_operator')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('role_toggle_donatur')));
    await tester.pumpAndSettle();
  });

  testWidgets('Transaksi Benevo screens use solid purple top navbar',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TransactionSuccessScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final successAppBarContainer = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(PreferredSize),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(successAppBarContainer.color, const Color(0xFF53388A));
    expect(successAppBarContainer.decoration, isNull);

    await tester.pumpWidget(
      const MaterialApp(
        home: TransactionFailedScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final failedAppBarContainer = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(PreferredSize),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(failedAppBarContainer.color, const Color(0xFF53388A));
    expect(failedAppBarContainer.decoration, isNull);
  });

  testWidgets('Dashboard category left and right arrows scroll category list',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(userName: 'Hanzel', isAnonymous: false),
      ),
    );
    await tester.pumpAndSettle();

    final leftBtn = find.byKey(const ValueKey('category_scroll_left_btn'));
    final rightBtn = find.byKey(const ValueKey('category_scroll_right_btn'));
    expect(leftBtn, findsOneWidget);
    expect(rightBtn, findsOneWidget);

    final categoryListFinder = find.byKey(const ValueKey('category_list_view'));
    expect(categoryListFinder, findsOneWidget);

    final scrollableState = tester.state<ScrollableState>(
      find.descendant(
        of: categoryListFinder,
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrollableState.position.pixels, 0.0);

    await tester.ensureVisible(rightBtn);
    await tester.tap(rightBtn);
    await tester.pumpAndSettle();
    expect(scrollableState.position.pixels, greaterThan(0.0));

    await tester.ensureVisible(leftBtn);
    await tester.tap(leftBtn);
    await tester.pumpAndSettle();
    expect(scrollableState.position.pixels, 0.0);
  });

  testWidgets(
      'CampaignDetailScreen hides favorite & more_vert icons and opens share popup',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CampaignDetailScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.more_vert_rounded), findsNothing);
    expect(find.byIcon(Icons.favorite_border_rounded), findsNothing);
    expect(find.byIcon(Icons.favorite_rounded), findsNothing);

    await tester.tap(find.byIcon(Icons.share_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Bagikan Program Donasi'), findsOneWidget);
    expect(
      find.text('https://benevo.id/kampanye/campaign_ntt_01'),
      findsOneWidget,
    );
    expect(find.text('Salin Link'), findsOneWidget);
    expect(find.text('Bagikan'), findsOneWidget);
  });
}
