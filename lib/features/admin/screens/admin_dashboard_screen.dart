import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/database/database_helper.dart';
import '../providers/language_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> with AutomaticKeepAliveClientMixin {
  Map<String, int> _stats = {
    'totalUsers': 0,
    'totalWorkshops': 0,
    'totalMechanics': 0,
    'totalTransactions': 0,
    'openWorkshops': 0,
    'availableMechanics': 0,
  };
  List<Map<String, dynamic>> _recentActivities = [];
  List<Map<String, dynamic>> _openWorkshops = [];
  bool _isLoading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _fetchStatsAndActivities();
  }

  bool _checkIsOpen(String openTime, String closeTime) {
    if (openTime == closeTime) return true;
    try {
      final now = DateTime.now();
      final openParts = openTime.split(':');
      final closeParts = closeTime.split(':');
      if (openParts.length < 2 || closeParts.length < 2) return false;

      final openHour = int.parse(openParts[0]);
      final openMin = int.parse(openParts[1]);
      final closeHour = int.parse(closeParts[0]);
      final closeMin = int.parse(closeParts[1]);

      final currentMinutes = now.hour * 60 + now.minute;
      final openMinutes = openHour * 60 + openMin;
      final closeMinutes = closeHour * 60 + closeMin;

      if (closeMinutes < openMinutes) {
        // Overnight shift, e.g. open 21:00 to 05:00
        return currentMinutes >= openMinutes || currentMinutes <= closeMinutes;
      } else {
        return currentMinutes >= openMinutes && currentMinutes <= closeMinutes;
      }
    } catch (e) {
      return false;
    }
  }

  Future<void> _fetchStatsAndActivities() async {
    setState(() => _isLoading = true);
    try {
      final stats = await DatabaseHelper().getDashboardStats();
      final activities = await DatabaseHelper().getRecentActivities();
      
      // Get additional operational stats
      final db = await DatabaseHelper().database;
      final workshopsList = await db.query('workshops');
      
      int openWorkshopsCount = 0;
      final List<Map<String, dynamic>> openWorkshopsList = [];
      
      for (final w in workshopsList) {
        final openTime = w['openTime'] as String? ?? '08:00';
        final closeTime = w['closeTime'] as String? ?? '17:00';
        final isOpen = _checkIsOpen(openTime, closeTime);
        if (isOpen) {
          openWorkshopsCount++;
          openWorkshopsList.add(w);
        }
      }
      
      stats['openWorkshops'] = openWorkshopsCount;
      stats['totalWorkshops'] = workshopsList.length;
      
      setState(() {
        _stats = stats;
        _recentActivities = activities;
        _openWorkshops = openWorkshopsList;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  String _formatDateTime(String? isoString) {
    if (isoString == null || isoString.isEmpty) return '';
    try {
      final dt = DateTime.parse(isoString);
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
      return '$hour:$minute - ${dt.day} ${months[dt.month - 1]}';
    } catch (_) {
      return isoString;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final lp = context.watch<LanguageProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: _fetchStatsAndActivities,
        color: AppColors.secondary,
        backgroundColor: AppColors.primary,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            _buildSliverAppBar(context, lp),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Operational Status Banner
                    _buildOverviewCard(lp, isDark),
                    const SizedBox(height: 28),
                    
                    _buildSectionTitle(lp.translate('ringkasan_data'), isDark),
                    const SizedBox(height: 16),
                    _isLoading 
                    ? _buildGridPlaceholder(isDark)
                    : Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              title: lp.translate('total_pengguna'),
                              count: '${_stats['totalUsers']}',
                              icon: Icons.people_rounded,
                              gradientColors: [Colors.blue.shade700, Colors.blue.shade400],
                              shadowColor: Colors.blue.withOpacity(0.2),
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              title: lp.translate('total_bengkel'),
                              count: '${_stats['totalWorkshops']}',
                              icon: Icons.store_rounded,
                              gradientColors: [AppColors.secondaryDark, AppColors.secondary],
                              shadowColor: AppColors.secondary.withOpacity(0.2),
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 32),
                    
                    _buildSectionTitle(lp.translate('aktivitas_terbaru'), isDark),
                    const SizedBox(height: 20),
                    _isLoading
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                      )
                    : _recentActivities.isEmpty
                      ? Container(
                          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: isDark ? const Color(0xFF334155) : AppColors.divider),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.history_rounded, size: 40, color: AppColors.textHint),
                              const SizedBox(height: 12),
                              Text(lp.translate('belum_ada_aktivitas'), style: AppTextStyles.bodyMedium.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary)),
                            ],
                          ),
                        )
                      : Column(
                          children: List.generate(_recentActivities.length, (index) {
                            final act = _recentActivities[index];
                            final isLast = index == _recentActivities.length - 1;
                            
                            IconData icon;
                            Color color;
                            String title = act['title'] as String? ?? '';
                            String subtitle = act['subtitle'] as String? ?? '';

                            switch (act['type']) {
                              case 'user':
                                icon = Icons.person_add_rounded;
                                color = Colors.blue;
                                title = lp.translate('pengguna_baru_terdaftar');
                                if (act['rawName'] != null) {
                                  subtitle = lp.isEnglish
                                      ? '${act['rawName']} registered as a new user'
                                      : '${act['rawName']} mendaftar sebagai pengguna baru';
                                } else {
                                  subtitle = act['subtitle'] as String? ?? '';
                                  if (lp.isEnglish) {
                                    final name = subtitle.replaceAll(' mendaftar sebagai pengguna baru', '');
                                    subtitle = '$name registered as a new user';
                                  }
                                }
                                break;
                              case 'workshop':
                                icon = Icons.store_rounded;
                                color = Colors.orange;
                                title = lp.translate('bengkel_baru_terdaftar');
                                if (act['rawName'] != null && act['rawOwner'] != null) {
                                  subtitle = lp.isEnglish
                                      ? '${act['rawName']} registered by ${act['rawOwner']}'
                                      : '${act['rawName']} didaftarkan oleh ${act['rawOwner']}';
                                } else {
                                  subtitle = act['subtitle'] as String? ?? '';
                                  if (lp.isEnglish) {
                                    subtitle = subtitle.replaceAll(' didaftarkan oleh ', ' registered by ');
                                  }
                                }
                                break;
                              case 'request':
                                icon = Icons.receipt_long_rounded;
                                color = Colors.green;
                                title = lp.translate('transaksi_servis_baru');
                                if (act['rawCustomer'] != null && act['rawComplaint'] != null && act['rawStatus'] != null) {
                                  String statusTrans = act['rawStatus'] as String;
                                  if (lp.isEnglish) {
                                    switch (statusTrans) {
                                      case 'Menunggu Montir':
                                        statusTrans = 'Waiting for Mechanic';
                                        break;
                                      case 'Montir Menuju Lokasi':
                                        statusTrans = 'Mechanic Heading to Location';
                                        break;
                                      case 'Sedang Dikerjakan':
                                        statusTrans = 'In Progress';
                                        break;
                                      case 'Servis Selesai':
                                        statusTrans = 'Completed';
                                        break;
                                      case 'Dibatalkan':
                                        statusTrans = 'Cancelled';
                                        break;
                                    }
                                  }
                                  subtitle = '${act['rawCustomer']}: ${act['rawComplaint']} ($statusTrans)';
                                } else {
                                  subtitle = act['subtitle'] as String? ?? '';
                                  if (lp.isEnglish) {
                                    subtitle = subtitle
                                        .replaceAll('(Menunggu Montir)', '(Waiting for Mechanic)')
                                        .replaceAll('(Montir Menuju Lokasi)', '(Mechanic Heading to Location)')
                                        .replaceAll('(Sedang Dikerjakan)', '(In Progress)')
                                        .replaceAll('(Servis Selesai)', '(Completed)')
                                        .replaceAll('(Dibatalkan)', '(Cancelled)');
                                  }
                                }
                                break;
                              default:
                                icon = Icons.info_rounded;
                                color = Colors.grey;
                            }
                            return _buildTimelineItem(
                              title: title,
                              subtitle: subtitle,
                              icon: icon,
                              color: color,
                              time: act['createdAt'] as String? ?? '',
                              isLast: isLast,
                              isDark: isDark,
                            );
                          }),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, LanguageProvider lp) {
    final user = context.watch<AuthProvider>().currentUser;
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(lp.translate('admin_dashboard'),
                                  style: AppTextStyles.headingMedium.copyWith(color: Colors.white)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.admin_panel_settings_rounded,
                                      color: AppColors.secondary, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${lp.translate('halo')}, ${user?.fullName.split(' ').first ?? 'Admin'}',
                                      style: AppTextStyles.captionLarge.copyWith(
                                        color: Colors.white.withOpacity(0.9)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          _buildLogoutButton(context),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await context.read<AuthProvider>().signOut();
        if (context.mounted) {
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        }
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.secondary, width: 2),
          color: AppColors.primaryLight,
        ),
        child: const Icon(Icons.logout_rounded, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTextStyles.headingMedium.copyWith(
            color: isDark ? Colors.white : AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showOpenWorkshopsDialog(BuildContext context, LanguageProvider lp, bool isDark) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: isDark ? const Color(0xFF1E293B) : AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 24,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.store_rounded, color: AppColors.secondary, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          lp.translate('bengkel_buka'),
                          style: AppTextStyles.headingMedium.copyWith(
                            color: isDark ? Colors.white : AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: isDark ? Colors.white70 : AppColors.textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_openWorkshops.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.storefront_rounded, size: 48, color: isDark ? Colors.white24 : AppColors.textHint),
                          const SizedBox(height: 12),
                          Text(
                            lp.isEnglish ? 'No workshops currently open' : 'Tidak ada bengkel yang buka saat ini',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: isDark ? Colors.white70 : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.5,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _openWorkshops.length,
                      separatorBuilder: (context, index) => Divider(
                        color: isDark ? const Color(0xFF334155) : AppColors.divider,
                      ),
                      itemBuilder: (context, index) {
                        final workshop = _openWorkshops[index];
                        final name = workshop['name'] as String? ?? '';
                        final owner = workshop['ownerName'] as String? ?? '';
                        final address = workshop['address'] as String? ?? '';
                        final openTime = workshop['openTime'] as String? ?? '';
                        final closeTime = workshop['closeTime'] as String? ?? '';

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.secondary.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.storefront_rounded, color: AppColors.secondary, size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: AppTextStyles.bodyLarge.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? Colors.white : AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${lp.isEnglish ? "Owner" : "Pemilik"}: $owner',
                                      style: AppTextStyles.captionLarge.copyWith(
                                        color: isDark ? Colors.white70 : AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${lp.isEnglish ? "Hours" : "Jam Buka"}: $openTime - $closeTime',
                                      style: AppTextStyles.captionLarge.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.greenAccent.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(Icons.location_on_rounded, size: 12, color: isDark ? Colors.white54 : AppColors.textHint),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            address,
                                            style: AppTextStyles.captionSmall.copyWith(
                                              color: isDark ? Colors.white54 : AppColors.textHint,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.bottomRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      lp.translate('selesai'),
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOverviewCard(LanguageProvider lp, bool isDark) {
    final openWorkshops = _stats['openWorkshops'] ?? 0;
    final totalWorkshops = _stats['totalWorkshops'] ?? 0;
    final openRatio = totalWorkshops > 0 ? openWorkshops / totalWorkshops : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF334155), const Color(0xFF1E293B)]
              : [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.3) : AppColors.primary.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                lp.translate('status_operasional'),
                style: AppTextStyles.headingSmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, color: Colors.green, size: 8),
                    const SizedBox(width: 6),
                    Text(
                      lp.translate('sistem_online'),
                      style: AppTextStyles.captionLarge.copyWith(
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(lp.translate('total_bengkel'), style: AppTextStyles.captionLarge.copyWith(color: Colors.white70)),
                        Text('$totalWorkshops', style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: 1.0,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.blueAccent),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showOpenWorkshopsDialog(context, lp, isDark),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(lp.translate('bengkel_buka'), style: AppTextStyles.captionLarge.copyWith(color: Colors.white70)),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.info_outline_rounded, color: Colors.white70, size: 14),
                                ],
                              ),
                              Text('$openWorkshops/$totalWorkshops', style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: openRatio,
                              backgroundColor: Colors.white.withOpacity(0.1),
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required List<Color> gradientColors,
    required Color shadowColor,
    required bool isDark,
  }) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(isDark ? 0.2 : 0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [gradientColors[0].withOpacity(0.15), gradientColors[1].withOpacity(0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white70 : AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: gradientColors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: shadowColor,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(icon, color: Colors.white, size: 18),
                    ),
                  ],
                ),
                Text(
                  count,
                  style: AppTextStyles.headingXL.copyWith(
                    fontSize: 26,
                    color: isDark ? Colors.white : AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String time,
    required bool isLast,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: color.withOpacity(0.2), width: 1.5),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 48,
                color: isDark ? const Color(0xFF334155) : AppColors.divider,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isDark ? const Color(0xFF334155) : AppColors.divider.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withOpacity(isDark ? 0.2 : 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatDateTime(time),
                      style: AppTextStyles.captionSmall.copyWith(color: isDark ? Colors.white54 : AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: AppTextStyles.captionLarge.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGridPlaceholder(bool isDark) {
    return Row(
      children: List.generate(2, (index) => Expanded(
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textHint),
            ),
          ),
        ),
      )),
    );
  }
}
