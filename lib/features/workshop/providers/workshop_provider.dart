import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/workshop_model.dart';
import '../services/workshop_service.dart';

enum WorkshopStatus { initial, loading, loaded, error }

class WorkshopProvider extends ChangeNotifier {
  final WorkshopService _service = WorkshopService();

  WorkshopStatus _status = WorkshopStatus.initial;
  List<WorkshopModel> _workshops = [];
  List<WorkshopModel> _nearbyWorkshops = [];
  List<WorkshopModel> _popularWorkshops = [];
  List<WorkshopModel> _searchResults = [];
  List<ReviewModel> _reviews = [];
  WorkshopModel? _selectedWorkshop;
  String? _errorMessage;
  Position? _userPosition;
  String? _selectedCategory;

  WorkshopStatus get status => _status;
  List<WorkshopModel> get workshops => _workshops;
  List<WorkshopModel> get nearbyWorkshops => _nearbyWorkshops;
  List<WorkshopModel> get popularWorkshops => _popularWorkshops;
  List<WorkshopModel> get searchResults => _searchResults;
  List<ReviewModel> get reviews => _reviews;
  WorkshopModel? get selectedWorkshop => _selectedWorkshop;
  String? get errorMessage => _errorMessage;
  Position? get userPosition => _userPosition;
  String? get selectedCategory => _selectedCategory;
  bool get isLoading => _status == WorkshopStatus.loading;

  Future<void> init() async {
    if (_status == WorkshopStatus.loaded) return;
    await _getUserLocation();
    await loadAll();
  }

  void _setDefaultLocation() {
    _userPosition = Position(
      latitude: -8.1724,
      longitude: 113.6983,
      timestamp: DateTime.now(),
      accuracy: 0.0,
      altitude: 0.0,
      altitudeAccuracy: 0.0,
      heading: 0.0,
      headingAccuracy: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
    );
  }

  Future<void> _getUserLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setDefaultLocation();
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever || permission == LocationPermission.denied) {
        _setDefaultLocation();
        return;
      }
      _userPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (_userPosition == null) {
        _setDefaultLocation();
      }
    } catch (_) {
      _setDefaultLocation();
    }
  }

  Future<void> loadAll() async {
    _setStatus(WorkshopStatus.loading);
    try {
      final results = await Future.wait([
        _service.getWorkshops(
          userLat: _userPosition?.latitude,
          userLng: _userPosition?.longitude,
        ),
        _service.getPopularWorkshops(),
      ]);
      _workshops = results[0] as List<WorkshopModel>;
      _nearbyWorkshops = _workshops.take(4).toList();
      _popularWorkshops = results[1] as List<WorkshopModel>;
      _setStatus(WorkshopStatus.loaded);
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(WorkshopStatus.error);
    }
  }

  void selectCategory(String? category) {
    _selectedCategory = category;
    if (category == null) {
      loadAll();
    } else {
      loadWorkshopsByCategory(category);
    }
  }

  Future<void> loadWorkshopsByCategory(String category) async {
    _setStatus(WorkshopStatus.loading);
    try {
      _workshops = await _service.getWorkshops(
        userLat: _userPosition?.latitude,
        userLng: _userPosition?.longitude,
        category: category,
      );
      _setStatus(WorkshopStatus.loaded);
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(WorkshopStatus.error);
    }
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    try {
      _searchResults = await _service.searchWorkshops(query);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> selectWorkshop(String id) async {
    try {
      _selectedWorkshop = await _service.getWorkshopById(id);
      _reviews = await _service.getReviews(id);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> addWorkshop(WorkshopModel workshop) async {
    _setStatus(WorkshopStatus.loading);
    try {
      await _service.addWorkshop(workshop);
      await loadAll(); // Refresh list after adding
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(WorkshopStatus.error);
    }
  }

  Future<void> updateWorkshop(WorkshopModel workshop) async {
    _setStatus(WorkshopStatus.loading);
    try {
      await _service.updateWorkshop(workshop);
      await loadAll(); // Refresh list after updating
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(WorkshopStatus.error);
    }
  }

  Future<void> deleteWorkshop(String id) async {
    _setStatus(WorkshopStatus.loading);
    try {
      await _service.deleteWorkshop(id);
      await loadAll(); // Refresh list after deleting
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(WorkshopStatus.error);
    }
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  void _setStatus(WorkshopStatus s) {
    _status = s;
    notifyListeners();
  }
}
