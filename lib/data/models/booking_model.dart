import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String vehicleId;
  final String vehicleName;
  final String vehicleImage;
  final String customerId;
  final String customerName;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final int totalPrice;
  final int depositAmount;
  final String status; // 'pending' | 'approved' | 'rejected' | 'paid' | 'active' | 'completed' | 'cancelled'
  final String paymentMethod;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.vehicleId,
    required this.vehicleName,
    required this.vehicleImage,
    required this.customerId,
    required this.customerName,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.totalPrice,
    required this.depositAmount,
    this.status = 'pending',
    this.paymentMethod = 'transfer',
    required this.createdAt,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map, String docId) {
    return BookingModel(
      id: docId,
      vehicleId: map['vehicleId'] ?? '',
      vehicleName: map['vehicleName'] ?? '',
      vehicleImage: map['vehicleImage'] ?? '',
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      startDate: (map['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (map['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      totalDays: (map['totalDays'] ?? 1).toInt(),
      totalPrice: (map['totalPrice'] ?? 0).toInt(),
      depositAmount: (map['depositAmount'] ?? 0).toInt(),
      status: map['status'] ?? 'pending',
      paymentMethod: map['paymentMethod'] ?? 'transfer',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'vehicleName': vehicleName,
      'vehicleImage': vehicleImage,
      'customerId': customerId,
      'customerName': customerName,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'totalDays': totalDays,
      'totalPrice': totalPrice,
      'depositAmount': depositAmount,
      'status': status,
      'paymentMethod': paymentMethod,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
