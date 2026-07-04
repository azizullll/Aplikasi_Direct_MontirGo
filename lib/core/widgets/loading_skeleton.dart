import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../constants/app_colors.dart';

class LoadingSkeleton extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;

  const LoadingSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.divider,
      highlightColor: AppColors.surface,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.divider,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class WorkshopCardSkeleton extends StatelessWidget {
  const WorkshopCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Shimmer.fromColors(
        baseColor: AppColors.divider,
        highlightColor: AppColors.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 18, width: 200, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(8))),
                  const SizedBox(height: 8),
                  Container(height: 14, width: 150, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(8))),
                  const SizedBox(height: 12),
                  Row(children: [
                    Container(height: 12, width: 80, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(8))),
                    const SizedBox(width: 16),
                    Container(height: 12, width: 60, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(8))),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeSkeletonLoader extends StatelessWidget {
  const HomeSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.divider,
      highlightColor: AppColors.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner
            Container(height: 160, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(20))),
            const SizedBox(height: 24),
            // Category title
            Container(height: 18, width: 140, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(8))),
            const SizedBox(height: 16),
            // Category grid
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(4, (_) => Container(
                width: 72, height: 80,
                decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(16)),
              )),
            ),
            const SizedBox(height: 24),
            // Workshop title
            Container(height: 18, width: 160, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(8))),
            const SizedBox(height: 16),
            // Workshop cards
            ...List.generate(3, (_) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(height: 100, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(20))),
            )),
          ],
        ),
      ),
    );
  }
}
