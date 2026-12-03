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

  final List<Map<String, dynamic>> _allCampaigns = [
    {
      'id': 'cat_ntt',
      'title': 'DARURAT!!! WARGA NTT BUTUH PERTOLONGAN',
      'category': 'Bencana Alam',
      'image': 'assets/images/campaigns/s2_ntt.png',
      'organizer': 'Benevo',
      'collected': 'Rp467.325.098',
      'collectedNum': 467325098,
      'targetNum': 650000000,
      'progress': 0.72,
      'daysLeft': '3',
      'daysLeftNum': 3,
    },
    {
      'id': 'cat_karhutla',
      'title': 'Darurat Karhutla Kalimantan',
      'category': 'Bencana Alam',
      'image': 'assets/images/campaigns/s2_karhutla.png',
      'organizer': 'Benevo',
      'collected': 'Rp26.821.440',
      'collectedNum': 26821440,
      'targetNum': 80000000,
      'progress': 0.34,
      'daysLeft': '13',
      'daysLeftNum': 13,
    },
    {
      'id': 'cat_abu',
      'title':
          'Bantuan Pengungsian Masyarakat terkena Abu Vulkanik Anak Krakatau',
      'category': 'Bencana Alam',
      'image': 'assets/images/campaigns/s2_abu.png',
      'organizer': 'Benevo',
      'collected': 'Rp26.821.440',
      'collectedNum': 26821440,
      'targetNum': 50000000,
      'progress': 0.54,
      'daysLeft': '2',
      'daysLeftNum': 2,
    },
    {
      'id': 'cat_banjir',
      'title': 'Bantuan Keselamatan Korban Banjir Bandang Aceh',
      'category': 'Bencana Alam',
      'image': 'assets/images/campaigns/s2_banjir.png',
      'organizer': 'Benevo',
      'collected': 'Rp112.776.230',
      'collectedNum': 112776230,
      'targetNum': 200000000,
      'progress': 0.56,
      'daysLeft': '15',
      'daysLeftNum': 15,
    },
    {
      'id': 'cat_anak_ntt',
      'title': 'Bantu Pulihkan Anak-Anak Korban Gempa NTT',
      'category': 'Bencana Alam',
      'image': 'assets/images/campaigns/s2_anak_ntt.png',
      'organizer': 'Benevo',
      'collected': 'Rp26.821.440',
      'collectedNum': 26821440,
      'targetNum': 90000000,
      'progress': 0.30,
      'daysLeft': '21',
      'daysLeftNum': 21,
    },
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

  Future<void> _loadCategoryData() async {
    try {
      final cats = await CampaignService.instance.getCategories();
      if (!mounted) return;
      int? resolvedId = _activeCategoryId;
      if (resolvedId == null && cats.isNotEmpty) {
        final match = cats.where(
          (c) => c.categoryName.toLowerCase() == _activeCategory.toLowerCase(),
        );
        if (match.isNotEmpty) {
          resolvedId = match.first.categoryId;
        }
      }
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
    try {
      final items = await CampaignService.instance.getCampaigns(
        kategori: _activeCategoryId,
        urutkan: _mapSortToApi(_currentSort),
      );
      if (!mounted) return;
      setState(() {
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
            'progress': (c.danaTerkumpul / target).clamp(0.0, 1.0),
            'daysLeft': (c.sisaHari ?? 30).toString(),
            'daysLeftNum': c.sisaHari ?? 30,
          };
        }).toList();
      });
    } catch (_) {
      // Fallback ke data statis jika offline/test
    }
  }

  List<Map<String, dynamic>> get _sortedCampaigns {
    if (_apiCampaigns != null) {
      return _apiCampaigns!;
    }
    final list = List<Map<String, dynamic>>.from(_allCampaigns);
    switch (_currentSort) {
      case SortOption.palingMendesak:
        list.sort(
          (a, b) => (a['daysLeftNum'] as int).compareTo(b['daysLeftNum'] as int),
        );
        break;
      case SortOption.palingSesuai:
        list.sort(
          (a, b) => (b['progress'] as double).compareTo(a['progress'] as double),
        );
        break;
      case SortOption.terbaru:
        list.sort(
          (a, b) => (b['daysLeftNum'] as int).compareTo(a['daysLeftNum'] as int),
        );
        break;
    }
    return list;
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
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              itemCount: campaigns.length,
              separatorBuilder: (context, index) => const SizedBox(height: 14),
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
                donorsCount: 840,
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
              child: Image.asset(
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
