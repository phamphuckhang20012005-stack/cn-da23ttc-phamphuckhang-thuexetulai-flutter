import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String avatarUrl;
  final String role; // 'customer' | 'admin'
  final String cccdFrontUrl;
  final String cccdBackUrl;
  final String gplxFrontUrl;
  final String gplxBackUrl;
  final String kycStatus; // 'unverified' | 'pending' | 'approved' | 'rejected'
  final String kycNote;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.avatarUrl = '',
    this.role = 'customer',
    this.cccdFrontUrl = '',
    this.cccdBackUrl = '',
    this.gplxFrontUrl = '',
    this.gplxBackUrl = '',
    this.kycStatus = 'unverified',
    this.kycNote = '',
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String docId) {
    return UserModel(
      uid: docId,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      avatarUrl: map['avatarUrl'] ?? '',
      role: map['role'] ?? 'customer',
      cccdFrontUrl: map['cccdFrontUrl'] ?? '',
      cccdBackUrl: map['cccdBackUrl'] ?? '',
      gplxFrontUrl: map['gplxFrontUrl'] ?? '',
      gplxBackUrl: map['gplxBackUrl'] ?? '',
      kycStatus: map['kycStatus'] ?? 'unverified',
      kycNote: map['kycNote'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'role': role,
      'cccdFrontUrl': cccdFrontUrl,
      'cccdBackUrl': cccdBackUrl,
      'gplxFrontUrl': gplxFrontUrl,
      'gplxBackUrl': gplxBackUrl,
      'kycStatus': kycStatus,
      'kycNote': kycNote,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
