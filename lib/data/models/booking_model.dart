import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String vehicleId;
  final String vehicleName;
  final String vehicleImage;
  final String vehiclePlate;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final int pricePerDay;
  final int totalPrice;
  final int depositAmount;
  final String status;
  final String paymentMethod;
  final String pickupMethod;
  final String deliveryAddress;
  final String notes;
  final bool contractSigned;
  final String signatureName;
  final DateTime? contractSignedAt;
  final String rejectionReason;
  final bool depositSubmitted;
  final DateTime? depositSubmittedAt;
  final DateTime? depositConfirmedAt;
  final String depositRejectionReason;
  final bool hasReviewed;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.vehicleId,
    required this.vehicleName,
    required this.vehicleImage,
    this.vehiclePlate = '',
    required this.customerId,
    required this.customerName,
    this.customerPhone = '',
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    this.pricePerDay = 0,
    required this.totalPrice,
    required this.depositAmount,
    required this.status,
    this.paymentMethod = 'VietQR MBBank',
    this.pickupMethod = 'Tại bãi xe TP. Vĩnh Long',
    this.deliveryAddress = '',
    this.notes = '',
    this.contractSigned = false,
    this.signatureName = '',
    this.contractSignedAt,
    this.rejectionReason = '',
    this.depositSubmitted = false,
    this.depositSubmittedAt,
    this.depositConfirmedAt,
    this.depositRejectionReason = '',
    this.hasReviewed = false,
    required this.createdAt,
  });

  int get remainingAmount => totalPrice - depositAmount;

  factory BookingModel.fromMap(Map<String, dynamic> map, String id) {
    final days = (map['totalDays'] ?? 1) as int;
    final total = (map['totalPrice'] ?? 0) as int;
    return BookingModel(
      id: id,
      vehicleId: map['vehicleId'] ?? '',
      vehicleName: map['vehicleName'] ?? '',
      vehicleImage: map['vehicleImage'] ?? '',
      vehiclePlate: map['vehiclePlate'] ?? '',
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      startDate: (map['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (map['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      totalDays: days,
      pricePerDay: (map['pricePerDay'] ?? (days > 0 ? total ~/ days : total)) as int,
      totalPrice: total,
      depositAmount: (map['depositAmount'] ?? 0) as int,
      status: map['status'] ?? 'pending',
      paymentMethod: map['paymentMethod'] ?? 'VietQR MBBank',
      pickupMethod: map['pickupMethod'] ?? 'Tại bãi xe TP. Vĩnh Long',
      deliveryAddress: map['deliveryAddress'] ?? '',
      notes: map['notes'] ?? '',
      contractSigned: map['contractSigned'] ?? false,
      signatureName: map['signatureName'] ?? '',
      contractSignedAt: (map['contractSignedAt'] as Timestamp?)?.toDate(),
      rejectionReason: map['rejectionReason'] ?? '',
      depositSubmitted: map['depositSubmitted'] ?? false,
      depositSubmittedAt: (map['depositSubmittedAt'] as Timestamp?)?.toDate(),
      depositConfirmedAt: (map['depositConfirmedAt'] as Timestamp?)?.toDate(),
      depositRejectionReason: map['depositRejectionReason'] ?? '',
      hasReviewed: map['hasReviewed'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'vehicleName': vehicleName,
      'vehicleImage': vehicleImage,
      'vehiclePlate': vehiclePlate,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'totalDays': totalDays,
      'pricePerDay': pricePerDay,
      'totalPrice': totalPrice,
      'depositAmount': depositAmount,
      'status': status,
      'paymentMethod': paymentMethod,
      'pickupMethod': pickupMethod,
      'deliveryAddress': deliveryAddress,
      'notes': notes,
      'contractSigned': contractSigned,
      'signatureName': signatureName,
      if (contractSignedAt != null)
        'contractSignedAt': Timestamp.fromDate(contractSignedAt!),
      'rejectionReason': rejectionReason,
      'depositSubmitted': depositSubmitted,
      if (depositSubmittedAt != null)
        'depositSubmittedAt': Timestamp.fromDate(depositSubmittedAt!),
      if (depositConfirmedAt != null)
        'depositConfirmedAt': Timestamp.fromDate(depositConfirmedAt!),
      'depositRejectionReason': depositRejectionReason,
      'hasReviewed': hasReviewed,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
