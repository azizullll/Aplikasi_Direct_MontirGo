import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'montirgo.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onOpen: (db) async {
        await _seedNewWorkshopsIfMissing(db);
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // ── USERS ────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE users (
        uid TEXT PRIMARY KEY,
        fullName TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT,
        photoUrl TEXT,
        role TEXT NOT NULL DEFAULT 'user',
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // ── VEHICLES ─────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE vehicles (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        type TEXT NOT NULL,
        brand TEXT NOT NULL,
        model TEXT NOT NULL,
        year TEXT NOT NULL,
        plateNumber TEXT NOT NULL,
        photoUrl TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // ── WORKSHOPS ────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE workshops (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        ownerName TEXT NOT NULL,
        description TEXT NOT NULL,
        address TEXT NOT NULL,
        phone TEXT NOT NULL,
        photoUrl TEXT,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        rating REAL NOT NULL,
        reviewCount INTEGER NOT NULL,
        isOpen INTEGER NOT NULL,
        openTime TEXT NOT NULL,
        closeTime TEXT NOT NULL,
        services TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // ── MECHANICS ────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE mechanics (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        workshopId TEXT NOT NULL,
        workshopName TEXT NOT NULL,
        photoUrl TEXT,
        phone TEXT NOT NULL,
        rating REAL NOT NULL,
        isAvailable INTEGER NOT NULL,
        latitude REAL,
        longitude REAL,
        specializations TEXT NOT NULL
      )
    ''');

    // ── SERVICE REQUESTS ─────────────────────────────────────
    await db.execute('''
      CREATE TABLE service_requests (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        customerName TEXT NOT NULL,
        customerPhone TEXT NOT NULL,
        vehicleType TEXT NOT NULL,
        vehicleBrand TEXT NOT NULL,
        plateNumber TEXT NOT NULL,
        complaint TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        locationAddress TEXT NOT NULL,
        additionalNote TEXT,
        status TEXT NOT NULL,
        mechanicId TEXT,
        mechanicName TEXT,
        workshopId TEXT,
        workshopName TEXT,
        estimatedArrival TEXT,
        totalCost REAL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // ── REVIEWS ──────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE reviews (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        userName TEXT NOT NULL,
        userPhotoUrl TEXT,
        workshopId TEXT NOT NULL,
        rating REAL NOT NULL,
        comment TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Seed data
    await _seedUsers(db);
    await _seedWorkshops(db);
    await _seedMechanics(db);
    await _seedReviews(db);
  }

  // ── SEED DATA ─────────────────────────────────────────────

  Future<void> _seedUsers(Database db) async {
    final now = DateTime.now().toIso8601String();
    await db.insert('users', {
      'uid': 'admin-001',
      'fullName': 'Administrator',
      'email': 'admin@montirgo.com',
      'password': 'adminpassword',
      'phone': '000000000000',
      'address': 'Kantor Pusat MontirGo',
      'role': 'admin',
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<void> _seedWorkshops(Database db) async {
    final now = DateTime.now();
    final workshops = [
      {
        'id': 'ws-001',
        'name': 'Bengkel Auto Prima',
        'ownerName': 'Hendra Wijaya',
        'description': 'Bengkel terpercaya dengan teknisi berpengalaman lebih dari 15 tahun. Melayani berbagai jenis kendaraan roda dua dan roda empat dengan peralatan modern dan bergaransi.',
        'address': 'Jl. Sudirman No. 45, Jakarta Pusat',
        'phone': '08112345678',
        'photoUrl': null,
        'latitude': -6.2088,
        'longitude': 106.8456,
        'rating': 4.8,
        'reviewCount': 127,
        'isOpen': 1,
        'openTime': '07:00',
        'closeTime': '20:00',
        'services': 'Servis Mesin,Ganti Oli,Tambal Ban,Servis Aki',
        'createdAt': now.subtract(const Duration(days: 365)).toIso8601String(),
      },
      {
        'id': 'ws-002',
        'name': 'Garage 88 Motor',
        'ownerName': 'Bambang Susilo',
        'description': 'Spesialis motor matic dan bebek. Bengkel resmi dengan spare part original bergaransi. Melayani servis berkala, ganti oli, dan perbaikan mesin total.',
        'address': 'Jl. Gatot Subroto No. 12, Jakarta Selatan',
        'phone': '08223456789',
        'photoUrl': null,
        'latitude': -6.2344,
        'longitude': 106.8010,
        'rating': 4.6,
        'reviewCount': 89,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '18:00',
        'services': 'Ganti Oli,Tambal Ban,Servis Aki',
        'createdAt': now.subtract(const Duration(days: 200)).toIso8601String(),
      },
      {
        'id': 'ws-003',
        'name': 'CV. Maju Jaya Otomotif',
        'ownerName': 'Suharto Prasetyo',
        'description': 'Bengkel lengkap untuk semua merk dan tipe kendaraan. Dilengkapi scanner diagnostic, spooring & balancing, serta layanan home service.',
        'address': 'Jl. Thamrin No. 8, Jakarta Pusat',
        'phone': '08334567890',
        'photoUrl': null,
        'latitude': -6.1944,
        'longitude': 106.8229,
        'rating': 4.9,
        'reviewCount': 203,
        'isOpen': 0,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Servis Mesin,Ganti Oli',
        'createdAt': now.subtract(const Duration(days: 500)).toIso8601String(),
      },
      {
        'id': 'ws-004',
        'name': 'Bengkel Karya Mandiri',
        'ownerName': 'Agus Setiawan',
        'description': 'Bengkel spesialis mobil dengan mekanik bersertifikat. Menggunakan alat diagnosis terkini.',
        'address': 'Jl. Rasuna Said No. 20, Kuningan',
        'phone': '08445678901',
        'photoUrl': null,
        'latitude': -6.2200,
        'longitude': 106.8300,
        'rating': 4.5,
        'reviewCount': 67,
        'isOpen': 1,
        'openTime': '07:30',
        'closeTime': '19:00',
        'services': 'Servis Mesin,Tambal Ban,Servis Aki',
        'createdAt': now.subtract(const Duration(days: 150)).toIso8601String(),
      },
      {
        'id': 'ws-005',
        'name': 'Super Speed Bengkel',
        'ownerName': 'Doni Pratama',
        'description': 'Bengkel cepat dan terpercaya. Garansi servis 30 hari. Tersedia layanan antar jemput kendaraan.',
        'address': 'Jl. HR. Rasuna Said Blok X, Jakarta',
        'phone': '08556789012',
        'photoUrl': null,
        'latitude': -6.2150,
        'longitude': 106.8350,
        'rating': 4.7,
        'reviewCount': 154,
        'isOpen': 1,
        'openTime': '06:00',
        'closeTime': '22:00',
        'services': 'Servis Mesin,Ganti Oli,Tambal Ban',
        'createdAt': now.subtract(const Duration(days: 300)).toIso8601String(),
      },
      {
        'id': 'ws-006',
        'name': 'Bengkel Sejahtera Motor',
        'ownerName': 'Rizki Aditya',
        'description': 'Bengkel motor terlengkap dengan harga bersaing. Servis kilat 30 menit.',
        'address': 'Jl. Pluit Raya No. 5, Jakarta Utara',
        'phone': '08667890123',
        'photoUrl': null,
        'latitude': -6.1200,
        'longitude': 106.7900,
        'rating': 4.4,
        'reviewCount': 45,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:30',
        'services': 'Ganti Oli,Tambal Ban,Servis Aki',
        'createdAt': now.subtract(const Duration(days: 90)).toIso8601String(),
      },
    ];
    for (final w in workshops) {
      await db.insert('workshops', w);
    }
  }

  Future<void> _seedMechanics(Database db) async {
    final mechanics = [
      {
        'id': 'mc-001', 'name': 'Pak Hendra', 'workshopId': 'ws-001',
        'workshopName': 'Bengkel Auto Prima', 'photoUrl': null,
        'phone': '08211223344', 'rating': 4.9, 'isAvailable': 1,
        'latitude': -6.2088, 'longitude': 106.8456,
        'specializations': 'Servis Mesin',
      },
      {
        'id': 'mc-002', 'name': 'Pak Budi', 'workshopId': 'ws-001',
        'workshopName': 'Bengkel Auto Prima', 'photoUrl': null,
        'phone': '08211223355', 'rating': 4.7, 'isAvailable': 1,
        'latitude': -6.2090, 'longitude': 106.8460,
        'specializations': 'Ganti Oli,Tambal Ban',
      },
      {
        'id': 'mc-003', 'name': 'Pak Agus', 'workshopId': 'ws-004',
        'workshopName': 'Bengkel Karya Mandiri', 'photoUrl': null,
        'phone': '08222334455', 'rating': 4.6, 'isAvailable': 1,
        'latitude': -6.2200, 'longitude': 106.8300,
        'specializations': 'Tambal Ban',
      },
    ];
    for (final m in mechanics) {
      await db.insert('mechanics', m);
    }
  }

  Future<void> _seedReviews(Database db) async {
    final now = DateTime.now();
    final reviews = [
      {
        'id': 'r-001', 'userId': 'seed-u1', 'userName': 'Andi Wijaya',
        'userPhotoUrl': null, 'workshopId': 'ws-001', 'rating': 5.0,
        'comment': 'Servis sangat memuaskan! Mekanik ramah dan profesional.',
        'createdAt': now.subtract(const Duration(days: 2)).toIso8601String(),
      },
      {
        'id': 'r-002', 'userId': 'seed-u2', 'userName': 'Siti Rahayu',
        'userPhotoUrl': null, 'workshopId': 'ws-001', 'rating': 4.0,
        'comment': 'Pelayanan cepat, harga wajar. Akan kembali lagi.',
        'createdAt': now.subtract(const Duration(days: 7)).toIso8601String(),
      },
      {
        'id': 'r-003', 'userId': 'seed-u3', 'userName': 'Dewi Lestari',
        'userPhotoUrl': null, 'workshopId': 'ws-002', 'rating': 4.0,
        'comment': 'Servis motor matic cepat, 1 jam langsung selesai.',
        'createdAt': now.subtract(const Duration(days: 3)).toIso8601String(),
      },
      {
        'id': 'r-004', 'userId': 'seed-u4', 'userName': 'Rahmat Hidayat',
        'userPhotoUrl': null, 'workshopId': 'ws-003', 'rating': 5.0,
        'comment': 'Home service sangat membantu! Montir datang tepat waktu.',
        'createdAt': now.subtract(const Duration(days: 1)).toIso8601String(),
      },
    ];
    for (final r in reviews) {
      await db.insert('reviews', r);
    }
  }

  Future<void> _seedNewWorkshopsIfMissing(Database db) async {
    final now = DateTime.now();
    final newWorkshops = [
      {
        'id': 'ws-preset-001',
        'name': 'Bengkel Mobil Maestro',
        'ownerName': 'Maestro Owner',
        'description': 'Spesialis perbaikan mobil, tune up, kelistrikan, dan sistem transmisi otomatis.',
        'address': 'Griya Rembangan Asri, Jl. Rasamala, Baratan, Kec. Patrang, Kabupaten Jember, Jawa Timur 68112',
        'phone': '081234567001',
        'photoUrl': null,
        'latitude': -8.136200,
        'longitude': 113.719800,
        'rating': 4.7,
        'reviewCount': 12,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Servis Injeksi',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-002',
        'name': 'Jember Onderstel Garage',
        'ownerName': 'Heri Onderstel',
        'description': 'Spesialis perbaikan kaki-kaki mobil (onderstel), suspensi, rem, dan spooring.',
        'address': 'Jl. Kasuari Gg. IV, Kasya B10, Kedawung Kidul, Gebang, Kec. Patrang, Kabupaten Jember, Jawa Timur 68117',
        'phone': '081336777788',
        'photoUrl': null,
        'latitude': -8.157800,
        'longitude': 113.717000,
        'rating': 4.8,
        'reviewCount': 18,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Tune Up Mesin,Ganti Aki',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-003',
        'name': 'BENGKEL FORMULA',
        'ownerName': 'Formula Team',
        'description': 'Bengkel mobil umum dengan layanan servis berkala cepat, ganti oli, dan tune up.',
        'address': 'Formula Auto Care, Jl. Letjen Sutoyo No. 99, Kebonsari, Sumbersari, Jember, Jawa Timur 68121',
        'phone': '081234567003',
        'photoUrl': null,
        'latitude': -8.175500,
        'longitude': 113.722000,
        'rating': 4.5,
        'reviewCount': 9,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Servis Injeksi',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-004',
        'name': 'TOP MOBIL JEMBER',
        'ownerName': 'Top Mobil Management',
        'description': 'Layanan perbaikan mobil menyeluruh, servis kelistrikan, AC mobil, dan turun mesin.',
        'address': 'TOP Mobil Jember, Jl. Imam Bonjol No. 18, Tegal Besar, Kaliwates, Jember, Jawa Timur 68131',
        'phone': '081234567004',
        'photoUrl': null,
        'latitude': -8.191200,
        'longitude': 113.682500,
        'rating': 4.9,
        'reviewCount': 24,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Ganti Aki,Overhaul (Turun Mesin)',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-005',
        'name': 'Mobil Car Care - Bengkel Okay Jember',
        'ownerName': 'Okay Care',
        'description': 'Perawatan eksterior, cuci salju, ganti oli, tune up, dan pembersihan injeksi.',
        'address': 'Bengkel Okay Jember, Jl. Rasamala No. 9, Baratan, Patrang, Jember, Jawa Timur 68112',
        'phone': '081234567005',
        'photoUrl': null,
        'latitude': -8.133200,
        'longitude': 113.721000,
        'rating': 4.6,
        'reviewCount': 15,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Servis Injeksi,Cuci Salju',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-006',
        'name': 'Mobil Car Care - Bengkel Purnomo',
        'ownerName': 'Purnomo Jaya',
        'description': 'Bengkel servis mobil terpercaya dengan montir handal, melayani ganti aki dan oli.',
        'address': 'Bengkel Purnomo, Jl. Basuki Rahmat Gg. SMP 8 No. 6, Tegal Besar, Kaliwates, Jember, Jawa Timur 68131',
        'phone': '081234567006',
        'photoUrl': null,
        'latitude': -8.192500,
        'longitude': 113.684500,
        'rating': 4.4,
        'reviewCount': 7,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Ganti Aki',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-007',
        'name': 'Bengkel mobil jember (BMJ)',
        'ownerName': 'BMJ Team',
        'description': 'Bengkel umum mobil roda empat untuk servis berkala, rem, ganti oli, dan ban.',
        'address': 'Bengkel Mobil Jember (BMJ), Jl. MT. Haryono No. 201, Wirolegi, Sumbersari, Jember, Jawa Timur 68124',
        'phone': '081234567007',
        'photoUrl': null,
        'latitude': -8.178200,
        'longitude': 113.734000,
        'rating': 4.5,
        'reviewCount': 10,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tambal Ban Tubeless,Tune Up Mesin',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-008',
        'name': 'BENGKEL PANGGILAN EMERGENCY RRR (MY AUTOCARE JEMBER)',
        'ownerName': 'RRR Autocare',
        'description': 'Layanan bengkel darurat panggilan 24 jam Jember. Mengatasi mobil mogok, ban kempes, aki drop.',
        'address': 'MY AUTOCARE JEMBER, Jl. Piere Tendean No. 77A, Karangrejo, Sumbersari, Jember, Jawa Timur 68124',
        'phone': '081234567008',
        'photoUrl': null,
        'latitude': -8.181800,
        'longitude': 113.722500,
        'rating': 4.8,
        'reviewCount': 30,
        'isOpen': 1,
        'openTime': '00:00',
        'closeTime': '23:59',
        'services': 'Ganti Aki,Tambal Ban Tubeless,Tune Up Mesin',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-009',
        'name': 'Bengkel Mobil Generasi',
        'ownerName': 'Generasi Auto',
        'description': 'Spesialis transmisi, turun mesin (overhaul), diagnosa scanner OBD, dan tune up.',
        'address': 'Generasi Bengkel Mobil, Jl. MT. Haryono No. 151, Sumber Ketangi, Wirolegi, Kec. Sumbersari, Kabupaten Jember, Jawa Timur 68124',
        'phone': '081234567009',
        'photoUrl': null,
        'latitude': -8.178000,
        'longitude': 113.730000,
        'rating': 4.7,
        'reviewCount': 14,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Overhaul (Turun Mesin)',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-010',
        'name': 'Bengkel Mobil 4Wedhe JEMBER',
        'ownerName': '4Wedhe Owner',
        'description': 'Perawatan dan servis rutin mobil, spesialis ganti aki, ganti oli, dan tune up berkala.',
        'address': 'Bengkel Mobil 4Wedhe, Jl. Pajajaran No. 02, Lingkungan Sumberdand, Kebonsari, Kecamatan Sumbersari, Kabupaten Jember, Jawa Timur 68122',
        'phone': '081234567010',
        'photoUrl': null,
        'latitude': -8.187500,
        'longitude': 113.705800,
        'rating': 4.6,
        'reviewCount': 11,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Ganti Aki',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-011',
        'name': 'Bengkel Pagah Jaya Motor',
        'ownerName': 'Pagah Jaya',
        'description': 'Bengkel motor roda dua, melayani tambal ban tubeless, servis karburator, ganti oli.',
        'address': 'Pagah Jaya Motor, Jl. Panglima Besar Sudirman No. 16, Wetan Ktr., Jemberlor, Kec. Patrang, Kabupaten Jember, Jawa Timur 68118',
        'phone': '081234567011',
        'photoUrl': null,
        'latitude': -8.165400,
        'longitude': 113.702800,
        'rating': 4.5,
        'reviewCount': 8,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tambal Ban Tubeless,Ganti Aki',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-012',
        'name': 'Maximus Bengkel Motor Jember',
        'ownerName': 'Maximus Team',
        'description': 'Spesialis motor matic modern dan servis injeksi terkomputerisasi.',
        'address': 'Maximus Bengkel Motor Jember, Jl. Kalimantan No. 2A, Sumbersari, Jember, Jawa Timur 68121',
        'phone': '081234567012',
        'photoUrl': null,
        'latitude': -8.168500,
        'longitude': 113.718000,
        'rating': 4.9,
        'reviewCount': 22,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Servis Injeksi,Ganti Oli,Tune Up Mesin,Ganti Aki',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-013',
        'name': 'Bengkel Sepeda Motor Fast Motor',
        'ownerName': 'Fast Motor',
        'description': 'Servis cepat untuk segala jenis motor bebek, matic, dan sport.',
        'address': 'Fast Motor Service and Sparepart, Jalan Riau No. 22, Krajan Barat, Kelurahan Sumbersari, Kecamatan Sumbersari, Kabupaten Jember, Jawa Timur 68121',
        'phone': '081234567013',
        'photoUrl': null,
        'latitude': -8.171000,
        'longitude': 113.715000,
        'rating': 4.6,
        'reviewCount': 13,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Tambal Ban Tubeless',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-014',
        'name': 'Mega Motor',
        'ownerName': 'Mega Jaya',
        'description': 'Toko ban dan spare part motor, melayani servis berkala, ganti oli dan aki.',
        'address': 'Mega Motor, Jl. Letjend Suprapto No. 24, RT 03 RW 05, Kebonsari, Kec. Sumbersari, Kabupaten Jember, Jawa Timur 68121',
        'phone': '081234567014',
        'photoUrl': null,
        'latitude': -8.172100,
        'longitude': 113.699500,
        'rating': 4.4,
        'reviewCount': 6,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Ganti Aki,Tune Up Mesin',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-015',
        'name': 'AGM',
        'ownerName': 'AGM Motor',
        'description': 'Servis motor harian, pembersihan CVT matic, ganti kampas rem, dan ganti oli.',
        'address': 'AGM Channel, Jl. Letjend Suprapto, Gg. VI No. 98, Kebonsari, Sumbersari, Jember, Jawa Timur 68121',
        'phone': '081234567015',
        'photoUrl': null,
        'latitude': -8.183400,
        'longitude': 113.713000,
        'rating': 4.5,
        'reviewCount': 9,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Tambal Ban Tubeless',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-016',
        'name': 'BIMA MOTOR',
        'ownerName': 'Bima Motor',
        'description': 'Layanan perbaikan sepeda motor umum, tune up karburator/injeksi, ganti oli, dan aki.',
        'address': 'Bima Motor, Jl. Imam Bonjol No. 141, Tegal Besar, Kec. Kaliwates, Kabupaten Jember, Jawa Timur 68131',
        'phone': '081234567016',
        'photoUrl': null,
        'latitude': -8.188500,
        'longitude': 113.681500,
        'rating': 4.6,
        'reviewCount': 10,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Ganti Aki',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-017',
        'name': 'HUCHA BRAKE FLUID - Osaka Motor',
        'ownerName': 'Osaka Owner',
        'description': 'Spesialis sistem pengereman, penggantian minyak rem Hucha, dan servis motor umum.',
        'address': 'Osaka Motor, Jl. Diponegoro No. 11, Tembaan, Kepatihan, Kec. Kaliwates, Kabupaten Jember, Jawa Timur 68131',
        'phone': '081234567017',
        'photoUrl': null,
        'latitude': -8.172000,
        'longitude': 113.700000,
        'rating': 4.5,
        'reviewCount': 8,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Ganti Aki',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-018',
        'name': 'Berdana Motor Jember (BM Speedshop Jember)',
        'ownerName': 'BM Speedshop',
        'description': 'Melayani servis motor harian, upgrade performa mesin (bore up/tune up), aksesoris.',
        'address': 'Berdana Motor Jember (BM Speedshop Jember), Jl. PB Sudirman No. 6, Jemberlor, Kec. Patrang, Kabupaten Jember, Jawa Timur 68118',
        'phone': '081234567018',
        'photoUrl': null,
        'latitude': -8.165400,
        'longitude': 113.702800,
        'rating': 4.7,
        'reviewCount': 12,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Ganti Aki',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-019',
        'name': 'Pusat Motor Jember',
        'ownerName': 'Pusat Motor',
        'description': 'Penjualan ban motor baru, ganti aki bergaransi, ganti oli mesin, dan tune up.',
        'address': 'Pusat Motor Jember, Jl. Hayam Wuruk No. 151, Kaliwates, Jember, Jawa Timur 68131',
        'phone': '081234567019',
        'photoUrl': null,
        'latitude': -8.187841,
        'longitude': 113.658097,
        'rating': 4.6,
        'reviewCount': 11,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Ganti Aki',
        'createdAt': now.toIso8601String(),
      },
      {
        'id': 'ws-preset-020',
        'name': 'Maitry Motor Jember',
        'ownerName': 'Maitry Motor',
        'description': 'Bengkel motor harian terpercaya, tune up matic/bebek, ganti oli, dan tambal ban.',
        'address': 'Maitri Motor, Jl. Letjend Suprapto No. 40, RT 02 RW 14, Kebonsari, Kec. Sumbersari, Kabupaten Jember, Jawa Timur 68121',
        'phone': '081234567020',
        'photoUrl': null,
        'latitude': -8.182500,
        'longitude': 113.712500,
        'rating': 4.5,
        'reviewCount': 7,
        'isOpen': 1,
        'openTime': '08:00',
        'closeTime': '17:00',
        'services': 'Ganti Oli,Tune Up Mesin,Tambal Ban Tubeless',
        'createdAt': now.toIso8601String(),
      },
    ];

    for (final w in newWorkshops) {
      final res = await db.query('workshops', where: 'id = ?', whereArgs: [w['id']]);
      if (res.isEmpty) {
        await db.insert('workshops', w);
      } else {
        await db.update('workshops', w, where: 'id = ?', whereArgs: [w['id']]);
      }
    }
  }

  // ── USER CRUD ─────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return db.query('users', orderBy: 'createdAt DESC');
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final res = await db.query('users', where: 'email = ?', whereArgs: [email]);
    return res.isNotEmpty ? res.first : null;
  }

  Future<Map<String, dynamic>?> getUserById(String uid) async {
    final db = await database;
    final res = await db.query('users', where: 'uid = ?', whereArgs: [uid]);
    return res.isNotEmpty ? res.first : null;
  }

  Future<void> insertUser(Map<String, dynamic> user) async {
    final db = await database;
    await db.insert('users', user, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateUser(Map<String, dynamic> user) async {
    final db = await database;
    await db.update('users', user, where: 'uid = ?', whereArgs: [user['uid']]);
  }

  Future<void> deleteUser(String uid) async {
    final db = await database;
    await db.delete('users', where: 'uid = ?', whereArgs: [uid]);
  }

  Future<void> updateUserRole(String uid, String newRole) async {
    final db = await database;
    await db.update('users', {'role': newRole}, where: 'uid = ?', whereArgs: [uid]);
  }

  Future<void> updateUserPassword(String uid, String newPassword) async {
    final db = await database;
    await db.update('users', {'password': newPassword}, where: 'uid = ?', whereArgs: [uid]);
  }

  Future<Map<String, int>> getDashboardStats() async {
    final db = await database;
    final userCountQuery = await db.rawQuery("SELECT COUNT(*) as count FROM users WHERE role = 'user'");
    final workshopCountQuery = await db.rawQuery("SELECT COUNT(*) as count FROM workshops");
    final mechanicCountQuery = await db.rawQuery("SELECT COUNT(*) as count FROM mechanics");
    final transactionCountQuery = await db.rawQuery("SELECT COUNT(*) as count FROM service_requests");

    return {
      'totalUsers': Sqflite.firstIntValue(userCountQuery) ?? 0,
      'totalWorkshops': Sqflite.firstIntValue(workshopCountQuery) ?? 0,
      'totalMechanics': Sqflite.firstIntValue(mechanicCountQuery) ?? 0,
      'totalTransactions': Sqflite.firstIntValue(transactionCountQuery) ?? 0,
    };
  }

  Future<List<Map<String, dynamic>>> getRecentActivities() async {
    final db = await database;
    final List<Map<String, dynamic>> activities = [];

    // 1. Fetch recent users (last 5)
    final users = await db.rawQuery(
      "SELECT fullName, createdAt FROM users WHERE role = 'user' ORDER BY createdAt DESC LIMIT 5"
    );
    for (final u in users) {
      activities.add({
        'type': 'user',
        'title': 'Pengguna Baru Terdaftar',
        'subtitle': '${u['fullName']} mendaftar sebagai pengguna baru',
        'createdAt': u['createdAt'],
        'rawName': u['fullName'],
      });
    }

    // 2. Fetch recent workshops (last 5)
    final workshops = await db.rawQuery(
      "SELECT name, ownerName, createdAt FROM workshops ORDER BY createdAt DESC LIMIT 5"
    );
    for (final w in workshops) {
      activities.add({
        'type': 'workshop',
        'title': 'Bengkel Baru Terdaftar',
        'subtitle': '${w['name']} didaftarkan oleh ${w['ownerName']}',
        'createdAt': w['createdAt'],
        'rawName': w['name'],
        'rawOwner': w['ownerName'],
      });
    }

    // 3. Fetch recent service requests (last 5)
    final requests = await db.rawQuery(
      "SELECT customerName, complaint, status, createdAt FROM service_requests ORDER BY createdAt DESC LIMIT 5"
    );
    for (final r in requests) {
      activities.add({
        'type': 'request',
        'title': 'Transaksi/Servis Baru',
        'subtitle': '${r['customerName']}: ${r['complaint']} (${r['status']})',
        'createdAt': r['createdAt'],
        'rawCustomer': r['customerName'],
        'rawComplaint': r['complaint'],
        'rawStatus': r['status'],
      });
    }

    // Sort by createdAt descending
    activities.sort((a, b) {
      final aTime = DateTime.tryParse(a['createdAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = DateTime.tryParse(b['createdAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });

    // Take top 5
    return activities.take(5).toList();
  }

  // ── VEHICLE CRUD ──────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getVehiclesByUser(String userId) async {
    final db = await database;
    return db.query('vehicles', where: 'userId = ?', whereArgs: [userId], orderBy: 'createdAt DESC');
  }

  Future<void> insertVehicle(Map<String, dynamic> vehicle) async {
    final db = await database;
    await db.insert('vehicles', vehicle, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteVehicle(String id) async {
    final db = await database;
    await db.delete('vehicles', where: 'id = ?', whereArgs: [id]);
  }

  // ── WORKSHOP CRUD ─────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getAllWorkshops() async {
    final db = await database;
    return db.query('workshops');
  }

  Future<Map<String, dynamic>?> getWorkshopById(String id) async {
    final db = await database;
    final res = await db.query('workshops', where: 'id = ?', whereArgs: [id]);
    return res.isNotEmpty ? res.first : null;
  }

  Future<List<Map<String, dynamic>>> searchWorkshops(String query) async {
    final db = await database;
    return db.rawQuery(
      "SELECT * FROM workshops WHERE name LIKE ? OR address LIKE ? OR services LIKE ?",
      ['%$query%', '%$query%', '%$query%'],
    );
  }

  Future<void> insertWorkshop(Map<String, dynamic> workshop) async {
    final db = await database;
    await db.insert('workshops', workshop, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteWorkshop(String id) async {
    final db = await database;
    await db.delete('workshops', where: 'id = ?', whereArgs: [id]);
  }

  // ── REVIEWS CRUD ──────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getReviewsByWorkshop(String workshopId) async {
    final db = await database;
    return db.query('reviews',
        where: 'workshopId = ?', whereArgs: [workshopId], orderBy: 'createdAt DESC');
  }

  Future<void> insertReview(Map<String, dynamic> review) async {
    final db = await database;
    await db.insert('reviews', review, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ── SERVICE REQUESTS CRUD ─────────────────────────────────

  Future<void> insertServiceRequest(Map<String, dynamic> req) async {
    final db = await database;
    await db.insert('service_requests', req, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateServiceRequest(Map<String, dynamic> req) async {
    final db = await database;
    await db.update('service_requests', req, where: 'id = ?', whereArgs: [req['id']]);
  }

  Future<Map<String, dynamic>?> getActiveRequest(String userId) async {
    final db = await database;
    final res = await db.rawQuery(
      "SELECT * FROM service_requests WHERE userId = ? AND status != 'Servis Selesai' AND status != 'Dibatalkan' ORDER BY createdAt DESC LIMIT 1",
      [userId],
    );
    return res.isNotEmpty ? res.first : null;
  }

  Future<List<Map<String, dynamic>>> getServiceHistory(String userId) async {
    final db = await database;
    return db.query('service_requests',
        where: 'userId = ?', whereArgs: [userId], orderBy: 'createdAt DESC');
  }

  // ── MECHANICS ─────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getAllMechanics() async {
    final db = await database;
    return db.query('mechanics', where: 'isAvailable = ?', whereArgs: [1]);
  }
}
