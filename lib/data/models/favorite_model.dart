import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteModel {
  final String userId;
  final String vehicleId;
  final DateTime createdAt;

  FavoriteModel({
    required this.userId,
    required this.vehicleId,
    required this.createdAt,
  });

  String get docId => '${userId}_$vehicleId';

  factory FavoriteModel.fromMap(Map<String, dynamic> map) {
    return FavoriteModel(
      userId: map['userId'] ?? '',
      vehicleId: map['vehicleId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'vehicleId': vehicleId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
