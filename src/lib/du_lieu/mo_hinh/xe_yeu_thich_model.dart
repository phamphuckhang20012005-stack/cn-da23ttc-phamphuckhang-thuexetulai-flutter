import 'package:cloud_firestore/cloud_firestore.dart';

class XeYeuThichModel {
  final String userId;
  final String maXe;
  final DateTime createdAt;

  XeYeuThichModel({
    required this.userId,
    required this.maXe,
    required this.createdAt,
  });

  String get docId => '${userId}_$maXe';

  factory XeYeuThichModel.tuMap(Map<String, dynamic> map) {
    return XeYeuThichModel(
      userId: map['ma_nguoi_dung'] ?? '',
      maXe: map['ma_xe'] ?? '',
      createdAt: (map['ngay_tao'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> sangMap() {
    return {
      'ma_nguoi_dung': userId,
      'ma_xe': maXe,
      'ngay_tao': Timestamp.fromDate(createdAt),
    };
  }
}
