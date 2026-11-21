import 'package:cloud_firestore/cloud_firestore.dart';

class HandoverRecordModel {
  final String id;
  final String bookingId;
  final String type; // 'pickup' | 'return'
  final List<String> imageUrls;
  final int odometerKm;
  final String fuelLevel;
  final String notes;
  final String createdBy;
  final DateTime createdAt;

  HandoverRecordModel({
    required this.id,
    required this.bookingId,
    required this.type,
    required this.imageUrls,
    required this.odometerKm,
    required this.fuelLevel,
    this.notes = '',
    required this.createdBy,
    required this.createdAt,
  });

  factory HandoverRecordModel.fromMap(Map<String, dynamic> map, String docId) {
    return HandoverRecordModel(
      id: docId,
      bookingId: map['bookingId'] ?? '',
      type: map['type'] ?? 'pickup',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      odometerKm: (map['odometerKm'] ?? 0).toInt(),
      fuelLevel: map['fuelLevel'] ?? '',
      notes: map['notes'] ?? '',
      createdBy: map['createdBy'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookingId': bookingId,
      'type': type,
      'imageUrls': imageUrls,
      'odometerKm': odometerKm,
      'fuelLevel': fuelLevel,
      'notes': notes,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
