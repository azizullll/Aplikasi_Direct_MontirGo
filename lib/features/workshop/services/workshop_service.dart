import 'dart:math';
import '../models/workshop_model.dart';
import '../../../core/database/database_helper.dart';

class WorkshopService {
  final _db = DatabaseHelper();

  bool _checkIsOpen(String openTime, String closeTime) {
    if (openTime == closeTime) return true;
    try {
      final now = DateTime.now();
      final openParts = openTime.split(':');
      final closeParts = closeTime.split(':');
      if (openParts.length < 2 || closeParts.length < 2) return false;

      final openHour = int.parse(openParts[0]);
      final openMin = int.parse(openParts[1]);
      final closeHour = int.parse(closeParts[0]);
      final closeMin = int.parse(closeParts[1]);

      final currentMinutes = now.hour * 60 + now.minute;
      final openMinutes = openHour * 60 + openMin;
      final closeMinutes = closeHour * 60 + closeMin;

      if (closeMinutes < openMinutes) {
        // Overnight shift, e.g. open 21:00 to 05:00
        return currentMinutes >= openMinutes || currentMinutes <= closeMinutes;
      } else {
        return currentMinutes >= openMinutes && currentMinutes <= closeMinutes;
      }
    } catch (e) {
      return false;
    }
  }

  WorkshopModel _rowToModel(Map<String, dynamic> row) {
    final openTime = row['openTime'] as String;
    final closeTime = row['closeTime'] as String;
    final isOpenDynamic = _checkIsOpen(openTime, closeTime);

    return WorkshopModel(
      id: row['id'] as String,
      name: row['name'] as String,
      ownerName: row['ownerName'] as String,
      description: row['description'] as String,
      address: row['address'] as String,
      phone: row['phone'] as String,
      photoUrl: row['photoUrl'] as String?,
      latitude: (row['latitude'] as num).toDouble(),
      longitude: (row['longitude'] as num).toDouble(),
      rating: (row['rating'] as num).toDouble(),
      reviewCount: row['reviewCount'] as int,
      isOpen: isOpenDynamic,
      openTime: openTime,
      closeTime: closeTime,
      services: (row['services'] as String).split(','),
      imageUrls: [],
      createdAt: DateTime.tryParse(row['createdAt'] as String) ?? DateTime.now(),
    );
  }

  ReviewModel _reviewRowToModel(Map<String, dynamic> row) {
    return ReviewModel(
      id: row['id'] as String,
      userId: row['userId'] as String,
      userName: row['userName'] as String,
      userPhotoUrl: row['userPhotoUrl'] as String?,
      workshopId: row['workshopId'] as String,
      rating: (row['rating'] as num).toDouble(),
      comment: row['comment'] as String,
      createdAt: DateTime.tryParse(row['createdAt'] as String) ?? DateTime.now(),
    );
  }

  Future<List<WorkshopModel>> getWorkshops({
    double? userLat,
    double? userLng,
    String? category,
  }) async {
    List<Map<String, dynamic>> rows;
    if (category != null && category.isNotEmpty) {
      final db = await _db.database;
      
      String dbSearch = '';
      switch (category) {
        case 'ganti_oli':
          dbSearch = 'Oli';
          break;
        case 'tambal_ban_tubeless':
          dbSearch = 'Ban';
          break;
        case 'servis_injeksi':
          dbSearch = 'Injeksi';
          break;
        case 'tune_up_mesin':
          dbSearch = 'Tune Up';
          break;
        case 'ganti_aki':
          dbSearch = 'Aki';
          break;
        case 'overhaul_turun_mesin':
          dbSearch = 'Overhaul';
          break;
        case 'cuci_salju':
          dbSearch = 'Salju';
          break;
        default:
          dbSearch = category;
      }
      
      rows = await db.rawQuery(
        "SELECT * FROM workshops WHERE services LIKE ?",
        ['%$dbSearch%'],
      );
    } else {
      rows = await _db.getAllWorkshops();
    }

    var list = rows.map(_rowToModel).toList();

    if (userLat != null && userLng != null) {
      list = list.map((w) {
        final d = _calcDistance(userLat, userLng, w.latitude, w.longitude);
        return w.copyWith(distanceKm: d);
      }).toList();
      list.sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
    }

    return list;
  }

  Future<List<WorkshopModel>> getNearbyWorkshops({
    required double userLat,
    required double userLng,
    double radiusKm = 20,
  }) async {
    final all = await getWorkshops(userLat: userLat, userLng: userLng);
    return all.where((w) => (w.distanceKm ?? 999) <= radiusKm).toList();
  }

  Future<List<WorkshopModel>> getPopularWorkshops({int limit = 5}) async {
    final all = await getWorkshops();
    all.sort((a, b) => b.rating.compareTo(a.rating));
    return all.take(limit).toList();
  }

  Future<WorkshopModel?> getWorkshopById(String id) async {
    final row = await _db.getWorkshopById(id);
    if (row == null) return null;
    return _rowToModel(row);
  }

  Future<List<ReviewModel>> getReviews(String workshopId) async {
    final rows = await _db.getReviewsByWorkshop(workshopId);
    return rows.map(_reviewRowToModel).toList();
  }

  Future<void> submitReview(ReviewModel review) async {
    await _db.insertReview({
      'id': review.id.isEmpty
          ? 'r-${DateTime.now().millisecondsSinceEpoch}'
          : review.id,
      'userId': review.userId,
      'userName': review.userName,
      'userPhotoUrl': review.userPhotoUrl,
      'workshopId': review.workshopId,
      'rating': review.rating,
      'comment': review.comment,
      'createdAt': review.createdAt.toIso8601String(),
    });
  }

  Future<void> addWorkshop(WorkshopModel workshop) async {
    final Map<String, dynamic> row = {
      'id': workshop.id.isEmpty ? 'ws-${DateTime.now().millisecondsSinceEpoch}' : workshop.id,
      'name': workshop.name,
      'ownerName': workshop.ownerName,
      'description': workshop.description,
      'address': workshop.address,
      'phone': workshop.phone,
      'photoUrl': workshop.photoUrl,
      'latitude': workshop.latitude,
      'longitude': workshop.longitude,
      'rating': workshop.rating,
      'reviewCount': workshop.reviewCount,
      'isOpen': workshop.isOpen ? 1 : 0,
      'openTime': workshop.openTime,
      'closeTime': workshop.closeTime,
      'services': workshop.services.join(','),
      'createdAt': workshop.createdAt.toIso8601String(),
    };
    await _db.insertWorkshop(row);
  }

  Future<void> updateWorkshop(WorkshopModel workshop) async {
    final Map<String, dynamic> row = {
      'id': workshop.id,
      'name': workshop.name,
      'ownerName': workshop.ownerName,
      'description': workshop.description,
      'address': workshop.address,
      'phone': workshop.phone,
      'photoUrl': workshop.photoUrl,
      'latitude': workshop.latitude,
      'longitude': workshop.longitude,
      'rating': workshop.rating,
      'reviewCount': workshop.reviewCount,
      'isOpen': workshop.isOpen ? 1 : 0,
      'openTime': workshop.openTime,
      'closeTime': workshop.closeTime,
      'services': workshop.services.join(','),
      'createdAt': workshop.createdAt.toIso8601String(),
    };
    await _db.insertWorkshop(row);
  }

  Future<void> deleteWorkshop(String id) async {
    await _db.deleteWorkshop(id);
  }

  Future<List<WorkshopModel>> searchWorkshops(String query) async {
    final rows = await _db.searchWorkshops(query);
    return rows.map(_rowToModel).toList();
  }

  double _calcDistance(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _toRad(double deg) => deg * (pi / 180);
}
