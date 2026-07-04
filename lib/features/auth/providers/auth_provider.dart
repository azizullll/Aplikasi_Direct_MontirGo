import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../../../core/database/database_helper.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.initial;
  UserModel? _currentUser;
  String? _errorMessage;
  String? _resetEmail;
  String? _resetOtp;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  String? get resetEmail => _resetEmail;
  bool get isLoading => _status == AuthStatus.loading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isAdmin => _currentUser?.role == 'admin';

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    _setStatus(AuthStatus.loading);
    try {
      final user = await _authService.getCurrentUserData();
      if (user != null) {
        _currentUser = user;
        _setStatus(AuthStatus.authenticated);
      } else {
        _setStatus(AuthStatus.unauthenticated);
      }
    } catch (_) {
      _setStatus(AuthStatus.unauthenticated);
    }
  }

  Future<bool> signIn(String email, String password) async {
    _setStatus(AuthStatus.loading);
    _errorMessage = null;
    try {
      _currentUser = await _authService.signIn(email, password);
      _setStatus(AuthStatus.authenticated);
      return true;
    } catch (e) {
      _errorMessage = _parseError(e.toString());
      _setStatus(AuthStatus.unauthenticated);
      return false;
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _setStatus(AuthStatus.loading);
    _errorMessage = null;
    try {
      _currentUser = await _authService.signUp(
        fullName: fullName, email: email, phone: phone, password: password);
      _setStatus(AuthStatus.authenticated);
      return true;
    } catch (e) {
      _errorMessage = _parseError(e.toString());
      _setStatus(AuthStatus.unauthenticated);
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    _setStatus(AuthStatus.unauthenticated);
  }

  Future<void> refreshUser() async {
    try {
      _currentUser = await _authService.getCurrentUserData();
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> resetPasswordDirectly(String email, String newPassword) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.resetPassword(email, newPassword);
      _status = AuthStatus.initial;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e.toString());
      _status = AuthStatus.initial;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    required String phone,
    String? address,
    String? photoUrl,
  }) async {
    if (_currentUser == null) return false;
    _status = AuthStatus.loading;
    notifyListeners();
    try {
      final updatedUser = _currentUser!.copyWith(
        fullName: fullName,
        phone: phone,
        address: address,
        photoUrl: photoUrl,
      );
      await _authService.updateUserProfile(updatedUser);
      _currentUser = updatedUser;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.authenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePassword(String oldPassword, String newPassword) async {
    if (_currentUser == null) return false;
    _errorMessage = null;
    try {
      final row = await DatabaseHelper().getUserById(_currentUser!.uid);
      if (row == null || row['password'] != oldPassword) {
        _errorMessage = 'Password lama salah.';
        notifyListeners();
        return false;
      }
      await DatabaseHelper().updateUserPassword(_currentUser!.uid, newPassword);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void _setStatus(AuthStatus s) {
    _status = s;
    notifyListeners();
  }

  String _parseError(String e) {
    if (e.contains('Email atau password')) return 'Email atau password salah.';
    if (e.contains('sudah digunakan')) return 'Email sudah digunakan.';
    if (e.contains('tidak terdaftar')) return 'Email tidak terdaftar.';
    return e.replaceAll('Exception: ', '');
  }
}
