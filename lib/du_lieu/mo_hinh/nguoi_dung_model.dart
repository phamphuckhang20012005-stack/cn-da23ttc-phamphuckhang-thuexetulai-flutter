import 'package:cloud_firestore/cloud_firestore.dart';
import '../../loi/hang_so/hang_so_ung_dung.dart';

class NguoiDungModel {
  final String uid;
  final String hoTen;
  final String email;
  final String phone;
  final String anhDaiDien;
  final String role; // 'customer' | 'admin'
  final String soCccd;
  final String soGplx; // Số GPLX tách riêng
  final String hangGplx; // Hạng bằng tách riêng (B1, B2, C, D...)
  final String anhCccdTruoc;
  final String anhCccdSau;
  final String anhGplxTruoc;
  final String anhGplxSau;
  final bool daTaiCccd;
  final bool daTaiGplx;
  final String trangThaiKyc; // 'unverified' | 'pending' | 'approved' | 'rejected'
  final String ghiChuKyc;
  final DateTime createdAt;

  NguoiDungModel({
    required this.uid,
    required this.hoTen,
    required this.email,
    required this.phone,
    this.anhDaiDien = '',
    this.role = VaiTroNguoiDung.khachHang,
    this.soCccd = '',
    this.soGplx = '',
    this.hangGplx = 'B2',
    this.anhCccdTruoc = '',
    this.anhCccdSau = '',
    this.anhGplxTruoc = '',
    this.anhGplxSau = '',
    bool? daTaiCccd,
    bool? daTaiGplx,
    this.trangThaiKyc = TrangThaiKyc.chuaXacThuc,
    this.ghiChuKyc = '',
    required this.createdAt,
  })  : daTaiCccd =
            daTaiCccd ?? (anhCccdTruoc.isNotEmpty && anhCccdSau.isNotEmpty),
        daTaiGplx =
            daTaiGplx ?? (anhGplxTruoc.isNotEmpty && anhGplxSau.isNotEmpty);

  bool get laQuanTri => role == VaiTroNguoiDung.quanTri;
  bool get daDuyetKyc => trangThaiKyc == TrangThaiKyc.daDuyet;

  factory NguoiDungModel.tuMap(Map<String, dynamic> map, String id) {
    final cFront = map['anh_cccd_truoc'] ?? '';
    final cBack = map['anh_cccd_sau'] ?? '';
    final gFront = map['anh_gplx_truoc'] ?? '';
    final gBack = map['anh_gplx_sau'] ?? '';
    return NguoiDungModel(
      uid: id,
      hoTen: map['ho_ten'] ?? '',
      email: map['email'] ?? '',
      phone: map['so_dien_thoai'] ?? '',
      anhDaiDien: map['anh_dai_dien'] ?? '',
      role: map['vai_tro'] ?? VaiTroNguoiDung.khachHang,
      soCccd: map['so_cccd'] ?? '',
      soGplx: map['so_gplx'] ?? '',
      hangGplx: map['hang_gplx'] ?? 'B2',
      anhCccdTruoc: cFront,
      anhCccdSau: cBack,
      anhGplxTruoc: gFront,
      anhGplxSau: gBack,
      daTaiCccd: map['da_tai_cccd'] ?? (cFront.isNotEmpty && cBack.isNotEmpty),
      daTaiGplx: map['da_tai_gplx'] ?? (gFront.isNotEmpty && gBack.isNotEmpty),
      trangThaiKyc: map['trang_thai_kyc'] ?? TrangThaiKyc.chuaXacThuc,
      ghiChuKyc: map['ghi_chu_kyc'] ?? '',
      createdAt: (map['ngay_tao'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> sangMap() {
    return {
      'ma_nguoi_dung': uid,
      'ho_ten': hoTen,
      'email': email,
      'so_dien_thoai': phone,
      'anh_dai_dien': anhDaiDien,
      'vai_tro': role,
      'so_cccd': soCccd,
      'so_gplx': soGplx,
      'hang_gplx': hangGplx,
      'anh_cccd_truoc': anhCccdTruoc,
      'anh_cccd_sau': anhCccdSau,
      'anh_gplx_truoc': anhGplxTruoc,
      'anh_gplx_sau': anhGplxSau,
      'da_tai_cccd': daTaiCccd,
      'da_tai_gplx': daTaiGplx,
      'trang_thai_kyc': trangThaiKyc,
      'ghi_chu_kyc': ghiChuKyc,
      'ngay_tao': Timestamp.fromDate(createdAt),
    };
  }
}
