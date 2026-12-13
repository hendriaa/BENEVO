import 'package:benevo_mobile/features/auth/screens/login_screen.dart';
import 'package:flutter/material.dart';
import '../pages/catatan_pengeluaran_page.dart';
import '../pages/dashboard_page.dart';
import '../pages/manajemen_kampanye_page.dart';
import '../pages/pemasukan_dana_page.dart';

final GlobalKey<NavigatorState> operatorNavigatorKey =
    GlobalKey<NavigatorState>();

Widget buildOperatorLoginScreen() {
  return LoginScreen(
    initialRole: 'operator',
    requireOperatorRole: true,
    onOperatorLoginSuccess: (context, operatorName) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => DashboardPage(operatorName: operatorName),
        ),
      );
    },
  );
}

void handleOperatorSessionExpired() {
  final navState = operatorNavigatorKey.currentState;
  if (navState == null) return;

  navState.pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (_) => buildOperatorLoginScreen(),
    ),
    (route) => false,
  );

  final context = operatorNavigatorKey.currentContext;
  if (context != null) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      const SnackBar(
        content: Text(
          'Sesi Anda telah berakhir atau tidak valid. Silakan masuk kembali.',
        ),
        backgroundColor: Color(0xFFD32F2F),
      ),
    );
  }
}

void navigateOperatorTab(
  BuildContext context, {
  required int currentIndex,
  required int targetIndex,
  String? operatorName,
}) {
  if (targetIndex == currentIndex) return;

  late final Widget destination;
  switch (targetIndex) {
    case 0:
      destination = DashboardPage(operatorName: operatorName);
    case 1:
      destination = ManajemenKampanyePage(operatorName: operatorName);
    case 2:
      destination = PemasukanDanaPage(operatorName: operatorName);
    case 3:
      destination = CatatanPengeluaranPage(operatorName: operatorName);
    default:
      return;
  }

  Navigator.of(context).pushReplacement(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, secondaryAnimation) => destination,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}
