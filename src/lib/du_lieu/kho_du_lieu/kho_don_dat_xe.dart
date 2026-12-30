import 'package:cloud_firestore/cloud_firestore.dart';
import '../../loi/hang_so/hang_so_ung_dung.dart';
import '../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../mo_hinh/don_dat_xe_model.dart';
import '../dich_vu/dich_vu_thong_bao.dart';

class KhoDonDatXe {
  final _db = FirebaseFirestore.instance;

  /// Lấy danh sách khoảng lịch đã khóa (`approved`, `paid`, `active`) của 1 xe
  Future<List<DonDatXeModel>> layLichDaKhoaCuaXe(String maXe) async {
    final snap = await _db
        .collection(HangSoUngDung.bangDonDatXe)
        .where('ma_xe', isEqualTo: maXe)
        .where('trang_thai', whereIn: [
          TrangThaiDon.daDuyet,
          TrangThaiDon.daCoc,
          TrangThaiDon.dangThue,
        ])
        .get();

    final list = snap.docs
        .map((d) => DonDatXeModel.tuMap(d.data(), d.id))
        .toList();
    list.sort((a, b) => a.ngayNhanXe.compareTo(b.ngayNhanXe));
    return list;
  }

  Stream<List<DonDatXeModel>> theoDoiLichDaKhoaCuaXe(String maXe) {
    return _db
        .collection(HangSoUngDung.bangDonDatXe)
        .where('ma_xe', isEqualTo: maXe)
        .where('trang_thai', whereIn: [
          TrangThaiDon.daDuyet,
          TrangThaiDon.daCoc,
          TrangThaiDon.dangThue,
        ])
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((d) => DonDatXeModel.tuMap(d.data(), d.id))
              .toList();
          list.sort((a, b) => a.ngayNhanXe.compareTo(b.ngayNhanXe));
          return list;
        });
  }

  Future<bool> kiemTraTrungLich({
    required String maXe,
    required DateTime ngayNhanXe,
    required DateTime ngayTraXe,
  }) async {
    final locked = await layLichDaKhoaCuaXe(maXe);
    for (final existing in locked) {
      if (TienIchUngDung.kiemTraTrungKhoangNgay(
        ngayNhanXe,
        ngayTraXe,
        existing.ngayNhanXe,
        existing.ngayTraXe,
      )) {
        return true;
      }
    }
    return false;
  }

  Future<String> taoDonDatXe(DonDatXeModel booking) async {
    final conflict = await kiemTraTrungLich(
      maXe: booking.maXe,
      ngayNhanXe: booking.ngayNhanXe,
      ngayTraXe: booking.ngayTraXe,
    );
    if (conflict) {
      throw Exception('Xe đã có người đặt trong khoảng thời gian này.');
    }
    final docRef = await _db.collection(HangSoUngDung.bangDonDatXe).add(booking.sangMap());
    await DichVuThongBao.thongBaoQuanTri(
      title: 'Yêu cầu đặt xe mới ${TienIchUngDung.maDonRutGon(docRef.id)}',
      body:
          '${booking.tenKhachHang} đặt ${booking.tenXe} (${TienIchUngDung.dinhDangNgay(booking.ngayNhanXe)} → ${TienIchUngDung.dinhDangNgay(booking.ngayTraXe)}).',
      type: LoaiThongBao.donThue,
    );
    return docRef.id;
  }

  Future<void> huyDonDatXe(DonDatXeModel booking) async {
    await _db.collection(HangSoUngDung.bangDonDatXe).doc(booking.id).update({
      'trang_thai': TrangThaiDon.daHuy,
    });
    await DichVuThongBao.thongBaoQuanTri(
      title: 'Khách hủy đơn ${TienIchUngDung.maDonRutGon(booking.id)}',
      body: '${booking.tenKhachHang} đã hủy yêu cầu thuê ${booking.tenXe}.',
      type: LoaiThongBao.donThue,
    );
  }

  Future<void> xoaDonDatXe(String maDon) async {
    await _db.collection(HangSoUngDung.bangDonDatXe).doc(maDon).delete();
  }

  Future<void> xoaLichSuDon(List<DonDatXeModel> removable) async {
    if (removable.isEmpty) return;
    final batch = _db.batch();
    for (final b in removable) {
      batch.delete(_db.collection(HangSoUngDung.bangDonDatXe).doc(b.id));
    }
    await batch.commit();
  }

  Future<void> kyHopDong({
    required String maDon,
    required String tenChuKy,
  }) async {
    await _db.collection(HangSoUngDung.bangDonDatXe).doc(maDon).update({
      'da_ky_hop_dong': true,
      'ten_chu_ky': tenChuKy.trim(),
      'ngay_ky_hop_dong': FieldValue.serverTimestamp(),
    });
  }

  Future<void> guiThongBaoChuyenCoc(DonDatXeModel booking) async {
    await _db.collection(HangSoUngDung.bangDonDatXe).doc(booking.id).update({
      'phuong_thuc_thanh_toan': HangSoUngDung.paymentMethods.first,
      'da_gui_coc': true,
      'ngay_gui_coc': FieldValue.serverTimestamp(),
      'ly_do_tu_choi_coc': '',
    });

    final code = TienIchUngDung.maDonRutGon(booking.id);
    await DichVuThongBao.thongBaoQuanTri(
      title: 'Khách báo đã cọc $code',
      body:
          '${booking.tenKhachHang} báo đã chuyển khoản ${TienIchUngDung.dinhDangTienVnd(booking.tienCoc)} qua VietQR MBBank cho ${booking.tenXe} (ND: COC $code). Vui lòng kiểm tra và xác nhận cọc.',
      type: LoaiThongBao.thanhToan,
    );
  }

  Future<void> adminXacNhanCoc(DonDatXeModel booking) async {
    await _db.collection(HangSoUngDung.bangDonDatXe).doc(booking.id).update({
      'trang_thai': TrangThaiDon.daCoc,
      'phuong_thuc_thanh_toan': HangSoUngDung.paymentMethods.first,
      'da_gui_coc': true,
      'ngay_xac_nhan_coc': FieldValue.serverTimestamp(),
      'ly_do_tu_choi_coc': '',
    });

    await DichVuThongBao.guiChoNguoiDung(
      userId: booking.maKhachHang,
      title: 'Admin đã xác nhận tiền cọc ${TienIchUngDung.maDonRutGon(booking.id)}',
      body:
          'Khoản cọc ${TienIchUngDung.dinhDangTienVnd(booking.tienCoc)} cho ${booking.tenXe} đã được xác nhận. Bạn có thể lập biên bản nhận xe ngay bây giờ.',
      type: LoaiThongBao.thanhToan,
    );
  }

  Future<void> adminTuChoiCoc(DonDatXeModel booking, String reason) async {
    final cleanReason = reason.trim().isEmpty
        ? 'Chưa nhận được tiền chuyển khoản cọc. Vui lòng kiểm tra lại và chuyển khoản đúng nội dung.'
        : reason.trim();

    await _db.collection(HangSoUngDung.bangDonDatXe).doc(booking.id).update({
      'da_gui_coc': false,
      'ly_do_tu_choi_coc': cleanReason,
    });

    await DichVuThongBao.guiChoNguoiDung(
      userId: booking.maKhachHang,
      title: 'Chưa xác nhận được tiền cọc ${TienIchUngDung.maDonRutGon(booking.id)}',
      body:
          'Admin chưa xác nhận khoản cọc cho ${booking.tenXe}. Lý do: $cleanReason',
      type: LoaiThongBao.thanhToan,
    );
  }

  Future<void> guiDanhGia({
    required DonDatXeModel booking,
    required int rating,
    required String comment,
  }) async {
    await _db.collection(HangSoUngDung.bangDanhGia).add({
      'ma_don': booking.id,
      'ma_xe': booking.maXe,
      'ma_khach_hang': booking.maKhachHang,
      'ten_khach_hang': booking.tenKhachHang,
      'so_sao': rating,
      'nhan_xet': comment.trim(),
      'ngay_tao': FieldValue.serverTimestamp(),
    });

    await _db.collection(HangSoUngDung.bangDonDatXe).doc(booking.id).update({
      'da_danh_gia': true,
    });

    // Cập nhật điểm đánh giá trung bình cho xe
    final reviewsSnap = await _db
        .collection(HangSoUngDung.bangDanhGia)
        .where('ma_xe', isEqualTo: booking.maXe)
        .get();
    if (reviewsSnap.docs.isNotEmpty) {
      final totalStars = reviewsSnap.docs.fold<num>(
        0,
        (acc, d) => acc + ((d.data()['so_sao'] ?? 5) as num),
      );
      final avg = double.parse(
        (totalStars / reviewsSnap.docs.length).toStringAsFixed(1),
      );
      await _db.collection(HangSoUngDung.bangPhuongTien).doc(booking.maXe).update({
        'diem_danh_gia': avg,
        'so_danh_gia': reviewsSnap.docs.length,
        'so_chuyen': FieldValue.increment(1),
      });
    }
  }
}
