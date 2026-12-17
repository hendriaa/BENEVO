import 'package:benevo_mobile/features/auth/screens/login_screen.dart';
import 'package:flutter/material.dart';
import '../pages/catatan_pengeluaran_page.dart';
import '../pages/dashboard_page.dart';
import '../pages/manajemen_kampanye_page.dart';
import '../pages/pemasukan_dana_page.dart';

Widget buildOperatorLoginScreen() {
  return LoginScreen(
    initialRole: 'operator',
    onOperatorLoginSuccess: (context, operatorName) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => DashboardPage(operatorName: operatorName),
        ),
      );
    },
  );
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
