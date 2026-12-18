import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/colors.dart';

class ShareCampaignBottomSheet extends StatefulWidget {
  final String campaignTitle;
  final Future<String> Function() loadShareUrl;

  const ShareCampaignBottomSheet({
    super.key,
    required this.campaignTitle,
    required this.loadShareUrl,
  });

  static Future<void> show(
    BuildContext context, {
    required String campaignTitle,
    required Future<String> Function() loadShareUrl,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ShareCampaignBottomSheet(
        campaignTitle: campaignTitle,
        loadShareUrl: loadShareUrl,
      ),
    );
  }

  @override
  State<ShareCampaignBottomSheet> createState() =>
      _ShareCampaignBottomSheetState();
}

class _ShareCampaignBottomSheetState extends State<ShareCampaignBottomSheet> {
  String? _shareUrl;
  String? _errorMessage;
  bool _isLoading = true;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _fetchLink();
  }

  Future<void> _fetchLink() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final url = await widget.loadShareUrl();
      if (!mounted) return;
      setState(() {
        _shareUrl = url;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _copyLink() async {
    final url = _shareUrl;
    if (url == null || url.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    setState(() {
      _copied = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Link kampanye berhasil disalin!'),
        backgroundColor: AppColors.primary,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB9A6DE),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Bagikan Kampanye',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF5D3A9E),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFE5FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  widget.campaignTitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF26183B),
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Link Kampanye',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF26183B),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F6FD),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFC8BBE2)),
                ),
                child: _isLoading
                    ? const Row(
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF7B52B8),
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Membuat link kampanye...',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF6E677D),
                            ),
                          ),
                        ],
                      )
                    : _errorMessage != null
                        ? Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFE53935),
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _fetchLink,
                                child: const Text('Coba lagi'),
                              ),
                            ],
                          )
                        : SelectableText(
                            _shareUrl ?? '',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF26183B),
                            ),
                          ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF3E2975),
                          side: const BorderSide(color: Color(0xFFD0C4E4)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Tutup',
                          style: TextStyle(
                            fontSize: 13.5,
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
                      child: ElevatedButton.icon(
                        onPressed:
                            (!_isLoading && _shareUrl != null) ? _copyLink : null,
                        icon: Icon(
                          _copied ? Icons.check_rounded : Icons.copy_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _copied ? 'Link Disalin' : 'Salin Link',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7B52B8),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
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
    );
  }
}
