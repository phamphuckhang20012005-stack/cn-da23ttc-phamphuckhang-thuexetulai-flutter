import 'package:cloud_firestore/cloud_firestore.dart';
import '../../loi/hang_so/hang_so_ung_dung.dart';

class DichVuThongBao {
  static final _db = FirebaseFirestore.instance;

  /// Gửi thông báo cho 1 người dùng cụ thể
  static Future<void> guiChoNguoiDung({
    required String userId,
    required String title,
    required String body,
    String type = LoaiThongBao.heThong,
  }) async {
    await _db.collection(HangSoUngDung.bangThongBao).add({
      'ma_nguoi_dung': userId,
      'tieu_de': title,
      'noi_dung': body,
      'loai_thong_bao': type,
      'da_doc': false,
      'ngay_tao': FieldValue.serverTimestamp(),
    });
  }

  /// Gửi thông báo cho tất cả Admin trong hệ thống
  static Future<void> thongBaoQuanTri({
    required String title,
    required String body,
    String type = LoaiThongBao.heThong,
  }) async {
    final admins = await _db
        .collection(HangSoUngDung.bangNguoiDung)
        .where('vai_tro', isEqualTo: VaiTroNguoiDung.quanTri)
        .get();

    if (admins.docs.isEmpty) return;
    final batch = _db.batch();
    for (final doc in admins.docs) {
      final ref = _db.collection(HangSoUngDung.bangThongBao).doc();
      batch.set(ref, {
        'ma_nguoi_dung': doc.id,
        'tieu_de': title,
        'noi_dung': body,
        'loai_thong_bao': type,
        'da_doc': false,
        'ngay_tao': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}
