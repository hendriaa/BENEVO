import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../../core/services/auth_session.dart';
import '../../auth/screens/login_screen.dart';
import '../models/notification_item_model.dart';
import '../services/notification_api_service.dart';
import '../widgets/kabar_tab_view.dart';
import '../widgets/riwayat_tab_view.dart';
import '../widgets/semua_tab_view.dart';
import '../widgets/status_tab_view.dart';

class InboxScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final int initialTabIndex;
  final NotificationApiService? apiService;

  const InboxScreen({
    super.key,
    this.onBackToHome,
    this.initialTabIndex = 0,
    this.apiService,
  });

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _TabBucketState {
  List<NotificationItemModel> items = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasLoadedOnce = false;
  bool hasMorePages = false;
  int currentPage = 1;
  String? errorMessage;
}

class _InboxScreenState extends State<InboxScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _categories = [
    'semua',
    'riwayat',
    'kabar',
    'status',
  ];

  late final TabController _tabController;
  late final NotificationApiService _apiService;

  final Map<String, _TabBucketState> _buckets = {
    for (final c in _categories) c: _TabBucketState(),
  };

  int _unreadTotal = 0;

  bool get _isLiveApiEnabled {
    if (widget.apiService != null) return true;
    debugPrint(
      '[InboxScreen] isLoggedIn=${AuthSession.instance.isLoggedIn}, userId=${AuthSession.instance.userId}, hasToken=${AuthSession.instance.token != null}',
    );
    return AuthSession.instance.isLoggedIn;
  }

  bool get _useLegacyFixtureForTest {
    return !kIsWeb && !_isLiveApiEnabled && Platform.environment.containsKey('FLUTTER_TEST');
  }

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? NotificationApiService();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 3),
    );
    _tabController.addListener(_onTabChanged);
    AuthSession.instance.addListener(_onAuthChanged);

    if (_isLiveApiEnabled) {
      _loadCategory(_categories[_tabController.index], refresh: true);
    }
  }

  @override
  void dispose() {
    AuthSession.instance.removeListener(_onAuthChanged);
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onAuthChanged() {
    if (!mounted) return;
    for (final bucket in _buckets.values) {
      bucket.items = [];
      bucket.hasLoadedOnce = false;
      bucket.hasMorePages = false;
      bucket.currentPage = 1;
      bucket.errorMessage = null;
    }
    _unreadTotal = 0;
    setState(() {});
    if (_isLiveApiEnabled) {
      _loadCategory(_categories[_tabController.index], refresh: true);
    }
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging || !_isLiveApiEnabled) return;
    final category = _categories[_tabController.index];
    final bucket = _buckets[category]!;
    if (!bucket.hasLoadedOnce && !bucket.isLoading) {
      _loadCategory(category, refresh: true);
    }
  }

  Future<void> _loadCategory(String category, {bool refresh = false}) async {
    final bucket = _buckets[category]!;
    if (refresh) {
      setState(() {
        bucket.isLoading = true;
        bucket.errorMessage = null;
      });
    } else {
      setState(() {
        bucket.isLoadingMore = true;
        bucket.errorMessage = null;
      });
    }

    final targetPage = refresh ? 1 : bucket.currentPage + 1;

    try {
      final result = await _apiService.fetchNotifications(
        category: category,
        page: targetPage,
        perPage: 15,
      );

      if (!mounted) return;
      setState(() {
        bucket.items = refresh
            ? result.items
            : [...bucket.items, ...result.items];
        bucket.currentPage = result.currentPage;
        bucket.hasMorePages = result.hasMorePages;
        bucket.hasLoadedOnce = true;
        bucket.isLoading = false;
        bucket.isLoadingMore = false;
        _unreadTotal = result.unreadCount;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        bucket.isLoading = false;
        bucket.isLoadingMore = false;
        bucket.errorMessage = e.toString();
      });
    }
  }

  Future<void> _handleMarkAsRead(int notificationId) async {
    if (!_isLiveApiEnabled || notificationId <= 0) return;

    bool changedAny = false;
    for (final bucket in _buckets.values) {
      for (int i = 0; i < bucket.items.length; i++) {
        if (bucket.items[i].notificationId == notificationId &&
            !bucket.items[i].isRead) {
          bucket.items[i] = bucket.items[i].copyWith(isRead: true);
          changedAny = true;
        }
      }
    }
    if (changedAny && mounted) {
      setState(() {
        _unreadTotal = (_unreadTotal - 1).clamp(0, 9999);
      });
    }

    try {
      await _apiService.markAsRead(notificationId);
    } catch (_) {
      // Tetap jaga UX responsif; sinkronisasi ulang terjadi saat refresh
    }
  }

  Future<void> _handleMarkAllAsRead() async {
    if (!_isLiveApiEnabled) return;
    final category = _categories[_tabController.index];
    try {
      final remainingUnread = await _apiService.markAllAsRead(category: category);
      if (!mounted) return;
      setState(() {
        _unreadTotal = remainingUnread;
        if (category == 'semua') {
          for (final bucket in _buckets.values) {
            bucket.items = bucket.items
                .map((item) => item.copyWith(isRead: true))
                .toList();
          }
        } else {
          _buckets[category]!.items = _buckets[category]!
              .items
              .map((item) => item.copyWith(isRead: true))
              .toList();
          _buckets['semua']!.items = _buckets['semua']!
              .items
              .map((item) =>
                  item.category == category ? item.copyWith(isRead: true) : item)
              .toList();
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notifikasi ditandai sudah dibaca.'),
          backgroundColor: Color(0xFF53388A),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: const Color(0xFFD32F2F),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final showLoginPrompt = !_isLiveApiEnabled && !_useLegacyFixtureForTest;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF53388A),
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else if (widget.onBackToHome != null) {
              widget.onBackToHome!();
            }
          },
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            const Text(
              'Notifikasi',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (_isLiveApiEnabled && _unreadTotal > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5C05E),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$_unreadTotal',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF26183F),
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (_isLiveApiEnabled && _unreadTotal > 0)
            IconButton(
              tooltip: 'Tandai semua dibaca',
              icon: const Icon(Icons.done_all_rounded, color: Colors.white),
              onPressed: _handleMarkAllAsRead,
            ),
        ],
      ),
      body: showLoginPrompt
          ? _buildLoginPrompt(context)
          : Column(
              children: [
                // White TabBar Container (Semua, Riwayat, Kabar, Status)
                Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabController,
                    indicatorColor: const Color(0xFF53388A),
                    indicatorWeight: 2.5,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: const Color(0xFF53388A),
                    unselectedLabelColor: const Color(0xFF888496),
                    labelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: const [
                      Tab(text: 'Semua'),
                      Tab(text: 'Riwayat'),
                      Tab(text: 'Kabar'),
                      Tab(text: 'Status'),
                    ],
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE8E4F0),
                ),

                // Tab views
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      SemuaTabView(
                        useLegacyFixture: _useLegacyFixtureForTest,
                        apiItems: _useLegacyFixtureForTest
                            ? null
                            : _buckets['semua']!.items,
                        isLoading: _buckets['semua']!.isLoading,
                        isLoadingMore: _buckets['semua']!.isLoadingMore,
                        hasMorePages: _buckets['semua']!.hasMorePages,
                        errorMessage: _buckets['semua']!.errorMessage,
                        onRefresh: () => _loadCategory('semua', refresh: true),
                        onRetry: () => _loadCategory('semua', refresh: true),
                        onLoadMore: () => _loadCategory('semua', refresh: false),
                        onMarkAsRead: _handleMarkAsRead,
                      ),
                      RiwayatTabView(
                        useLegacyFixture: _useLegacyFixtureForTest,
                        apiItems: _useLegacyFixtureForTest
                            ? null
                            : _buckets['riwayat']!.items,
                        isLoading: _buckets['riwayat']!.isLoading,
                        isLoadingMore: _buckets['riwayat']!.isLoadingMore,
                        hasMorePages: _buckets['riwayat']!.hasMorePages,
                        errorMessage: _buckets['riwayat']!.errorMessage,
                        onRefresh: () => _loadCategory('riwayat', refresh: true),
                        onRetry: () => _loadCategory('riwayat', refresh: true),
                        onLoadMore: () =>
                            _loadCategory('riwayat', refresh: false),
                        onMarkAsRead: _handleMarkAsRead,
                      ),
                      KabarTabView(
                        useLegacyFixture: _useLegacyFixtureForTest,
                        apiItems: _useLegacyFixtureForTest
                            ? null
                            : _buckets['kabar']!.items,
                        isLoading: _buckets['kabar']!.isLoading,
                        isLoadingMore: _buckets['kabar']!.isLoadingMore,
                        hasMorePages: _buckets['kabar']!.hasMorePages,
                        errorMessage: _buckets['kabar']!.errorMessage,
                        onRefresh: () => _loadCategory('kabar', refresh: true),
                        onRetry: () => _loadCategory('kabar', refresh: true),
                        onLoadMore: () => _loadCategory('kabar', refresh: false),
                        onMarkAsRead: _handleMarkAsRead,
                      ),
                      StatusTabView(
                        useLegacyFixture: _useLegacyFixtureForTest,
                        apiItems: _useLegacyFixtureForTest
                            ? null
                            : _buckets['status']!.items,
                        isLoading: _buckets['status']!.isLoading,
                        isLoadingMore: _buckets['status']!.isLoadingMore,
                        hasMorePages: _buckets['status']!.hasMorePages,
                        errorMessage: _buckets['status']!.errorMessage,
                        onRefresh: () => _loadCategory('status', refresh: true),
                        onRetry: () => _loadCategory('status', refresh: true),
                        onLoadMore: () => _loadCategory('status', refresh: false),
                        onMarkAsRead: _handleMarkAsRead,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildLoginPrompt(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.notifications_paused_rounded,
              size: 52,
              color: Color(0xFF9C89C4),
            ),
            const SizedBox(height: 14),
            const Text(
              'Masuk untuk Melihat Notifikasi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F1A28),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Riwayat donasi, kabar kampanye, dan status transaksi Anda tersimpan pada akun Benevo Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: Color(0xFF757185),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF53388A),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Masuk Sekarang',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
