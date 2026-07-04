import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/models/user_model.dart';
import '../../../core/routes/app_routes.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  bool _notifSound = true;
  bool _notifVibrate = true;
  bool _notifAutoRefresh = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notifSound = prefs.getBool('admin_notif_sound') ?? true;
      _notifVibrate = prefs.getBool('admin_notif_vibrate') ?? true;
      _notifAutoRefresh = prefs.getBool('admin_notif_autorefresh') ?? true;
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  Future<void> _pickProfilePhoto(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (file != null && context.mounted) {
        final success = await context.read<AuthProvider>().updateProfile(
          fullName: context.read<AuthProvider>().currentUser!.fullName,
          phone: context.read<AuthProvider>().currentUser!.phone,
          address: context.read<AuthProvider>().currentUser!.address,
          photoUrl: file.path,
        );
        if (success && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foto profil berhasil diperbarui'), backgroundColor: AppColors.success),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui foto: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final lp = context.watch<LanguageProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          _buildSliverAppBar(lp),
          SliverPadding(
            padding: const EdgeInsets.only(top: 16, bottom: 120),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (user != null) _buildProfileHeaderCard(context, user, lp, isDark),
                const SizedBox(height: 16),
                
                _buildSectionHeader(lp.translate('akun_keamanan'), isDark),
                _buildSettingsTile(
                  icon: Icons.person_outline,
                  title: lp.translate('profil_admin'),
                  subtitle: lp.translate('ubah_nama_telp_alamat'),
                  onTap: () => user != null ? _showEditProfileDialog(context, user, lp, isDark) : null,
                  isDark: isDark,
                ),
                _buildSettingsTile(
                  icon: Icons.lock_outline_rounded,
                  title: lp.translate('ubah_password'),
                  subtitle: lp.translate('perbarui_kata_sandi'),
                  onTap: () => _showChangePasswordDialog(context, lp, isDark),
                  isDark: isDark,
                ),
                const SizedBox(height: 16),

                _buildSectionHeader(lp.translate('sistem_preferensi'), isDark),
                _buildSettingsTile(
                  icon: Icons.notifications_none,
                  title: lp.translate('notifikasi_sinkronisasi'),
                  subtitle: lp.translate('atur_suara_getar_sync'),
                  onTap: () => _showNotificationSettingsDialog(context, lp, isDark),
                  isDark: isDark,
                ),
                _buildSettingsTile(
                  icon: Icons.language,
                  title: lp.translate('bahasa'),
                  subtitle: lp.language,
                  onTap: () => _showLanguageDialog(context, lp, isDark),
                  isDark: isDark,
                ),
                _buildThemeToggleTile(context, lp, isDark),
                const SizedBox(height: 16),

                _buildSectionHeader(lp.translate('bantuan_informasi'), isDark),
                _buildSettingsTile(
                  icon: Icons.help_outline,
                  title: lp.translate('pusat_bantuan_faq'),
                  subtitle: lp.translate('hubungi_dukungan_faq'),
                  onTap: () => _showHelpCenterSheet(context, lp, isDark),
                  isDark: isDark,
                ),
                _buildSettingsTile(
                  icon: Icons.info_outline,
                  title: lp.translate('tentang_aplikasi'),
                  subtitle: 'Versi 1.0.0 (Build 1)',
                  onTap: () => _showAboutAppSheet(context, lp, isDark),
                  isDark: isDark,
                ),
                const SizedBox(height: 32),
                _buildLogoutButton(context, lp, isDark),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(LanguageProvider lp) {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lp.translate('pengaturan'), style: AppTextStyles.headingLarge.copyWith(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(lp.translate('konfigurasi_sistem'), style: AppTextStyles.bodySmall.copyWith(color: Colors.white70)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeaderCard(BuildContext context, UserModel user, LanguageProvider lp, bool isDark) {
    final hasPhoto = user.photoUrl != null && user.photoUrl!.isNotEmpty;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(isDark ? 0.2 : 0.1),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _pickProfilePhoto(context),
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.secondary,
                  backgroundImage: hasPhoto ? FileImage(File(user.photoUrl!)) : null,
                  child: !hasPhoto
                      ? Text(
                          user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'A',
                          style: AppTextStyles.headingXL.copyWith(color: AppColors.primary, fontSize: 28),
                        )
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: AppTextStyles.headingMedium.copyWith(color: isDark ? Colors.white : AppColors.textPrimary),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: AppTextStyles.bodySmall.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.secondary.withOpacity(0.15) : AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    user.role.toUpperCase(),
                    style: AppTextStyles.captionLarge.copyWith(
                      color: isDark ? AppColors.secondary : AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 6),
      child: Text(
        title,
        style: AppTextStyles.headingSmall.copyWith(color: isDark ? AppColors.secondary : AppColors.primary),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.shadow.withOpacity(isDark ? 0.2 : 0.1), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : AppColors.primaryLight.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: isDark ? AppColors.secondary : AppColors.primary),
        ),
        title: Text(title, style: AppTextStyles.bodyLarge.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
        subtitle: subtitle != null ? Text(subtitle, style: AppTextStyles.captionLarge.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary)) : null,
        trailing: Icon(Icons.chevron_right, color: isDark ? Colors.white54 : AppColors.textSecondary, size: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onTap,
      ),
    );
  }

  Widget _buildThemeToggleTile(BuildContext context, LanguageProvider lp, bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.shadow.withOpacity(isDark ? 0.2 : 0.1), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: SwitchListTile(
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : AppColors.primaryLight.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            themeProvider.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            color: isDark ? AppColors.secondary : AppColors.primary,
          ),
        ),
        title: Text(
          lp.isEnglish ? 'Dark Mode' : 'Mode Gelap',
          style: AppTextStyles.bodyLarge.copyWith(color: isDark ? Colors.white : AppColors.textPrimary),
        ),
        subtitle: Text(
          lp.isEnglish ? 'Switch to dark theme' : 'Ubah tampilan ke tema gelap',
          style: AppTextStyles.captionLarge.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary),
        ),
        value: themeProvider.isDarkMode,
        activeColor: AppColors.secondary,
        onChanged: (value) {
          themeProvider.toggleTheme(value);
        },
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, LanguageProvider lp, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.errorLight,
          foregroundColor: AppColors.error,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        icon: const Icon(Icons.logout),
        label: Text(lp.translate('keluar_aplikasi'), style: AppTextStyles.buttonMedium.copyWith(color: AppColors.error)),
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(lp.translate('keluar_aplikasi')),
              content: Text(lp.isEnglish ? 'Are you sure you want to log out from the admin account?' : 'Apakah Anda yakin ingin keluar dari akun admin?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(lp.translate('batal'))),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(lp.isEnglish ? 'Log Out' : 'Keluar', style: const TextStyle(color: AppColors.error)),
                ),
              ],
            ),
          );

          if (confirm == true && context.mounted) {
            await context.read<AuthProvider>().signOut();
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
            }
          }
        },
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, UserModel user, LanguageProvider lp, bool isDark) {
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.phone);
    final addressCtrl = TextEditingController(text: user.address ?? '');
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setLocalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(lp.translate('profil_admin'), style: AppTextStyles.headingSmall.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: lp.isEnglish ? 'Full Name' : 'Nama Lengkap',
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? (lp.isEnglish ? 'Name cannot be empty' : 'Nama tidak boleh kosong') : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: lp.isEnglish ? 'Phone Number' : 'Nomor Telepon',
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? (lp.isEnglish ? 'Phone number cannot be empty' : 'Nomor telepon tidak boleh kosong') : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressCtrl,
                    maxLines: 2,
                    style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: lp.isEnglish ? 'Office Address' : 'Alamat Kantor',
                      prefixIcon: const Icon(Icons.location_on_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(dialogCtx),
              child: Text(lp.translate('batal')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? AppColors.secondary : AppColors.primary,
                foregroundColor: isDark ? AppColors.primary : Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                minimumSize: const Size(80, 40),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              onPressed: isSaving ? null : () async {
                if (formKey.currentState!.validate()) {
                  setLocalState(() => isSaving = true);
                  final success = await context.read<AuthProvider>().updateProfile(
                    fullName: nameCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    address: addressCtrl.text.trim().isNotEmpty ? addressCtrl.text.trim() : null,
                  );
                  if (success) {
                    if (context.mounted) {
                      Navigator.pop(dialogCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(lp.isEnglish ? 'Profile updated successfully' : 'Profil berhasil disimpan'), backgroundColor: AppColors.success),
                      );
                    }
                  } else {
                    setLocalState(() => isSaving = false);
                    final errMsg = context.read<AuthProvider>().errorMessage ?? (lp.isEnglish ? 'Failed to update profile' : 'Gagal memperbarui profil');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(errMsg), backgroundColor: AppColors.error),
                      );
                    }
                  }
                }
              },
              child: isSaving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(lp.translate('simpan')),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, LanguageProvider lp, bool isDark) {
    final oldPasswordCtrl = TextEditingController();
    final newPasswordCtrl = TextEditingController();
    final confirmPasswordCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setLocalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(lp.translate('ubah_password'), style: AppTextStyles.headingSmall.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: oldPasswordCtrl,
                    obscureText: true,
                    style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: lp.isEnglish ? 'Old Password' : 'Password Lama',
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    validator: (v) => v == null || v.isEmpty ? (lp.isEnglish ? 'Enter old password' : 'Masukkan password lama') : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: newPasswordCtrl,
                    obscureText: true,
                    style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: lp.isEnglish ? 'New Password' : 'Password Baru',
                      prefixIcon: const Icon(Icons.lock_reset_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return lp.isEnglish ? 'Enter new password' : 'Masukkan password baru';
                      if (v.length < 6) return lp.isEnglish ? 'Password must be at least 6 characters' : 'Password minimal 6 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: confirmPasswordCtrl,
                    obscureText: true,
                    style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: lp.isEnglish ? 'Confirm Password' : 'Konfirmasi Password',
                      prefixIcon: const Icon(Icons.check_circle_outline),
                    ),
                    validator: (v) {
                      if (v != newPasswordCtrl.text) return lp.isEnglish ? 'Confirm password does not match' : 'Konfirmasi password tidak cocok';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(dialogCtx),
              child: Text(lp.translate('batal')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? AppColors.secondary : AppColors.primary,
                foregroundColor: isDark ? AppColors.primary : Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                minimumSize: const Size(80, 40),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              onPressed: isSaving ? null : () async {
                if (formKey.currentState!.validate()) {
                  setLocalState(() => isSaving = true);
                  final success = await context.read<AuthProvider>().updatePassword(
                    oldPasswordCtrl.text,
                    newPasswordCtrl.text,
                  );
                  if (success) {
                    if (context.mounted) {
                      Navigator.pop(dialogCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(lp.isEnglish ? 'Password changed successfully' : 'Password berhasil diubah'), backgroundColor: AppColors.success),
                      );
                    }
                  } else {
                    setLocalState(() => isSaving = false);
                    final errMsg = context.read<AuthProvider>().errorMessage ?? (lp.isEnglish ? 'Failed to change password' : 'Gagal mengubah password');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(errMsg), backgroundColor: AppColors.error),
                      );
                    }
                  }
                }
              },
              child: isSaving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(lp.translate('simpan')),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationSettingsDialog(BuildContext context, LanguageProvider lp, bool isDark) {
    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setLocalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(lp.translate('notifikasi_sinkronisasi'), style: AppTextStyles.headingSmall.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: Text(lp.isEnglish ? 'Notification Sound' : 'Suara Notifikasi', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary)),
                subtitle: Text(lp.isEnglish ? 'Play alert sound on new transaction' : 'Bunyi alarm saat ada transaksi masuk', style: TextStyle(color: isDark ? Colors.white70 : AppColors.textSecondary)),
                value: _notifSound,
                activeColor: AppColors.secondary,
                onChanged: (v) {
                  setLocalState(() => _notifSound = v);
                  setState(() => _notifSound = v);
                  _saveSetting('admin_notif_sound', v);
                },
              ),
              const Divider(),
              SwitchListTile(
                title: Text(lp.isEnglish ? 'Vibration' : 'Getaran', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary)),
                subtitle: Text(lp.isEnglish ? 'Vibrate device on alert' : 'Dapatkan getaran di perangkat Anda', style: TextStyle(color: isDark ? Colors.white70 : AppColors.textSecondary)),
                value: _notifVibrate,
                activeColor: AppColors.secondary,
                onChanged: (v) {
                  setLocalState(() => _notifVibrate = v);
                  setState(() => _notifVibrate = v);
                  _saveSetting('admin_notif_vibrate', v);
                },
              ),
              const Divider(),
              SwitchListTile(
                title: Text(lp.isEnglish ? 'Auto Data Sync' : 'Sinkronisasi Data Otomatis', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary)),
                subtitle: Text(lp.isEnglish ? 'Periodic background refresh' : 'Refresh dashboard secara berkala', style: TextStyle(color: isDark ? Colors.white70 : AppColors.textSecondary)),
                value: _notifAutoRefresh,
                activeColor: AppColors.secondary,
                onChanged: (v) {
                  setLocalState(() => _notifAutoRefresh = v);
                  setState(() => _notifAutoRefresh = v);
                  _saveSetting('admin_notif_autorefresh', v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(lp.translate('selesai')),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, LanguageProvider lp, bool isDark) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(lp.translate('bahasa'), style: AppTextStyles.headingSmall.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Text('Bahasa Indonesia', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary)),
              value: 'Indonesia',
              groupValue: lp.language,
              activeColor: isDark ? AppColors.secondary : AppColors.primary,
              onChanged: (v) {
                if (v != null) {
                  lp.setLanguage(v);
                  Navigator.pop(dialogCtx);
                }
              },
            ),
            RadioListTile<String>(
              title: Text('English', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary)),
              value: 'English',
              groupValue: lp.language,
              activeColor: isDark ? AppColors.secondary : AppColors.primary,
              onChanged: (v) {
                if (v != null) {
                  lp.setLanguage(v);
                  Navigator.pop(dialogCtx);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showHelpCenterSheet(BuildContext context, LanguageProvider lp, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : AppColors.background,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.textHint, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Text(lp.translate('pusat_bantuan_faq'), style: AppTextStyles.headingLarge.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(
              lp.isEnglish ? 'MontirGo system operational support desk' : 'Layanan bantuan operasional sistem MontirGo', 
              style: AppTextStyles.captionLarge.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary),
            ),
            const Divider(height: 24),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                physics: const BouncingScrollPhysics(),
                children: [
                  Text(lp.isEnglish ? 'Support Hotlines' : 'Kontak Layanan Dukungan', style: AppTextStyles.headingSmall.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : AppColors.surface, 
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.phone_android_rounded, color: Colors.green),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('WhatsApp Support', style: AppTextStyles.bodyLarge.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
                                  Text('+62 812-3456-7890', style: AppTextStyles.captionLarge.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            const Icon(Icons.email_outlined, color: Colors.blue),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Email Support', style: AppTextStyles.bodyLarge.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
                                  Text('admin.support@montirgo.com', style: AppTextStyles.captionLarge.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    lp.isEnglish ? 'Frequently Asked Questions' : 'Pertanyaan Sering Diajukan (FAQ)', 
                    style: AppTextStyles.headingSmall.copyWith(color: isDark ? Colors.white : AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  _buildFaqItem(
                    lp.isEnglish ? 'How to verify a new workshop?' : 'Bagaimana cara memverifikasi bengkel baru?',
                    lp.isEnglish 
                      ? 'Go to the "Workshops" tab in main shell, choose the workshop with pending status, check coordinates/services accuracy, then click Edit/Save to release it online.'
                      : 'Buka tab "Bengkel" di panel utama, pilih bengkel yang berstatus pending, periksa alamat koordinat serta kelengkapan layanan, lalu klik Edit/Simpan untuk meluncurkan status operasional.',
                    isDark,
                  ),
                  _buildFaqItem(
                    lp.isEnglish ? 'How to report abuse or block users?' : 'Bagaimana jika pelanggan melaporkan penyalahgunaan?',
                    lp.isEnglish 
                      ? 'Admins can directly go to the "Users" tab, search for the user in question, then click the red trash icon to delete or modify their credentials.'
                      : 'Admin dapat langsung membuka tab "Pengguna", mencari nama pengguna yang dilaporkan, kemudian menekan tombol Hapus Akun atau mengubah profil secara permanen.',
                    isDark,
                  ),
                  _buildFaqItem(
                    lp.isEnglish ? 'How is mechanic availability managed?' : 'Bagaimana mengelola ketersediaan montir?',
                    lp.isEnglish 
                      ? 'Mechanic availability status is managed independently by workshops under the mechanics table. Admins can monitor live Active Mechanics count on the dashboard.'
                      : 'Status montir dikelola secara mandiri oleh masing-masing bengkel di bawah tabel mekanik. Admin dapat memantau Montir Siaga langsung dari diagram Status Operasional di Dashboard.',
                    isDark,
                  ),
                  _buildFaqItem(
                    lp.isEnglish ? 'Can workshop map coordinates be edited?' : 'Apakah koordinat lokasi bengkel dapat diedit?',
                    lp.isEnglish 
                      ? 'Yes. Through the edit workshop form, you can directly input latitude and longitude coordinates or use the map picker to pinpoint the accurate location.'
                      : 'Ya. Dari form Edit Bengkel, Anda dapat menginput langsung koordinat Latitude dan Longitude atau menggunakan picker peta untuk menunjuk lokasi presisi.',
                    isDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : AppColors.surface, 
        borderRadius: BorderRadius.circular(16),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(question, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textPrimary)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedAlignment: Alignment.topLeft,
          iconColor: isDark ? AppColors.secondary : AppColors.primary,
          collapsedIconColor: isDark ? Colors.white54 : AppColors.textSecondary,
          children: [
            Text(answer, style: AppTextStyles.bodySmall.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  void _showAboutAppSheet(BuildContext context, LanguageProvider lp, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 4),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.textHint, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.engineering_rounded, color: AppColors.secondary, size: 48),
            ),
            const SizedBox(height: 16),
            Text('MontirGo Admin', style: AppTextStyles.headingXL.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
            Text('Versi 1.0.0 (Build 1)', style: AppTextStyles.captionLarge.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary)),
            const SizedBox(height: 16),
            Text(
              lp.isEnglish
                ? 'Administrator management dashboard application for the MontirGo platform. Used to manage the ecosystem of users, partner workshops, active mechanics, and monitor emergency service requests in real time.'
                : 'Aplikasi manajemen dashboard administrator untuk platform MontirGo. Digunakan untuk mengelola ekosistem pengguna, bengkel mitra, montir siaga, serta mengawasi permintaan servis darurat secara real-time.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            Text('© 2026 MontirGo Inc. All rights reserved.', style: AppTextStyles.captionSmall.copyWith(color: isDark ? Colors.white38 : AppColors.textHint)),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
