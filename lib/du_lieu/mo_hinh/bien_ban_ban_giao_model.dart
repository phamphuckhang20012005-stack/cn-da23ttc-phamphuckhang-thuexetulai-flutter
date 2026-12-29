import 'package:cloud_firestore/cloud_firestore.dart';
import '../../loi/hang_so/hang_so_ung_dung.dart';

class BienBanBanGiaoModel {
  final String id;
  final String maDon;
  final String type; // 'pickup' | 'return'
  final List<String> imageUrls;
  final int soKmOdo;
  final String mucNhienLieu;
  final String notes;
  final String createdBy;
  final DateTime createdAt;

  BienBanBanGiaoModel({
    required this.id,
    required this.maDon,
    required this.type,
    required this.imageUrls,
    required this.soKmOdo,
    required this.mucNhienLieu,
    this.notes = '',
    required this.createdBy,
    required this.createdAt,
  });

  factory BienBanBanGiaoModel.tuMap(Map<String, dynamic> map, String docId) {
    return BienBanBanGiaoModel(
      id: docId,
      maDon: map['ma_don'] ?? '',
      type: map['loai_bien_ban'] ?? LoaiBienBan.nhanXe,
      imageUrls: List<String>.from(map['danh_sach_anh'] ?? []),
      soKmOdo: (map['so_km_odo'] ?? 0).toInt(),
      mucNhienLieu: map['muc_nhien_lieu'] ?? '',
      notes: map['ghi_chu'] ?? '',
      createdBy: map['nguoi_lap'] ?? '',
      createdAt: (map['ngay_tao'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> sangMap() {
    return {
      'ma_bien_ban': id,
      'ma_don': maDon,
      'loai_bien_ban': type,
      'danh_sach_anh': imageUrls,
      'so_km_odo': soKmOdo,
      'muc_nhien_lieu': mucNhienLieu,
      'ghi_chu': notes,
      'nguoi_lap': createdBy,
      'ngay_tao': Timestamp.fromDate(createdAt),
    };
  }
}
