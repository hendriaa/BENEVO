import 'package:flutter/material.dart';
import 'config/app_colors.dart';
import 'pages/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BenevoOperatorApp());
}

class BenevoOperatorApp extends StatelessWidget {
  const BenevoOperatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BENEVO Operator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        splashFactory: InkRipple.splashFactory,
        scaffoldBackgroundColor: AppColors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
