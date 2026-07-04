class VehicleModel {
  final String id;
  final String userId;
  final String type;
  final String brand;
  final String model;
  final String year;
  final String plateNumber;
  final String? photoUrl;
  final DateTime createdAt;

  const VehicleModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.brand,
    required this.model,
    required this.year,
    required this.plateNumber,
    this.photoUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'userId': userId, 'type': type, 'brand': brand,
    'model': model, 'year': year, 'plateNumber': plateNumber,
    'photoUrl': photoUrl, 'createdAt': createdAt.toIso8601String(),
  };

  factory VehicleModel.fromMap(Map<String, dynamic> map) => VehicleModel(
    id: map['id'] ?? '', userId: map['userId'] ?? '', type: map['type'] ?? '',
    brand: map['brand'] ?? '', model: map['model'] ?? '', year: map['year'] ?? '',
    plateNumber: map['plateNumber'] ?? '', photoUrl: map['photoUrl'],
    createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
  );

  String get displayName => '$brand $model ($year)';
  String get typeEmoji => type == 'Motor' ? '🏍️' : '🚗';
}
