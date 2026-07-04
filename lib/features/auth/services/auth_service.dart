import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../../../core/database/database_helper.dart';
import 'email_service.dart';

class AuthService {
  static const _keyUid = 'montirgo_uid';
  static const _keyLoggedIn = 'montirgo_logged_in';

  final _db = DatabaseHelper();
  final _emailService = EmailService();

  Future<UserModel?> getCurrentUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyLoggedIn) ?? false;
    if (!isLoggedIn) return null;
    final uid = prefs.getString(_keyUid);
    if (uid == null) return null;
    final row = await _db.getUserById(uid);
    if (row == null) return null;
    return UserModel.fromMap(row);
  }

  Future<UserModel> signIn(String email, String password) async {
    final row = await _db.getUserByEmail(email.trim());
    if (row == null || row['password'] != password) {
      throw Exception('Email atau password salah.');
    }
    final user = UserModel.fromMap(row);
    await _saveSession(user.uid);
    return user;
  }

  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final exists = await _db.getUserByEmail(email.trim());
    if (exists != null) throw Exception('Email sudah digunakan.');

    final uid = 'user-${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now().toIso8601String();
    final newUser = {
      'uid': uid,
      'fullName': fullName.trim(),
      'email': email.trim(),
      'password': password,
      'phone': phone.trim(),
      'address': null,
      'photoUrl': null,
      'role': 'user',
      'createdAt': now,
      'updatedAt': now,
    };
    await _db.insertUser(newUser);
    await _saveSession(uid);
    return UserModel.fromMap(newUser);
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUid);
    await prefs.setBool(_keyLoggedIn, false);
  }

  Future<void> updateUserProfile(UserModel user) async {
    final row = {
      'uid': user.uid,
      'fullName': user.fullName,
      'email': user.email,
      'phone': user.phone,
      'address': user.address,
      'photoUrl': user.photoUrl,
      'updatedAt': user.updatedAt.toIso8601String(),
    };
    await _db.updateUser(row);
    // keep password intact — only update provided fields
  }

  Future<String> sendPasswordResetEmail(String email) async {
    final cleanEmail = email.trim();
    final exists = await _db.getUserByEmail(cleanEmail);
    if (exists == null) throw Exception('Email tidak terdaftar.');

    // Generate random 6-digit OTP code
    final random = Random();
    final otp = (100000 + random.nextInt(900000)).toString();

    // Send the verification email using SMTP
    await _emailService.sendOtpEmail(cleanEmail, otp);

    return otp;
  }

  Future<void> resetPassword(String email, String newPassword) async {
    final cleanEmail = email.trim();
    final exists = await _db.getUserByEmail(cleanEmail);
    if (exists == null) throw Exception('Email tidak terdaftar.');
    await _db.updateUserPassword(exists['uid'], newPassword);
  }

  Future<List<UserModel>> getAllUsers() async {
    final rows = await _db.getAllUsers();
    return rows.map((row) => UserModel.fromMap(row)).toList();
  }

  Future<void> deleteUser(String uid) async {
    await _db.deleteUser(uid);
  }

  Future<void> _saveSession(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUid, uid);
    await prefs.setBool(_keyLoggedIn, true);
  }
}
