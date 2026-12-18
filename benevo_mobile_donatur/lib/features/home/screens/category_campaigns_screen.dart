import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/services/campaign_service.dart';
import '../../donation/models/campaign_model.dart';
import '../../donation/screens/campaign_detail_screen.dart';
import 'sort_screen.dart';

class CategoryCampaignsScreen extends StatefulWidget {
  final String categoryTitle;
  final int? categoryId;

  const CategoryCampaignsScreen({
    super.key,
    this.categoryTitle = 'Bencana Alam',
    this.categoryId,
  });

  @override
  State<CategoryCampaignsScreen> createState() =>
      _CategoryCampaignsScreenState();
}

class _CategoryCampaignsScreenState extends State<CategoryCampaignsScreen> {
  late String _activeCategory;
  int? _activeCategoryId;
  SortOption _currentSort = SortOption.palingMendesak;
  List<ApiCategory> _apiCategories = const [];
  List<Map<String, dynamic>>? _apiCampaigns;
  bool _isLoading = true;
  String? _loadError;

  static const List<String> _categories = [
    'Bencana Alam',
    'Balita & Anak Sakit',
    'Bantuan & Medis',
    'Bantuan Pendidikan',
    'Lingkungan',
    'Kegiatan Sosial',
    'Infrastruktur Umum',
    'Karya Kreatif & Modal Usaha',
    'Panti Asuhan',
    'Tempat Ibadah',
    'Menolong Hewan',
    'Difabel',
  ];

  @override
  void initState() {
    super.initState();
    _activeCategory = widget.categoryTitle;
    _activeCategoryId = widget.categoryId;
    _loadCategoryData();
  }

  String _mapSortToApi(SortOption sort) {
    switch (sort) {
      case SortOption.palingMendesak:
        return 'mendesak';
      case SortOption.palingSesuai:
        return 'sesuai';
      case SortOption.terbaru:
        return 'terbaru';
    }
  }

  String _formatRupiah(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp$buf';
  }

  int? _resolveCategoryIdFromList(List<ApiCategory> cats, String title) {
    final normalized = title.trim().toLowerCase();
    for (final c in cats) {
      if (c.categoryName.trim().toLowerCase() == normalized) {
        return c.categoryId;
      }
    }
    const aliases = <String, String>{
      'bantuan & medis': 'medis & kesehatan',
      'kegiatan sosial': 'sosial',
    };
    final aliasTarget = aliases[normalized];
    if (aliasTarget != null) {
      for (final c in cats) {
        if (c.categoryName.trim().toLowerCase() == aliasTarget) {
          return c.categoryId;
        }
      }
    }
    return null;
  }

  Future<void> _loadCategoryData() async {
    try {
      final cats = await CampaignService.instance.getCategories();
      if (!mounted) return;
      final resolvedId = _activeCategoryId ??
          (cats.isNotEmpty
              ? _resolveCategoryIdFromList(cats, _activeCategory)
              : null);
      setState(() {
        if (cats.isNotEmpty) {
          _apiCategories = cats;
        }
        _activeCategoryId = resolvedId;
      });
    } catch (_) {
      // Offline / test fallback
    }
    await _loadCampaignsFromApi();
  }

  Future<void> _loadCampaignsFromApi() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }
    try {
      final items = await CampaignService.instance.getCampaigns(
        kategori: _activeCategoryId,
        kategoriName: _activeCategoryId == null ? _activeCategory : null,
        urutkan: _mapSortToApi(_currentSort),
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _apiCampaigns = items.map((c) {
          final target = c.targetAmount > 0 ? c.targetAmount : 1;
          return {
            'id': c.campaignId.toString(),
            'title': c.title,
            'category': c.categoryName ?? _activeCategory,
            'image': c.coverImageUrl ?? 'assets/images/campaigns/s2_ntt.png',
            'organizer': c.penggalang ?? 'Benevo',
            'collected': _formatRupiah(c.danaTerkumpul),
            'collectedNum': c.danaTerkumpul,
            'targetNum': target,
            'donorsCount': c.jumlahDonatur,
            'progress': (c.danaTerkumpul / target).clamp(0.0, 1.0),
            'daysLeft': (c.sisaHari ?? 30).toString(),
            'daysLeftNum': c.sisaHari ?? 30,
          };
        }).toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _apiCampaigns = const [];
        _loadError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  List<Map<String, dynamic>> get _sortedCampaigns {
    return _apiCampaigns ?? const [];
  }

  void _openCategoryPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDED8EA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Pilih Kategori',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _apiCategories.isNotEmpty
                      ? _apiCategories.length
                      : _categories.length,
                  separatorBuilder: (_, _) => const Divider(
                    height: 1,
                    color: Color(0xFFEFEBF5),
                  ),
                  itemBuilder: (_, index) {
                    final catName = _apiCategories.isNotEmpty
                        ? _apiCategories[index].categoryName
                        : _categories[index];
                    final catId = _apiCategories.isNotEmpty
                        ? _apiCategories[index].categoryId
                        : null;
                    final isSelected = catName == _activeCategory;
                    return ListTile(
                      dense: true,
                      title: Text(
                        catName,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              color: AppColors.primary,
                              size: 20,
                            )
                          : null,
                      onTap: () {
                        setState(() {
                          _activeCategory = catName;
                          _activeCategoryId = catId;
                        });
                        Navigator.of(ctx).pop();
                        _loadCampaignsFromApi();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openFilter() async {
    final result = await Navigator.of(context).push<SortOption>(
      MaterialPageRoute(
        builder: (_) => SortScreen(
          title: 'Filter',
          initialSort: _currentSort,
        ),
      ),
    );
    if (result != null) {
      setState(() {
        _currentSort = result;
      });
      _loadCampaignsFromApi();
    }
  }

  @override
  Widget build(BuildContext context) {
    final campaigns = _sortedCampaigns;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _activeCategory,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // White Sub-header Bar: Kategori (left) | Filter (right) with center divider
          Container(
            height: 46,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE5E0EE), width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _openCategoryPicker,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.grid_view_rounded,
                          size: 17,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Kategori',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: Color(0xFFE5E0EE),
                ),
                Expanded(
                  child: InkWell(
                    onTap: _openFilter,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.filter_alt_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Filter',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // List of Campaign cards
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  )
                : _loadError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _loadError!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ElevatedButton(
                                onPressed: _loadCampaignsFromApi,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                ),
                                child: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : campaigns.isEmpty
                        ? Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.campaign_outlined,
                                    size: 52,
                                    color: Color(0xFFB9A6DE),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Belum ada kampanye untuk kategori "$_activeCategory".',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            itemCount: campaigns.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 14),
                            itemBuilder: (context, index) {
                              final item = campaigns[index];
                              return _buildCampaignCard(item);
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildCampaignCard(Map<String, dynamic> item) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CampaignDetailScreen(
              campaign: CampaignModel(
                id: item['id'] as String,
                title: item['title'] as String,
                category: _activeCategory.toUpperCase(),
                imageUrl: item['image'] as String,
                currentAmount: item['collectedNum'] as int,
                targetAmount: item['targetNum'] as int,
                donorsCount: item['donorsCount'] as int? ?? 0,
                updatesCount: 4,
                disbursementsCount: 2,
                organizerName: item['organizer'] as String,
                organizerAvatarUrl:
                    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
                storyDate: '20 Oktober 2026',
                storyContent:
                    'Mari bantu saudara kita yang terdampak melalui kampanye ${item['title']}.',
                urgentNeeds: const [
                  UrgentNeed(title: 'Kebutuhan Darurat', iconType: 'food'),
                  UrgentNeed(title: 'Bantuan Medis', iconType: 'medical'),
                ],
              ),
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: (item['image'] as String).startsWith('http://') ||
                      (item['image'] as String).startsWith('https://')
                  ? Image.network(
                      item['image'] as String,
                      width: 118,
                      height: 84,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 118,
                        height: 84,
                        color: const Color(0xFFE8E4F0),
                        child: const Icon(Icons.image, color: Colors.grey),
                      ),
                    )
                  : Image.asset(
                      item['image'] as String,
                      width: 118,
                      height: 84,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 118,
                        height: 84,
                        color: const Color(0xFFE8E4F0),
                        child: const Icon(Icons.image, color: Colors.grey),
                      ),
                    ),
            ),
            const SizedBox(width: 12),

            // Right Information
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title'] as String,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        item['organizer'] as String,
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
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (item['progress'] as double?) ?? 0.5,
                      minHeight: 4,
                      backgroundColor: const Color(0xFFEBE6F3),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Terkumpul',
                            style: TextStyle(
                              fontSize: 9.5,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            item['collected'] as String,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Sisa Hari',
                            style: TextStyle(
                              fontSize: 9.5,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            item['daysLeft'] as String,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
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
}
