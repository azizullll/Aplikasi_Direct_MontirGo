import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/service_request_model.dart';
import '../services/mechanic_service.dart';

enum MechanicStatus { initial, loading, submitting, tracking, error }

class MechanicProvider extends ChangeNotifier {
  final MechanicService _service = MechanicService();

  MechanicStatus _status = MechanicStatus.initial;
  ServiceRequestModel? _activeRequest;
  String? _errorMessage;

  MechanicStatus get status => _status;
  ServiceRequestModel? get activeRequest => _activeRequest;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == MechanicStatus.loading;
  bool get isSubmitting => _status == MechanicStatus.submitting;

  Future<void> loadActiveRequest(String userId) async {
    _setStatus(MechanicStatus.loading);
    try {
      _activeRequest = await _service.getActiveRequest(userId);
      _setStatus(_activeRequest != null ? MechanicStatus.tracking : MechanicStatus.initial);
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(MechanicStatus.error);
    }
  }

  Future<bool> submitRequest({
    required String userId,
    required String customerName,
    required String customerPhone,
    required String vehicleType,
    required String vehicleBrand,
    required String plateNumber,
    required String complaint,
    required Position location,
    required String locationAddress,
    String? additionalNote,
  }) async {
    _setStatus(MechanicStatus.submitting);
    _errorMessage = null;
    try {
      final req = ServiceRequestModel(
        id: '', userId: userId, customerName: customerName,
        customerPhone: customerPhone, vehicleType: vehicleType,
        vehicleBrand: vehicleBrand, plateNumber: plateNumber,
        complaint: complaint, latitude: location.latitude,
        longitude: location.longitude, locationAddress: locationAddress,
        additionalNote: additionalNote, status: '',
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      );
      _activeRequest = await _service.submitRequest(req);
      _setStatus(MechanicStatus.tracking);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengirim permintaan: ${e.toString()}';
      _setStatus(MechanicStatus.error);
      return false;
    }
  }

  Future<void> cancelRequest() async {
    if (_activeRequest == null) return;
    try {
      await _service.cancelRequest(_activeRequest!.id);
      _activeRequest = null;
      _setStatus(MechanicStatus.initial);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Stream<ServiceRequestModel?> streamActiveRequest(String requestId) {
    return _service.streamRequest(requestId).map((req) {
      if (req != null) _activeRequest = req;
      notifyListeners();
      return req;
    });
  }

  void _setStatus(MechanicStatus s) {
    _status = s;
    notifyListeners();
  }
}
