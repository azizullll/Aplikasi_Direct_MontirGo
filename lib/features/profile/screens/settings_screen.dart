import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../admin/providers/theme_provider.dart';
import '../../admin/providers/language_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/routes/app_routes.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifOrder = true;
  bool _notifPromo = true;
  bool _notifStatus = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notifOrder = prefs.getBool('notif_order') ?? true;
      _notifPromo = prefs.getBool('notif_promo') ?? true;
      _notifStatus = prefs.getBool('notif_status') ?? true;
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(lp.isEnglish ? 'Settings' : 'Pengaturan'),
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        physics: const BouncingScrollPhysics(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Notifikasi
          _sectionTitle(lp.isEnglish ? '🔔 Notifications' : '🔔 Notifikasi'),
          const SizedBox(height: 10),
          _buildCard(children: [
            _switchTile(
              lp.isEnglish ? 'Order Notifications' : 'Notifikasi Pesanan',
              lp.isEnglish ? 'Your service request status' : 'Status permintaan servis Anda',
              _notifOrder,
              (v) {
                setState(() => _notifOrder = v);
                _saveSetting('notif_order', v);
              }),
            const Divider(height: 20),
            _switchTile(
              lp.isEnglish ? 'Promo Notifications' : 'Notifikasi Promo',
              lp.isEnglish ? 'Latest offers and discounts' : 'Penawaran dan diskon terbaru',
              _notifPromo,
              (v) {
                setState(() => _notifPromo = v);
                _saveSetting('notif_promo', v);
              }),
            const Divider(height: 20),
            _switchTile(
              lp.isEnglish ? 'Mechanic Status Updates' : 'Update Status Montir',
              lp.isEnglish ? 'Real-time mechanic position and status' : 'Posisi dan status montir real-time',
              _notifStatus,
              (v) {
                setState(() => _notifStatus = v);
                _saveSetting('notif_status', v);
              }),
          ]),
          const SizedBox(height: 20),

          // Tampilan
          _sectionTitle(lp.isEnglish ? '🎨 Appearance' : '🎨 Tampilan'),
          const SizedBox(height: 10),
          _buildCard(children: [
            _switchTile(
              lp.isEnglish ? 'Dark Mode' : 'Mode Gelap',
              lp.isEnglish ? 'Change appearance to dark theme' : 'Ubah tampilan ke tema gelap',
              context.watch<ThemeProvider>().isDarkMode,
              (v) => context.read<ThemeProvider>().toggleTheme(v)),
            const Divider(height: 20),
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.language_rounded, size: 18, color: AppColors.primary),
              ),
              title: Text(lp.isEnglish ? 'Language' : 'Bahasa', style: AppTextStyles.bodyMedium),
              subtitle: Text(lp.language, style: AppTextStyles.captionLarge),
              trailing: DropdownButton<String>(
                value: lp.language,
                underline: const SizedBox.shrink(),
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
                items: const [
                  DropdownMenuItem(value: 'Indonesia', child: Text('Indonesia')),
                  DropdownMenuItem(value: 'English', child: Text('English')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    lp.setLanguage(v);
                  }
                },
              ),
            ),
          ]),
          const SizedBox(height: 20),

          // Akun
          _sectionTitle(lp.isEnglish ? '🔐 Account & Security' : '🔐 Akun & Keamanan'),
          const SizedBox(height: 10),
          _buildCard(children: [
            _navTile(Icons.lock_outline_rounded, lp.isEnglish ? 'Change Password' : 'Ubah Password', () => _showChangePasswordDialog(lp)),
            const Divider(height: 20),
            _navTile(Icons.phone_android_rounded, lp.isEnglish ? 'Verify Phone Number' : 'Verifikasi Nomor HP', () => _showVerifyPhoneDialog(lp)),
            const Divider(height: 20),
            _navTile(Icons.delete_outline_rounded, lp.isEnglish ? 'Delete Account' : 'Hapus Akun', () => _showDeleteAccountDialog(lp), color: AppColors.error),
          ]),
          const SizedBox(height: 20),

          // Tentang
          _sectionTitle(lp.isEnglish ? '📱 About App' : '📱 Tentang Aplikasi'),
          const SizedBox(height: 10),
          _buildCard(children: [
            _navTile(Icons.info_outline_rounded, lp.isEnglish ? 'App Version' : 'Versi Aplikasi', () {}, subtitle: '1.0.0 (Build 1)'),
            const Divider(height: 20),
            _navTile(Icons.gavel_rounded, lp.isEnglish ? 'Terms & Conditions' : 'Syarat & Ketentuan', () => _showTermsDialog(lp)),
            const Divider(height: 20),
            _navTile(Icons.privacy_tip_outlined, lp.isEnglish ? 'Privacy Policy' : 'Kebijakan Privasi', () => _showPrivacyDialog(lp)),
            const Divider(height: 20),
            _navTile(Icons.star_rate_rounded, lp.isEnglish ? 'Rate App' : 'Beri Penilaian', () => _showRateAppDialog(lp)),
          ]),

          const SizedBox(height: 24),
          Center(
            child: Column(children: [
              const Text('🔧', style: TextStyle(fontSize: 32)),
              const SizedBox(height: 8),
              Text('MontirGo v1.0.0', style: AppTextStyles.bodySmall),
              Text(lp.isEnglish ? 'Mechanic Ready, You Keep Calm' : 'Montir Siap, Kamu Tenang', style: AppTextStyles.captionLarge),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _sectionTitle(String title) =>
    Text(title, style: AppTextStyles.headingSmall);

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _switchTile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppTextStyles.bodyMedium),
          Text(subtitle, style: AppTextStyles.captionLarge),
        ]),
      ),
      Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.secondary,
      ),
    ]);
  }

  Widget _navTile(IconData icon, String title, VoidCallback onTap,
      {String? subtitle, Color? color}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: (color ?? AppColors.primary).withOpacity(0.08),
            borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 18, color: color ?? AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppTextStyles.bodyMedium.copyWith(color: color)),
          if (subtitle != null)
            Text(subtitle, style: AppTextStyles.captionLarge),
        ])),
        Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 18),
      ]),
    );
  }

  void _showChangePasswordDialog(LanguageProvider lp) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(lp.isEnglish ? 'Change Password' : 'Ubah Password', style: AppTextStyles.headingSmall),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
            controller: currentCtrl,
            obscureText: true,
            decoration: InputDecoration(labelText: lp.isEnglish ? 'Old Password' : 'Password Lama'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: newCtrl,
            obscureText: true,
            decoration: InputDecoration(labelText: lp.isEnglish ? 'New Password' : 'Password Baru'),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(lp.isEnglish ? 'Cancel' : 'Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (currentCtrl.text.isEmpty || newCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(lp.isEnglish ? 'All password fields must be filled!' : 'Semua field password harus diisi!'),
                    backgroundColor: AppColors.error,
                  ),
                );
                return;
              }
              final auth = context.read<AuthProvider>();
              final ok = await auth.updatePassword(currentCtrl.text, newCtrl.text);
              if (mounted) {
                Navigator.pop(context);
                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(lp.isEnglish ? 'Password changed successfully!' : 'Password Anda berhasil diubah!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                } else {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      title: Text(
                        lp.isEnglish ? 'Failed to Change Password' : 'Gagal Mengubah Password',
                        style: const TextStyle(color: AppColors.error),
                      ),
                      content: Text(
                        auth.errorMessage != null
                            ? (lp.isEnglish && auth.errorMessage == 'Password lama salah.'
                                ? 'Old password incorrect.'
                                : auth.errorMessage!)
                            : (lp.isEnglish ? 'Incorrect old password or an error occurred.' : 'Password lama salah atau terjadi kesalahan.'),
                      ),
                      actions: [
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                          child: const Text('OK', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, elevation: 0),
            child: Text(lp.isEnglish ? 'Save' : 'Simpan', style: const TextStyle(fontFamily: 'Poppins', color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showVerifyPhoneDialog(LanguageProvider lp) {
    final auth = context.read<AuthProvider>();
    final phoneCtrl = TextEditingController(text: auth.currentUser?.phone ?? '');
    final otpCtrl = TextEditingController();
    bool otpSent = false;
    bool isVerifying = false;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            otpSent
                ? (lp.isEnglish ? 'Enter OTP Code' : 'Masukkan Kode OTP')
                : (lp.isEnglish ? 'Verify Phone Number' : 'Verifikasi Nomor HP'),
            style: AppTextStyles.headingSmall,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!otpSent) ...[
                Text(
                  lp.isEnglish
                      ? 'Enter your phone number to proceed with security verification.'
                      : 'Masukkan nomor HP Anda untuk melakukan verifikasi keamanan.',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: lp.isEnglish ? 'Phone Number' : 'Nomor HP',
                    prefixIcon: const Icon(Icons.phone_rounded),
                  ),
                ),
              ] else ...[
                Text(
                  lp.isEnglish
                      ? 'An OTP code has been sent to ${phoneCtrl.text}.'
                      : 'Kode OTP telah dikirimkan ke nomor ${phoneCtrl.text}.',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  lp.isEnglish
                      ? 'Enter OTP code "1234" to verify.'
                      : 'Masukkan kode OTP "1234" untuk verifikasi.',
                  style: AppTextStyles.captionLarge.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: otpCtrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    labelText: lp.isEnglish ? 'OTP Code' : 'Kode OTP',
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(lp.isEnglish ? 'Cancel' : 'Batal'),
            ),
            if (!otpSent)
              ElevatedButton(
                onPressed: () {
                  if (phoneCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(lp.isEnglish ? 'Phone number cannot be empty!' : 'Nomor HP tidak boleh kosong!'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                    return;
                  }
                  setDialogState(() {
                    otpSent = true;
                  });
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, elevation: 0),
                child: Text(lp.isEnglish ? 'Send OTP' : 'Kirim OTP', style: const TextStyle(color: Colors.white)),
              )
            else
              ElevatedButton(
                onPressed: isVerifying ? null : () async {
                  if (otpCtrl.text == '1234') {
                    setDialogState(() => isVerifying = true);
                    final ok = await auth.updateProfile(
                      fullName: auth.currentUser?.fullName ?? '',
                      phone: phoneCtrl.text,
                      address: auth.currentUser?.address,
                      photoUrl: auth.currentUser?.photoUrl,
                    );
                    if (mounted) {
                      Navigator.pop(context);
                      if (ok) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(lp.isEnglish ? 'Phone number verified successfully!' : 'Nomor HP berhasil diverifikasi!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(lp.isEnglish ? 'Failed to save verified phone number.' : 'Gagal menyimpan nomor HP terverifikasi.'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                      }
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(lp.isEnglish ? 'Incorrect OTP code! Use "1234".' : 'Kode OTP salah! Gunakan "1234".'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, elevation: 0),
                child: isVerifying
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(lp.isEnglish ? 'Verify' : 'Verifikasi', style: const TextStyle(color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(LanguageProvider lp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          lp.isEnglish ? 'Delete Account Permanently?' : 'Hapus Akun Permanen?',
          style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
        ),
        content: Text(
          lp.isEnglish
              ? 'This action cannot be undone. All vehicle data, transaction history, and profile info will be permanently deleted from the system.'
              : 'Tindakan ini tidak dapat dibatalkan. Semua data kendaraan, riwayat transaksi, dan informasi profil Anda akan dihapus secara permanen dari sistem.',
          style: const TextStyle(fontFamily: 'Poppins'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(lp.isEnglish ? 'Cancel' : 'Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final auth = context.read<AuthProvider>();
              final uid = auth.currentUser?.uid;
              if (uid != null) {
                await DatabaseHelper().deleteUser(uid);
                await auth.signOut();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(lp.isEnglish ? 'Your account has been permanently deleted.' : 'Akun Anda berhasil dihapus secara permanen.'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, elevation: 0),
            child: Text(lp.isEnglish ? 'Delete Permanently' : 'Hapus Permanen', style: const TextStyle(fontFamily: 'Poppins', color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog(LanguageProvider lp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(lp.isEnglish ? 'Terms & Conditions' : 'Syarat & Ketentuan', style: AppTextStyles.headingSmall),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lp.isEnglish
                      ? 'Welcome to MontirGo. By using our application, you agree to the following terms:\n\n'
                        '1. Application Service\n'
                        'MontirGo provides a platform to search for workshops and call nearest mechanics in Jember and surrounding areas.\n\n'
                        '2. Account Usage\n'
                        'You are responsible for maintaining the confidentiality of your password and account.\n\n'
                        '3. Location Services\n'
                        'The application requires GPS/real-time location permissions to calculate distances and route mechanics to your position.\n\n'
                        '4. Payment\n'
                        'Repair rates are determined transparently based on the mechanic\'s diagnosis and official spare part costs.'
                      : 'Selamat datang di MontirGo. Dengan menggunakan aplikasi kami, Anda menyetujui ketentuan berikut:\n\n'
                        '1. Layanan Aplikasi\n'
                        'MontirGo menyediakan platform pencarian bengkel dan pemanggilan montir terdekat di wilayah Jember dan sekitarnya.\n\n'
                        '2. Penggunaan Akun\n'
                        'Anda bertanggung jawab untuk menjaga kerahasiaan password dan akun Anda.\n\n'
                        '3. Layanan Lokasi\n'
                        'Aplikasi memerlukan izin akses GPS/lokasi real-time untuk menghitung jarak ke bengkel terdekat dan memandu rute perjalanan montir.\n\n'
                        '4. Pembayaran\n'
                        'Tarif perbaikan ditentukan secara transparan berdasarkan hasil diagnosa montir dan biaya spare part resmi.',
                  style: AppTextStyles.bodySmall.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, elevation: 0),
            child: Text(lp.isEnglish ? 'Close' : 'Tutup', style: const TextStyle(fontFamily: 'Poppins', color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(LanguageProvider lp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(lp.isEnglish ? 'Privacy Policy' : 'Kebijakan Privasi', style: AppTextStyles.headingSmall),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lp.isEnglish
                      ? 'MontirGo\'s Privacy Policy explains how we collect and protect your data:\n\n'
                        '1. Collected Data\n'
                        'We collect profile information such as name, email, phone number, vehicle data, and geological coordinates of your device.\n\n'
                        '2. Usage of Location Data\n'
                        'Real-time location access is specifically used to offer recommendations of nearest workshops and display routes from your position to the workshop.\n\n'
                        '3. Data Security\n'
                        'All data is stored in the local encrypted SQLite database. We do not share your personal information with third parties without your consent.'
                      : 'Kebijakan Privasi MontirGo menjelaskan bagaimana kami mengumpulkan dan melindungi data Anda:\n\n'
                        '1. Data yang Dikumpulkan\n'
                        'Kami mengumpulkan informasi profil seperti nama, email, nomor HP, data kendaraan, dan koordinat lokasi geografis perangkat Anda.\n\n'
                        '2. Penggunaan Data Lokasi\n'
                        'Akses lokasi real-time digunakan khusus untuk memberikan rekomendasi bengkel terdekat dan menampilkan rute navigasi dari posisi Anda ke lokasi bengkel.\n\n'
                        '3. Keamanan Data\n'
                        'Semua data disimpan di dalam database terenkripsi lokal sqflite. Kami tidak membagikan data pribadi Anda kepada pihak ketiga tanpa izin Anda.',
                  style: AppTextStyles.bodySmall.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, elevation: 0),
            child: Text(lp.isEnglish ? 'Close' : 'Tutup', style: const TextStyle(fontFamily: 'Poppins', color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showRateAppDialog(LanguageProvider lp) {
    int selectedStars = 5;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(lp.isEnglish ? 'Rate App' : 'Beri Penilaian', style: AppTextStyles.headingSmall),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                lp.isEnglish ? 'How is your experience using MontirGo?' : 'Bagaimana pengalaman Anda menggunakan MontirGo?',
                style: const TextStyle(fontFamily: 'Poppins'),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starIndex = index + 1;
                  return IconButton(
                    icon: Icon(
                      starIndex <= selectedStars ? Icons.star_rounded : Icons.star_border_rounded,
                      color: AppColors.secondary,
                      size: 36,
                    ),
                    onPressed: () {
                      setDialogState(() {
                        selectedStars = starIndex;
                      });
                    },
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(lp.isEnglish ? 'Cancel' : 'Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      lp.isEnglish
                          ? 'Thank you for your $selectedStars-star review!'
                          : 'Terima kasih atas ulasan bintang $selectedStars Anda!',
                    ),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, elevation: 0),
              child: Text(lp.isEnglish ? 'Submit' : 'Kirim', style: const TextStyle(fontFamily: 'Poppins', color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
