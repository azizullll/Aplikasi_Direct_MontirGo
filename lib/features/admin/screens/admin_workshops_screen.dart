import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../workshop/models/workshop_model.dart';
import '../../workshop/providers/workshop_provider.dart';
import 'admin_add_workshop_screen.dart';

class AdminWorkshopsScreen extends StatefulWidget {
  const AdminWorkshopsScreen({super.key});

  @override
  State<AdminWorkshopsScreen> createState() => _AdminWorkshopsScreenState();
}

class _AdminWorkshopsScreenState extends State<AdminWorkshopsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkshopProvider>().loadAll();
    });
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Consumer<WorkshopProvider>(
        builder: (context, provider, child) {
          final query = _searchCtrl.text.trim().toLowerCase();
          final workshops = provider.workshops.where((w) {
            if (query.isEmpty) return true;
            return w.name.toLowerCase().contains(query) ||
                w.address.toLowerCase().contains(query) ||
                w.services.any((s) => s.toLowerCase().contains(query));
          }).toList();

          return CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              _buildSliverAppBar(isDark),
              SliverToBoxAdapter(child: _buildSearchBar(isDark)),
              if (provider.isLoading)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(child: CircularProgressIndicator(color: isDark ? AppColors.secondary : AppColors.primary)),
                  ),
                )
              else if (provider.workshops.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        'Belum ada data bengkel.',
                        style: AppTextStyles.bodyMedium.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary),
                      ),
                    ),
                  ),
                )
              else if (workshops.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        'Bengkel tidak ditemukan.',
                        style: AppTextStyles.bodyMedium.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(top: 16, bottom: 120),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildWorkshopCard(workshops[index], isDark),
                      childCount: workshops.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AdminAddWorkshopScreen()),
            );
          },
          backgroundColor: isDark ? AppColors.secondary : AppColors.primary,
          child: Icon(Icons.add, color: isDark ? AppColors.primary : Colors.white),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: isDark ? const Color(0xFF1E293B) : AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : AppColors.heroGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Manajemen Bengkel', style: AppTextStyles.headingLarge.copyWith(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('Kelola data mitra bengkel', style: AppTextStyles.bodySmall.copyWith(color: Colors.white70)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.shadow.withOpacity(isDark ? 0.2 : 0.1), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: TextField(
        controller: _searchCtrl,
        style: AppTextStyles.bodyMedium.copyWith(color: isDark ? Colors.white : AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Cari nama bengkel...',
          hintStyle: AppTextStyles.bodySmall.copyWith(color: isDark ? Colors.white54 : AppColors.textHint),
          prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 22),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear_rounded, color: AppColors.textSecondary, size: 20),
                  onPressed: () {
                    _searchCtrl.clear();
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildWorkshopCard(WorkshopModel w, bool isDark) {
    bool isVerified = true; // Temporary
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow.withOpacity(isDark ? 0.1 : 0.05), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 70, height: 70,
              color: isDark ? const Color(0xFF0F172A) : AppColors.surfaceVariant,
              child: _buildImage(w.photoUrl),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  w.name, 
                  style: AppTextStyles.bodyLarge.copyWith(color: isDark ? Colors.white : AppColors.textPrimary), 
                  maxLines: 1, 
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  w.address, 
                  style: AppTextStyles.captionLarge.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary), 
                  maxLines: 1, 
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isVerified
                        ? (isDark ? Colors.green.withOpacity(0.2) : AppColors.successLight)
                        : (isDark ? Colors.red.withOpacity(0.2) : AppColors.errorLight),
                    borderRadius: BorderRadius.circular(8)),
                  child: Text(isVerified ? 'Terverifikasi' : 'Belum Diverifikasi',
                    style: AppTextStyles.captionSmall.copyWith(
                      color: isVerified
                          ? (isDark ? Colors.greenAccent : AppColors.success)
                          : (isDark ? Colors.redAccent : AppColors.error),
                      fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                icon: Icon(Icons.edit_outlined, color: isDark ? AppColors.secondary : AppColors.primary, size: 20),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminAddWorkshopScreen(workshop: w),
                    ),
                  );
                },
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(8),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                onPressed: () => _showDeleteConfirmation(context, w, isDark),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(8),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WorkshopModel w, bool isDark) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Hapus Bengkel'),
        content: Text('Apakah Anda yakin ingin menghapus bengkel "${w.name}" dari database? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogCtx);
              await context.read<WorkshopProvider>().deleteWorkshop(w.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Bengkel "${w.name}" berhasil dihapus.'),
                    backgroundColor: AppColors.error,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String? url) {
    final placeholder = Icon(Icons.store_rounded, color: AppColors.border, size: 32);
    if (url == null || url.isEmpty) return placeholder;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder);
    } else {
      return Image.file(File(url), fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder);
    }
  }
}
