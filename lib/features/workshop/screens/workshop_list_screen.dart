import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/workshop_provider.dart';
import '../models/workshop_model.dart';
import 'workshop_detail_screen.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/constants/app_constants.dart';

class WorkshopListScreen extends StatefulWidget {
  const WorkshopListScreen({super.key});

  @override
  State<WorkshopListScreen> createState() => _WorkshopListScreenState();
}

class _WorkshopListScreenState extends State<WorkshopListScreen>
    with AutomaticKeepAliveClientMixin {
  final _searchCtrl = TextEditingController();
  String _sortBy = 'distance';
  bool _openOnly = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final wp = context.read<WorkshopProvider>();
      if (wp.selectedCategory != null) {
        wp.loadWorkshopsByCategory(wp.selectedCategory!);
      } else {
        wp.loadAll();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<WorkshopModel> _getSortedList(List<WorkshopModel> list) {
    var filtered = _openOnly ? list.where((w) => w.isOpen).toList() : list;
    if (_searchCtrl.text.isNotEmpty) {
      final q = _searchCtrl.text.toLowerCase();
      filtered = filtered.where((w) =>
          w.name.toLowerCase().contains(q) ||
          w.address.toLowerCase().contains(q)).toList();
    }
    switch (_sortBy) {
      case 'rating':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'name':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      default:
        filtered.sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final wp = context.watch<WorkshopProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildFilterBar(),
          _buildCategoryFilterBar(wp),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Daftar Bengkel'),
      backgroundColor: AppColors.primary,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: Colors.white, fontFamily: 'Poppins', fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Cari bengkel...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.6), fontFamily: 'Poppins', fontSize: 14),
                prefixIcon: Icon(Icons.search_rounded, color: Colors.white.withOpacity(0.7), size: 20),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                fillColor: Colors.transparent,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // Sort
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _filterChip('Terdekat', 'distance'),
                  const SizedBox(width: 8),
                  _filterChip('Rating', 'rating'),
                  const SizedBox(width: 8),
                  _filterChip('A-Z', 'name'),
                  const SizedBox(width: 8),
                  _openFilterChip(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilterBar(WorkshopProvider wp) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: SizedBox(
        height: 38,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: AppConstants.serviceCategories.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              final isSelected = wp.selectedCategory == null;
              return GestureDetector(
                onTap: () => wp.selectCategory(null),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      'Semua',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            }
            final cat = AppConstants.serviceCategories[i - 1];
            final code = cat['code'] as String;
            final isSelected = wp.selectedCategory == code;
            final label = cat['label'].toString().replaceAll('\n', ' ');

            return GestureDetector(
              onTap: () => wp.selectCategory(code),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(cat['icon'] as String),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final isSelected = _sortBy == value;
    return GestureDetector(
      onTap: () => setState(() => _sortBy = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(label,
          style: AppTextStyles.labelMedium.copyWith(
            color: isSelected ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }

  Widget _openFilterChip() {
    return GestureDetector(
      onTap: () => setState(() => _openOnly = !_openOnly),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: _openOnly ? AppColors.success : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.circle, size: 8, color: _openOnly ? Colors.white : AppColors.success),
          const SizedBox(width: 5),
          Text('Buka', style: AppTextStyles.labelMedium.copyWith(
            color: _openOnly ? Colors.white : AppColors.textSecondary)),
        ]),
      ),
    );
  }

  Widget _buildList() {
    return Consumer<WorkshopProvider>(builder: (_, wp, __) {
      if (wp.isLoading) {
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: 5,
          itemBuilder: (_, __) => const WorkshopCardSkeleton(),
        );
      }
      final list = _getSortedList(wp.workshops);
      if (list.isEmpty) {
        return const Center(child: NoWorkshopFound());
      }
      return RefreshIndicator(
        color: AppColors.secondary,
        onRefresh: () => wp.loadAll(),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          itemCount: list.length,
          itemBuilder: (_, i) => _buildCard(list[i]),
        ),
      );
    });
  }

  Widget _buildCard(WorkshopModel w) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => WorkshopDetailScreen(workshopId: w.id))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Stack(children: [
                Container(
                  height: 160, width: double.infinity,
                  color: AppColors.surfaceVariant,
                  child: _buildImage(w.photoUrl),
                ),
                // Gradient overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(gradient: AppColors.cardOverlayGradient),
                  ),
                ),
                // Status badge
                Positioned(top: 12, right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: w.isOpen ? AppColors.success : AppColors.error,
                      borderRadius: BorderRadius.circular(10)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 6, height: 6,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                      const SizedBox(width: 5),
                      Text(w.isOpen ? 'Buka' : 'Tutup',
                        style: AppTextStyles.labelSmall.copyWith(color: Colors.white)),
                    ]),
                  ),
                ),
                // Distance badge
                Positioned(bottom: 10, left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(10)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.near_me_rounded, color: Colors.white, size: 12),
                      const SizedBox(width: 4),
                      Text(w.distanceDisplay,
                        style: AppTextStyles.labelSmall.copyWith(color: Colors.white)),
                    ]),
                  ),
                ),
              ]),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(w.name,
                          style: AppTextStyles.headingSmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      Row(children: [
                        const Icon(Icons.star_rounded, color: AppColors.secondary, size: 15),
                        const SizedBox(width: 3),
                        Text(w.ratingDisplay,
                          style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600)),
                        Text(' (${w.reviewCount})',
                          style: AppTextStyles.captionLarge),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(children: [
                    Icon(Icons.location_on_outlined, color: AppColors.textSecondary, size: 14),
                    const SizedBox(width: 4),
                    Expanded(child: Text(w.address,
                      style: AppTextStyles.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: 10),
                  // Services chips
                  Wrap(spacing: 6, runSpacing: 6,
                    children: w.services.take(3).map((s) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                      ),
                      child: Text(s, style: AppTextStyles.captionSmall.copyWith(
                        color: AppColors.primary, fontWeight: FontWeight.w500)),
                    )).toList(),
                  ),
                  const SizedBox(height: 12),
                  // CTA
                  ElevatedButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => WorkshopDetailScreen(workshopId: w.id))),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: const Text('Lihat Detail', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Center(
    child: Icon(Icons.car_repair_rounded, color: AppColors.border, size: 48));

  Widget _buildImage(String? url) {
    if (url == null || url.isEmpty) return _placeholder();
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder());
    } else {
      return Image.file(File(url), fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder());
    }
  }
}
