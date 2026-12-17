import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/operator_registration_service.dart';
import '../widgets/operator_registration_widgets.dart';
import 'operator_registration_form_screen.dart';

class OperatorRegistrationRejectedScreen extends StatelessWidget {
  final VoidCallback? onBackToHome;

  const OperatorRegistrationRejectedScreen({
    super.key,
    this.onBackToHome,
  });

  void _goHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    onBackToHome?.call();
  }

  void _reRegister(BuildContext context) {
    OperatorRegistrationService.instance.resetToForm();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => OperatorRegistrationFormScreen(
          onBackToHome: onBackToHome,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reason = OperatorRegistrationService.instance.rejectionReason;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: buildOperatorRegistrationAppBar(context),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Red Person-X Badge
              Center(
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFAD2D2),
                    shape: BoxShape.circle,
                  ),
                  child: const Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: Icon(
                          Icons.person_rounded,
                          color: Color(0xFFC62828),
                          size: 34,
                        ),
                      ),
                      Positioned(
                        right: 13,
                        top: 20,
                        child: Icon(
                          Icons.close_rounded,
                          color: Color(0xFFC62828),
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Pendaftaran Ditolak',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E192B),
                ),
              ),
              const SizedBox(height: 18),

              // Alasan Penolakan Card
              OperatorInfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Alasan Penolakan',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      reason,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF6B657B),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              const Text(
                'Perbaiki data atau dokumen sesuai alasan di atas, lalu daftar ulang.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF4A4559),
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 22),

              // Daftar Ulang Primary Button
              OperatorPrimaryButton(
                label: 'Daftar Ulang',
                onPressed: () => _reRegister(context),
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
