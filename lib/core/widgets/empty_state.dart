import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../../features/admin/providers/language_provider.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String emoji;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.emoji = '🔍',
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildIllustration(),
            const SizedBox(height: 24),
            Text(
              title,
              style: AppTextStyles.headingMedium.copyWith(
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 24),
              action!,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 30,
            spreadRadius: 10,
          ),
        ],
      ),
      child: Center(
        child: Text(
          emoji,
          style: const TextStyle(fontSize: 52),
        ),
      ),
    );
  }
}

// Specific empty states
class NoWorkshopFound extends StatelessWidget {
  const NoWorkshopFound({super.key});

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    return EmptyState(
      emoji: '🔧',
      title: lp.isEnglish ? 'No Workshops Found' : 'Bengkel Tidak Ditemukan',
      subtitle: lp.isEnglish
          ? 'Try changing the search filter or expanding your location radius.'
          : 'Coba ubah filter pencarian atau perbesar radius lokasi Anda.',
    );
  }
}

class NoHistoryFound extends StatelessWidget {
  const NoHistoryFound({super.key});

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    return EmptyState(
      emoji: '📋',
      title: lp.isEnglish ? 'No Service History Yet' : 'Belum Ada Riwayat Servis',
      subtitle: lp.isEnglish
          ? 'Your service history will appear here after using MontirGo services.'
          : 'Riwayat servis Anda akan muncul di sini setelah menggunakan layanan MontirGo.',
    );
  }
}

class NoNotificationFound extends StatelessWidget {
  const NoNotificationFound({super.key});

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    return EmptyState(
      emoji: '🔔',
      title: lp.isEnglish ? 'No Notifications' : 'Tidak Ada Notifikasi',
      subtitle: lp.isEnglish
          ? 'Your latest notifications will appear here.'
          : 'Notifikasi terbaru akan muncul di sini.',
    );
  }
}
