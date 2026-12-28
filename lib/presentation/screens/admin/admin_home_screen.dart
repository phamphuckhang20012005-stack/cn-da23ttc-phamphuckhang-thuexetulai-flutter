import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/emergency_report_model.dart';
import '../../../data/models/message_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../../data/services/notification_service.dart';
import '../../providers/auth_provider.dart';
import '../shared/support_notifications.dart';
import 'admin_banners_screen.dart';
import 'admin_chat_screen.dart';
import 'admin_emergencies_screen.dart';
import 'admin_kyc_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  final ValueChanged<int> onSwitchTab;

  const AdminHomeScreen({super.key, required this.onSwitchTab});

  Future<void> _approveBooking(
    BuildContext context,
    BookingModel b,
  ) async {
    await FirebaseFirestore.instance
        .collection(AppConstants.colBookings)
        .doc(b.id)
        .update({'status': BookingStatus.approved});

    await NotificationService.sendToUser(
      userId: b.customerId,
      title: 'Đơn thuê ${AppUtils.bookingCode(b.id)} đã được duyệt',
      body:
          'Yêu cầu thuê ${b.vehicleName} đã được Admin xác nhận. Vui lòng ký hợp đồng điện tử và đặt cọc 30%.',
      type: 'booking',
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã xác nhận đơn ${AppUtils.bookingCode(b.id)}!'),
        ),
      );
    }
  }

  Future<void> _rejectBooking(
    BuildContext context,
    BookingModel b,
  ) async {
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Từ chối đơn ${AppUtils.bookingCode(b.id)}?'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Lý do từ chối (tùy chọn)',
            hintText: 'Ví dụ: Xe trùng lịch bảo dưỡng đột xuất...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xác nhận từ chối'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final reason = reasonCtrl.text.trim().isEmpty
        ? 'Đơn thuê không phù hợp lịch vận hành hiện tại'
        : reasonCtrl.text.trim();

    await FirebaseFirestore.instance
        .collection(AppConstants.colBookings)
        .doc(b.id)
        .update({
      'status': BookingStatus.rejected,
      'rejectionReason': reason,
    });

    await NotificationService.sendToUser(
      userId: b.customerId,
      title: 'Đơn thuê ${AppUtils.bookingCode(b.id)} bị từ chối',
      body: 'Đơn ${b.vehicleName} chưa được duyệt. Lý do: $reason',
      type: 'booking',
    );
  }

  Future<void> _confirmDepositQuick(
    BuildContext context,
    BookingModel b,
  ) async {
    final code = AppUtils.bookingCode(b.id);
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Đối soát tiền cọc $code'),
        content: Text(
          'Khách hàng: ${b.customerName}\n'
          'Phương tiện: ${b.vehicleName}\n'
          'Số tiền cọc: ${AppUtils.formatVnd(b.depositAmount)}\n'
          'Nội dung CK: COC $code\n\n'
          'Xác nhận đã nhận đúng số tiền chuyển khoản VietQR MBBank?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, 'reject'),
            child: const Text('Chưa nhận cọc'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            onPressed: () => Navigator.pop(ctx, 'confirm'),
            child: const Text('Xác nhận đã nhận cọc'),
          ),
        ],
      ),
    );
    if (action == 'confirm') {
      await BookingRepository().adminConfirmDeposit(b);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã xác nhận cọc $code! Đã mở khóa nhận xe cho khách.',
            ),
          ),
        );
      }
    } else if (action == 'reject') {
      await BookingRepository().adminRejectDeposit(b, '');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã gửi thông báo chưa nhận cọc cho đơn $code.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminUser = context.watch<AuthProvider>().currentUser!;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(AppConstants.colVehicles)
          .snapshots(),
      builder: (context, vehSnap) {
        final vehicles = vehSnap.data?.docs
                .map((d) => VehicleModel.fromMap(d.data(), d.id))
                .toList() ??
            [];

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(AppConstants.colBookings)
              .snapshots(),
          builder: (context, bookSnap) {
            final bookings = (bookSnap.data?.docs
                        .map((d) => BookingModel.fromMap(d.data(), d.id))
                        .toList() ??
                    [])
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

            final pendingBookings = bookings
                .where((b) => b.status == BookingStatus.pending)
                .toList();
            final waitingDepositBookings = bookings
                .where(
                  (b) =>
                      b.status == BookingStatus.approved &&
                      b.contractSigned &&
                      b.depositSubmitted,
                )
                .toList();
            final activeVehicleIds = bookings
                .where((b) => b.status == BookingStatus.active)
                .map((b) => b.vehicleId)
                .toSet();
            final rentedCount = vehicles
                .where(
                  (v) =>
                      v.status == VehicleStatus.rented ||
                      activeVehicleIds.contains(v.id),
                )
                .length;
            final readyCount = vehicles
                .where(
                  (v) =>
                      v.status == VehicleStatus.available &&
                      v.visibleForRent &&
                      !activeVehicleIds.contains(v.id),
                )
                .length;

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(AppConstants.colEmergencies)
                  .snapshots(),
              builder: (context, emerSnap) {
                final emergencies = (emerSnap.data?.docs
                            .map(
                              (d) =>
                                  EmergencyReportModel.fromMap(d.data(), d.id),
                            )
                            .toList() ??
                        [])
                    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
                final pendingEmergencies = emergencies
                    .where((e) => e.status == 'pending')
                    .toList();

                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection(AppConstants.colUsers)
                      .where('kycStatus', isEqualTo: KycStatus.pending)
                      .snapshots(),
                  builder: (context, kycSnap) {
                    final pendingKyc = kycSnap.data?.docs
                            .map((d) => UserModel.fromMap(d.data(), d.id))
                            .toList() ??
                        [];

                    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection(AppConstants.colMessages)
                          .snapshots(),
                      builder: (context, msgSnap) {
                        final allMessages = (msgSnap.data?.docs
                                    .map(
                                      (d) =>
                                          MessageModel.fromMap(d.data(), d.id),
                                    )
                                    .toList() ??
                                [])
                            ..sort(
                              (a, b) => b.createdAt.compareTo(a.createdAt),
                            );
                        final roomIds =
                            allMessages.map((m) => m.roomId).toSet();
                        final customerMessages = allMessages
                            .where((m) => m.senderRole == UserRole.customer)
                            .toList();
                        final latestCustomerMsg = customerMessages.isNotEmpty
                            ? customerMessages.first
                            : null;

                        return StreamBuilder<
                            QuerySnapshot<Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance
                              .collection(AppConstants.colNotifications)
                              .where('userId', isEqualTo: adminUser.uid)
                              .where('isRead', isEqualTo: false)
                              .snapshots(),
                          builder: (context, notifSnap) {
                            final unreadNotifs =
                                notifSnap.data?.docs.length ?? 0;

                            return SafeArea(
                              child: Column(
                                children: [
                                  // Top bar gọn gàng: CHỈ tiêu đề + phụ đề trái & 1 nút "Thoát" phải
                                  _AdminTopBar(
                                    onLogout: () =>
                                        context.read<AuthProvider>().logout(),
                                  ),
                                  Expanded(
                                    child: ListView(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        14,
                                        16,
                                        24,
                                      ),
                                      children: [
                                        // 1. Thẻ tổng quan điều hành nền gradient Sky Blue
                                        Container(
                                          padding: const EdgeInsets.all(18),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                AppColors.heroStart,
                                                AppColors.heroEnd,
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                              color: AppColors.heroBorder,
                                            ),
                                            boxShadow: AppColors.cardShadow,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  const Expanded(
                                                    child: Text(
                                                      'Trung tâm điều hành · TP. Vĩnh Long',
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 5,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.surface,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        20,
                                                      ),
                                                      border: Border.all(
                                                        color: AppColors
                                                            .heroBorder,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      '$rentedCount/${vehicles.length} đang chạy',
                                                      style: AppTheme
                                                          .tabularNumber
                                                          .copyWith(
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color:
                                                            AppColors.primaryDark,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                pendingBookings.isEmpty &&
                                                        pendingEmergencies
                                                            .isEmpty &&
                                                        waitingDepositBookings
                                                            .isEmpty
                                                    ? 'Hệ thống đang vận hành ổn định'
                                                    : waitingDepositBookings
                                                            .isEmpty
                                                        ? 'Có ${pendingBookings.length} đơn thuê & ${pendingEmergencies.length} sự cố cần xử lý'
                                                        : 'Có ${pendingBookings.length} đơn duyệt, ${waitingDepositBookings.length} cọc & ${pendingEmergencies.length} sự cố chờ xử lý',
                                                style: const TextStyle(
                                                  fontSize: 18.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.textPrimary,
                                                  height: 1.25,
                                                ),
                                              ),
                                              const SizedBox(height: 14),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .assignment_outlined,
                                                      count: pendingBookings
                                                          .length,
                                                      label: 'Đơn chờ duyệt',
                                                      color: AppColors.warning,
                                                      onTap: () =>
                                                          onSwitchTab(3),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .verified_user_outlined,
                                                      count: pendingKyc.length,
                                                      label: 'KYC chờ duyệt',
                                                      color: AppColors.success,
                                                      onTap: () =>
                                                          Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              const AdminKycScreen(),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .directions_car_outlined,
                                                      count: readyCount,
                                                      label: 'Xe sẵn sàng',
                                                      color: AppColors.primary,
                                                      onTap: () =>
                                                          onSwitchTab(1),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .warning_amber_rounded,
                                                      count: pendingEmergencies
                                                          .length,
                                                      label: 'Sự cố',
                                                      color: AppColors.error,
                                                      onTap: () =>
                                                          Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              const AdminEmergenciesScreen(),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .chat_bubble_outline_rounded,
                                                      count: roomIds.length,
                                                      label: 'Chat khách',
                                                      color: AppColors.primary,
                                                      onTap: () =>
                                                          Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              const AdminChatScreen(),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .notifications_none_rounded,
                                                      count: unreadNotifs,
                                                      label: 'Thông báo',
                                                      color: AppColors.warning,
                                                      onTap: () =>
                                                          Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              const NotificationsScreen(),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),

                                        const SizedBox(height: 18),
                                        // 2. Danh sách "Đơn thuê mới cần duyệt"
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Đơn thuê mới cần duyệt (${pendingBookings.length})',
                                              style: AppTheme.tabularNumber
                                                  .copyWith(
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () => onSwitchTab(3),
                                              child: Text(
                                                'Tất cả (${bookings.length})',
                                                style: AppTheme.tabularNumber,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (pendingBookings.isEmpty)
                                          Container(
                                            padding: const EdgeInsets.all(14),
                                            decoration: BoxDecoration(
                                              color: AppColors.surface,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                color: AppColors.border,
                                              ),
                                            ),
                                            child: const Text(
                                              'Hiện không có đơn thuê nào đang chờ duyệt.',
                                              style: TextStyle(
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          )
                                        else
                                          ...pendingBookings.take(3).map(
                                                (b) => _PendingBookingQuickCard(
                                                  booking: b,
                                                  onReject: () =>
                                                      _rejectBooking(
                                                    context,
                                                    b,
                                                  ),
                                                  onApprove: () =>
                                                      _approveBooking(
                                                    context,
                                                    b,
                                                  ),
                                                ),
                                              ),

                                        const SizedBox(height: 18),
                                        // 4. Khối "Việc cần xử lý ngay"
                                        const Text(
                                          'Việc cần xử lý ngay',
                                          style: TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        if (pendingEmergencies.isEmpty &&
                                            waitingDepositBookings.isEmpty &&
                                            pendingKyc.isEmpty &&
                                            latestCustomerMsg == null)
                                          Container(
                                            padding: const EdgeInsets.all(14),
                                            decoration: BoxDecoration(
                                              color: AppColors.surface,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                color: AppColors.border,
                                              ),
                                            ),
                                            child: const Text(
                                              'Tất cả sự cố, hồ sơ KYC và tin nhắn đã được xử lý.',
                                              style: TextStyle(
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          )
                                        else ...[
                                          if (waitingDepositBookings
                                              .isNotEmpty) ...[
                                            _UrgentActionBanner(
                                              bgColor: AppColors.warningBg,
                                              borderColor:
                                                  AppColors.warningBorder,
                                              icon: Icons.qr_code_2_rounded,
                                              accentColor: AppColors.warning,
                                              title:
                                                  'Xác nhận cọc ${AppUtils.bookingCode(waitingDepositBookings.first.id)} · ${AppUtils.formatVnd(waitingDepositBookings.first.depositAmount)}',
                                              subtitle:
                                                  '${waitingDepositBookings.first.customerName} · ${waitingDepositBookings.first.vehicleName} (${waitingDepositBookings.length} đơn chờ cọc)',
                                              buttonLabel: 'Xác nhận cọc',
                                              onPressed: () =>
                                                  _confirmDepositQuick(
                                                context,
                                                waitingDepositBookings.first,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                          ],
                                          if (pendingEmergencies.isNotEmpty)
                                            _UrgentActionBanner(
                                              bgColor: AppColors.errorBg,
                                              borderColor:
                                                  AppColors.errorBorder,
                                              icon: Icons
                                                  .warning_amber_rounded,
                                              accentColor: AppColors.error,
                                              title:
                                                  '${pendingEmergencies.first.issueType} · ${AppUtils.bookingCode(pendingEmergencies.first.bookingId)}',
                                              subtitle:
                                                  '${pendingEmergencies.first.customerName} · ${pendingEmergencies.first.vehicleName}',
                                              buttonLabel: 'Xử lý ngay',
                                              onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const AdminEmergenciesScreen(),
                                                ),
                                              ),
                                            ),
                                          if (pendingKyc.isNotEmpty) ...[
                                            const SizedBox(height: 8),
                                            _UrgentActionBanner(
                                              bgColor: AppColors.warningBg,
                                              borderColor:
                                                  AppColors.warningBorder,
                                              icon: Icons
                                                  .verified_user_outlined,
                                              accentColor: AppColors.warning,
                                              title:
                                                  'KYC chờ duyệt: ${pendingKyc.first.fullName}',
                                              subtitle:
                                                  'GPLX ${pendingKyc.first.gplxNumber.isEmpty ? "chưa nhập" : pendingKyc.first.gplxNumber} · Hạng ${pendingKyc.first.gplxClass}',
                                              buttonLabel: 'Duyệt KYC',
                                              onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const AdminKycScreen(),
                                                ),
                                              ),
                                            ),
                                          ],
                                          if (latestCustomerMsg != null) ...[
                                            const SizedBox(height: 8),
                                            _UrgentActionBanner(
                                              bgColor: AppColors.reminderBg,
                                              borderColor:
                                                  AppColors.heroBorder,
                                              icon: Icons
                                                  .chat_bubble_outline_rounded,
                                              accentColor: AppColors.primary,
                                              title:
                                                  'Tin nhắn từ ${latestCustomerMsg.senderName.isEmpty ? "Khách hàng" : latestCustomerMsg.senderName}',
                                              subtitle:
                                                  '"${latestCustomerMsg.content}"',
                                              buttonLabel: 'Trả lời',
                                              onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      AdminChatScreen(
                                                    initialRoomId:
                                                        latestCustomerMsg
                                                            .roomId,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],

                                        const SizedBox(height: 18),
                                        // 5. Lưới "Chức năng vận hành"
                                        const Text(
                                          'Chức năng vận hành',
                                          style: TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        GridView.count(
                                          crossAxisCount: 2,
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          mainAxisSpacing: 10,
                                          crossAxisSpacing: 10,
                                          childAspectRatio: 2.3,
                                          children: [
                                            _OpShortcutTile(
                                              icon: Icons.assignment_outlined,
                                              color: AppColors.primary,
                                              bg: AppColors.primaryLight,
                                              title: 'Đơn thuê',
                                              subtitle:
                                                  '${pendingBookings.length} đơn chờ duyệt',
                                              onTap: () => onSwitchTab(3),
                                            ),
                                            _OpShortcutTile(
                                              icon: Icons
                                                  .directions_car_outlined,
                                              color: AppColors.primary,
                                              bg: AppColors.primaryLight,
                                              title: 'Đội xe',
                                              subtitle:
                                                  '${vehicles.length} xe trong bãi',
                                              onTap: () => onSwitchTab(1),
                                            ),
                                            _OpShortcutTile(
                                              icon: Icons.near_me_outlined,
                                              color: AppColors.primary,
                                              bg: AppColors.primaryLight,
                                              title: 'Theo dõi GPS',
                                              subtitle:
                                                  '$rentedCount xe đang chạy',
                                              onTap: () => onSwitchTab(2),
                                            ),
                                            _OpShortcutTile(
                                              icon: Icons.bar_chart_rounded,
                                              color: AppColors.success,
                                              bg: AppColors.successBg,
                                              title: 'Thống kê',
                                              subtitle: 'Doanh thu đa kỳ',
                                              onTap: () => onSwitchTab(4),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        GridView.count(
                                          crossAxisCount: 2,
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          mainAxisSpacing: 10,
                                          crossAxisSpacing: 10,
                                          childAspectRatio: 2.3,
                                          children: [
                                            _OpShortcutTile(
                                              icon:
                                                  Icons.verified_user_outlined,
                                              color: AppColors.success,
                                              bg: AppColors.successBg,
                                              title: 'Duyệt hồ sơ KYC',
                                              subtitle:
                                                  '${pendingKyc.length} hồ sơ chờ xác thực',
                                              onTap: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const AdminKycScreen(),
                                                ),
                                              ),
                                            ),
                                            _OpShortcutTile(
                                              icon:
                                                  Icons.view_carousel_outlined,
                                              color: AppColors.primary,
                                              bg: AppColors.primaryLight,
                                              title: 'Banner trang chủ',
                                              subtitle:
                                                  'Cập nhật nội dung nổi bật',
                                              onTap: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const AdminBannersScreen(),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

class _AdminTopBar extends StatelessWidget {
  final VoidCallback onLogout;

  const _AdminTopBar({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppColors.skyButtonGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.admin_panel_settings_outlined,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trang chủ Quản trị',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Tin chính & Điều phối hệ thống DriveVN',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: onLogout,
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.errorBg,
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.errorBorder),
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            icon: const Icon(Icons.logout_rounded, size: 17),
            label: const Text('Thoát'),
          ),
        ],
      ),
    );
  }
}

class _MetricChipBox extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MetricChipBox({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 5),
                  Text(
                    '$count',
                    style: AppTheme.tabularNumber.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PendingBookingQuickCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onReject;
  final VoidCallback onApprove;

  const _PendingBookingQuickCard({
    required this.booking,
    required this.onReject,
    required this.onApprove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.warningBorder, width: 1.2),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${AppUtils.bookingCode(booking.id)} · ${booking.vehicleName}',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppUtils.formatVnd(booking.totalPrice),
                style: AppTheme.tabularNumber.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Khách: ${booking.customerName} · ${AppUtils.formatDate(booking.startDate)} → ${AppUtils.formatDate(booking.endDate)}',
            style: AppTheme.tabularNumber.copyWith(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReject,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.errorBg,
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.errorBorder),
                    minimumSize: const Size(0, 44),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 17),
                  label: const Text('Từ chối'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onApprove,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 17),
                  label: const Text('Xác nhận đơn'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UrgentActionBanner extends StatelessWidget {
  final Color bgColor;
  final Color borderColor;
  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _UrgentActionBanner({
    required this.bgColor,
    required this.borderColor,
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: accentColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}

class _OpShortcutTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OpShortcutTile({
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.tabularNumber.copyWith(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
