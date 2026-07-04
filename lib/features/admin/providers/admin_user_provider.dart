import 'package:flutter/material.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/auth_service.dart';
import '../../../core/database/database_helper.dart';

enum AdminUserStatus { initial, loading, loaded, error }

class AdminUserProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final DatabaseHelper _db = DatabaseHelper();

  AdminUserStatus _status = AdminUserStatus.initial;
  List<UserModel> _allUsers = [];
  List<UserModel> _filteredUsers = [];
  String? _errorMessage;

  AdminUserStatus get status => _status;
  List<UserModel> get users => _filteredUsers;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == AdminUserStatus.loading;

  Future<void> loadAllUsers() async {
    _setStatus(AdminUserStatus.loading);
    try {
      _allUsers = await _authService.getAllUsers();
      _filteredUsers = List.from(_allUsers);
      _setStatus(AdminUserStatus.loaded);
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(AdminUserStatus.error);
    }
  }

  void searchUsers(String query) {
    if (query.isEmpty) {
      _filteredUsers = List.from(_allUsers);
    } else {
      final q = query.toLowerCase();
      _filteredUsers = _allUsers.where((u) {
        return u.fullName.toLowerCase().contains(q) || u.email.toLowerCase().contains(q);
      }).toList();
    }
    notifyListeners();
  }

  Future<bool> addUser(UserModel user, String password) async {
    _setStatus(AdminUserStatus.loading);
    try {
      final exists = await _db.getUserByEmail(user.email);
      if (exists != null) {
        _errorMessage = 'Email sudah digunakan oleh akun lain.';
        _setStatus(AdminUserStatus.loaded);
        return false;
      }
      final row = {
        'uid': user.uid,
        'fullName': user.fullName,
        'email': user.email,
        'password': password,
        'phone': user.phone,
        'address': user.address,
        'photoUrl': user.photoUrl,
        'role': user.role,
        'createdAt': user.createdAt.toIso8601String(),
        'updatedAt': user.updatedAt.toIso8601String(),
      };
      await _db.insertUser(row);
      await loadAllUsers();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(AdminUserStatus.error);
      return false;
    }
  }

  Future<bool> updateUser(UserModel user, {String? password}) async {
    _setStatus(AdminUserStatus.loading);
    try {
      final row = {
        'uid': user.uid,
        'fullName': user.fullName,
        'email': user.email,
        'phone': user.phone,
        'address': user.address,
        'photoUrl': user.photoUrl,
        'role': user.role,
        'updatedAt': user.updatedAt.toIso8601String(),
      };
      if (password != null && password.isNotEmpty) {
        row['password'] = password;
      }
      await _db.updateUser(row);
      await loadAllUsers();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(AdminUserStatus.error);
      return false;
    }
  }

  Future<bool> deleteUser(String uid) async {
    try {
      await _authService.deleteUser(uid);
      _allUsers.removeWhere((u) => u.uid == uid);
      _filteredUsers.removeWhere((u) => u.uid == uid);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void _setStatus(AdminUserStatus s) {
    _status = s;
    notifyListeners();
  }
}
