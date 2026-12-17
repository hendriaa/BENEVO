import 'package:benevo_mobile/features/auth/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'config/app_colors.dart';
import 'utils/operator_navigation.dart';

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
      home: SplashScreen(
        nextScreenBuilder: (_) => buildOperatorLoginScreen(),
      ),
    );
  }
}
