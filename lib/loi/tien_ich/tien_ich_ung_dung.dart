import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../hang_so/hang_so_ung_dung.dart';
import '../giao_dien/giao_dien_ung_dung.dart';

class TienIchUngDung {
  static final _currencyFormat = NumberFormat('#,###', 'vi_VN');
  static final _dateFormat = DateFormat('dd/MM/yyyy');
  static final _timeFormat = DateFormat('HH:mm');
  static final _dateTimeFormat = DateFormat('HH:mm, dd/MM/yyyy');

  /// Định dạng tiền tệ VNĐ chuẩn: `750.000 ₫`
  static String dinhDangTienVnd(num amount) => '${_currencyFormat.format(amount)} ₫';

  /// Định dạng ngày chuẩn: `DD/MM/YYYY`
  static String dinhDangNgay(DateTime dt) => _dateFormat.format(dt);

  /// Định dạng giờ chuẩn: `HH:mm`
  static String dinhDangGio(DateTime dt) => _timeFormat.format(dt);

  /// Định dạng ngày giờ chuẩn: `HH:mm, DD/MM/YYYY`
  static String dinhDangNgayGio(DateTime dt) => _dateTimeFormat.format(dt);

  /// Parse chuỗi ngày `DD/MM/YYYY` người dùng nhập tay
  static DateTime? phanTichNgayDdMmYyyy(String raw) {
    final trimmed = raw.trim();
    final match = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(trimmed);
    if (match == null) return null;
    final day = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    final year = int.tryParse(match.group(3)!);
    if (day == null || month == null || year == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    try {
      final dt = DateTime(year, month, day);
      if (dt.year != year || dt.month != month || dt.day != day) return null;
      return dt;
    } catch (_) {
      return null;
    }
  }

  /// Tính số ngày thuê (tối thiểu 1 ngày)
  static int tinhSoNgayThue(DateTime start, DateTime end) {
    final diffHours = end.difference(start).inHours;
    if (diffHours <= 0) return 1;
    final days = (diffHours / 24).ceil();
    return days < 1 ? 1 : days;
  }

  /// Kiểm tra 2 khoảng thời gian thuê có bị trùng lịch hay không:
  /// `startA < endB && endA > startB`
  static bool kiemTraTrungKhoangNgay(
    DateTime startA,
    DateTime endA,
    DateTime startB,
    DateTime endB,
  ) {
    return startA.isBefore(endB) && endA.isAfter(startB);
  }

  static String maDonRutGon(String id) {
    if (id.isEmpty) return '#BK-MỚI';
    final clean = id.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    final suffix = clean.length >= 4 ? clean.substring(clean.length - 4) : clean;
    return '#BK-$suffix';
  }

  static String nhanTrangThaiKyc(String status) {
    switch (status) {
      case TrangThaiKyc.daDuyet:
        return 'Đã xác thực KYC';
      case TrangThaiKyc.choDuyet:
        return 'Đang chờ duyệt KYC';
      case TrangThaiKyc.tuChoi:
        return 'KYC bị từ chối';
      default:
        return 'Chưa xác thực KYC';
    }
  }

  static Color mauTrangThaiKyc(String status) {
    switch (status) {
      case TrangThaiKyc.daDuyet:
        return MauSacUngDung.success;
      case TrangThaiKyc.choDuyet:
        return MauSacUngDung.warning;
      case TrangThaiKyc.tuChoi:
        return MauSacUngDung.error;
      default:
        return MauSacUngDung.textSecondary;
    }
  }

  static Color nenTrangThaiKyc(String status) {
    switch (status) {
      case TrangThaiKyc.daDuyet:
        return MauSacUngDung.successBg;
      case TrangThaiKyc.choDuyet:
        return MauSacUngDung.warningBg;
      case TrangThaiKyc.tuChoi:
        return MauSacUngDung.errorBg;
      default:
        return MauSacUngDung.background;
    }
  }

  static String nhanTrangThaiDon(
    String status, {
    bool daKyHopDong = false,
    bool daGuiCoc = false,
  }) {
    switch (status) {
      case TrangThaiDon.choDuyet:
        return 'Chờ duyệt';
      case TrangThaiDon.daDuyet:
        if (daKyHopDong && daGuiCoc) {
          return 'Chờ Admin xác nhận cọc';
        }
        return daKyHopDong ? 'Đã duyệt · Chờ cọc' : 'Đã duyệt · Chờ ký HĐ';
      case TrangThaiDon.daCoc:
        return 'Đã cọc · Chờ nhận xe';
      case TrangThaiDon.dangThue:
        return 'Đang thuê';
      case TrangThaiDon.hoanThanh:
        return 'Hoàn thành';
      case TrangThaiDon.tuChoi:
        return 'Bị từ chối';
      case TrangThaiDon.daHuy:
        return 'Đã hủy';
      default:
        return status;
    }
  }

  static Color mauTrangThaiDon(
    String status, {
    bool daGuiCoc = false,
  }) {
    switch (status) {
      case TrangThaiDon.daDuyet:
        return daGuiCoc ? MauSacUngDung.warning : MauSacUngDung.primary;
      case TrangThaiDon.daCoc:
        return MauSacUngDung.primary;
      case TrangThaiDon.dangThue:
      case TrangThaiDon.hoanThanh:
        return MauSacUngDung.success;
      case TrangThaiDon.choDuyet:
        return MauSacUngDung.warning;
      case TrangThaiDon.tuChoi:
      case TrangThaiDon.daHuy:
        return MauSacUngDung.error;
      default:
        return MauSacUngDung.textSecondary;
    }
  }

  static Color nenTrangThaiDon(
    String status, {
    bool daGuiCoc = false,
  }) {
    switch (status) {
      case TrangThaiDon.daDuyet:
        return daGuiCoc ? MauSacUngDung.warningBg : MauSacUngDung.heroStart;
      case TrangThaiDon.daCoc:
        return MauSacUngDung.heroStart;
      case TrangThaiDon.dangThue:
      case TrangThaiDon.hoanThanh:
        return MauSacUngDung.successBg;
      case TrangThaiDon.choDuyet:
        return MauSacUngDung.warningBg;
      case TrangThaiDon.tuChoi:
      case TrangThaiDon.daHuy:
        return MauSacUngDung.errorBg;
      default:
        return MauSacUngDung.background;
    }
  }

  static String nhanTrangThaiXe(String status) {
    switch (status) {
      case TrangThaiXe.sanSang:
        return 'Sẵn sàng';
      case TrangThaiXe.dangChoThue:
        return 'Đang cho thuê';
      case TrangThaiXe.tamNgung:
        return 'Đang bảo trì';
      default:
        return status;
    }
  }

  /// Header User-Agent chuẩn cho Android/iOS khi tải ảnh Wikimedia Commons (tránh lỗi 403).
  /// Trên Web trả về null để không vướng CORS preflight.
  static Map<String, String>? get headerAnhMang => kIsWeb
      ? null
      : const {
          'User-Agent': 'DriveVN/1.0 (https://drivevn.vn; contact@drivevn.vn)',
        };

  /// Tạo URL ảnh QR VietQR MBBank động theo số tiền & nội dung chuyển khoản
  static String taoUrlVietQr({
    required int amount,
    required String addInfo,
  }) {
    final encodedInfo = Uri.encodeComponent(addInfo);
    final encodedName = Uri.encodeComponent(HangSoUngDung.vietQrAccountName);
    return 'https://img.vietqr.io/image/${HangSoUngDung.vietQrBankId}-${HangSoUngDung.vietQrAccountNumber}-compact2.png'
        '?amount=$amount&addInfo=$encodedInfo&accountName=$encodedName';
  }
}
