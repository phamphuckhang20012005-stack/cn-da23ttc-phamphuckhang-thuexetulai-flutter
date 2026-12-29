import 'package:cloud_firestore/cloud_firestore.dart';

class DanhGiaModel {
  final String id;
  final String maDon;
  final String maXe;
  final String maKhachHang;
  final String tenKhachHang;
  final int rating; // 1 - 5
  final String comment;
  final DateTime createdAt;

  DanhGiaModel({
    required this.id,
    required this.maDon,
    required this.maXe,
    required this.maKhachHang,
    required this.tenKhachHang,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory DanhGiaModel.tuMap(Map<String, dynamic> map, String docId) {
    return DanhGiaModel(
      id: docId,
      maDon: map['ma_don'] ?? '',
      maXe: map['ma_xe'] ?? '',
      maKhachHang: map['ma_khach_hang'] ?? '',
      tenKhachHang: map['ten_khach_hang'] ?? '',
      rating: (map['so_sao'] ?? 5).toInt(),
      comment: map['nhan_xet'] ?? '',
      createdAt: (map['ngay_tao'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> sangMap() {
    return {
      'ma_danh_gia': id,
      'ma_don': maDon,
      'ma_xe': maXe,
      'ma_khach_hang': maKhachHang,
      'ten_khach_hang': tenKhachHang,
      'so_sao': rating,
      'nhan_xet': comment,
      'ngay_tao': Timestamp.fromDate(createdAt),
    };
  }
}
