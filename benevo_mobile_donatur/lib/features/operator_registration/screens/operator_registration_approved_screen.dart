import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/operator_registration_service.dart';
import '../widgets/operator_registration_widgets.dart';
import 'operator_mode_dashboard_screen.dart';

class OperatorRegistrationApprovedScreen extends StatelessWidget {
  final VoidCallback? onBackToHome;

  const OperatorRegistrationApprovedScreen({
    super.key,
    this.onBackToHome,
  });

  void _goHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    onBackToHome?.call();
  }

  void _enterOperatorMode(BuildContext context) {
    OperatorRegistrationService.instance.switchToOperatorMode();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const OperatorModeDashboardScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: buildOperatorRegistrationAppBar(context),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 36, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Green Person-Check Badge
              Center(
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    color: Color(0xFFA9F5C2),
                    shape: BoxShape.circle,
                  ),
                  child: const Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: Icon(
                          Icons.person_rounded,
                          color: Color(0xFF1B7E3C),
                          size: 34,
                        ),
                      ),
                      Positioned(
                        right: 12,
                        top: 20,
                        child: Icon(
                          Icons.check_rounded,
                          color: Color(0xFF1B7E3C),
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Pendaftaran Disetujui',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E192B),
                ),
              ),
              const SizedBox(height: 8),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Selamat, Anda sekarang Operator. Anda dapat membuat kampanye mulai sekarang.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B657B),
                    height: 1.4,
                  ),
                ),
              ),

              const SizedBox(height: 26),

              // Masuk sebagai Operator Primary Button
              OperatorPrimaryButton(
                label: 'Masuk sebagai Operator',
                onPressed: () => _enterOperatorMode(context),
              ),
              const SizedBox(height: 10),

              // Kembali ke Beranda Outlined Button
              OperatorOutlinedButton(
                label: 'Kembali ke Beranda',
                onPressed: () => _goHome(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
