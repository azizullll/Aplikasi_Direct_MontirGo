import '../../../core/constants/app_constants.dart';

class ServiceRequestModel {
  final String id;
  final String userId;
  final String customerName;
  final String customerPhone;
  final String vehicleType;
  final String vehicleBrand;
  final String plateNumber;
  final String complaint;
  final double latitude;
  final double longitude;
  final String locationAddress;
  final String? additionalNote;
  final String status;
  final String? mechanicId;
  final String? mechanicName;
  final String? workshopId;
  final String? workshopName;
  final String? estimatedArrival;
  final double? totalCost;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ServiceRequestModel({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerPhone,
    required this.vehicleType,
    required this.vehicleBrand,
    required this.plateNumber,
    required this.complaint,
    required this.latitude,
    required this.longitude,
    required this.locationAddress,
    this.additionalNote,
    required this.status,
    this.mechanicId,
    this.mechanicName,
    this.workshopId,
    this.workshopName,
    this.estimatedArrival,
    this.totalCost,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceRequestModel.fromMap(Map<String, dynamic> map) {
    return ServiceRequestModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      customerName: map['customerName'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      vehicleType: map['vehicleType'] ?? '',
      vehicleBrand: map['vehicleBrand'] ?? '',
      plateNumber: map['plateNumber'] ?? '',
      complaint: map['complaint'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      locationAddress: map['locationAddress'] ?? '',
      additionalNote: map['additionalNote'],
      status: map['status'] ?? AppConstants.statusWaiting,
      mechanicId: map['mechanicId'],
      mechanicName: map['mechanicName'],
      workshopId: map['workshopId'],
      workshopName: map['workshopName'],
      estimatedArrival: map['estimatedArrival'],
      totalCost: map['totalCost']?.toDouble(),
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id, 'userId': userId, 'customerName': customerName,
    'customerPhone': customerPhone, 'vehicleType': vehicleType,
    'vehicleBrand': vehicleBrand, 'plateNumber': plateNumber,
    'complaint': complaint, 'latitude': latitude, 'longitude': longitude,
    'locationAddress': locationAddress, 'additionalNote': additionalNote,
    'status': status, 'mechanicId': mechanicId, 'mechanicName': mechanicName,
    'workshopId': workshopId, 'workshopName': workshopName,
    'estimatedArrival': estimatedArrival, 'totalCost': totalCost,
    'createdAt': createdAt.toIso8601String(), 'updatedAt': updatedAt.toIso8601String(),
  };

  ServiceRequestModel copyWith({String? status, String? mechanicName, String? workshopName, String? estimatedArrival}) {
    return ServiceRequestModel(
      id: id, userId: userId, customerName: customerName, customerPhone: customerPhone,
      vehicleType: vehicleType, vehicleBrand: vehicleBrand, plateNumber: plateNumber,
      complaint: complaint, latitude: latitude, longitude: longitude,
      locationAddress: locationAddress, additionalNote: additionalNote,
      status: status ?? this.status, mechanicId: mechanicId,
      mechanicName: mechanicName ?? this.mechanicName,
      workshopId: workshopId, workshopName: workshopName ?? this.workshopName,
      estimatedArrival: estimatedArrival ?? this.estimatedArrival,
      totalCost: totalCost, createdAt: createdAt, updatedAt: DateTime.now(),
    );
  }

  bool get isDone => status == AppConstants.statusDone;
  bool get isCancelled => status == AppConstants.statusCancelled;
  bool get isActive => !isDone && !isCancelled;

  int get statusIndex {
    const order = [
      AppConstants.statusWaiting,
      AppConstants.statusAccepted,
      AppConstants.statusOnWay,
      AppConstants.statusArrived,
      AppConstants.statusDone,
    ];
    final idx = order.indexOf(status);
    return idx == -1 ? 0 : idx;
  }
}
