import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/mechanic_provider.dart';
import '../models/service_request_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';

class TrackingScreen extends StatefulWidget {
  final String requestId;
  const TrackingScreen({super.key, required this.requestId});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  final List<Map<String, dynamic>> _statusSteps = [
    {'label': 'Menunggu\nKonfirmasi', 'icon': Icons.hourglass_empty_rounded, 'status': AppConstants.statusWaiting},
    {'label': 'Permintaan\nDiterima', 'icon': Icons.check_circle_outline_rounded, 'status': AppConstants.statusAccepted},
    {'label': 'Montir\nDalam Perjalanan', 'icon': Icons.directions_bike_rounded, 'status': AppConstants.statusOnWay},
    {'label': 'Montir\nTiba', 'icon': Icons.location_on_rounded, 'status': AppConstants.statusArrived},
    {'label': 'Servis\nSelesai', 'icon': Icons.task_alt_rounded, 'status': AppConstants.statusDone},
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _callMechanic(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _showCancelDialog(MechanicProvider mp) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Batalkan Permintaan?', style: AppTextStyles.headingSmall),
        content: Text('Apakah Anda yakin ingin membatalkan permintaan montir ini?',
          style: AppTextStyles.bodySmall),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Tidak', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, elevation: 0),
            child: const Text('Ya, Batalkan', style: TextStyle(fontFamily: 'Poppins')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await mp.cancelRequest();
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ServiceRequestModel?>(
      stream: context.read<MechanicProvider>().streamActiveRequest(widget.requestId),
      builder: (_, snap) {
        final req = snap.data ?? context.read<MechanicProvider>().activeRequest;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Tracking Montir'),
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: req == null
              ? const Center(child: CircularProgressIndicator(color: AppColors.secondary))
              : _buildContent(req),
        );
      },
    );
  }

  Widget _buildContent(ServiceRequestModel req) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      child: Column(
        children: [
          _buildStatusCard(req),
          const SizedBox(height: 16),
          _buildTimeline(req),
          const SizedBox(height: 16),
          _buildMechanicCard(req),
          const SizedBox(height: 16),
          _buildRequestInfoCard(req),
          const SizedBox(height: 16),
          _buildMapPlaceholder(),
          const SizedBox(height: 20),
          _buildActionButtons(req),
        ],
      ),
    );
  }

  Widget _buildStatusCard(ServiceRequestModel req) {
    final isDone = req.isDone;
    final isCancelled = req.isCancelled;
    final Color cardColor = isDone
        ? AppColors.success
        : isCancelled
            ? AppColors.error
            : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(
          color: cardColor.withOpacity(0.3),
          blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          ScaleTransition(
            scale: !isDone && !isCancelled ? _pulseAnim : const AlwaysStoppedAnimation(1),
            child: Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isDone ? Icons.check_circle_rounded
                    : isCancelled ? Icons.cancel_rounded
                    : Icons.directions_bike_rounded,
                color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(req.status,
                  style: AppTextStyles.headingSmall.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text(
                  isDone ? 'Servis telah selesai. Terima kasih!'
                      : isCancelled ? 'Permintaan dibatalkan'
                      : req.estimatedArrival != null
                          ? 'ETA: ${req.estimatedArrival}'
                          : 'Mohon tunggu sebentar...',
                  style: AppTextStyles.bodySmall.copyWith(color: Colors.white70)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(ServiceRequestModel req) {
    final currentIdx = req.statusIndex;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Progress Layanan', style: AppTextStyles.headingSmall),
          const SizedBox(height: 20),
          ...List.generate(_statusSteps.length, (i) {
            final step = _statusSteps[i];
            final isDone = i <= currentIdx;
            final isActive = i == currentIdx;
            final isLast = i == _statusSteps.length - 1;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Indicator column
                Column(children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: isDone ? (isActive ? AppColors.secondary : AppColors.primary)
                          : AppColors.surfaceVariant,
                      shape: BoxShape.circle,
                      border: isActive
                          ? Border.all(color: AppColors.secondary, width: 3)
                          : null,
                    ),
                    child: Icon(step['icon'] as IconData,
                      size: 18,
                      color: isDone ? Colors.white : AppColors.border),
                  ),
                  if (!isLast) Container(
                    width: 2, height: 40,
                    color: i < currentIdx ? AppColors.primary : AppColors.divider,
                  ),
                ]),
                const SizedBox(width: 14),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step['label'] as String,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isDone ? AppColors.textPrimary : AppColors.textHint,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                          height: 1.3,
                        )),
                      if (isActive && !isLast)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryLight,
                            borderRadius: BorderRadius.circular(8)),
                          child: Text('Saat ini',
                            style: AppTextStyles.captionSmall.copyWith(
                              color: AppColors.secondaryDark, fontWeight: FontWeight.w600)),
                        ),
                    ],
                  ),
                ),
                if (!isLast) const SizedBox(height: 40),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMechanicCard(ServiceRequestModel req) {
    if (req.mechanicName == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Montir', style: AppTextStyles.headingSmall),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primaryLight,
                child: const Icon(Icons.build_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(req.mechanicName ?? '', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    if (req.workshopName != null)
                      Text(req.workshopName!, style: AppTextStyles.bodySmall),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.star_rounded, color: AppColors.secondary, size: 14),
                      const SizedBox(width: 3),
                      Text('4.8', style: AppTextStyles.captionLarge.copyWith(fontWeight: FontWeight.w600)),
                    ]),
                  ],
                ),
              ),
              Column(children: [
                _actionIconBtn(Icons.phone_rounded, AppColors.success, () => _callMechanic('+')),
                const SizedBox(height: 8),
                _actionIconBtn(Icons.chat_rounded, AppColors.primary, () {}),
              ]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionIconBtn(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  Widget _buildRequestInfoCard(ServiceRequestModel req) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Detail Permintaan', style: AppTextStyles.headingSmall),
          const SizedBox(height: 16),
          _infoRow('Kendaraan', '${req.vehicleType} ${req.vehicleBrand}'),
          const Divider(height: 20),
          _infoRow('Nomor Polisi', req.plateNumber),
          const Divider(height: 20),
          _infoRow('Keluhan', req.complaint),
          if (req.totalCost != null) ...[
            const Divider(height: 20),
            _infoRow('Total Biaya', 'Rp ${req.totalCost!.toStringAsFixed(0)}',
              valueColor: AppColors.success),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 110,
          child: Text(label, style: AppTextStyles.bodySmall)),
        Text(': ', style: TextStyle(color: AppColors.textSecondary)),
        Expanded(child: Text(value,
          style: AppTextStyles.bodyMedium.copyWith(
            color: valueColor ?? AppColors.textPrimary,
            fontWeight: FontWeight.w600))),
      ],
    );
  }

  Widget _buildMapPlaceholder() {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF0B2545)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: const Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.map_rounded, color: Colors.white54, size: 40),
          SizedBox(height: 8),
          Text('Google Maps tersedia\nsetelah konfigurasi API Key',
            style: TextStyle(fontFamily: 'Poppins', color: Colors.white60, fontSize: 12, height: 1.5),
            textAlign: TextAlign.center),
        ]),
      ),
    );
  }

  Widget _buildActionButtons(ServiceRequestModel req) {
    if (req.isDone || req.isCancelled) return const SizedBox.shrink();
    return Consumer<MechanicProvider>(
      builder: (_, mp, __) => ElevatedButton(
        onPressed: () => _showCancelDialog(mp),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.errorLight,
          foregroundColor: AppColors.error,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: const Text('Batalkan Permintaan',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14)),
      ),
    );
  }
}
