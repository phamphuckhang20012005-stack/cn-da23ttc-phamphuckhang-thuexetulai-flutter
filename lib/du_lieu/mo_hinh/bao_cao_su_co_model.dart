import 'package:cloud_firestore/cloud_firestore.dart';
import '../../loi/hang_so/hang_so_ung_dung.dart';

class BaoCaoSuCoModel {
  final String id;
  final String maDon;
  final String tenXe;
  final String maKhachHang;
  final String tenKhachHang;
  final String loaiSuCo;
  final String description;
  final List<String> imageUrls;
  final double lat;
  final double lng;
  final String tenViTri;
  final String status; // 'pending' | 'resolved'
  final DateTime createdAt;

  BaoCaoSuCoModel({
    required this.id,
    required this.maDon,
    this.tenXe = '',
    required this.maKhachHang,
    this.tenKhachHang = '',
    required this.loaiSuCo,
    required this.description,
    required this.imageUrls,
    required this.lat,
    required this.lng,
    this.tenViTri = 'TP. Vĩnh Long',
    this.status = TrangThaiSuCo.choXuLy,
    required this.createdAt,
  });

  factory BaoCaoSuCoModel.tuMap(Map<String, dynamic> map, String docId) {
    return BaoCaoSuCoModel(
      id: docId,
      maDon: map['ma_don'] ?? '',
      tenXe: map['ten_xe'] ?? '',
      maKhachHang: map['ma_khach_hang'] ?? '',
      tenKhachHang: map['ten_khach_hang'] ?? '',
      loaiSuCo: map['loai_su_co'] ?? '',
      description: map['mo_ta'] ?? '',
      imageUrls: List<String>.from(map['danh_sach_anh'] ?? []),
      lat: (map['vi_do'] ?? 10.2537).toDouble(),
      lng: (map['kinh_do'] ?? 105.9722).toDouble(),
      tenViTri: map['ten_vi_tri'] ?? 'TP. Vĩnh Long',
      status: map['trang_thai'] ?? TrangThaiSuCo.choXuLy,
      createdAt: (map['ngay_tao'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> sangMap() {
    return {
      'ma_su_co': id,
      'ma_don': maDon,
      'ten_xe': tenXe,
      'ma_khach_hang': maKhachHang,
      'ten_khach_hang': tenKhachHang,
      'loai_su_co': loaiSuCo,
      'mo_ta': description,
      'danh_sach_anh': imageUrls,
      'vi_do': lat,
      'kinh_do': lng,
      'ten_vi_tri': tenViTri,
      'trang_thai': status,
      'ngay_tao': Timestamp.fromDate(createdAt),
    };
  }
}
