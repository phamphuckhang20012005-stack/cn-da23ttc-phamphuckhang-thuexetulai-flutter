import 'package:cloud_firestore/cloud_firestore.dart';
import '../../loi/hang_so/hang_so_ung_dung.dart';

class TinNhanModel {
  final String id;
  final String maPhongChat; // Dùng customerId làm roomId chat với Admin
  final String maNguoiGui;
  final String tenNguoiGui;
  final String vaiTroGui; // 'customer' | 'admin'
  final String content;
  final String maDon;
  final String nhanDon;
  final DateTime createdAt;

  TinNhanModel({
    required this.id,
    required this.maPhongChat,
    required this.maNguoiGui,
    this.tenNguoiGui = '',
    required this.vaiTroGui,
    required this.content,
    this.maDon = '',
    this.nhanDon = '',
    required this.createdAt,
  });

  factory TinNhanModel.tuMap(Map<String, dynamic> map, String docId) {
    return TinNhanModel(
      id: docId,
      maPhongChat: map['ma_phong_chat'] ?? '',
      maNguoiGui: map['ma_nguoi_gui'] ?? '',
      tenNguoiGui: map['ten_nguoi_gui'] ?? '',
      vaiTroGui: map['vai_tro_gui'] ?? VaiTroNguoiDung.khachHang,
      content: map['noi_dung'] ?? '',
      maDon: map['ma_don'] ?? '',
      nhanDon: map['nhan_don'] ?? '',
      createdAt: (map['ngay_tao'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> sangMap() {
    return {
      'ma_tin_nhan': id,
      'ma_phong_chat': maPhongChat,
      'ma_nguoi_gui': maNguoiGui,
      'ten_nguoi_gui': tenNguoiGui,
      'vai_tro_gui': vaiTroGui,
      'noi_dung': content,
      'ma_don': maDon,
      'nhan_don': nhanDon,
      'ngay_tao': Timestamp.fromDate(createdAt),
    };
  }
}
