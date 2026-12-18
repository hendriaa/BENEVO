import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/auth_session.dart';
import '../../../core/services/campaign_service.dart';
import '../../../core/services/donation_service.dart';
import '../widgets/campaign_card.dart';
import '../widgets/category_item.dart';
import '../widgets/benevo_bottom_nav_bar.dart';
import '../../donation/screens/campaign_detail_screen.dart';
import '../../donation/models/campaign_model.dart';
import '../../donation/screens/donation_catalog_screen.dart';
import '../../inbox/screens/inbox_screen.dart';
import '../../operator_registration/screens/operator_mode_intro_screen.dart';
import '../../operator_registration/screens/operator_registration_intro_screen.dart';
import '../../operator_registration/services/operator_registration_service.dart';
import '../../profile/screens/profile_screen.dart';
import '../../celengan/screens/celengan_benevo_screen.dart';
import 'category_campaigns_screen.dart';
import 'search_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String userName;
  final bool isAnonymous;

  const DashboardScreen({
    super.key,
    this.userName = 'Hanzel',
    this.isAnonymous = false,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedFilterIndex = 0;
  int _currentNavIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _categoryScrollController = ScrollController();
  late String _profileUserName;
  String _profileHandle = '@hn.zell_';
  List<ApiCampaignItem>? _apiCampaigns;
  int? _celenganBalance;
  int _totalDonated = 0;
  int _campaignsSupported = 0;

  @override
  void initState() {
    super.initState();
    final currentUser = AuthService.instance.currentUser;
    if (!widget.isAnonymous && currentUser != null) {
      _profileUserName =
          currentUser.name.isNotEmpty ? currentUser.name : widget.userName;
      if (currentUser.email.isNotEmpty) {
        _profileHandle = currentUser.email;
      }
      _totalDonated = currentUser.totalDonated;
      _campaignsSupported = currentUser.campaignsSupported;
    } else if (!widget.isAnonymous &&
        AuthSession.instance.userName != null &&
        AuthSession.instance.userName!.isNotEmpty) {
      _profileUserName = AuthSession.instance.userName!;
    } else {
      _profileUserName = widget.userName;
    }
    AuthService.instance.addListener(_onAuthChanged);
    _loadHomeData();
  }

  void _onAuthChanged() {
    if (!mounted || widget.isAnonymous) return;
    final user = AuthService.instance.currentUser;
    if (user != null) {
      setState(() {
        if (user.name.isNotEmpty) {
          _profileUserName = user.name;
        }
        if (user.email.isNotEmpty) {
          _profileHandle = user.email;
        }
        _totalDonated = user.totalDonated;
        _campaignsSupported = user.campaignsSupported;
      });
    } else {
      setState(() {
        _totalDonated = 0;
        _campaignsSupported = 0;
      });
    }
  }

  Future<void> _loadHomeData() async {
    if (!widget.isAnonymous && AuthService.instance.isLoggedIn) {
      try {
        final profile = await AuthService.instance.fetchProfile();
        if (mounted) {
          setState(() {
            if (profile.name.isNotEmpty) {
              _profileUserName = profile.name;
            }
            if (profile.email.isNotEmpty) {
              _profileHandle = profile.email;
            }
            _totalDonated = profile.totalDonated;
            _campaignsSupported = profile.campaignsSupported;
          });
        }
      } catch (_) {
        // Abaikan jika gagal memuat profil terbaru
      }
    }

    try {
      final items = await CampaignService.instance.getCampaigns();
      if (mounted && items.isNotEmpty) {
        setState(() {
          _apiCampaigns = items;
        });
      }
    } catch (_) {
      // Tetap gunakan fallback jika offline/test
    }

    if (AuthService.instance.isLoggedIn || AuthSession.instance.isLoggedIn) {
      try {
        final summary = await DonationService.instance.getCelengan();
        if (mounted) {
          setState(() {
            _celenganBalance = summary.balance;
          });
        }
      } catch (_) {
        // Abaikan jika gagal memuat saldo Celengan
      }
    }
  }

  Future<void> _loadFilteredCampaigns(int filterIndex) async {
    String? kategoriName;
    if (filterIndex == 1) {
      kategoriName = 'Bencana';
    } else if (filterIndex == 2) {
      kategoriName = 'Kesehatan';
    }
    try {
      final items = await CampaignService.instance.getCampaigns(
        kategoriName: kategoriName,
      );
      if (!mounted || _selectedFilterIndex != filterIndex) return;
      setState(() {
        _apiCampaigns = items;
      });
    } catch (_) {
      // Tetap gunakan fallback jika offline/test
    }
  }

  String _formatNumber(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  CampaignModel _toCampaignModel(ApiCampaignItem item) {
    return CampaignModel(
      id: item.campaignId.toString(),
      title: item.title,
      category: (item.categoryName ?? 'KAMPANYE').toUpperCase(),
      imageUrl: item.coverImageUrl ?? 'assets/images/campaigns/s2_ntt.png',
      currentAmount: item.danaTerkumpul,
      targetAmount: item.targetAmount,
      donorsCount: item.jumlahDonatur,
      updatesCount: 0,
      disbursementsCount: 0,
      organizerName: item.penggalang ?? 'Benevo',
      organizerAvatarUrl: '',
      storyDate: '',
      storyContent: '',
      urgentNeeds: const [],
    );
  }

  final List<String> _filters = [
    'Semua',
    'Darurat & Bencana',
    'Kesehatan',
  ];

  final List<Map<String, dynamic>> _categories = const [
    {'title': 'Bencana Alam', 'icon': Icons.flood_outlined},
    {'title': 'Balita & Anak Sakit', 'icon': Icons.child_care_rounded},
    {'title': 'Bantuan & Medis', 'icon': Icons.medical_services_outlined},
    {'title': 'Bantuan Pendidikan', 'icon': Icons.school_outlined},
    {'title': 'Lingkungan', 'icon': Icons.park_outlined},
    {'title': 'Kegiatan Sosial', 'icon': Icons.groups_outlined},
    {'title': 'Infrastruktur Umum', 'icon': Icons.apartment_outlined},
    {'title': 'Karya Kreatif & Modal Usaha', 'icon': Icons.storefront_outlined},
    {'title': 'Panti Asuhan', 'icon': Icons.family_restroom_rounded},
    {'title': 'Tempat Ibadah', 'icon': Icons.mosque_outlined},
    {'title': 'Menolong Hewan', 'icon': Icons.pets_outlined},
    {'title': 'Difabel', 'icon': Icons.accessible_rounded},
  ];

  void _scrollCategoriesLeft() {
    if (_categoryScrollController.hasClients) {
      final maxScroll = _categoryScrollController.position.maxScrollExtent;
      final currentScroll = _categoryScrollController.offset;
      final targetScroll = (currentScroll - 240).clamp(0.0, maxScroll);
      _categoryScrollController.animateTo(
        targetScroll,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _scrollCategoriesRight() {
    if (_categoryScrollController.hasClients) {
      final maxScroll = _categoryScrollController.position.maxScrollExtent;
      final currentScroll = _categoryScrollController.offset;
      final targetScroll = (currentScroll + 240).clamp(0.0, maxScroll);
      _categoryScrollController.animateTo(
        targetScroll,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    AuthService.instance.removeListener(_onAuthChanged);
    _searchController.dispose();
    _categoryScrollController.dispose();
    super.dispose();
  }

  void _showNotification(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.isAnonymous ? 'Donatur' : _profileUserName;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentNavIndex,
        children: [
          _buildHomeTab(displayName),
          DonationCatalogScreen(
            onProfileTap: () {
              setState(() {
                _currentNavIndex = 4;
              });
            },
          ),
          InboxScreen(
            onBackToHome: () {
              setState(() {
                _currentNavIndex = 0;
              });
            },
          ),
          ListenableBuilder(
            listenable: OperatorRegistrationService.instance,
            builder: (context, _) {
              final isApproved = OperatorRegistrationService.instance.status ==
                  OperatorRegistrationStatus.approved;
              if (isApproved) {
                return OperatorModeIntroScreen(
                  onBackToHome: () {
                    setState(() {
                      _currentNavIndex = 0;
                    });
                  },
                );
              }
              return OperatorRegistrationIntroScreen(
                isAnonymous: widget.isAnonymous,
                onBackToHome: () {
                  setState(() {
                    _currentNavIndex = 0;
                  });
                },
              );
            },
          ),
          ProfileScreen(
            userName: _profileUserName,
            userHandle: _profileHandle,
            isAnonymous: widget.isAnonymous,
            onBackToHome: () {
              setState(() {
                _currentNavIndex = 0;
              });
            },
            onProfileUpdated: (name, handle) {
              setState(() {
                if (name != null) _profileUserName = name;
                if (handle != null) _profileHandle = handle;
              });
            },
          ),
        ],
      ),
      bottomNavigationBar: BenevoBottomNavBar(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          setState(() {
            _currentNavIndex = index;
          });
          if (index == 0) {
            _loadHomeData();
          }
        },
      ),
    );
  }

  Widget _buildHomeTab(String displayName) {
    return Stack(
      children: [
        // Background Gradient (purple top gracefully fading to white background)
        Container(
          height: 380,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF8E6FB7),
                Color(0xFFA78BCB),
                Color(0xFFC7B4DF),
                Color(0xFFEAE2F4),
                Colors.white,
              ],
              stops: [0.0, 0.28, 0.55, 0.82, 1.0],
            ),
          ),
        ),

        SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),

                // Top Header: Profile Avatar, Search Bar & Wallet Balance Pill
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      // Profile Avatar
                      GestureDetector(
                        onTap: () => _showNotification('Membuka profil $displayName'),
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
                          child: const Center(
                            child: Icon(
                              Icons.person_outline_rounded,
                              color: Color(0xFF756F82),
                              size: 21,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      // Search Bar
                      Expanded(
                        child: Container(
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            readOnly: true,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SearchScreen(),
                                ),
                              );
                            },
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textPrimary,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'cari kampanye...',
                              hintStyle: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF9E98AA),
                                fontWeight: FontWeight.w400,
                              ),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: Color(0xFF8E889C),
                                size: 20,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      // Balance Badge: Rp 25.000
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CelenganBenevoScreen(),
                            ),
                          );
                        },
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF9D84D),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Text(
                                    'Rp',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _celenganBalance != null
                                    ? _formatNumber(_celenganBalance!)
                                    : ((AuthService.instance.isLoggedIn ||
                                            AuthSession.instance.isLoggedIn)
                                        ? '0'
                                        : '25.000'),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF5D5769),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Greeting Section & Donation Summary Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC7B6E4).withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.45),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF53388A).withValues(alpha: 0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // "Halo, Hanzel"
                        Text(
                          'Halo, $displayName',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF381F68),
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Terima Kasih atas kebaikanmu yang terus mengalir',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF5C4978),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Donation Summary Row
                        Row(
                          children: [
                            // Bare Heart Icon
                            const Icon(
                              Icons.favorite_border_rounded,
                              color: Color(0xFF4C2F82),
                              size: 32,
                            ),

                            const SizedBox(width: 12),

                            // Amount & Label
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total Donasi yang telah anda salurkan',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF594575),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Rp${_formatNumber(widget.isAnonymous ? 0 : _totalDonated)}',
                                    style: const TextStyle(
                                      fontSize: 18.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF351D5C),
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Right status: "0 kampanye" + Green Checkmark "Tersalurkan"
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF7DD56),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${widget.isAnonymous ? 0 : _campaignsSupported} kampanye',
                                    style: const TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF45380A),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 19,
                                      height: 19,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF67BB6A),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Tersalurkan',
                                      style: TextStyle(
                                        fontSize: 7.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF382359),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Horizontal Filter Tabs ("Semua", "Darurat & Bencana", "Kesehatan")
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _filters.length,
                    itemBuilder: (context, index) {
                      final isSelected = _selectedFilterIndex == index;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedFilterIndex = index;
                            });
                            _loadFilteredCampaigns(index);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF503287)
                                  : const Color(0xFFEDE4F8),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF503287)
                                    : const Color(0xFFD4C7EC),
                                width: 1.0,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _filters[index],
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF4C3E68),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                  const SizedBox(height: 18),

                  // Featured Campaign Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Builder(
                      builder: (context) {
                        final apiFeatured =
                            (_apiCampaigns != null && _apiCampaigns!.isNotEmpty)
                                ? _apiCampaigns!.first
                                : null;
                        final featuredCampaign = apiFeatured != null
                            ? _toCampaignModel(apiFeatured)
                            : CampaignModel.nttEarthquakeCampaign;
                        final isFrozen = featuredCampaign.isFrozen;
                        final coverUrl = featuredCampaign.imageUrl;
                        final isNetworkImage = coverUrl.startsWith('http://') ||
                            coverUrl.startsWith('https://');
                        final fallbackContainer = Container(
                          height: 180,
                          color: isFrozen
                              ? const Color(0xFFCFCFCF)
                              : const Color(0xFFD9D0EB),
                          child: Center(
                            child: Icon(
                              Icons.image_rounded,
                              size: 48,
                              color: isFrozen
                                  ? const Color(0xFF8C8C8C)
                                  : AppColors.primary,
                            ),
                          ),
                        );
                        final imageWidget = isNetworkImage
                            ? Image.network(
                                coverUrl,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    fallbackContainer,
                              )
                            : Image.asset(
                                coverUrl,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    fallbackContainer,
                              );

                        return GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CampaignDetailScreen(
                                  campaign: featuredCampaign,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isFrozen
                                  ? const Color(0xFFE0E0E0)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: isFrozen
                                      ? Colors.black.withValues(alpha: 0.10)
                                      : AppColors.primary
                                          .withValues(alpha: 0.10),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Main Featured Image with Tag Badges
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(22),
                                  ),
                                  child: Stack(
                                    children: [
                                      isFrozen
                                          ? ColorFiltered(
                                              colorFilter:
                                                  AppColors.grayscaleFilter,
                                              child: imageWidget,
                                            )
                                          : imageWidget,
                                      if (!isFrozen) ...[
                                        // Bottom-left Tag: "Hingga 03/10/2030"
                                        Positioned(
                                          bottom: 10,
                                          left: 10,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFDE87B),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Text(
                                              'Hingga 03/10/2030',
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF4A3B05),
                                              ),
                                            ),
                                          ),
                                        ),
                                        // Bottom-right Tag: "9.610 Donatur"
                                        Positioned(
                                          bottom: 10,
                                          right: 10,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF1E172C)
                                                  .withValues(alpha: 0.65),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '${_formatNumber(featuredCampaign.donorsCount)} Donatur',
                                              style: const TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Title
                                      Text(
                                        featuredCampaign.title,
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                          color: isFrozen
                                              ? const Color(0xFF7D7D7D)
                                              : AppColors.textPrimary,
                                          height: 1.3,
                                        ),
                                      ),

                                      const SizedBox(height: 6),

                                      // Organizer Line
                                      Row(
                                        children: [
                                          Text(
                                            featuredCampaign.organizerName,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: isFrozen
                                                  ? const Color(0xFF8C8C8C)
                                                  : AppColors.primary,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.verified_rounded,
                                            color: isFrozen
                                                ? const Color(0xFF8C8C8C)
                                                : AppColors.primary,
                                            size: 14,
                                          ),
                                          if (isFrozen) ...[
                                            const SizedBox(width: 6),
                                            Text(
                                              'â€¢ ${featuredCampaign.frozenMessage}',
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF6B6B6B),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),

                                      const SizedBox(height: 10),

                                      // Progress Bar
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: featuredCampaign.targetAmount > 0
                                              ? (featuredCampaign.currentAmount /
                                                      featuredCampaign
                                                          .targetAmount)
                                                  .clamp(0.0, 1.0)
                                              : 0.0,
                                          minHeight: 7,
                                          backgroundColor: isFrozen
                                              ? const Color(0xFFD0D0D0)
                                              : const Color(0xFFEFEAF7),
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            isFrozen
                                                ? const Color(0xFF909090)
                                                : const Color(0xFF502E88),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      // Donation Stats (Stacked)
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Total Donasi:',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: isFrozen
                                                  ? const Color(0xFF8C8C8C)
                                                  : const Color(0xFF756F82),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            'RP ${_formatNumber(featuredCampaign.currentAmount.round())} / ${_formatNumber(featuredCampaign.targetAmount.round())}',
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w800,
                                              color: isFrozen
                                                  ? const Color(0xFF7A7A7A)
                                                  : const Color(0xFF321B59),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 14),

                                      // Action Buttons: "Berdonasi", Share, Flag
                                      Row(
                                        children: [
                                          // "Berdonasi" button
                                          Expanded(
                                            child: GestureDetector(
                                              onTap: isFrozen ? () {} : null,
                                              child: SizedBox(
                                                height: 46,
                                                child: ElevatedButton(
                                                onPressed: isFrozen
                                                    ? null
                                                    : () {
                                                        Navigator.of(context)
                                                            .push(
                                                          MaterialPageRoute(
                                                            builder: (_) =>
                                                                CampaignDetailScreen(
                                                              campaign:
                                                                  featuredCampaign,
                                                              openDonationImmediately:
                                                                  true,
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      AppColors.primary,
                                                  foregroundColor: Colors.white,
                                                  disabledBackgroundColor:
                                                      const Color(0xFFA8A8A8),
                                                  disabledForegroundColor:
                                                      const Color(0xFFEAEAEA),
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            14),
                                                  ),
                                                ),
                                                child: isFrozen
                                                    ? const Text(
                                                        'Berdonasi',
                                                        style: TextStyle(
                                                          fontSize: 14.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      )
                                                    : const Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(
                                                            'Berdonasi',
                                                            style: TextStyle(
                                                              fontSize: 14.5,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ),
                                                          ),
                                                          SizedBox(width: 6),
                                                          Icon(
                                                            Icons
                                                                .favorite_border_rounded,
                                                            size: 18,
                                                          ),
                                                        ],
                                                      ),
                                              ),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(width: 10),

                                          // Share button
                                          Container(
                                            width: 46,
                                            height: 46,
                                            decoration: BoxDecoration(
                                              color: isFrozen
                                                  ? const Color(0xFFC2C2C2)
                                                  : const Color(0xFF8F7EBA),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: IconButton(
                                              icon: const Icon(
                                                Icons.share_rounded,
                                                color: Colors.white,
                                                size: 20,
                                              ),
                                              onPressed: () => _showNotification(
                                                'Bagikan kampanye Bencana NTT',
                                              ),
                                            ),
                                          ),

                                          const SizedBox(width: 8),

                                          // Flag / Report button
                                          Container(
                                            width: 46,
                                            height: 46,
                                            decoration: BoxDecoration(
                                              color: isFrozen
                                                  ? const Color(0xFFD4D4D4)
                                                  : const Color(0xFFEDE9F5),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: IconButton(
                                              tooltip: 'Laporkan Kampanye',
                                              icon: Icon(
                                                Icons.outlined_flag_rounded,
                                                color: isFrozen
                                                    ? const Color(0xFF757575)
                                                    : const Color(0xFF5E5175),
                                                size: 20,
                                              ),
                                              onPressed: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        CampaignDetailScreen(
                                                      campaign:
                                                          featuredCampaign,
                                                      openReportImmediately:
                                                          true,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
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
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Categories Section Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kategori Yang dapat kamu pilih',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              key: const ValueKey('category_scroll_left_btn'),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(
                                Icons.chevron_left_rounded,
                                color: AppColors.textSecondary,
                                size: 24,
                              ),
                              onPressed: _scrollCategoriesLeft,
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              key: const ValueKey('category_scroll_right_btn'),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textSecondary,
                                size: 24,
                              ),
                              onPressed: _scrollCategoriesRight,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Category Items Horizontal Scroll
                  SizedBox(
                    height: 104,
                    child: ListView.separated(
                      key: const ValueKey('category_list_view'),
                      controller: _categoryScrollController,
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      itemCount: _categories.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final title = category['title'] as String;
                        final icon = category['icon'] as IconData;

                        return CategoryItem(
                          title: title,
                          icon: icon,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CategoryCampaignsScreen(
                                  categoryTitle: title,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Secondary Campaigns (Bottom Cards)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              final item1 = (_apiCampaigns != null &&
                                      _apiCampaigns!.length > 1)
                                  ? _apiCampaigns![1]
                                  : null;
                              final campaign1 = item1 != null
                                  ? _toCampaignModel(item1)
                                  : const CampaignModel(
                                      id: 'campaign_maluku',
                                      title:
                                          'Bantuan Sekolah terpelosok di Maluku Utara',
                                      category: 'PENDIDIKAN',
                                      imageUrl:
                                          'assets/images/campaigns/s5_pendidikan.png',
                                      currentAmount: 131000000,
                                      targetAmount: 134000000,
                                      donorsCount: 420,
                                      updatesCount: 3,
                                      disbursementsCount: 1,
                                      organizerName: 'Yayasan Peduli Maluku',
                                      organizerAvatarUrl:
                                          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
                                      storyDate: '12 September 2026',
                                      storyContent:
                                          'Bantuan fasilitas pendidikan, perbaikan ruang kelas, dan perlengkapan belajar bagi murid di Halmahera.',
                                      urgentNeeds: [
                                        UrgentNeed(
                                          title: 'Buku Pelajaran',
                                          iconType: 'book',
                                        ),
                                        UrgentNeed(
                                          title: 'Seragam Sekolah',
                                          iconType: 'clothes',
                                        ),
                                      ],
                                    );
                              return SecondaryCampaignCard(
                                title: campaign1.title,
                                tag: item1 != null
                                    ? '${item1.persentase}% Tercapai'
                                    : 'Tercapai',
                                imageAsset: campaign1.imageUrl,
                                currentAmount: campaign1.currentAmount.toDouble(),
                                targetAmount: campaign1.targetAmount.toDouble(),
                                statusLabel: 'Terkumpul',
                                rightLabel: 'Sisa Hari',
                                rightValue:
                                    item1 != null ? '${item1.sisaHari ?? 30}' : '3',
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => CampaignDetailScreen(
                                        campaign: campaign1,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              final item2 = (_apiCampaigns != null &&
                                      _apiCampaigns!.length > 2)
                                  ? _apiCampaigns![2]
                                  : null;
                              final campaign2 = item2 != null
                                  ? _toCampaignModel(item2)
                                  : const CampaignModel(
                                      id: 'campaign_papua',
                                      title:
                                          'Bantuan Infrastruktur Sekolah Prihatinkan di Papua Barat',
                                      category: 'INFRASTRUKTUR',
                                      imageUrl:
                                          'assets/images/campaigns/s2_anak_ntt.png',
                                      currentAmount: 121000000,
                                      targetAmount: 134000000,
                                      donorsCount: 890,
                                      updatesCount: 5,
                                      disbursementsCount: 2,
                                      organizerName: 'Komunitas Peduli Papua',
                                      organizerAvatarUrl:
                                          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
                                      storyDate: '5 Oktober 2026',
                                      storyContent:
                                          'Pembangunan ruang kelas baru dan jembatan penyeberangan aman untuk anak-anak sekolah di pedalaman Papua Barat.',
                                      urgentNeeds: [
                                        UrgentNeed(
                                          title: 'Bahan Bangunan',
                                          iconType: 'building',
                                        ),
                                        UrgentNeed(
                                          title: 'Fasilitas Air',
                                          iconType: 'water',
                                        ),
                                      ],
                                    );
                              return SecondaryCampaignCard(
                                title: campaign2.title,
                                tag: item2 != null
                                    ? '${item2.sisaHari ?? 30} Hari Lagi'
                                    : 'Hingga 20/10/2034',
                                imageAsset: campaign2.imageUrl,
                                currentAmount: campaign2.currentAmount.toDouble(),
                                targetAmount: campaign2.targetAmount.toDouble(),
                                statusLabel: 'Tersedia',
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => CampaignDetailScreen(
                                        campaign: campaign2,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 90), // Bottom padding for floating nav bar
                ],
              ),
            ),
          ),
        ],
      );
  }
}
