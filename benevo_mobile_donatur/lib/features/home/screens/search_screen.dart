import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/services/campaign_service.dart';
import '../../donation/models/campaign_model.dart';
import '../../donation/screens/campaign_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  List<ApiCampaignItem>? _apiResults;
  List<ApiCampaignItem>? _recommendedCampaigns;
  String? _searchError;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    try {
      final items = await CampaignService.instance.getCampaigns(limit: 5);
      if (!mounted || items.isEmpty) return;
      setState(() {
        _recommendedCampaigns = items;
      });
    } catch (_) {
      // Tetap gunakan fallback jika offline/test
    }
  }

  final List<String> _recentSearches = [
    'Pengobatan Balita',
    'DARURAT Bantu Korban Gempa NTT',
    'Infrastruktur Jalan Desa',
  ];

  final List<String> _keywordChips = [
    'Balita',
    'Palestina',
    'Yatim',
    'Petani',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _removeRecentSearch(int index) {
    setState(() {
      _recentSearches.removeAt(index);
    });
  }

  void _clearAllRecentSearches() {
    setState(() {
      _recentSearches.clear();
    });
  }

  void _applyQuery(String value, {bool saveHistory = false}) {
    final trimmed = value.trim();
    setState(() {
      _query = trimmed;
      if (trimmed.isEmpty) {
        _apiResults = null;
      }
      if (saveHistory && trimmed.isNotEmpty) {
        _recentSearches.remove(trimmed);
        _recentSearches.insert(0, trimmed);
      }
    });
    if (trimmed.isNotEmpty) {
      _fetchSearchResults(trimmed);
    }
  }

  Future<void> _fetchSearchResults(String keyword) async {
    setState(() => _searchError = null);
    try {
      final items = await CampaignService.instance.getCampaigns(cari: keyword);
      if (!mounted || _query != keyword) return;
      setState(() {
        _apiResults = items;
      });
    } catch (e) {
      if (!mounted || _query != keyword) return;
      setState(() {
        _apiResults = const [];
        _searchError = e.toString();
      });
    }
  }

  List<ApiCampaignItem> get _searchResults => _apiResults ?? const [];

  @override
  Widget build(BuildContext context) {
    final results = _query.isEmpty ? const <ApiCampaignItem>[] : _searchResults;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Container(
          height: 38,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            controller: _searchController,
            autofocus: false,
            textInputAction: TextInputAction.search,
            onChanged: (value) => _applyQuery(value),
            onSubmitted: (value) => _applyQuery(value, saveHistory: true),
            decoration: InputDecoration(
              hintText: 'cari yang ingin kamu bantu',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: Color(0xFF9E98A8),
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF9E98A8),
                size: 20,
              ),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Color(0xFF9E98A8),
                      ),
                      onPressed: () {
                        _searchController.clear();
                        _applyQuery('');
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 9),
            ),
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: _query.isNotEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hasil Pencarian "$_query"',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_searchError != null)
                      Center(
                        child: Column(
                          children: [
                            Text(
                              _searchError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.redAccent),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: () => _fetchSearchResults(_query),
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      )
                    else if (results.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'Kampanye tidak ditemukan. Coba kata kunci lain.',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      )
                    else
                      ...results.map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildRecommendationItem(
                            imagePath: c.coverImageUrl ?? 'assets/images/campaigns/s2_ntt.png',
                            title: c.title,
                            organizer: c.penggalang ?? 'Benevo',
                            onTap: () => _openApiCampaign(c),
                          ),
                        ),
                      ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              // 1. RIWAYAT PENCARIAN
              const Text(
                'Riwayat Pencarian',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2C2438),
                ),
              ),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pencarian Terakhir',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2C2438),
                    ),
                  ),
                  if (_recentSearches.isNotEmpty)
                    GestureDetector(
                      onTap: _clearAllRecentSearches,
                      child: const Text(
                        'Hapus Semua',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Recent searches list
              if (_recentSearches.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'Tidak ada pencarian terakhir',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF9E98A8)),
                  ),
                )
              else
                Column(
                  children: List.generate(_recentSearches.length, (index) {
                    final item = _recentSearches[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                _searchController.text = item;
                                _applyQuery(item);
                              },
                              child: Text(
                                item,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF5A5265),
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _removeRecentSearch(index),
                            child: const Padding(
                              padding: EdgeInsets.all(4.0),
                              child: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: Color(0xFF9E98A8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),

              const SizedBox(height: 18),

              // Terakhir Dilihat
              const Text(
                'Terakhir Dilihat',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2C2438),
                ),
              ),
              const SizedBox(height: 10),

              // Horizontal thumbnail list
              SizedBox(
                height: 64,
                child: _recommendedCampaigns != null &&
                        _recommendedCampaigns!.isNotEmpty
                    ? ListView(
                        scrollDirection: Axis.horizontal,
                        children: _recommendedCampaigns!
                            .take(3)
                            .map(
                              (c) => _buildRecentThumbnail(
                                c.coverImageUrl ??
                                    'assets/images/campaigns/s2_ntt.png',
                                () => _openApiCampaign(c),
                              ),
                            )
                            .toList(),
                      )
                    : ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildRecentThumbnail(
                            'assets/images/campaigns/s2_ntt.png',
                            () => _openCampaign(
                                'DARURAT!!! WARGA NTT BUTUH PERTOLONGAN'),
                          ),
                          _buildRecentThumbnail(
                            'assets/images/campaigns/c1_jalan.png',
                            () => _openCampaign('Pengecoran Jalan Desa Purukan'),
                          ),
                          _buildRecentThumbnail(
                            'assets/images/campaigns/c2_bayi.png',
                            () => _openCampaign('Pengobatan Bayi Stunting'),
                          ),
                        ],
                      ),
              ),

              const SizedBox(height: 24),
              const Divider(height: 1, thickness: 1, color: Color(0xFFECE7F4)),
              const SizedBox(height: 20),

              // 2. PENCARIAN PILIHAN
              const Text(
                'Pencarian Pilihan',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2C2438),
                ),
              ),
              const SizedBox(height: 10),

              const Text(
                'Kata Kunci',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF867E94),
                ),
              ),
              const SizedBox(height: 8),

              // Keyword chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _keywordChips.map((chip) {
                  return GestureDetector(
                    onTap: () {
                      _searchController.text = chip;
                      _applyQuery(chip, saveHistory: true);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFD6D2DE),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        chip,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4A4254),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 18),

              // Recommendation Items
              if (_recommendedCampaigns != null &&
                  _recommendedCampaigns!.isNotEmpty)
                ..._recommendedCampaigns!.take(3).map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildRecommendationItem(
                          imagePath: c.coverImageUrl ??
                              'assets/images/campaigns/s2_ntt.png',
                          title: c.title,
                          organizer: c.penggalang ?? 'Benevo',
                          onTap: () => _openApiCampaign(c),
                        ),
                      ),
                    )
              else ...[
                _buildRecommendationItem(
                  imagePath: 'assets/images/campaigns/s5_petani.png',
                  title: 'Dukung Petani Perempuan Indonesia Berdaya',
                  onTap: () =>
                      _openCampaign('Dukung Petani Perempuan Indonesia Berdaya'),
                ),
                const SizedBox(height: 10),
                _buildRecommendationItem(
                  imagePath: 'assets/images/campaigns/s5_pendidikan.png',
                  title: 'Bantu Akses Pendidikan Anak di NTT',
                  onTap: () =>
                      _openCampaign('Bantu Akses Pendidikan Anak di NTT'),
                ),
                const SizedBox(height: 10),
                _buildRecommendationItem(
                  imagePath: 'assets/images/campaigns/s5_palestina.png',
                  title: 'Sembako Selamatkan Saudara kita di Palestina',
                  onTap: () =>
                      _openCampaign('Sembako Selamatkan Saudara kita di Palestina'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentThumbnail(String path, VoidCallback onTap) {
    final isNetwork = path.startsWith('http://') || path.startsWith('https://');
    final fallback = Container(
      color: const Color(0xFFE8E4F0),
      child: const Icon(Icons.image_outlined, color: Colors.grey),
    );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 88,
        height: 64,
        margin: const EdgeInsets.only(right: 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: isNetwork
              ? Image.network(
                  path,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => fallback,
                )
              : Image.asset(
                  path,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => fallback,
                ),
        ),
      ),
    );
  }

  Widget _buildRecommendationItem({
    required String imagePath,
    required String title,
    String organizer = 'Benevo',
    required VoidCallback onTap,
  }) {
    final isNetwork =
        imagePath.startsWith('http://') || imagePath.startsWith('https://');
    final fallback = Container(
      width: 72,
      height: 48,
      color: const Color(0xFFE8E4F0),
      child: const Icon(Icons.image, color: Colors.grey),
    );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: isNetwork
                  ? Image.network(
                      imagePath,
                      width: 72,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => fallback,
                    )
                  : Image.asset(
                      imagePath,
                      width: 72,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => fallback,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2C2438),
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        organizer,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(
                        Icons.verified_rounded,
                        color: AppColors.primary,
                        size: 13,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openApiCampaign(ApiCampaignItem item) {
    final campaign = CampaignModel(
      id: item.campaignId.toString(),
      title: item.title,
      category: (item.categoryName ?? 'KAMPANYE').toUpperCase(),
      imageUrl: item.coverImageUrl ?? 'assets/images/campaigns/s2_ntt.png',
      currentAmount: item.danaTerkumpul,
      targetAmount: item.targetAmount > 0 ? item.targetAmount : 1,
      donorsCount: item.jumlahDonatur,
      updatesCount: 0,
      disbursementsCount: 0,
      organizerName: item.penggalang ?? 'Benevo',
      organizerAvatarUrl: 'assets/images/aktivis_avatar.png',
      storyDate: '-',
      storyContent: '',
      urgentNeeds: const [],
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CampaignDetailScreen(campaign: campaign),
      ),
    );
  }

  void _openCampaign(
    String title, {
    String? id,
    String? image,
    String? organizer,
  }) {
    final campaign = (id != null && int.tryParse(id) != null)
        ? CampaignModel(
            id: id,
            title: title,
            category: 'KAMPANYE',
            imageUrl: image ?? 'assets/images/campaigns/s2_ntt.png',
            currentAmount: 0,
            targetAmount: 1,
            donorsCount: 0,
            updatesCount: 0,
            disbursementsCount: 0,
            organizerName: organizer ?? 'Benevo',
            organizerAvatarUrl: 'assets/images/aktivis_avatar.png',
            storyDate: '-',
            storyContent: '',
            urgentNeeds: const [],
          )
        : null;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CampaignDetailScreen(campaign: campaign),
      ),
    );
  }
}
