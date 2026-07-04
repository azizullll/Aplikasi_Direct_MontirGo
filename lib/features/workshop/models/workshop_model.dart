class WorkshopModel {
  final String id;
  final String name;
  final String ownerName;
  final String description;
  final String address;
  final String phone;
  final String? photoUrl;
  final String? logoUrl;
  final double latitude;
  final double longitude;
  final double rating;
  final int reviewCount;
  final bool isOpen;
  final String openTime;
  final String closeTime;
  final List<String> services;
  final List<String> imageUrls;
  final double? distanceKm;
  final DateTime createdAt;

  const WorkshopModel({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.description,
    required this.address,
    required this.phone,
    this.photoUrl,
    this.logoUrl,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.reviewCount,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
    required this.services,
    required this.imageUrls,
    this.distanceKm,
    required this.createdAt,
  });

  WorkshopModel copyWith({double? distanceKm}) => WorkshopModel(
    id: id, name: name, ownerName: ownerName, description: description,
    address: address, phone: phone, photoUrl: photoUrl, logoUrl: logoUrl,
    latitude: latitude, longitude: longitude, rating: rating,
    reviewCount: reviewCount, isOpen: isOpen, openTime: openTime,
    closeTime: closeTime, services: services, imageUrls: imageUrls,
    distanceKm: distanceKm ?? this.distanceKm, createdAt: createdAt,
  );

  String get ratingDisplay => rating.toStringAsFixed(1);
  String get distanceDisplay {
    if (distanceKm == null) return '-';
    return distanceKm! < 1
        ? '${(distanceKm! * 1000).toStringAsFixed(0)} m'
        : '${distanceKm!.toStringAsFixed(1)} km';
  }
}

class ReviewModel {
  final String id;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final String workshopId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.workshopId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'userId': userId, 'userName': userName, 'userPhotoUrl': userPhotoUrl,
    'workshopId': workshopId, 'rating': rating, 'comment': comment,
    'createdAt': createdAt.toIso8601String(),
  };
}
