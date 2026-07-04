import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/vehicle_model.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/auth_service.dart';
import '../../../core/database/database_helper.dart';

class ProfileProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final _db = DatabaseHelper();

  UserModel? _user;
  List<VehicleModel> _vehicles = [];
  bool _isLoading = false;
  bool _isUpdating = false;
  String? _errorMessage;
  int _serviceCount = 0;
  double _avgRatingGiven = 0.0;

  UserModel? get user => _user;
  List<VehicleModel> get vehicles => _vehicles;
  bool get isLoading => _isLoading;
  bool get isUpdating => _isUpdating;
  String? get errorMessage => _errorMessage;
  int get serviceCount => _serviceCount;
  double get avgRatingGiven => _avgRatingGiven;

  Future<void> loadProfile(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await _authService.getCurrentUserData();
      await _loadVehicles(userId);
      
      final history = await _db.getServiceHistory(userId);
      _serviceCount = history.length;

      final reviews = await (await _db.database).query('reviews', where: 'userId = ?', whereArgs: [userId]);
      if (reviews.isNotEmpty) {
        final sum = reviews.fold<double>(0.0, (acc, r) => acc + (r['rating'] as num).toDouble());
        _avgRatingGiven = sum / reviews.length;
      } else {
        _avgRatingGiven = 0.0;
      }
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadVehicles(String userId) async {
    final rows = await _db.getVehiclesByUser(userId);
    _vehicles = rows.map((r) => VehicleModel.fromMap(r)).toList();
  }

  Future<bool> updateProfile({
    required String fullName,
    required String phone,
    String? address,
  }) async {
    if (_user == null) return false;
    _isUpdating = true;
    notifyListeners();
    try {
      final updated = _user!.copyWith(
        fullName: fullName,
        phone: phone,
        address: address,
      );
      await _authService.updateUserProfile(updated);
      _user = updated;
      _isUpdating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isUpdating = false;
      notifyListeners();
      return false;
    }
  }

  /// Simpan path foto lokal ke database (tanpa cloud upload)
  Future<String?> uploadProfilePhoto(XFile file) async {
    if (_user == null) return null;
    _isUpdating = true;
    notifyListeners();
    try {
      // Simpan path lokal sebagai photoUrl
      final updated = _user!.copyWith(photoUrl: file.path);
      await _authService.updateUserProfile(updated);
      _user = updated;
      _isUpdating = false;
      notifyListeners();
      return file.path;
    } catch (e) {
      _errorMessage = e.toString();
      _isUpdating = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> addVehicle(VehicleModel vehicle) async {
    try {
      final newV = VehicleModel(
        id: 'v-${DateTime.now().millisecondsSinceEpoch}',
        userId: vehicle.userId,
        type: vehicle.type,
        brand: vehicle.brand,
        model: vehicle.model,
        year: vehicle.year,
        plateNumber: vehicle.plateNumber,
        createdAt: DateTime.now(),
      );
      await _db.insertVehicle(newV.toMap());
      _vehicles.insert(0, newV);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> deleteVehicle(String vehicleId) async {
    await _db.deleteVehicle(vehicleId);
    _vehicles.removeWhere((v) => v.id == vehicleId);
    notifyListeners();
  }
}
