import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  String _language = 'Indonesia';

  String get language => _language;
  bool get isEnglish => _language == 'English';

  LanguageProvider() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _language = prefs.getString('admin_language') ?? 'Indonesia';
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_language', lang);
  }

  static const Map<String, Map<String, String>> _translations = {
    // Shared / Admin General
    'admin_dashboard': {
      'Indonesia': 'Dashboard Admin',
      'English': 'Admin Dashboard',
    },
    'halo': {
      'Indonesia': 'Halo',
      'English': 'Hello',
    },
    'sistem_online': {
      'Indonesia': 'Sistem Online',
      'English': 'System Online',
    },
    // Dashboard Screen
    'status_operasional': {
      'Indonesia': 'Status Operasional',
      'English': 'Operational Status',
    },
    'bengkel_buka': {
      'Indonesia': 'Bengkel Buka',
      'English': 'Open Workshops',
    },
    'montir_siaga': {
      'Indonesia': 'Montir Siaga',
      'English': 'Available Mechanics',
    },
    'servis_selesai': {
      'Indonesia': 'Servis Selesai',
      'English': 'Completed Services',
    },
    'ringkasan_data': {
      'Indonesia': 'Ringkasan Data',
      'English': 'Data Summary',
    },
    'total_pengguna': {
      'Indonesia': 'Total Pengguna',
      'English': 'Total Users',
    },
    'total_bengkel': {
      'Indonesia': 'Total Bengkel',
      'English': 'Total Workshops',
    },
    'aktivitas_terbaru': {
      'Indonesia': 'Aktivitas Terbaru',
      'English': 'Recent Activities',
    },
    'belum_ada_aktivitas': {
      'Indonesia': 'Belum ada aktivitas terbaru',
      'English': 'No recent activity yet',
    },
    // Activity Log Types
    'pengguna_baru_terdaftar': {
      'Indonesia': 'Pengguna Baru Terdaftar',
      'English': 'New User Registered',
    },
    'bengkel_baru_terdaftar': {
      'Indonesia': 'Bengkel Baru Terdaftar',
      'English': 'New Workshop Registered',
    },
    'transaksi_servis_baru': {
      'Indonesia': 'Transaksi/Servis Baru',
      'English': 'New Transaction/Service',
    },
    // Settings Screen
    'pengaturan': {
      'Indonesia': 'Pengaturan',
      'English': 'Settings',
    },
    'konfigurasi_sistem': {
      'Indonesia': 'Konfigurasi sistem, akun, dan profil',
      'English': 'Configure system, accounts, and profiles',
    },
    'akun_keamanan': {
      'Indonesia': 'Akun & Keamanan',
      'English': 'Account & Security',
    },
    'profil_admin': {
      'Indonesia': 'Profil Admin',
      'English': 'Admin Profile',
    },
    'ubah_nama_telp_alamat': {
      'Indonesia': 'Ubah nama, telepon, dan alamat Anda',
      'English': 'Change your name, phone, and address',
    },
    'ubah_password': {
      'Indonesia': 'Ubah Password',
      'English': 'Change Password',
    },
    'perbarui_kata_sandi': {
      'Indonesia': 'Perbarui kata sandi akun Anda',
      'English': 'Update your account password',
    },
    'sistem_preferensi': {
      'Indonesia': 'Sistem & Preferensi',
      'English': 'System & Preferences',
    },
    'notifikasi_sinkronisasi': {
      'Indonesia': 'Notifikasi & Sinkronisasi',
      'English': 'Notifications & Sync',
    },
    'atur_suara_getar_sync': {
      'Indonesia': 'Atur suara, getaran, dan sinkronisasi otomatis',
      'English': 'Configure sound, vibration, and auto-sync',
    },
    'bahasa': {
      'Indonesia': 'Bahasa',
      'English': 'Language',
    },
    'bantuan_informasi': {
      'Indonesia': 'Bantuan & Informasi',
      'English': 'Help & Info',
    },
    'pusat_bantuan_faq': {
      'Indonesia': 'Pusat Bantuan (FAQ)',
      'English': 'Help Center (FAQ)',
    },
    'hubungi_dukungan_faq': {
      'Indonesia': 'Hubungi dukungan dan tanya jawab aplikasi',
      'English': 'Contact support and application Q&A',
    },
    'tentang_aplikasi': {
      'Indonesia': 'Tentang Aplikasi',
      'English': 'About App',
    },
    'keluar_aplikasi': {
      'Indonesia': 'Keluar Aplikasi',
      'English': 'Log Out',
    },
    'batal': {
      'Indonesia': 'Batal',
      'English': 'Cancel',
    },
    'simpan': {
      'Indonesia': 'Simpan',
      'English': 'Save',
    },
    'selesai': {
      'Indonesia': 'Selesai',
      'English': 'Done',
    },
  };

  String translate(String key) {
    if (!_translations.containsKey(key)) return key;
    return _translations[key]![_language] ?? key;
  }
}
