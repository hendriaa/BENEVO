import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/auth_session.dart';
import '../services/operator_registration_service.dart';
import '../widgets/operator_login_required_view.dart';
import '../widgets/operator_registration_widgets.dart';
import 'operator_registration_pending_screen.dart';

class OperatorRegistrationFormScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final bool isAnonymous;

  const OperatorRegistrationFormScreen({
    super.key,
    this.onBackToHome,
    this.isAnonymous = false,
  });

  @override
  State<OperatorRegistrationFormScreen> createState() =>
      _OperatorRegistrationFormScreenState();
}

class _OperatorRegistrationFormScreenState
    extends State<OperatorRegistrationFormScreen> {
  final _nameController = TextEditingController();
  final _nikController = TextEditingController();
  final _phoneController = TextEditingController();

  String? _ktpFileName;
  String? _kkFileName;
  bool _agreedToPolicy = false;

  @override
  void initState() {
    super.initState();
    final service = OperatorRegistrationService.instance;
    if (service.fullName != null) {
      _nameController.text = service.fullName!;
    }
    if (service.nik != null) {
      _nikController.text = service.nik!;
    }
    if (service.phoneNumber != null) {
      _phoneController.text = service.phoneNumber!;
    }
    _ktpFileName = service.ktpFileName;
    _kkFileName = service.kkFileName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nikController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _pickDocument({required bool isKtp}) {
    final docTitle = isKtp ? 'KTP' : 'Kartu Keluarga';
    final defaultFile = isKtp ? 'foto_ktp.jpg' : 'foto_kartu_keluarga.jpg';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Unggah Dokumen $docTitle',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E192B),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pilih sumber dokumen (JPG, PNG, PDF)',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF757185),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEDE8F8),
                  child: Icon(
                    Icons.photo_library_outlined,
                    color: Color(0xFF4E2E9A),
                  ),
                ),
                title: const Text(
                  'Pilih dari Galeri',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    if (isKtp) {
                      _ktpFileName = defaultFile;
                    } else {
                      _kkFileName = defaultFile;
                    }
                  });
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEDE8F8),
                  child: Icon(
                    Icons.camera_alt_outlined,
                    color: Color(0xFF4E2E9A),
                  ),
                ),
                title: const Text(
                  'Ambil Foto Kamera',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    final camFile =
                        isKtp ? 'kamera_ktp.jpg' : 'kamera_kk.jpg';
                    if (isKtp) {
                      _ktpFileName = camFile;
                    } else {
                      _kkFileName = camFile;
                    }
                  });
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEDE8F8),
                  child: Icon(
                    Icons.picture_as_pdf_outlined,
                    color: Color(0xFF4E2E9A),
                  ),
                ),
                title: const Text(
                  'Pilih Dokumen PDF',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    final pdfFile = isKtp ? 'dokumen_ktp.pdf' : 'dokumen_kk.pdf';
                    if (isKtp) {
                      _ktpFileName = pdfFile;
                    } else {
                      _kkFileName = pdfFile;
                    }
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFD32F2F),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  bool get _isAccessBlocked =>
      widget.isAnonymous || !AuthSession.instance.isRegisteredDonatur;

  void _submitForm() {
    if (_isAccessBlocked) {
      _showError(
        'Silakan login terlebih dahulu untuk mendaftar menjadi Operator.',
      );
      return;
    }
    if (_nameController.text.trim().isEmpty) {
      _showError('Nama Lengkap wajib diisi');
      return;
    }
    if (_nikController.text.trim().isEmpty) {
      _showError('NIK wajib diisi');
      return;
    }
    if (_phoneController.text.trim().isEmpty) {
      _showError('No. Handphone wajib diisi');
      return;
    }
    if (_ktpFileName == null) {
      _showError('Silakan unggah dokumen KTP');
      return;
    }
    if (_kkFileName == null) {
      _showError('Silakan unggah dokumen Kartu Keluarga');
      return;
    }
    if (!_agreedToPolicy) {
      _showError('Anda harus menyetujui peraturan dan kebijakan aplikasi');
      return;
    }

    final submitted = OperatorRegistrationService.instance.submitRegistration(
      fullName: _nameController.text,
      nik: _nikController.text,
      phoneNumber: _phoneController.text,
      ktpFileName: _ktpFileName!,
      kkFileName: _kkFileName!,
    );
    if (!submitted) {
      _showError(
        'Silakan login terlebih dahulu untuk mendaftar menjadi Operator.',
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => OperatorRegistrationPendingScreen(
          onBackToHome: widget.onBackToHome,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthSession.instance,
      builder: (context, _) {
        if (_isAccessBlocked) {
          return OperatorLoginRequiredView(onBackToHome: widget.onBackToHome);
        }

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: Colors.white,
            appBar: buildOperatorRegistrationAppBar(context),
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Syarat Menjadi Operator Card
                  OperatorInfoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Syarat Menjadi Operator',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF582DA1),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildRichRule(
                          children: const [
                            TextSpan(text: '1. Operator '),
                            TextSpan(
                              text: 'wajib',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(
                              text:
                                  ' membuat kampanye. Jika tidak membuat kampanye selama 3 hari, akun ',
                            ),
                            TextSpan(
                              text: 'dihapus',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: ' dan tidak lagi menjadi operator.'),
                          ],
                        ),
                        const SizedBox(height: 4),
                        _buildPlainRule(
                          '2. Menyetujui peraturan dan kebijakan aplikasi.',
                        ),
                        const SizedBox(height: 4),
                        _buildPlainRule(
                          '3. Mengunggah KTP dan KK (dokumen atau gambar).',
                        ),
                        const SizedBox(height: 4),
                        _buildPlainRule(
                          '4. Mengisi form data diri dengan benar.',
                        ),
                        const SizedBox(height: 4),
                        _buildRichRule(
                          children: const [
                            TextSpan(text: '5. Wajib memiliki rekening Bank '),
                            TextSpan(
                              text: 'Mandiri, BCA',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: ' dan '),
                            TextSpan(
                              text: 'BNI',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Data Diri*
                  _buildSectionTitle('Data Diri'),
                  const SizedBox(height: 10),
                  _buildFieldLabel('Nama Lengkap'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: _nameController,
                    hintText: 'Sesuai KTP',
                  ),
                  const SizedBox(height: 12),

                  _buildFieldLabel('NIK'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: _nikController,
                    hintText: 'Sesuai KTP',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),

                  _buildFieldLabel('No. Handphone'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: _phoneController,
                    hintText: '+62',
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 18),

                  // Dokumen*
                  _buildSectionTitle('Dokumen'),
                  const SizedBox(height: 10),
                  _buildFieldLabel('KTP'),
                  const SizedBox(height: 6),
                  _buildUploadBox(
                    fileName: _ktpFileName,
                    onTap: () => _pickDocument(isKtp: true),
                  ),
                  const SizedBox(height: 12),

                  _buildFieldLabel('Kartu Keluarga'),
                  const SizedBox(height: 6),
                  _buildUploadBox(
                    fileName: _kkFileName,
                    onTap: () => _pickDocument(isKtp: false),
                  ),

                  const SizedBox(height: 14),

                  // Policy Checkbox
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: Checkbox(
                          value: _agreedToPolicy,
                          activeColor: const Color(0xFF582DA1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          side: const BorderSide(
                            color: Color(0xFF7D7692),
                            width: 1.5,
                          ),
                          onChanged: (val) {
                            setState(() {
                              _agreedToPolicy = val ?? false;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _agreedToPolicy = !_agreedToPolicy;
                            });
                          },
                          child: const Text(
                            'Saya menyetujui peraturan dan kebijakan aplikasi',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF333333),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Kirim Pendaftaran Button
                  OperatorPrimaryButton(
                    label: 'Kirim Pendaftaran',
                    onPressed: _submitForm,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRichRule({required List<InlineSpan> children}) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 11.5,
          color: Color(0xFF4A4559),
          height: 1.4,
        ),
        children: children,
      ),
    );
  }

  Widget _buildPlainRule(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11.5,
        color: Color(0xFF4A4559),
        height: 1.4,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return RichText(
      text: TextSpan(
        text: title,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1E192B),
        ),
        children: const [
          TextSpan(
            text: '*',
            style: TextStyle(
              color: Color(0xFFD32F2F),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: Color(0xFF333333),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontSize: 13,
        color: Color(0xFF1E192B),
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontSize: 12.5,
          color: Color(0xFF9E98B0),
        ),
        filled: true,
        fillColor: const Color(0xFFECE8F4),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD8CEE8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD8CEE8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4E2E9A), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildUploadBox({
    required String? fileName,
    required VoidCallback onTap,
  }) {
    final hasFile = fileName != null && fileName.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedRectPainter(
          color: hasFile ? const Color(0xFF582DA1) : const Color(0xFFC9BFE0),
          radius: 8,
        ),
        child: Container(
          width: double.infinity,
          height: 82,
          decoration: BoxDecoration(
            color: const Color(0xFFEFEBF7),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                hasFile
                    ? Icons.check_circle_rounded
                    : Icons.file_upload_outlined,
                color: hasFile
                    ? const Color(0xFF1B9E28)
                    : const Color(0xFF8C85A0),
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                hasFile ? fileName : 'Unggah',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: hasFile ? FontWeight.w600 : FontWeight.w500,
                  color: hasFile
                      ? const Color(0xFF1E192B)
                      : const Color(0xFF7D7692),
                ),
              ),
              if (!hasFile) ...[
                const SizedBox(height: 2),
                const Text(
                  '(JPG, PNG, PDF)',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF9E98B0),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedRectPainter({
    required this.color,
    this.radius = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 5.0;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
