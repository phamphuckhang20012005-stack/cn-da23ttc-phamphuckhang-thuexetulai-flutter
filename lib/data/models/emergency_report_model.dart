import 'package:cloud_firestore/cloud_firestore.dart';

class EmergencyReportModel {
  final String id;
  final String bookingId;
  final String vehicleName;
  final String customerId;
  final String customerName;
  final String issueType;
  final String description;
  final List<String> imageUrls;
  final double lat;
  final double lng;
  final String locationLabel;
  final String status; // 'pending' | 'resolved'
  final DateTime createdAt;

  EmergencyReportModel({
    required this.id,
    required this.bookingId,
    this.vehicleName = '',
    required this.customerId,
    this.customerName = '',
    required this.issueType,
    required this.description,
    required this.imageUrls,
    required this.lat,
    required this.lng,
    this.locationLabel = 'TP. Vĩnh Long',
    this.status = 'pending',
    required this.createdAt,
  });

  factory EmergencyReportModel.fromMap(Map<String, dynamic> map, String docId) {
    return EmergencyReportModel(
      id: docId,
      bookingId: map['bookingId'] ?? '',
      vehicleName: map['vehicleName'] ?? '',
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      issueType: map['issueType'] ?? '',
      description: map['description'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      lat: (map['lat'] ?? 10.2537).toDouble(),
      lng: (map['lng'] ?? 105.9722).toDouble(),
      locationLabel: map['locationLabel'] ?? 'TP. Vĩnh Long',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookingId': bookingId,
      'vehicleName': vehicleName,
      'customerId': customerId,
      'customerName': customerName,
      'issueType': issueType,
      'description': description,
      'imageUrls': imageUrls,
      'lat': lat,
      'lng': lng,
      'locationLabel': locationLabel,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
