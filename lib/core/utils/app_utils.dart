import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../theme/app_theme.dart';

class AppUtils {
  static final _currencyFormat = NumberFormat('#,###', 'vi_VN');
  static final _dateFormat = DateFormat('dd/MM/yyyy');
  static final _timeFormat = DateFormat('HH:mm');
  static final _dateTimeFormat = DateFormat('HH:mm, dd/MM/yyyy');

  /// Định dạng tiền tệ VNĐ chuẩn: `750.000 ₫`
  static String formatVnd(num amount) => '${_currencyFormat.format(amount)} ₫';

  /// Định dạng ngày chuẩn: `DD/MM/YYYY`
  static String formatDate(DateTime dt) => _dateFormat.format(dt);

  /// Định dạng giờ chuẩn: `HH:mm`
  static String formatTime(DateTime dt) => _timeFormat.format(dt);

  /// Định dạng ngày giờ chuẩn: `HH:mm, DD/MM/YYYY`
  static String formatDateTime(DateTime dt) => _dateTimeFormat.format(dt);

  /// Parse chuỗi ngày `DD/MM/YYYY` người dùng nhập tay
  static DateTime? parseDateDdMmYyyy(String raw) {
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
  static int calculateRentalDays(DateTime start, DateTime end) {
    final diffHours = end.difference(start).inHours;
    if (diffHours <= 0) return 1;
    final days = (diffHours / 24).ceil();
    return days < 1 ? 1 : days;
  }

  /// Kiểm tra 2 khoảng thời gian thuê có bị trùng lịch hay không:
  /// `startA < endB && endA > startB`
  static bool isDateOverlap(
    DateTime startA,
    DateTime endA,
    DateTime startB,
    DateTime endB,
  ) {
    return startA.isBefore(endB) && endA.isAfter(startB);
  }

  static String bookingCode(String id) {
    if (id.isEmpty) return '#BK-MỚI';
    final clean = id.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    final suffix = clean.length >= 4 ? clean.substring(clean.length - 4) : clean;
    return '#BK-$suffix';
  }

  static String kycLabel(String status) {
    switch (status) {
      case KycStatus.approved:
        return 'Đã xác thực KYC';
      case KycStatus.pending:
        return 'Đang chờ duyệt KYC';
      case KycStatus.rejected:
        return 'KYC bị từ chối';
      default:
        return 'Chưa xác thực KYC';
    }
  }

  static Color kycColor(String status) {
    switch (status) {
      case KycStatus.approved:
        return AppColors.success;
      case KycStatus.pending:
        return AppColors.warning;
      case KycStatus.rejected:
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  static Color kycBgColor(String status) {
    switch (status) {
      case KycStatus.approved:
        return AppColors.successBg;
      case KycStatus.pending:
        return AppColors.warningBg;
      case KycStatus.rejected:
        return AppColors.errorBg;
      default:
        return AppColors.background;
    }
  }

  static String bookingStatusLabel(
    String status, {
    bool contractSigned = false,
    bool depositSubmitted = false,
  }) {
    switch (status) {
      case BookingStatus.pending:
        return 'Chờ duyệt';
      case BookingStatus.approved:
        if (contractSigned && depositSubmitted) {
          return 'Chờ Admin xác nhận cọc';
        }
        return contractSigned ? 'Đã duyệt · Chờ cọc' : 'Đã duyệt · Chờ ký HĐ';
      case BookingStatus.paid:
        return 'Đã cọc · Chờ nhận xe';
      case BookingStatus.active:
        return 'Đang thuê';
      case BookingStatus.completed:
        return 'Hoàn thành';
      case BookingStatus.rejected:
        return 'Bị từ chối';
      case BookingStatus.cancelled:
        return 'Đã hủy';
      default:
        return status;
    }
  }

  static Color bookingStatusColor(
    String status, {
    bool depositSubmitted = false,
  }) {
    switch (status) {
      case BookingStatus.approved:
        return depositSubmitted ? AppColors.warning : AppColors.primary;
      case BookingStatus.paid:
        return AppColors.primary;
      case BookingStatus.active:
      case BookingStatus.completed:
        return AppColors.success;
      case BookingStatus.pending:
        return AppColors.warning;
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  static Color bookingStatusBg(
    String status, {
    bool depositSubmitted = false,
  }) {
    switch (status) {
      case BookingStatus.approved:
        return depositSubmitted ? AppColors.warningBg : AppColors.heroStart;
      case BookingStatus.paid:
        return AppColors.heroStart;
      case BookingStatus.active:
      case BookingStatus.completed:
        return AppColors.successBg;
      case BookingStatus.pending:
        return AppColors.warningBg;
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return AppColors.errorBg;
      default:
        return AppColors.background;
    }
  }

  static String vehicleStatusLabel(String status) {
    switch (status) {
      case VehicleStatus.available:
        return 'Sẵn sàng';
      case VehicleStatus.rented:
        return 'Đang cho thuê';
      case VehicleStatus.maintenance:
        return 'Đang bảo trì';
      default:
        return status;
    }
  }

  /// Tạo URL ảnh QR VietQR MBBank động theo số tiền & nội dung chuyển khoản
  static String buildVietQrUrl({
    required int amount,
    required String addInfo,
  }) {
    final encodedInfo = Uri.encodeComponent(addInfo);
    final encodedName = Uri.encodeComponent(AppConstants.vietQrAccountName);
    return 'https://img.vietqr.io/image/${AppConstants.vietQrBankId}-${AppConstants.vietQrAccountNumber}-compact2.png'
        '?amount=$amount&addInfo=$encodedInfo&accountName=$encodedName';
  }
}
