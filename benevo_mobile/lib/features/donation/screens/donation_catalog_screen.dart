import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/services/campaign_service.dart';
import '../models/campaign_model.dart';
import 'campaign_detail_screen.dart';
import '../../home/screens/category_campaigns_screen.dart';
import '../../home/screens/sort_screen.dart';
import '../../home/screens/filter_screen.dart';
import '../../home/screens/search_screen.dart';

class DonationCatalogScreen extends StatefulWidget {
  final VoidCallback? onProfileTap;

  const DonationCatalogScreen({
    super.key,
    this.onProfileTap,
  });

  @override
  State<DonationCatalogScreen> createState() => _DonationCatalogScreenState();
}

class _DonationCatalogScreenState extends State<DonationCatalogScreen> {
  SortOption _currentSort = SortOption.palingMendesak;
  bool _hasCustomSort = false;
  bool _olehBenevo = true;
  bool _digalangYayasan = true;
  bool _digalangPublik = false;
  List<Map<String, dynamic>>? _apiCampaigns;

  @override
  void initState() {
    super.initState();
    _loadCampaignsFromApi();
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

  Future<void> _loadCampaignsFromApi() async {
    try {
      final items = await CampaignService.instance.getCampaigns(
        urutkan: _mapSortToApi(_currentSort),
      );
      if (!mounted || items.isEmpty) return;
      setState(() {
        _apiCampaigns = items.map((c) {
          final target = c.targetAmount > 0 ? c.targetAmount : 1;
          return {
            'id': c.campaignId.toString(),
            'title': c.title,
            'category': 'Kampanye',
            'image': c.coverImageUrl ?? 'assets/images/campaigns/c1_kanker.png',
            'organizer': c.penggalang ?? 'Benevo',
            'collected': _formatRupiah(c.danaTerkumpul),
            'collectedNum': c.danaTerkumpul,
            'targetNum': target,
            'progress': (c.danaTerkumpul / target).clamp(0.0, 1.0),
            'daysLeft': (c.sisaHari ?? 30).toString(),
            'daysLeftNum': c.sisaHari ?? 30,
            'source': 'benevo',
          };
        }).toList();
      });
    } catch (_) {
      // Fallback ke data statis jika offline/test
    }
  }

  final List<String> _categories = const [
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

  final List<Map<String, dynamic>> _pilihanBenevo = [
    {
      'title': 'Pengecoran Jalan Desa Purukan',
      'image': 'assets/images/campaigns/c1_jalan.png',
      'organizer': 'Benevo',
      'progress': 0.72,
      'amount': 'Rp 128.000.000',
    },
    {
      'title': 'Pengobatan Bayi Stunting',
      'image': 'assets/images/campaigns/c2_bayi.png',
      'organizer': 'Benevo',
      'progress': 0.54,
      'amount': 'Rp 45.000.000',
    },
  ];

  final List<Map<String, dynamic>> _penggalanganLainnya = [
    {
      'id': 'other_kanker',
      'title': 'Bantuan Dana untuk Penderita Penyakit Kanker',
      'category': 'Bantuan & Medis',
      'image': 'assets/images/campaigns/c1_kanker.png',
      'organizer': 'Benevo',
      'collected': 'Rp314.521.780',
      'collectedNum': 314521780,
      'targetNum': 500000000,
      'progress': 0.63,
      'daysLeft': '79',
      'daysLeftNum': 79,
      'source': 'benevo',
    },
    {
      'id': 'other_pohon',
      'title': 'Penanaman 250.000 Pohon di Sumatra',
      'category': 'Lingkungan',
      'image': 'assets/images/campaigns/c2_pohon.png',
      'organizer': 'Benevo',
      'collected': 'Rp3.462.970.128',
      'collectedNum': 3462970128,
      'targetNum': 4500000000,
      'progress': 0.77,
      'daysLeft': '48',
      'daysLeftNum': 48,
      'source': 'yayasan',
    },
    {
      'id': 'other_panti',
      'title': 'Sedekah untuk Kebutuhan Panti Asuhan di Kalimantan Timur',
      'category': 'Panti Asuhan',
      'image': 'assets/images/campaigns/c3_panti.png',
      'organizer': 'Benevo',
      'collected': 'Rp685.342.117',
      'collectedNum': 685342117,
      'targetNum': 1000000000,
      'progress': 0.69,
      'daysLeft': '48',
      'daysLeftNum': 48,
      'source': 'benevo',
    },
  ];

  List<Map<String, dynamic>> get _filteredCampaigns {
    final sourceList = _apiCampaigns ?? _penggalanganLainnya;
    final filtered = sourceList.where((item) {
      final src = item['source'] as String;
      if (src == 'benevo' && _olehBenevo) return true;
      if (src == 'yayasan' && _digalangYayasan) return true;
      if (src == 'publik' && _digalangPublik) return true;
      return false;
    }).toList();

    if (_hasCustomSort) {
      switch (_currentSort) {
        case SortOption.palingMendesak:
          filtered.sort(
            (a, b) => (a['daysLeftNum'] as int).compareTo(b['daysLeftNum'] as int),
          );
          break;
        case SortOption.palingSesuai:
          filtered.sort(
            (a, b) => (b['progress'] as double).compareTo(a['progress'] as double),
          );
          break;
        case SortOption.terbaru:
          filtered.sort(
            (a, b) => (b['daysLeftNum'] as int).compareTo(a['daysLeftNum'] as int),
          );
          break;
      }
    }
    return filtered;
  }

  void _openCategory(String categoryTitle) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryCampaignsScreen(categoryTitle: categoryTitle),
      ),
    );
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SearchScreen(),
      ),
    );
  }

  void _openSort() async {
    final result = await Navigator.of(context).push<SortOption>(
      MaterialPageRoute(
        builder: (_) => SortScreen(
          title: 'Urutkan',
          initialSort: _currentSort,
        ),
      ),
    );
    if (result != null) {
      setState(() {
        _currentSort = result;
        _hasCustomSort = true;
      });
    }
  }

  void _openFilter() async {
    final result = await Navigator.of(context).push<Map<String, bool>>(
      MaterialPageRoute(
        builder: (_) => FilterScreen(
          initialOlehBenevo: _olehBenevo,
          initialDigalangYayasan: _digalangYayasan,
          initialDigalangPublik: _digalangPublik,
        ),
      ),
    );
    if (result != null) {
      setState(() {
        _olehBenevo = result['olehBenevo'] ?? true;
        _digalangYayasan = result['digalangYayasan'] ?? true;
        _digalangPublik = result['digalangPublik'] ?? false;
      });
    }
  }

  void _openCampaignDetail([Map<String, dynamic>? item]) {
    final campaign = item != null && item.containsKey('collectedNum')
        ? CampaignModel(
            id: item['id'] as String? ?? 'campaign_catalog',
            title: item['title'] as String,
            category: (item['category'] as String? ?? 'SOSIAL').toUpperCase(),
            imageUrl: item['image'] as String,
            currentAmount: item['collectedNum'] as int,
            targetAmount: item['targetNum'] as int,
            donorsCount: 1240,
            updatesCount: 4,
            disbursementsCount: 2,
            organizerName: item['organizer'] as String? ?? 'Benevo',
            organizerAvatarUrl:
                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
            storyDate: '20 Oktober 2026',
            storyContent:
                'Mari salurkan bantuan terbaikmu untuk mendukung program ${item['title']}. Setiap donasi sangat berarti bagi penerima manfaat.',
            urgentNeeds: const [
              UrgentNeed(title: 'Kebutuhan Dasar', iconType: 'food'),
              UrgentNeed(title: 'Dukungan Medis', iconType: 'medical'),
            ],
          )
        : null;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CampaignDetailScreen(campaign: campaign),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleCampaigns = _filteredCampaigns;
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gradient Top Area covering Header, 12 Categories, and Pilihan Benevo
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF7D62B8),
                    Color(0xFF9F88CE),
                    Color(0xFFC8B9E6),
                    Color(0xFFEBE4F6),
                    Colors.white,
                  ],
                  stops: [0.0, 0.30, 0.62, 0.86, 1.0],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: topInset + 10),

                  // TOP BAR: Profile Icon + Search Field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        // Profile Avatar Icon
                        GestureDetector(
                          onTap: widget.onProfileTap,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.person_outline_rounded,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Search Input (Tap opens SearchScreen)
                        Expanded(
                          child: GestureDetector(
                            onTap: _openSearch,
                            child: Container(
                              height: 38,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.search_rounded,
                                    color: Color(0xFF867E96),
                                    size: 19,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'cari yang ingin kamu bantu',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF867E96),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // SECTION 1: "Berdonasi untuk membantu sesama"
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'Berdonasi untuk membantu sesama',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2E1954),
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 12 CATEGORIES GRID (3 rows x 4 columns)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: GridView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _categories.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 6,
                        childAspectRatio: 0.88,
                      ),
                      itemBuilder: (context, index) {
                        final catTitle = _categories[index];
                        return GestureDetector(
                          onTap: () => _openCategory(catTitle),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildIllustratedCategoryCard(catTitle),
                              const SizedBox(height: 4),
                              Text(
                                catTitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 10.0,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2C2438),
                                  height: 1.15,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 14),

                  // SECTION 2: "Pilihan Benevo"
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'Pilihan Benevo',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Horizontal Cards Row for "Pilihan Benevo"
                  SizedBox(
                    height: 200,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: _pilihanBenevo.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final item = _pilihanBenevo[index];
                        return _buildPilihanBenevoCard(item);
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

                  // SECTION 3: "Penggalangan Dana Lainnya"
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'Penggalangan Dana Lainnya',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Combined Filter & Sort Bar (full-width clean bar with top/bottom borders & center vertical divider)
                  Container(
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(color: Color(0xFFECE8F4), width: 1),
                        bottom: BorderSide(color: Color(0xFFECE8F4), width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        // Urutkan Half
                        Expanded(
                          child: InkWell(
                            onTap: _openSort,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.swap_vert_rounded,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Urutkan',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2C2438),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Vertical divider
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: VerticalDivider(
                            width: 1,
                            thickness: 1,
                            color: Color(0xFFDED8EA),
                          ),
                        ),

                        // Filter Half
                        Expanded(
                          child: InkWell(
                            onTap: _openFilter,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.filter_alt_rounded,
                                  size: 19,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Filter',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2C2438),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // List of "Penggalangan Dana Lainnya" with thin dividers
                  if (visibleCampaigns.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                      child: Center(
                        child: Text(
                          'Tidak ada kampanye yang sesuai dengan filter.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: visibleCampaigns.length,
                      separatorBuilder: (context, index) => const Divider(
                        height: 1,
                        thickness: 1,
                        indent: 16,
                        endIndent: 16,
                        color: Color(0xFFECE8F4),
                      ),
                      itemBuilder: (context, index) {
                        final item = visibleCampaigns[index];
                        return _buildOtherCampaignCard(item);
                      },
                    ),

                  const SizedBox(height: 96),
                ],
              ),
            ),
    );
  }

  /// Illustrated Category Icon Card (two-tone purple & yellow illustration matching screenshot)
  Widget _buildIllustratedCategoryCard(String title) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: SizedBox(
          width: 40,
          height: 40,
          child: _buildCategoryIconContent(title),
        ),
      ),
    );
  }

  Widget _buildCategoryIconContent(String title) {
    const purple = Color(0xFF53388A);
    const yellow = Color(0xFFF6C744);

    switch (title) {
      case 'Bencana Alam':
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 5,
              right: 5,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: yellow,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const Icon(Icons.flood_rounded, color: purple, size: 26),
          ],
        );
      case 'Balita & Anak Sakit':
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE685),
                shape: BoxShape.circle,
              ),
            ),
            const Icon(Icons.child_care_rounded, color: purple, size: 24),
            const Positioned(
              top: 5,
              right: 6,
              child: Icon(Icons.healing_rounded, color: yellow, size: 10),
            ),
          ],
        );
      case 'Bantuan & Medis':
        return const Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.medical_services_rounded, color: purple, size: 24),
            Positioned(
              top: 4,
              right: 5,
              child: Icon(Icons.favorite_rounded, color: yellow, size: 12),
            ),
          ],
        );
      case 'Bantuan Pendidikan':
        return const Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.school_rounded, color: purple, size: 25),
            Positioned(
              bottom: 4,
              right: 5,
              child: Icon(Icons.auto_stories_rounded, color: yellow, size: 12),
            ),
          ],
        );
      case 'Lingkungan':
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 5,
              right: 6,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: yellow,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const Icon(Icons.eco_rounded, color: purple, size: 25),
          ],
        );
      case 'Kegiatan Sosial':
        return const Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.inventory_2_rounded, color: purple, size: 24),
            Positioned(
              top: 4,
              right: 5,
              child: Icon(Icons.favorite_rounded, color: yellow, size: 12),
            ),
          ],
        );
      case 'Infrastruktur Umum':
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 6,
              child: Container(
                width: 22,
                height: 3,
                decoration: BoxDecoration(
                  color: yellow,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Icon(Icons.domain_rounded, color: purple, size: 24),
          ],
        );
      case 'Karya Kreatif & Modal Usaha':
        return const Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.lightbulb_rounded, color: yellow, size: 27),
            Icon(Icons.auto_awesome_rounded, color: purple, size: 13),
          ],
        );
      case 'Panti Asuhan':
        return const Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 3,
              child: Icon(Icons.roofing_rounded, color: yellow, size: 26),
            ),
            Positioned(
              bottom: 4,
              child: Icon(Icons.groups_rounded, color: purple, size: 21),
            ),
          ],
        );
      case 'Tempat Ibadah':
        return const Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.mosque_rounded, color: purple, size: 24),
            Positioned(
              top: 4,
              right: 6,
              child: Icon(Icons.star_rounded, color: yellow, size: 11),
            ),
          ],
        );
      case 'Menolong Hewan':
        return const Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.pets_rounded, color: purple, size: 24),
            Positioned(
              top: 5,
              right: 5,
              child: Icon(Icons.pets_rounded, color: yellow, size: 12),
            ),
          ],
        );
      case 'Difabel':
        return Stack(
          alignment: Alignment.center,
          children: [
            const Icon(Icons.accessible_forward_rounded, color: purple, size: 25),
            Positioned(
              bottom: 6,
              right: 6,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: yellow, width: 2.2),
                ),
              ),
            ),
          ],
        );
      default:
        return const Icon(Icons.category_rounded, color: purple, size: 24);
    }
  }

  Widget _buildPilihanBenevoCard(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () => _openCampaignDetail(),
      child: Container(
        width: 206,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEDE8F5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
              child: Image.asset(
                item['image'] as String,
                height: 100,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 100,
                  color: const Color(0xFFE8E4F0),
                  child: const Icon(Icons.image, color: Colors.grey),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'Benevo',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(
                        Icons.verified_rounded,
                        color: AppColors.primary,
                        size: 12,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item['title'] as String,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['amount'] as String,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: item['progress'] as double,
                      minHeight: 4,
                      backgroundColor: const Color(0xFFEBE6F3),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtherCampaignCard(Map<String, dynamic> item) {
    return InkWell(
      onTap: () => _openCampaignDetail(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                item['image'] as String,
                width: 124,
                height: 82,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 124,
                  height: 82,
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
                        size: 12,
                      ),
                    ],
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
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            item['collected'] as String,
                            style: const TextStyle(
                              fontSize: 13,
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
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            item['daysLeft'] as String,
                            style: const TextStyle(
                              fontSize: 13,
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
