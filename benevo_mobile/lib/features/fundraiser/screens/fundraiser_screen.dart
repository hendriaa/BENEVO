import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../../../core/constants/colors.dart';
import '../../../core/services/auth_session.dart';

enum _OperatorRegStep {
  landing,
  form,
  pending,
  rejected,
  approved,
  modeOperator,
}

class FundraiserScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const FundraiserScreen({
    super.key,
    this.onBackToHome,
  });

  @override
  State<FundraiserScreen> createState() => _FundraiserScreenState();
}

class _FundraiserScreenState extends State<FundraiserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nikController = TextEditingController();
  final _phoneController = TextEditingController();

  _OperatorRegStep _step = _OperatorRegStep.landing;
  bool _agreed = true;
  bool _isSubmitting = false;
  String? _ktpFileName;
  String? _kkFileName;
  String _rejectionReason =
      'Gambar dan Foto KTP buram, dan Gambar Kartu Keluarga tidak valid';

  @override
  void initState() {
    super.initState();
    final session = AuthSession.instance;
    if (session.userName != null && session.userName!.isNotEmpty) {
      _nameController.text = session.userName!;
    }
    _fetchRegistrationStatus();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nikController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _fetchRegistrationStatus() async {
    final token = AuthSession.instance.token;
    if (token == null || token.isEmpty) return;

    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/operator-registration/status');
      final res = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 12));

      if (!mounted || res.statusCode != 200) return;
      final decoded = jsonDecode(res.body);
      final data = decoded is Map<String, dynamic> ? decoded['data'] : null;
      if (data is Map<String, dynamic>) {
        final status = data['status'] as String?;
        setState(() {
          if (status == 'approved') {
            _step = _OperatorRegStep.approved;
          } else if (status == 'pending') {
            _step = _OperatorRegStep.pending;
          }
        });
      }
    } catch (_) {
      // Tetap tampilkan landing jika offline/test
    }
  }

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap setujui peraturan dan kebijakan aplikasi'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final token = AuthSession.instance.token;
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login terlebih dahulu untuk mendaftar sebagai operator.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/operator-registration');
      final res = await http
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'name': _nameController.text.trim(),
              'nik': _nikController.text.trim(),
              'phone': _phoneController.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;
      if (res.statusCode == 200 || res.statusCode == 201) {
        setState(() => _step = _OperatorRegStep.pending);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pendaftaran operator berhasil dikirim.'),
            backgroundColor: AppColors.primary,
          ),
        );
      } else {
        String msg = 'Gagal mengirim pendaftaran (${res.statusCode})';
        try {
          final decoded = jsonDecode(res.body);
          if (decoded is Map<String, dynamic> && decoded['message'] is String) {
            msg = decoded['message'] as String;
          }
        } catch (_) {}
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat terhubung ke server.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _goBackOrHome() {
    if (_step == _OperatorRegStep.form) {
      setState(() => _step = _OperatorRegStep.landing);
      return;
    }
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _step == _OperatorRegStep.modeOperator
        ? 'Mode Operator'
        : 'Daftar menjadi Operator';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 28),
          onPressed: _goBackOrHome,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: switch (_step) {
        _OperatorRegStep.landing => _buildLanding(isOperatorMode: false),
        _OperatorRegStep.modeOperator => _buildLanding(isOperatorMode: true),
        _OperatorRegStep.form => _buildForm(),
        _OperatorRegStep.pending => _buildPending(),
        _OperatorRegStep.rejected => _buildRejected(),
        _OperatorRegStep.approved => _buildApproved(),
      },
    );
  }

  Widget _buildLanding({required bool isOperatorMode}) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF6B3FA0),
            Color(0xFF9F7AC7),
            Color(0xFFE7DCF4),
            Colors.white,
          ],
          stops: [0.0, 0.45, 0.85, 1.0],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/fundraiser_hero.png',
              height: 180,
              errorBuilder: (_, _, _) => const Icon(
                Icons.volunteer_activism_rounded,
                size: 110,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Buat dan Salurkan Donasi\ndari Kampanye mu!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Jadilah operator yang amanah dan bermanfaat',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: isOperatorMode ? double.infinity : 180,
              height: 44,
              child: ElevatedButton(
                onPressed: () {
                  if (isOperatorMode) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Mode Operator aktif!'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  } else {
                    setState(() => _step = _OperatorRegStep.form);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  isOperatorMode ? 'Masuk Sebagai Operator' : 'Daftar Sekarang',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF9FD),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFDED4EC)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Syarat Menjadi Operator',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '1. Operator wajib membuat kampanye. Jika tidak membuat kampanye selama 3 hari, akun dihapus dan tidak lagi menjadi operator.\n'
                    '2. Menyetujui peraturan dan kebijakan aplikasi.\n'
                    '3. Mengunggah KTP dan KK (dokumen atau gambar).\n'
                    '4. Mengisi form data diri dengan benar.\n'
                    '5. Wajib memiliki rekening Bank Mandiri, BCA dan BNI.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Data Diri*',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                hintText: 'Sesuai KTP',
                filled: true,
                fillColor: Color(0xFFF3EFF8),
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _nikController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'NIK',
                hintText: 'Sesuai KTP',
                filled: true,
                fillColor: Color(0xFFF3EFF8),
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'NIK wajib diisi' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'No. Handphone',
                hintText: '+62',
                filled: true,
                fillColor: Color(0xFFF3EFF8),
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'No. HP wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            const Text(
              'Dokumen*',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 8),
            _buildUploadBox(
              label: 'KTP',
              fileName: _ktpFileName,
              onTap: () => setState(() => _ktpFileName = 'KTP_PENDAFTAR.jpg'),
            ),
            const SizedBox(height: 10),
            _buildUploadBox(
              label: 'Kartu Keluarga',
              fileName: _kkFileName,
              onTap: () => setState(() => _kkFileName = 'KK_PENDAFTAR.pdf'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Checkbox(
                  value: _agreed,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                ),
                const Expanded(
                  child: Text(
                    'Saya menyetujui peraturan dan kebijakan aplikasi',
                    style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitRegistration,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Kirim Pendaftaran',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadBox({
    required String label,
    required String? fileName,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF3EFF8),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            const Icon(Icons.upload_rounded, color: AppColors.textSecondary),
            const SizedBox(height: 4),
            Text(
              fileName ?? 'Unggah $label (JPG, PNG, PDF)',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPending() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.primary,
            child: Icon(Icons.access_time_rounded, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 16),
          const Text(
            'Menunggu Tinjauan Admin',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pendaftaran Anda sudah terkirim. Admin sedang meninjau data dan dokumen Anda.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: _goBackOrHome,
              child: const Text('Kembali ke Beranda'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRejected() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Color(0xFFFEE4E2),
            child: Icon(Icons.person_off_rounded, color: Color(0xFFD92D20), size: 30),
          ),
          const SizedBox(height: 16),
          const Text(
            'Pendaftaran Ditolak',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFFD92D20),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EFF8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Alasan Penolakan:\n$_rejectionReason',
              style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () => setState(() => _step = _OperatorRegStep.form),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Daftar Ulang'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: _goBackOrHome,
              child: const Text('Kembali ke Beranda'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApproved() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Color(0xFFD1FADF),
            child: Icon(Icons.verified_user_rounded, color: Color(0xFF12B76A), size: 30),
          ),
          const SizedBox(height: 16),
          const Text(
            'Pendaftaran Disetujui',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF12B76A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Selamat, Anda sekarang Operator. Anda dapat membuat kampanye mulai sekarang.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () => setState(() => _step = _OperatorRegStep.modeOperator),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Masuk sebagai Operator'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: _goBackOrHome,
              child: const Text('Kembali ke Beranda'),
            ),
          ),
        ],
      ),
    );
  }
}
