import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_colors.dart';
import '../models/campaign_management_item.dart';
import '../models/disbursement_request.dart';
import '../models/operator_dashboard_data.dart';
import '../widgets/bank_method_badge.dart';
import '../widgets/benevo_logo.dart';
import 'status_pencairan_dana_page.dart';

class PencairanDanaPage extends StatefulWidget {
  final CampaignManagementItem campaign;

  const PencairanDanaPage({
    super.key,
    required this.campaign,
  });

  @override
  State<PencairanDanaPage> createState() => _PencairanDanaPageState();
}

class _PencairanDanaPageState extends State<PencairanDanaPage> {
  static const List<String> _bankOptions = [
    'BCA (VA)',
    'Mandiri (VA)',
    'BNI (VA)',
  ];

  static const List<SupportingDocument> _dummyDocuments = [
    SupportingDocument(
      fileName: 'Rincian harga pemesanan barang.pdf',
      fileSize: '1.2 MB',
      fileType: 'PDF',
    ),
    SupportingDocument(
      fileName: 'Pengaduk_semen.png',
      fileSize: '1.2 MB',
      fileType: 'PNG',
    ),
  ];

  final _accountController = TextEditingController();
  final _ownerController = TextEditingController();
  final _purposeController = TextEditingController();
  final _newsController = TextEditingController();

  String? _selectedBank;
  final List<SupportingDocument> _documents = [];
  bool _isAgreed = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  @override
  void dispose() {
    _accountController.dispose();
    _ownerController.dispose();
    _purposeController.dispose();
    _newsController.dispose();
    super.dispose();
  }

  Future<void> _openBankMenu(BuildContext fieldContext) async {
    final RenderBox button = fieldContext.findRenderObject()! as RenderBox;
    final RenderBox overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;

    final Offset topLeft =
        button.localToGlobal(Offset.zero, ancestor: overlay);
    final double menuWidth = button.size.width;
    final RelativeRect position = RelativeRect.fromLTRB(
      topLeft.dx,
      topLeft.dy + button.size.height + 2,
      overlay.size.width - (topLeft.dx + menuWidth),
      0,
    );

    final List<PopupMenuEntry<String>> entries = [];
    for (int i = 0; i < _bankOptions.length; i++) {
      final option = _bankOptions[i];
      entries.add(
        PopupMenuItem<String>(
          value: option,
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              BankMethodBadge(bankLabel: option),
              const SizedBox(width: 8),
              Text(
                option,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
      if (i < _bankOptions.length - 1) {
        entries.add(const PopupMenuDivider(height: 1));
      }
    }

    final selected = await showMenu<String>(
      context: context,
      position: position,
      color: AppColors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE0DCEB), width: 1),
      ),
      constraints: BoxConstraints(
        minWidth: menuWidth,
        maxWidth: menuWidth,
      ),
      items: entries,
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedBank = selected;
      });
    }
  }

  void _attachSampleDocuments() {
    setState(() {
      _documents
        ..clear()
        ..addAll(_dummyDocuments);
    });
  }

  void _removeDocument(int index) {
    setState(() {
      _documents.removeAt(index);
    });
  }

  void _submitDisbursement() {
    if (_selectedBank == null) {
      _showError('Silakan pilih metode bank rekening tujuan.');
      return;
    }
    if (_accountController.text.trim().isEmpty) {
      _showError('Nomor rekening / Virtual Account tidak boleh kosong.');
      return;
    }
    if (_ownerController.text.trim().isEmpty) {
      _showError('Nama pemilik metode pembayaran tidak boleh kosong.');
      return;
    }
    if (_purposeController.text.trim().isEmpty) {
      _showError('Tujuan penggunaan dana tidak boleh kosong.');
      return;
    }
    if (_newsController.text.trim().isEmpty) {
      _showError('Kabar terbaru kampanye tidak boleh kosong.');
      return;
    }
    if (_documents.isEmpty) {
      _showError('Silakan tambahkan minimal 1 dokumen pendukung.');
      return;
    }
    if (!_isAgreed) {
      _showError('Centang pernyataan penggunaan dana terlebih dahulu.');
      return;
    }

    final formattedBank = _selectedBank!.replaceAll(' (VA)', '(VA)');
    final request = DisbursementRequest(
      campaignTitle: widget.campaign.title,
      amount: widget.campaign.collectedAmount,
      bankName: 'Bank - $formattedBank',
      accountNumber: _accountController.text.trim(),
      ownerName: _ownerController.text.trim(),
      purpose: _purposeController.text.trim(),
      updateNews: _newsController.text.trim(),
      documents: List<SupportingDocument>.from(_documents),
      submittedAt: '20/11/2026 10:28',
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => StatusPencairanDanaPage(request: request),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final campaign = widget.campaign;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          _buildTopAppBar(context),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SectionLabel('Kampanye'),
                  const SizedBox(height: 6),
                  _ReadOnlyLavenderBox(text: campaign.title),
                  const SizedBox(height: 12),
                  const _SectionLabel('Jumlah Pencairan'),
                  const SizedBox(height: 6),
                  _ReadOnlyLavenderBox(
                    text:
                        'Rp ${OperatorDashboardData.formatDotNumber(campaign.collectedAmount)}',
                  ),
                  const SizedBox(height: 12),
                  const _SectionLabel('Rekening Tujuan'),
                  const SizedBox(height: 6),
                  const _SubFieldLabel('Bank'),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: 0.58,
                      child: Builder(
                        builder: (fieldContext) {
                          return InkWell(
                            key: const ValueKey('bank_method_dropdown'),
                            onTap: () => _openBankMenu(fieldContext),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              height: 36,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFFDCD8E5),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  if (_selectedBank != null) ...[
                                    BankMethodBadge(bankLabel: _selectedBank!),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        _selectedBank!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ] else
                                    const Expanded(
                                      child: Text(
                                        'Pilih Metode',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  const Icon(
                                    Icons.arrow_drop_down_rounded,
                                    size: 18,
                                    color: AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _SubFieldLabel(
                    _selectedBank == null
                        ? 'Virtual Account / No. Rekening'
                        : 'Virtual Account',
                  ),
                  const SizedBox(height: 4),
                  _CompactOutlinedField(
                    fieldKey: const ValueKey('account_number_field'),
                    controller: _accountController,
                    hintText: 'Isi dengan relevan',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                  const _SubFieldLabel('Nama pemilik metode pembayaran'),
                  const SizedBox(height: 4),
                  _CompactOutlinedField(
                    fieldKey: const ValueKey('owner_name_field'),
                    controller: _ownerController,
                    hintText: 'Nama sesuai bank',
                  ),
                  const SizedBox(height: 14),
                  const _SectionLabel('Tujuan Penggunaan'),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE8F5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: TextField(
                      key: const ValueKey('purpose_field'),
                      controller: _purposeController,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _SectionLabel('Perbarui Kabar terbaru kampanye'),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE8F5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          key: const ValueKey('update_news_field'),
                          controller: _newsController,
                          minLines: 4,
                          maxLines: null,
                          maxLength: 1000,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.38,
                            color: AppColors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            counterText: '',
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${_newsController.text.length}/1000',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryIndigo,
                      ),
                      children: [
                        TextSpan(text: 'Dokumen pendukung'),
                        TextSpan(
                          text: '*',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_documents.isEmpty)
                    InkWell(
                      key: const ValueKey('add_document_button'),
                      onTap: _attachSampleDocuments,
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDE8F5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          '+ Tambah dokumen (PDF/JPG, maks. 5 file • 2 MB per file)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    Column(
                      children: List.generate(_documents.length, (index) {
                        final doc = _documents[index];
                        return Container(
                          margin: EdgeInsets.only(
                            bottom: index < _documents.length - 1 ? 8 : 0,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE8F5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              DocumentTypeBadge(fileType: doc.fileType),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doc.fileName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryIndigo,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      doc.fileSize,
                                      style: const TextStyle(
                                        fontSize: 9.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                key: ValueKey('remove_doc_$index'),
                                onTap: () => _removeDocument(index),
                                borderRadius: BorderRadius.circular(12),
                                child: const Icon(
                                  Icons.cancel_rounded,
                                  size: 16,
                                  color: Color(0xFF8C84A0),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          key: const ValueKey('agreement_checkbox'),
                          value: _isAgreed,
                          onChanged: (value) {
                            setState(() {
                              _isAgreed = value ?? false;
                            });
                          },
                          activeColor: AppColors.primary,
                          checkColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          side: const BorderSide(
                            color: Color(0xFF615B6F),
                            width: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Saya menyatakan dana digunakan sesuai tujuan kampanye dan akan dicatat di Catatan Pengeluaran Donasi.',
                          style: TextStyle(
                            fontSize: 9.5,
                            height: 1.35,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            key: const ValueKey('batal_pencairan_button'),
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.white,
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(
                                color: AppColors.primary,
                                width: 1.3,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Batal',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            key: const ValueKey('submit_pencairan_button'),
                            onPressed: _submitDisbursement,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Ajukan Pencairan',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopAppBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFECEAF2),
            width: 1,
          ),
        ),
      ),
      child: const Row(
        children: [
          BenevoLogo(
            size: 30,
            borderRadius: 8,
            showShadow: false,
            transparentBackground: false,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pengajuan Pencairan Dana',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryIndigo,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryIndigo,
      ),
    );
  }
}

class _SubFieldLabel extends StatelessWidget {
  final String text;

  const _SubFieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _ReadOnlyLavenderBox extends StatelessWidget {
  final String text;

  const _ReadOnlyLavenderBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEDE8F5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: Color(0xFF9A95A6),
        ),
      ),
    );
  }
}

class _CompactOutlinedField extends StatelessWidget {
  final Key? fieldKey;
  final TextEditingController controller;
  final String hintText;
  final TextInputType keyboardType;

  const _CompactOutlinedField({
    this.fieldKey,
    required this.controller,
    required this.hintText,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.58,
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: const Color(0xFFDCD8E5),
              width: 1,
            ),
          ),
          alignment: Alignment.centerLeft,
          child: TextField(
            key: fieldKey,
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              hintText: hintText,
              hintStyle: const TextStyle(
                fontSize: 10.5,
                color: Color(0xFFB5B0C0),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
