import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/workshop_provider.dart';
import '../models/workshop_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/loading_skeleton.dart';


class WorkshopDetailScreen extends StatefulWidget {
  final String workshopId;
  const WorkshopDetailScreen({super.key, required this.workshopId});

  @override
  State<WorkshopDetailScreen> createState() => _WorkshopDetailScreenState();
}

class _WorkshopDetailScreenState extends State<WorkshopDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkshopProvider>().selectWorkshop(widget.workshopId);
    });
  }

  Future<void> _callPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _launchMaps(String name, String address) async {
    final destination = Uri.encodeComponent('$name, $address');
    final url = 'https://www.google.com/maps/dir/?api=1&destination=$destination';
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint('Could not launch maps: $e');
    }
  }



  @override
  Widget build(BuildContext context) {
    return Consumer<WorkshopProvider>(builder: (_, wp, __) {
      final w = wp.selectedWorkshop;
      if (w == null) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator(color: AppColors.secondary)),
        );
      }
      return Scaffold(
        backgroundColor: AppColors.background,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildSliverAppBar(w),
            SliverToBoxAdapter(child: _buildContent(w, wp.reviews)),
          ],
        ),
        bottomNavigationBar: _buildBottomBar(w),
      );
    });
  }

  Widget _buildSliverAppBar(WorkshopModel w) {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
        style: IconButton.styleFrom(backgroundColor: Colors.black26),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.share_rounded, color: Colors.white),
          onPressed: () {},
          style: IconButton.styleFrom(backgroundColor: Colors.black26),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
             _buildImage(w.photoUrl),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black54],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(WorkshopModel w, List<ReviewModel> reviews) {
    return Column(
      children: [
        _buildInfoCard(w),
        _buildServicesCard(w),
        _buildOperationalCard(w),
        _buildMapPreview(w),
        _buildReviewsSection(reviews),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildInfoCard(WorkshopModel w) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(w.name, style: AppTextStyles.headingLarge),
                    const SizedBox(height: 4),
                    Text('Pemilik: ${w.ownerName}',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: w.isOpen ? AppColors.successLight : AppColors.errorLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 8, height: 8,
                    decoration: BoxDecoration(
                      color: w.isOpen ? AppColors.success : AppColors.error,
                      shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text(w.isOpen ? 'Buka' : 'Tutup',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: w.isOpen ? AppColors.success : AppColors.error)),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Rating row
          Row(children: [
            ...List.generate(5, (i) => Icon(
              i < w.rating.floor() ? Icons.star_rounded : Icons.star_border_rounded,
              color: AppColors.secondary, size: 18)),
            const SizedBox(width: 8),
            Text('${w.ratingDisplay} (${w.reviewCount} ulasan)',
              style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          // Description
          Text('Tentang Bengkel', style: AppTextStyles.headingSmall),
          const SizedBox(height: 6),
          Text(w.description, style: AppTextStyles.bodySmall.copyWith(height: 1.6)),
          const SizedBox(height: 16),
          // Address & phone
          _infoRow(Icons.location_on_rounded, w.address),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _callPhone(w.phone),
            child: _infoRow(Icons.phone_rounded, w.phone,
              color: AppColors.primary, isLink: true),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {Color? color, bool isLink = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color ?? AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
            style: AppTextStyles.bodySmall.copyWith(
              color: color,
              decoration: isLink ? TextDecoration.underline : null)),
        ),
      ],
    );
  }

  Widget _buildServicesCard(WorkshopModel w) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Layanan Tersedia', style: AppTextStyles.headingSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: w.services.map((s) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.check_circle_rounded, color: AppColors.secondary, size: 14),
                const SizedBox(width: 6),
                Text(s, style: AppTextStyles.labelMedium.copyWith(color: Colors.white)),
              ]),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOperationalCard(WorkshopModel w) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Jam Operasional', style: AppTextStyles.headingSmall),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _timeBox('Buka', w.openTime, AppColors.successLight, AppColors.success),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _timeBox('Tutup', w.closeTime, AppColors.errorLight, AppColors.error),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timeBox(String label, String time, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Text(label, style: AppTextStyles.captionLarge.copyWith(color: fg)),
        const SizedBox(height: 4),
        Text(time, style: AppTextStyles.headingMedium.copyWith(color: fg)),
      ]),
    );
  }

  Widget _buildMapPreview(WorkshopModel w) {
    return GestureDetector(
      onTap: () => _launchMaps(w.name, w.address),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        height: 180,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(gradient: AppColors.heroGradient),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.map_rounded, color: Colors.white54, size: 48),
                      const SizedBox(height: 8),
                      Text('Lihat Rute Navigasi',
                        style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70)),
                      const SizedBox(height: 4),
                      Text('${w.latitude.toStringAsFixed(4)}, ${w.longitude.toStringAsFixed(4)}',
                        style: AppTextStyles.captionLarge.copyWith(color: Colors.white38)),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(top: 12, right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(12)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.navigation_rounded, size: 14, color: AppColors.primary),
                  const SizedBox(width: 5),
                  Text('Lihat Rute', style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsSection(List<ReviewModel> reviews) {
    if (reviews.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ulasan Pelanggan', style: AppTextStyles.headingSmall),
          const SizedBox(height: 16),
          ...reviews.take(5).map((r) => _buildReviewItem(r)),
        ],
      ),
    );
  }

  Widget _buildReviewItem(ReviewModel r) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryLight,
            backgroundImage: r.userPhotoUrl != null ? NetworkImage(r.userPhotoUrl!) : null,
            child: r.userPhotoUrl == null
                ? Text(r.userName.isNotEmpty ? r.userName[0].toUpperCase() : 'U',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(r.userName, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Row(children: List.generate(5, (i) =>
                    Icon(i < r.rating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: AppColors.secondary, size: 12))),
                ]),
                const SizedBox(height: 4),
                Text(r.comment, style: AppTextStyles.bodySmall.copyWith(height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(WorkshopModel w) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, -4))],
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _launchMaps(w.name, w.address),
          icon: const Icon(Icons.navigation_rounded, size: 18),
          label: const Text('Navigasi Sekarang'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 15),
            elevation: 0,
          ),
        ),
      ),
    );
  }

  Widget _buildImage(String? url) {
    final fallback = Container(
      decoration: BoxDecoration(gradient: AppColors.heroGradient),
      child: const Center(child: Icon(Icons.car_repair_rounded, size: 80, color: Colors.white24)),
    );
    if (url == null || url.isEmpty) return fallback;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback);
    } else {
      return Image.file(File(url), fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback);
    }
  }
}
