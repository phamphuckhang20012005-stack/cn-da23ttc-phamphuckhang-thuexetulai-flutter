import 'package:cloud_firestore/cloud_firestore.dart';
import '../../loi/hang_so/hang_so_ung_dung.dart';

class ThongBaoModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  final bool daDoc;
  final DateTime createdAt;

  ThongBaoModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.daDoc = false,
    required this.createdAt,
  });

  factory ThongBaoModel.tuMap(Map<String, dynamic> map, String docId) {
    return ThongBaoModel(
      id: docId,
      userId: map['ma_nguoi_dung'] ?? '',
      title: map['tieu_de'] ?? '',
      body: map['noi_dung'] ?? '',
      type: map['loai_thong_bao'] ?? LoaiThongBao.heThong,
      daDoc: map['da_doc'] ?? false,
      createdAt: (map['ngay_tao'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> sangMap() {
    return {
      'ma_thong_bao': id,
      'ma_nguoi_dung': userId,
      'tieu_de': title,
      'noi_dung': body,
      'loai_thong_bao': type,
      'da_doc': daDoc,
      'ngay_tao': Timestamp.fromDate(createdAt),
    };
  }
}
