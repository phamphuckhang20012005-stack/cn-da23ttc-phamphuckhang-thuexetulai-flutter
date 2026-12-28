import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String avatarUrl;
  final String role; // 'customer' | 'admin'
  final String cccdNumber;
  final String gplxNumber; // Số GPLX tách riêng
  final String gplxClass; // Hạng bằng tách riêng (B1, B2, C, D...)
  final String cccdFrontUrl;
  final String cccdBackUrl;
  final String gplxFrontUrl;
  final String gplxBackUrl;
  final bool cccdUploaded;
  final bool gplxUploaded;
  final String kycStatus; // 'unverified' | 'pending' | 'approved' | 'rejected'
  final String kycNote;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    this.avatarUrl = '',
    this.role = 'customer',
    this.cccdNumber = '',
    this.gplxNumber = '',
    this.gplxClass = 'B2',
    this.cccdFrontUrl = '',
    this.cccdBackUrl = '',
    this.gplxFrontUrl = '',
    this.gplxBackUrl = '',
    bool? cccdUploaded,
    bool? gplxUploaded,
    this.kycStatus = 'unverified',
    this.kycNote = '',
    required this.createdAt,
  })  : cccdUploaded =
            cccdUploaded ?? (cccdFrontUrl.isNotEmpty && cccdBackUrl.isNotEmpty),
        gplxUploaded =
            gplxUploaded ?? (gplxFrontUrl.isNotEmpty && gplxBackUrl.isNotEmpty);

  bool get isAdmin => role == 'admin';
  bool get isKycApproved => kycStatus == 'approved';

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    final cFront = map['cccdFrontUrl'] ?? '';
    final cBack = map['cccdBackUrl'] ?? '';
    final gFront = map['gplxFrontUrl'] ?? '';
    final gBack = map['gplxBackUrl'] ?? '';
    return UserModel(
      uid: id,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      avatarUrl: map['avatarUrl'] ?? '',
      role: map['role'] ?? 'customer',
      cccdNumber: map['cccdNumber'] ?? '',
      gplxNumber: map['gplxNumber'] ?? '',
      gplxClass: map['gplxClass'] ?? 'B2',
      cccdFrontUrl: cFront,
      cccdBackUrl: cBack,
      gplxFrontUrl: gFront,
      gplxBackUrl: gBack,
      cccdUploaded: map['cccdUploaded'] ?? (cFront.isNotEmpty && cBack.isNotEmpty),
      gplxUploaded: map['gplxUploaded'] ?? (gFront.isNotEmpty && gBack.isNotEmpty),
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
      'cccdNumber': cccdNumber,
      'gplxNumber': gplxNumber,
      'gplxClass': gplxClass,
      'cccdFrontUrl': cccdFrontUrl,
      'cccdBackUrl': cccdBackUrl,
      'gplxFrontUrl': gplxFrontUrl,
      'gplxBackUrl': gplxBackUrl,
      'cccdUploaded': cccdUploaded,
      'gplxUploaded': gplxUploaded,
      'kycStatus': kycStatus,
      'kycNote': kycNote,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
