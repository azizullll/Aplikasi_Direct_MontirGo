import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/profile_provider.dart';
import '../models/vehicle_model.dart';
import '../../auth/providers/auth_provider.dart';
import 'settings_screen.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid != null) context.read<ProfileProvider>().loadProfile(uid);
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (file != null && mounted) {
      await context.read<ProfileProvider>().uploadProfilePhoto(file);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Keluar?', style: AppTextStyles.headingSmall),
        content: Text('Apakah Anda yakin ingin keluar dari akun ini?',
          style: AppTextStyles.bodySmall),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, elevation: 0),
            child: const Text('Keluar', style: TextStyle(fontFamily: 'Poppins')),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().signOut();
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer2<ProfileProvider, AuthProvider>(
        builder: (_, pp, auth, __) {
          if (pp.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.secondary));
          }
          final user = pp.user ?? auth.currentUser;
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverHeader(pp, user?.fullName ?? '', user?.email ?? '', user?.photoUrl),
              SliverToBoxAdapter(child: _buildInfoSection(pp, auth)),
              SliverToBoxAdapter(child: _buildVehiclesSection(pp.vehicles, auth.currentUser?.uid ?? '')),
              SliverToBoxAdapter(child: _buildMenuSection()),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSliverHeader(ProfileProvider pp, String name, String email, String? photoUrl) {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
          child: Stack(
            children: [
              Positioned(right: -30, top: -30,
                child: Container(width: 180, height: 180,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05)))),
              SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: Stack(
                        children: [
                          Container(
                            width: 88, height: 88,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.secondary, width: 3),
                                color: AppColors.primaryLight),
                            child: ClipOval(
                              child: photoUrl != null
                                  ? (photoUrl.startsWith('http')
                                      ? Image.network(photoUrl, fit: BoxFit.cover)
                                      : Image.file(File(photoUrl), fit: BoxFit.cover))
                                  : Center(
                                      child: Text(
                                        name.isNotEmpty ? name[0].toUpperCase() : 'M',
                                        style: AppTextStyles.displayLarge.copyWith(color: Colors.white),
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: Container(
                              width: 26, height: 26,
                              decoration: const BoxDecoration(
                                color: AppColors.secondary, shape: BoxShape.circle),
                              child: Icon(Icons.camera_alt_rounded, size: 14, color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(name, style: AppTextStyles.headingMedium.copyWith(color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(email, style: AppTextStyles.bodySmall.copyWith(color: Colors.white70)),
                    const SizedBox(height: 16),
                    // Stats row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _statChip('🔧', pp.serviceCount.toString(), 'Servis'),
                        Container(width: 1, height: 30, color: Colors.white24,
                          margin: const EdgeInsets.symmetric(horizontal: 20)),
                        _statChip('⭐', pp.avgRatingGiven > 0 ? pp.avgRatingGiven.toStringAsFixed(1) : '-', 'Rating'),
                        Container(width: 1, height: 30, color: Colors.white24,
                          margin: const EdgeInsets.symmetric(horizontal: 20)),
                        _statChip('🚗', pp.vehicles.length.toString(), 'Kendaraan'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statChip(String emoji, String value, String label) {
    return Column(children: [
      Row(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 4),
        Text(value, style: AppTextStyles.headingSmall.copyWith(color: Colors.white)),
      ]),
      Text(label, style: AppTextStyles.captionSmall.copyWith(color: Colors.white60)),
    ]);
  }

  Widget _buildInfoSection(ProfileProvider pp, AuthProvider auth) {
    final user = pp.user ?? auth.currentUser;
    return _buildCard(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(children: [
        _infoTile(Icons.person_outline_rounded, 'Nama Lengkap', user?.fullName ?? '-'),
        const Divider(height: 20),
        _infoTile(Icons.email_outlined, 'Email', user?.email ?? '-'),
        const Divider(height: 20),
        _infoTile(Icons.phone_outlined, 'Nomor HP', user?.phone ?? '-'),
        const Divider(height: 20),
        _infoTile(Icons.location_on_outlined, 'Alamat', user?.address ?? 'Belum diisi'),
        const SizedBox(height: 16),
        AppButton(
          label: 'Edit Profil',
          variant: AppButtonVariant.outlined,
          size: AppButtonSize.medium,
          prefixIcon: Icon(Icons.edit_rounded, size: 16, color: AppColors.primary),
          onPressed: () => _showEditSheet(pp, auth),
        ),
      ]),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Row(children: [
      Icon(icon, size: 18, color: AppColors.textSecondary),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppTextStyles.captionLarge),
          Text(value, style: AppTextStyles.bodyMedium),
        ]),
      ),
    ]);
  }

  void _showEditSheet(ProfileProvider pp, AuthProvider auth) {
    final user = pp.user ?? auth.currentUser;
    final nameCtrl = TextEditingController(text: user?.fullName);
    final phoneCtrl = TextEditingController(text: user?.phone);
    final addressCtrl = TextEditingController(text: user?.address);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24,
          MediaQuery.of(sheetCtx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 20),
            Text('Edit Profil', style: AppTextStyles.headingMedium),
            const SizedBox(height: 20),
            TextFormField(controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Lengkap',
                prefixIcon: Icon(Icons.person_outline_rounded, size: 20))),
            const SizedBox(height: 12),
            TextFormField(controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Nomor HP',
                prefixIcon: Icon(Icons.phone_outlined, size: 20))),
            const SizedBox(height: 12),
            TextFormField(controller: addressCtrl,
              decoration: const InputDecoration(labelText: 'Alamat',
                prefixIcon: Icon(Icons.location_on_outlined, size: 20))),
            const SizedBox(height: 24),
            Consumer<ProfileProvider>(
              builder: (_, pp2, __) => AppButton(
                label: 'Simpan Perubahan',
                isLoading: pp2.isUpdating,
                onPressed: () async {
                  final ok = await pp2.updateProfile(
                    fullName: nameCtrl.text,
                    phone: phoneCtrl.text,
                    address: addressCtrl.text,
                  );
                  if (ok && mounted) Navigator.pop(context);
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildVehiclesSection(List<VehicleModel> vehicles, String uid) {
    return _buildCard(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('Kendaraan Saya', style: AppTextStyles.headingSmall),
          const Spacer(),
          TextButton.icon(
            onPressed: () => _showAddVehicleSheet(uid),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Tambah'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: EdgeInsets.zero,
              textStyle: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ]),
        if (vehicles.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text('Belum ada kendaraan tersimpan',
                style: AppTextStyles.bodySmall),
            ),
          )
        else
          ...vehicles.map((v) => _vehicleTile(v)),
      ]),
    );
  }

  Widget _vehicleTile(VehicleModel v) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Text(v.typeEmoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(v.displayName, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
            Text(v.plateNumber, style: AppTextStyles.captionLarge),
          ]),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 18),
          onPressed: () => context.read<ProfileProvider>().deleteVehicle(v.id),
        ),
      ]),
    );
  }

  void _showAddVehicleSheet(String uid) {
    final brandCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final yearCtrl = TextEditingController();
    final plateCtrl = TextEditingController();
    String type = 'Mobil';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24,
          MediaQuery.of(sheetCtx).viewInsets.bottom + 24),
        child: StatefulBuilder(
          builder: (modalCtx, setModalState) => SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 20),
              Text('Tambah Kendaraan', style: AppTextStyles.headingMedium),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: type,
                items: AppConstants.vehicleTypes.map((t) =>
                  DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setModalState(() => type = v!),
                decoration: const InputDecoration(labelText: 'Jenis Kendaraan'),
              ),
              const SizedBox(height: 12),
              TextFormField(controller: brandCtrl,
                decoration: const InputDecoration(labelText: 'Merek')),
              const SizedBox(height: 12),
              TextFormField(controller: modelCtrl,
                decoration: const InputDecoration(labelText: 'Model/Tipe')),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: TextFormField(controller: yearCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Tahun'))),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: plateCtrl,
                  decoration: const InputDecoration(labelText: 'No. Polisi'))),
              ]),
              const SizedBox(height: 24),
              AppButton(
                label: 'Simpan Kendaraan',
                onPressed: () async {
                  final v = VehicleModel(
                    id: '', userId: uid, type: type,
                    brand: brandCtrl.text, model: modelCtrl.text,
                    year: yearCtrl.text, plateNumber: plateCtrl.text,
                    createdAt: DateTime.now(),
                  );
                  await context.read<ProfileProvider>().addVehicle(v);
                  if (mounted) Navigator.pop(modalCtx);
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuSection() {
    return _buildCard(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(children: [
        _menuItem(Icons.settings_rounded, 'Pengaturan', () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        const Divider(height: 8),
        _menuItem(Icons.help_outline_rounded, 'Pusat Bantuan', _showHelpCenterDialog),
        const Divider(height: 8),
        _menuItem(Icons.privacy_tip_outlined, 'Kebijakan Privasi', _showPrivacyDialog),
        const Divider(height: 8),
        _menuItem(Icons.info_outline_rounded, 'Tentang Aplikasi', _showAboutDialog),
        const Divider(height: 8),
        _menuItem(Icons.logout_rounded, 'Keluar', _logout, color: AppColors.error),
      ]),
    );
  }

  void _showHelpCenterDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Pusat Bantuan', style: AppTextStyles.headingSmall),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Butuh bantuan atau mengalami kendala? Hubungi tim support kami:', style: TextStyle(fontFamily: 'Poppins')),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.mail_outline_rounded, color: AppColors.primary),
                const SizedBox(width: 12),
                Text('support@montirgo.com', style: AppTextStyles.bodyMedium),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.phone_rounded, color: AppColors.primary),
                const SizedBox(width: 12),
                Text('+62 812-3456-7890', style: AppTextStyles.bodyMedium),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.location_on_outlined, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text('Jl. Kalimantan No. 37, Sumbersari, Jember', style: AppTextStyles.bodyMedium)),
              ],
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Tutup', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Kebijakan Privasi', style: AppTextStyles.headingSmall),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Text(
              'Kebijakan Privasi MontirGo menjelaskan bagaimana kami mengumpulkan dan melindungi data Anda:\n\n'
              '1. Data yang Dikumpulkan\n'
              'Kami mengumpulkan informasi profil seperti nama, email, nomor HP, data kendaraan, dan koordinat lokasi geografis perangkat Anda.\n\n'
              '2. Penggunaan Data Lokasi\n'
              'Akses lokasi real-time digunakan khusus untuk memberikan rekomendasi bengkel terdekat dan menampilkan rute navigasi dari posisi Anda ke lokasi bengkel.\n\n'
              '3. Keamanan Data\n'
              'Semua data disimpan di dalam database terenkripsi lokal sqflite. Kami tidak membagikan data pribadi Anda kepada pihak ketiga tanpa izin Anda.',
              style: AppTextStyles.bodySmall.copyWith(height: 1.5),
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Tutup', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Tentang Aplikasi', style: AppTextStyles.headingSmall),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🔧', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('MontirGo', style: AppTextStyles.headingMedium),
            Text('Versi 1.0.0 (Build 1)', style: AppTextStyles.captionLarge),
            const SizedBox(height: 16),
            const Text(
              'MontirGo adalah aplikasi penyedia layanan montir panggilan darurat dan navigasi bengkel terpercaya di wilayah Jember. Nikmati kemudahan mencari bengkel terbaik dan memanggil teknisi ahli langsung ke lokasi Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Poppins', height: 1.4),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Tutup', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: (color ?? AppColors.primary).withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color ?? AppColors.primary),
      ),
      title: Text(label, style: AppTextStyles.bodyMedium.copyWith(color: color)),
      trailing: Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 18),
      onTap: onTap,
    );
  }

  Widget _buildCard({required Widget child, EdgeInsets? margin}) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: child,
    );
  }
}
