class AppConstants {
  AppConstants._();

  static const String appName = 'MontirGo';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Montir Siap, Kamu Tenang';

  // Google Maps
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY_HERE';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String workshopsCollection = 'workshops';
  static const String mechanicsCollection = 'mechanics';
  static const String serviceRequestsCollection = 'service_requests';
  static const String serviceHistoryCollection = 'service_history';
  static const String notificationsCollection = 'notifications';
  static const String reviewsCollection = 'reviews';
  static const String vehiclesCollection = 'vehicles';

  // Storage Paths
  static const String profileImagesPath = 'profile_images';
  static const String workshopImagesPath = 'workshop_images';
  static const String mechanicImagesPath = 'mechanic_images';

  // Animation Durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 350);
  static const Duration slowAnimation = Duration(milliseconds: 600);
  static const Duration splashDuration = Duration(seconds: 3);

  // Pagination
  static const int pageSize = 10;

  // Radius
  static const double cardRadius = 20.0;
  static const double buttonRadius = 20.0;
  static const double textFieldRadius = 18.0;
  static const double chipRadius = 12.0;
  static const double iconRadius = 12.0;
  static const double avatarRadius = 28.0;

  // Padding & Spacing
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 12.0;
  static const double paddingL = 16.0;
  static const double paddingXL = 20.0;
  static const double paddingXXL = 24.0;
  static const double padding3XL = 32.0;

  // Shadow
  static const double shadowBlurRadius = 20.0;
  static const double shadowSpreadRadius = 0.0;

  // Service Categories
  static const List<Map<String, dynamic>> serviceCategories = [
    {'icon': '🛢️', 'label': 'Ganti\nOli', 'code': 'ganti_oli'},
    {'icon': '🔩', 'label': 'Tambal\nBan', 'code': 'tambal_ban_tubeless'},
    {'icon': '💻', 'label': 'Servis\nInjeksi', 'code': 'servis_injeksi'},
    {'icon': '🔧', 'label': 'Tune Up\nMesin', 'code': 'tune_up_mesin'},
    {'icon': '🔋', 'label': 'Ganti\nAki', 'code': 'ganti_aki'},
    {'icon': '⚙️', 'label': 'Turun\nMesin', 'code': 'overhaul_turun_mesin'},
    {'icon': '🧼', 'label': 'Cuci\nSalju', 'code': 'cuci_salju'},
  ];

  // Vehicle Types
  static const List<String> vehicleTypes = [
    'Motor',
    'Mobil',
  ];

  // Service Request Status
  static const String statusWaiting = 'Menunggu Konfirmasi';
  static const String statusAccepted = 'Permintaan Diterima';
  static const String statusOnWay = 'Montir Dalam Perjalanan';
  static const String statusArrived = 'Montir Tiba';
  static const String statusDone = 'Servis Selesai';
  static const String statusCancelled = 'Dibatalkan';

  // SMTP Configuration
  static const String smtpHost = 'smtp.gmail.com';
  static const int smtpPort = 587;
  static const String smtpUsername = 'your-email@gmail.com'; // Gantilah dengan email SMTP Anda
  static const String smtpPassword = 'your-app-password';     // Gantilah dengan password aplikasi SMTP Anda
  static const String smtpSenderName = 'MontirGo Support';
}
