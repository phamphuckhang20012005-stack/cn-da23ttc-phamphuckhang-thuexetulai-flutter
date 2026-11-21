import 'package:cloud_firestore/cloud_firestore.dart';

class EmergencyReportModel {
  final String id;
  final String bookingId;
  final String customerId;
  final String issueType;
  final String description;
  final List<String> imageUrls;
  final double lat;
  final double lng;
  final String status; // 'pending' | 'resolved'
  final DateTime createdAt;

  EmergencyReportModel({
    required this.id,
    required this.bookingId,
    required this.customerId,
    required this.issueType,
    required this.description,
    required this.imageUrls,
    required this.lat,
    required this.lng,
    this.status = 'pending',
    required this.createdAt,
  });

  factory EmergencyReportModel.fromMap(Map<String, dynamic> map, String docId) {
    return EmergencyReportModel(
      id: docId,
      bookingId: map['bookingId'] ?? '',
      customerId: map['customerId'] ?? '',
      issueType: map['issueType'] ?? '',
      description: map['description'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      lat: (map['lat'] ?? 0.0).toDouble(),
      lng: (map['lng'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookingId': bookingId,
      'customerId': customerId,
      'issueType': issueType,
      'description': description,
      'imageUrls': imageUrls,
      'lat': lat,
      'lng': lng,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
