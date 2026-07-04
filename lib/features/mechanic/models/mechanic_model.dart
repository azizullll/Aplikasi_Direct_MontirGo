
class MechanicModel {
  final String id;
  final String name;
  final String workshopId;
  final String workshopName;
  final String? photoUrl;
  final String phone;
  final double rating;
  final bool isAvailable;
  final double? latitude;
  final double? longitude;
  final List<String> specializations;

  const MechanicModel({
    required this.id,
    required this.name,
    required this.workshopId,
    required this.workshopName,
    this.photoUrl,
    required this.phone,
    required this.rating,
    required this.isAvailable,
    this.latitude,
    this.longitude,
    required this.specializations,
  });

  factory MechanicModel.fromMap(Map<String, dynamic> map, String id) {
    return MechanicModel(
      id: id,
      name: map['name'] ?? '',
      workshopId: map['workshopId'] ?? '',
      workshopName: map['workshopName'] ?? '',
      photoUrl: map['photoUrl'],
      phone: map['phone'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      isAvailable: map['isAvailable'] ?? false,
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      specializations: List<String>.from(map['specializations'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name, 'workshopId': workshopId, 'workshopName': workshopName,
    'photoUrl': photoUrl, 'phone': phone, 'rating': rating,
    'isAvailable': isAvailable, 'latitude': latitude, 'longitude': longitude,
    'specializations': specializations,
  };
}
