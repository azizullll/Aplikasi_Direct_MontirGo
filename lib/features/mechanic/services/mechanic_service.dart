import 'dart:async';
import '../models/service_request_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/database/database_helper.dart';

class MechanicService {
  final _db = DatabaseHelper();

  // In-memory stream controllers for real-time status updates
  static final Map<String, StreamController<ServiceRequestModel?>> _streams = {};

  Future<ServiceRequestModel> submitRequest(ServiceRequestModel req) async {
    final newReq = ServiceRequestModel(
      id: 'req-${DateTime.now().millisecondsSinceEpoch}',
      userId: req.userId,
      customerName: req.customerName,
      customerPhone: req.customerPhone,
      vehicleType: req.vehicleType,
      vehicleBrand: req.vehicleBrand,
      plateNumber: req.plateNumber,
      complaint: req.complaint,
      latitude: req.latitude,
      longitude: req.longitude,
      locationAddress: req.locationAddress,
      additionalNote: req.additionalNote,
      status: AppConstants.statusWaiting,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _db.insertServiceRequest(newReq.toMap());
    _simulateStatusProgress(newReq.id);
    return newReq;
  }

  void _simulateStatusProgress(String id) async {
    final statuses = [
      (AppConstants.statusAccepted, 'Pak Budi - 082211223344', 'Bengkel Auto Prima', '15 menit', 3),
      (AppConstants.statusOnWay, null, null, '10 menit', 5),
      (AppConstants.statusArrived, null, null, 'Tiba!', 3),
    ];

    for (final (status, mechanic, workshop, eta, delaySeconds) in statuses) {
      await Future.delayed(Duration(seconds: delaySeconds));

      // Update di DB
      final updatedMap = {
        'id': id,
        'status': status,
        if (mechanic != null) 'mechanicName': mechanic,
        if (workshop != null) 'workshopName': workshop,
        'estimatedArrival': eta,
        'updatedAt': DateTime.now().toIso8601String(),
      };
      await _db.updateServiceRequest(updatedMap);

      // Notif stream
      final reqRow = await _getRequestById(id);
      if (reqRow != null) {
        _streams[id]?.add(ServiceRequestModel.fromMap(reqRow));
      }
    }
  }

  Future<Map<String, dynamic>?> _getRequestById(String id) async {
    final db = await _db.database;
    final res = await db.query(
      'service_requests',
      where: 'id = ?',
      whereArgs: [id],
    );
    return res.isNotEmpty ? res.first : null;
  }

  Future<ServiceRequestModel?> getActiveRequest(String userId) async {
    final row = await _db.getActiveRequest(userId);
    if (row == null) return null;
    return ServiceRequestModel.fromMap(row);
  }

  Stream<ServiceRequestModel?> streamRequest(String requestId) {
    _streams[requestId] ??=
        StreamController<ServiceRequestModel?>.broadcast();
    return _streams[requestId]!.stream;
  }

  Future<void> cancelRequest(String requestId) async {
    await _db.updateServiceRequest({
      'id': requestId,
      'status': AppConstants.statusCancelled,
      'updatedAt': DateTime.now().toIso8601String(),
    });
    final row = await _getRequestById(requestId);
    if (row != null) {
      _streams[requestId]?.add(ServiceRequestModel.fromMap(row));
    }
  }

  Future<List<ServiceRequestModel>> getHistory(String userId) async {
    final rows = await _db.getServiceHistory(userId);
    return rows.map((r) => ServiceRequestModel.fromMap(r)).toList();
  }
}
