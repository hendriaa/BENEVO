import 'package:flutter/material.dart';
import 'core/constants/colors.dart';
import 'core/services/auth_service.dart';
import 'features/home/screens/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.restoreSession();
  runApp(const BenevoApp());
}

class BenevoApp extends StatelessWidget {
  const BenevoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Benevo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        splashFactory: InkRipple.splashFactory,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}
