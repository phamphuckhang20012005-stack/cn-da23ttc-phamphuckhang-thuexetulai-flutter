import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';
import '../models/booking_model.dart';
import '../services/notification_service.dart';

class BookingRepository {
  final _db = FirebaseFirestore.instance;

  /// Lấy danh sách khoảng lịch đã khóa (`approved`, `paid`, `active`) của 1 xe
  Future<List<BookingModel>> getLockedBookingsForVehicle(String vehicleId) async {
    final snap = await _db
        .collection(AppConstants.colBookings)
        .where('vehicleId', isEqualTo: vehicleId)
        .where('status', whereIn: [
          BookingStatus.approved,
          BookingStatus.paid,
          BookingStatus.active,
        ])
        .get();

    final list = snap.docs
        .map((d) => BookingModel.fromMap(d.data(), d.id))
        .toList();
    list.sort((a, b) => a.startDate.compareTo(b.startDate));
    return list;
  }

  Stream<List<BookingModel>> watchLockedBookingsForVehicle(String vehicleId) {
    return _db
        .collection(AppConstants.colBookings)
        .where('vehicleId', isEqualTo: vehicleId)
        .where('status', whereIn: [
          BookingStatus.approved,
          BookingStatus.paid,
          BookingStatus.active,
        ])
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((d) => BookingModel.fromMap(d.data(), d.id))
              .toList();
          list.sort((a, b) => a.startDate.compareTo(b.startDate));
          return list;
        });
  }

  Future<bool> hasScheduleConflict({
    required String vehicleId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final locked = await getLockedBookingsForVehicle(vehicleId);
    for (final existing in locked) {
      if (AppUtils.isDateOverlap(
        startDate,
        endDate,
        existing.startDate,
        existing.endDate,
      )) {
        return true;
      }
    }
    return false;
  }

  Future<String> createBooking(BookingModel booking) async {
    final conflict = await hasScheduleConflict(
      vehicleId: booking.vehicleId,
      startDate: booking.startDate,
      endDate: booking.endDate,
    );
    if (conflict) {
      throw Exception('Xe đã có người đặt trong khoảng thời gian này.');
    }
    final docRef = await _db.collection(AppConstants.colBookings).add(booking.toMap());
    await NotificationService.notifyAdmins(
      title: 'Yêu cầu đặt xe mới ${AppUtils.bookingCode(docRef.id)}',
      body:
          '${booking.customerName} đặt ${booking.vehicleName} (${AppUtils.formatDate(booking.startDate)} → ${AppUtils.formatDate(booking.endDate)}).',
      type: 'booking',
    );
    return docRef.id;
  }

  Future<void> cancelBooking(BookingModel booking) async {
    await _db.collection(AppConstants.colBookings).doc(booking.id).update({
      'status': BookingStatus.cancelled,
    });
    await NotificationService.notifyAdmins(
      title: 'Khách hủy đơn ${AppUtils.bookingCode(booking.id)}',
      body: '${booking.customerName} đã hủy yêu cầu thuê ${booking.vehicleName}.',
      type: 'booking',
    );
  }

  Future<void> deleteBooking(String bookingId) async {
    await _db.collection(AppConstants.colBookings).doc(bookingId).delete();
  }

  Future<void> clearHistoryBookings(List<BookingModel> removable) async {
    if (removable.isEmpty) return;
    final batch = _db.batch();
    for (final b in removable) {
      batch.delete(_db.collection(AppConstants.colBookings).doc(b.id));
    }
    await batch.commit();
  }

  Future<void> signContract({
    required String bookingId,
    required String signatureName,
  }) async {
    await _db.collection(AppConstants.colBookings).doc(bookingId).update({
      'contractSigned': true,
      'signatureName': signatureName.trim(),
      'contractSignedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> submitDepositTransfer(BookingModel booking) async {
    await _db.collection(AppConstants.colBookings).doc(booking.id).update({
      'paymentMethod': AppConstants.paymentMethods.first,
      'depositSubmitted': true,
      'depositSubmittedAt': FieldValue.serverTimestamp(),
      'depositRejectionReason': '',
    });

    final code = AppUtils.bookingCode(booking.id);
    await NotificationService.notifyAdmins(
      title: 'Khách báo đã cọc $code',
      body:
          '${booking.customerName} báo đã chuyển khoản ${AppUtils.formatVnd(booking.depositAmount)} qua VietQR MBBank cho ${booking.vehicleName} (ND: COC $code). Vui lòng kiểm tra và xác nhận cọc.',
      type: 'payment',
    );
  }

  Future<void> adminConfirmDeposit(BookingModel booking) async {
    await _db.collection(AppConstants.colBookings).doc(booking.id).update({
      'status': BookingStatus.paid,
      'paymentMethod': AppConstants.paymentMethods.first,
      'depositSubmitted': true,
      'depositConfirmedAt': FieldValue.serverTimestamp(),
      'depositRejectionReason': '',
    });

    await NotificationService.sendToUser(
      userId: booking.customerId,
      title: 'Admin đã xác nhận tiền cọc ${AppUtils.bookingCode(booking.id)}',
      body:
          'Khoản cọc ${AppUtils.formatVnd(booking.depositAmount)} cho ${booking.vehicleName} đã được xác nhận. Bạn có thể lập biên bản nhận xe ngay bây giờ.',
      type: 'payment',
    );
  }

  Future<void> adminRejectDeposit(BookingModel booking, String reason) async {
    final cleanReason = reason.trim().isEmpty
        ? 'Chưa nhận được tiền chuyển khoản cọc. Vui lòng kiểm tra lại và chuyển khoản đúng nội dung.'
        : reason.trim();

    await _db.collection(AppConstants.colBookings).doc(booking.id).update({
      'depositSubmitted': false,
      'depositRejectionReason': cleanReason,
    });

    await NotificationService.sendToUser(
      userId: booking.customerId,
      title: 'Chưa xác nhận được tiền cọc ${AppUtils.bookingCode(booking.id)}',
      body:
          'Admin chưa xác nhận khoản cọc cho ${booking.vehicleName}. Lý do: $cleanReason',
      type: 'payment',
    );
  }

  Future<void> submitReview({
    required BookingModel booking,
    required int rating,
    required String comment,
  }) async {
    await _db.collection(AppConstants.colReviews).add({
      'bookingId': booking.id,
      'vehicleId': booking.vehicleId,
      'customerId': booking.customerId,
      'customerName': booking.customerName,
      'rating': rating,
      'comment': comment.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _db.collection(AppConstants.colBookings).doc(booking.id).update({
      'hasReviewed': true,
    });

    // Cập nhật điểm đánh giá trung bình cho xe
    final reviewsSnap = await _db
        .collection(AppConstants.colReviews)
        .where('vehicleId', isEqualTo: booking.vehicleId)
        .get();
    if (reviewsSnap.docs.isNotEmpty) {
      final totalStars = reviewsSnap.docs.fold<num>(
        0,
        (acc, d) => acc + ((d.data()['rating'] ?? 5) as num),
      );
      final avg = double.parse(
        (totalStars / reviewsSnap.docs.length).toStringAsFixed(1),
      );
      await _db.collection(AppConstants.colVehicles).doc(booking.vehicleId).update({
        'ratingAvg': avg,
        'reviewCount': reviewsSnap.docs.length,
        'tripCount': FieldValue.increment(1),
      });
    }
  }
}
