import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../workshop/providers/workshop_provider.dart';
import '../../admin/providers/language_provider.dart';
import '../../workshop/models/workshop_model.dart';
import '../../workshop/screens/workshop_detail_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../shared/main_shell.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  final _searchCtrl = TextEditingController();
  int _bannerIndex = 0;
  final _bannerController = PageController();
  bool _isSearching = false;

  final List<Map<String, dynamic>> _banners = [
    {'title': 'Montir Darurat\n24 Jam', 'sub': 'Siap membantu kapan saja', 'color': AppColors.secondary, 'emoji': '🚨'},
    {'title': 'Ganti Oli\nGratis Cek Mobil', 'sub': 'Promo spesial hari ini', 'color': AppColors.accent, 'emoji': '🛢️'},
    {'title': 'Download & Hemat\n50rb Pertama', 'sub': 'Gunakan kode: MONTIRGO50', 'color': AppColors.primaryLight, 'emoji': '🎁'},
  ];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkshopProvider>().init();
      _startBannerAutoplay();
    });
  }

  void _startBannerAutoplay() {
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      final next = (_bannerIndex + 1) % _banners.length;
      _bannerController.animateToPage(next,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      _startBannerAutoplay();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.secondary,
        backgroundColor: AppColors.surface,
        onRefresh: () => context.read<WorkshopProvider>().loadAll(),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            _buildSliverAppBar(),
            SliverToBoxAdapter(child: _buildSearchBar()),
            SliverToBoxAdapter(child: _buildBannerSection()),
            SliverToBoxAdapter(child: _buildCategorySection()),
            SliverToBoxAdapter(child: _buildNearbySection()),
            SliverToBoxAdapter(child: _buildPopularSection()),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    final lp = context.watch<LanguageProvider>();
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
          child: Stack(
            children: [
              Positioned(right: -20, top: -20,
                child: Container(width: 160, height: 160,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05)))),
              Positioned(left: -40, bottom: -40,
                child: Container(width: 200, height: 200,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: AppColors.secondary.withOpacity(0.06)))),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Consumer<AuthProvider>(
                    builder: (_, auth, __) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lp.isEnglish
                                        ? 'Hello, ${auth.currentUser?.fullName.split(' ').first ?? 'User'} 👋'
                                        : 'Halo, ${auth.currentUser?.fullName.split(' ').first ?? 'Pengguna'} 👋',
                                    style: AppTextStyles.headingMedium.copyWith(color: Colors.white),
                                  ),
                                  const SizedBox(height: 4),
                                  Consumer<WorkshopProvider>(
                                    builder: (_, wp, __) => Row(
                                      children: [
                                        const Icon(Icons.location_on_rounded,
                                          color: AppColors.secondary, size: 14),
                                        const SizedBox(width: 4),
                                        Text(
                                          wp.userPosition != null
                                              ? (lp.isEnglish ? 'Location detected' : 'Lokasi terdeteksi')
                                              : (lp.isEnglish ? 'Enable location' : 'Aktifkan lokasi'),
                                          style: AppTextStyles.captionLarge.copyWith(
                                            color: Colors.white.withOpacity(0.75)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _buildAvatarButton(auth),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarButton(AuthProvider auth) {
    final photoUrl = auth.currentUser?.photoUrl;
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.secondary, width: 2),
          color: AppColors.primaryLight,
        ),
        child: ClipOval(
          child: photoUrl != null
              ? (photoUrl.startsWith('http')
                  ? Image.network(photoUrl, fit: BoxFit.cover)
                  : Image.file(File(photoUrl), fit: BoxFit.cover))
              : Center(
                  child: Text(
                    (auth.currentUser?.fullName.isNotEmpty ?? false)
                        ? auth.currentUser!.fullName[0].toUpperCase()
                        : 'M',
                    style: AppTextStyles.headingSmall.copyWith(color: Colors.white),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    final lp = context.watch<LanguageProvider>();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Consumer<WorkshopProvider>(
        builder: (_, wp, __) => Column(
          children: [
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: lp.isEnglish ? 'Search workshops, services...' : 'Cari bengkel, layanan...',
                hintStyle: AppTextStyles.bodySmall,
                prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 22),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          wp.clearSearch();
                          setState(() => _isSearching = false);
                        })
                    : null,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                fillColor: Colors.transparent,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onChanged: (v) {
                setState(() => _isSearching = v.isNotEmpty);
                wp.search(v);
              },
            ),
            if (_isSearching && wp.searchResults.isNotEmpty) _buildSearchResults(wp.searchResults),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults(List<WorkshopModel> results) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 250),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: results.length,
        itemBuilder: (_, i) {
          final w = results[i];
          return ListTile(
            dense: true,
            leading: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.car_repair_rounded, color: AppColors.primary, size: 18),
            ),
            title: Text(w.name, style: AppTextStyles.bodyMedium),
            subtitle: Text(w.address, style: AppTextStyles.captionLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: Text(w.distanceDisplay, style: AppTextStyles.captionLarge.copyWith(color: AppColors.primary)),
            onTap: () {
              FocusScope.of(context).unfocus();
              _searchCtrl.clear();
              context.read<WorkshopProvider>().clearSearch();
              setState(() => _isSearching = false);
              Navigator.push(context, MaterialPageRoute(
                  builder: (_) => WorkshopDetailScreen(workshopId: w.id)));
            },
          );
        },
      ),
    );
  }

  Widget _buildBannerSection() {
    return Column(
      children: [
        const SizedBox(height: 20),
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _bannerController,
            onPageChanged: (i) => setState(() => _bannerIndex = i),
            itemCount: _banners.length,
            itemBuilder: (_, i) => _buildBannerCard(_banners[i]),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == _bannerIndex ? 24 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == _bannerIndex ? AppColors.primary : AppColors.divider,
              borderRadius: BorderRadius.circular(4),
            ),
          )),
        ),
      ],
    );
  }

  Widget _buildBannerCard(Map<String, dynamic> b) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: b['color'] as Color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(
          color: (b['color'] as Color).withOpacity(0.35),
          blurRadius: 20, offset: const Offset(0, 6))],
      ),
      child: Stack(
        children: [
          Positioned(right: -16, bottom: -16,
            child: Text(b['emoji'] as String,
              style: const TextStyle(fontSize: 90))),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(b['title'] as String,
                  style: AppTextStyles.headingLarge.copyWith(color: Colors.white, height: 1.2)),
                const SizedBox(height: 8),
                Text(b['sub'] as String,
                  style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withOpacity(0.85))),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.4)),
                  ),
                  child: Text('Lihat Sekarang →',
                    style: AppTextStyles.labelMedium.copyWith(color: Colors.white)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection() {
    final lp = context.watch<LanguageProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Row(
            children: [
              Text(lp.isEnglish ? 'Services' : 'Layanan', style: AppTextStyles.headingMedium),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  context.read<WorkshopProvider>().selectCategory(null);
                  context.findAncestorStateOfType<MainShellState>()?.setTab(1);
                },
                child: Text(lp.isEnglish ? 'All' : 'Semua', style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 95,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            physics: const BouncingScrollPhysics(),
            itemCount: AppConstants.serviceCategories.length,
            itemBuilder: (_, i) {
              final cat = AppConstants.serviceCategories[i];
              return _buildCategoryItem(cat, lp);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(Map<String, dynamic> cat, LanguageProvider lp) {
    String getCategoryLabel(Map<String, dynamic> c, bool isEnglish) {
      if (!isEnglish) return c['label'] as String;
      switch (c['code'] as String) {
        case 'ganti_oli': return 'Oil\nChange';
        case 'tambal_ban_tubeless': return 'Tire\nPatch';
        case 'servis_injeksi': return 'Injection\nService';
        case 'tune_up_mesin': return 'Engine\nTune Up';
        case 'ganti_aki': return 'Battery\nChange';
        case 'overhaul_turun_mesin': return 'Engine\nOverhaul';
        case 'cuci_salju': return 'Snow\nWash';
        default: return c['label'] as String;
      }
    }
    
    

    return GestureDetector(
      onTap: () {
        context.read<WorkshopProvider>().selectCategory(cat['code'] as String);
        context.findAncestorStateOfType<MainShellState>()?.setTab(1);
      },
      child: Container(
        width: 72,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 12, offset: const Offset(0, 3))],
              ),
              child: Center(child: Text(cat['icon'] as String, style: const TextStyle(fontSize: 26))),
            ),
            const SizedBox(height: 8),
            Text(getCategoryLabel(cat, lp.isEnglish),
              style: AppTextStyles.captionSmall.copyWith(color: AppColors.textSecondary, height: 1.2),
              textAlign: TextAlign.center, maxLines: 2),
          ],
        ),
      ),
    );
  }

  Widget _buildNearbySection() {
    final lp = context.watch<LanguageProvider>();
    return Consumer<WorkshopProvider>(builder: (_, wp, __) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Row(
              children: [
                Text(lp.isEnglish ? 'Nearest Workshops' : 'Bengkel Terdekat', style: AppTextStyles.headingMedium),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    context.read<WorkshopProvider>().selectCategory(null);
                    context.findAncestorStateOfType<MainShellState>()?.setTab(1);
                  },
                  child: Text(lp.isEnglish ? 'See All' : 'Lihat Semua', style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          if (wp.isLoading)
            const HomeSkeletonLoader()
          else if (wp.nearbyWorkshops.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: NoWorkshopFound())
          else
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                physics: const BouncingScrollPhysics(),
                itemCount: wp.nearbyWorkshops.length,
                itemBuilder: (_, i) => _buildNearbyCard(wp.nearbyWorkshops[i], lp),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildNearbyCard(WorkshopModel w, LanguageProvider lp) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          _pageRoute(WorkshopDetailScreen(workshopId: w.id))),
      child: Container(
        width: 200,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Stack(
                children: [
                  Container(
                    height: 100,
                    color: AppColors.surfaceVariant,
                    child: _buildImage(w.photoUrl, height: 100),
                  ),
                  Positioned(top: 8, right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: w.isOpen ? AppColors.success : AppColors.error,
                        borderRadius: BorderRadius.circular(8)),
                      child: Text(w.isOpen ? (lp.isEnglish ? 'Open' : 'Buka') : (lp.isEnglish ? 'Closed' : 'Tutup'),
                        style: AppTextStyles.labelSmall.copyWith(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.name, style: AppTextStyles.bodyLarge,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.star_rounded, color: AppColors.secondary, size: 13),
                    const SizedBox(width: 3),
                    Text(w.ratingDisplay, style: AppTextStyles.captionLarge.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Icon(Icons.location_on_rounded, color: AppColors.textSecondary, size: 13),
                    const SizedBox(width: 2),
                    Text(w.distanceDisplay, style: AppTextStyles.captionLarge),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularSection() {
    final lp = context.watch<LanguageProvider>();
    return Consumer<WorkshopProvider>(builder: (_, wp, __) {
      if (wp.popularWorkshops.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Text(lp.isEnglish ? 'Popular Workshops ⭐' : 'Bengkel Populer ⭐', style: AppTextStyles.headingMedium),
          ),
          ...wp.popularWorkshops.map((w) => _buildPopularCard(w, lp)),
        ],
      );
    });
  }

  Widget _buildPopularCard(WorkshopModel w, LanguageProvider lp) {
    return GestureDetector(
      onTap: () => Navigator.push(context, _pageRoute(WorkshopDetailScreen(workshopId: w.id))),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 70, height: 70,
                color: AppColors.surfaceVariant,
                child: _buildImage(w.photoUrl),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.name, style: AppTextStyles.bodyLarge,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(w.address, style: AppTextStyles.captionLarge,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(children: [
                    _ratingChip(w.ratingDisplay),
                    const SizedBox(width: 8),
                    _distanceChip(w.distanceDisplay),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: w.isOpen ? AppColors.successLight : AppColors.errorLight,
                        borderRadius: BorderRadius.circular(8)),
                      child: Text(w.isOpen ? (lp.isEnglish ? 'Open' : 'Buka') : (lp.isEnglish ? 'Closed' : 'Tutup'),
                        style: AppTextStyles.captionSmall.copyWith(
                          color: w.isOpen ? AppColors.success : AppColors.error,
                          fontWeight: FontWeight.w600)),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ratingChip(String rating) => Row(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.star_rounded, color: AppColors.secondary, size: 13),
    const SizedBox(width: 2),
    Text(rating, style: AppTextStyles.captionLarge.copyWith(fontWeight: FontWeight.w600)),
  ]);

  Widget _distanceChip(String dist) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.near_me_rounded, color: AppColors.primary, size: 12),
    const SizedBox(width: 2),
    Text(dist, style: AppTextStyles.captionLarge.copyWith(color: AppColors.primary)),
  ]);

  Widget _workshopPlaceholder() => Center(
    child: Icon(Icons.car_repair_rounded, color: AppColors.border, size: 32));



  PageRouteBuilder _pageRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, anim, __) => page,
      transitionsBuilder: (_, anim, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: child,
      ),
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildImage(String? url, {double? height}) {
    if (url == null || url.isEmpty) return _workshopPlaceholder();
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(url, width: double.infinity, height: height, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _workshopPlaceholder());
    } else {
      return Image.file(File(url), width: double.infinity, height: height, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _workshopPlaceholder());
    }
  }
}
