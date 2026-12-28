import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/handover_record_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../../data/services/notification_service.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  String _filter = 'all';

  static const List<({String key, String label})> _tabs = [
    (key: 'all', label: 'Tất cả'),
    (key: 'pending', label: 'Chờ duyệt'),
    (key: 'deposit_pending', label: 'Chờ xác nhận cọc'),
    (key: 'approved', label: 'Đã duyệt'),
    (key: 'paid', label: 'Đã cọc'),
    (key: 'active', label: 'Đang thuê'),
    (key: 'completed', label: 'Hoàn thành'),
    (key: 'cancelled', label: 'Đã hủy'),
  ];

  Future<void> _approve(BookingModel b) async {
    await FirebaseFirestore.instance
        .collection(AppConstants.colBookings)
        .doc(b.id)
        .update({'status': BookingStatus.approved});

    await NotificationService.sendToUser(
      userId: b.customerId,
      title: 'Đơn thuê ${AppUtils.bookingCode(b.id)} được xác nhận',
      body:
          'Đơn thuê ${b.vehicleName} đã được duyệt. Vui lòng ký hợp đồng điện tử và đặt cọc 30%.',
      type: 'booking',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã duyệt đơn ${AppUtils.bookingCode(b.id)}!'),
        ),
      );
    }
  }

  Future<void> _reject(BookingModel b) async {
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Từ chối đơn ${AppUtils.bookingCode(b.id)}?'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Lý do từ chối',
            hintText: 'Ví dụ: Trùng lịch bảo dưỡng xe',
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
            child: const Text('Từ chối đơn'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final reason = reasonCtrl.text.trim().isEmpty
        ? 'Không phù hợp lịch vận hành'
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
      body: 'Đơn thuê ${b.vehicleName} bị từ chối. Lý do: $reason',
      type: 'booking',
    );
  }

  Future<void> _confirmDeposit(BookingModel b) async {
    final code = AppUtils.bookingCode(b.id);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xác nhận đã nhận cọc $code?'),
        content: Text(
          'Khách hàng: ${b.customerName}\n'
          'Phương tiện: ${b.vehicleName}\n'
          'Số tiền cọc: ${AppUtils.formatVnd(b.depositAmount)}\n'
          'Nội dung CK: COC $code\n\n'
          'Sau khi xác nhận, khách hàng sẽ được mở khóa nút lập biên bản nhận xe.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xác nhận cọc'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await BookingRepository().adminConfirmDeposit(b);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đã xác nhận cọc $code! Đã mở khóa nhận xe cho khách.',
          ),
        ),
      );
    }
  }

  Future<void> _rejectDeposit(BookingModel b) async {
    final code = AppUtils.bookingCode(b.id);
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Chưa nhận được cọc $code?'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Lý do (tùy chọn)',
            hintText: 'Ví dụ: Chưa thấy giao dịch vào MBBank...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Báo chưa nhận cọc'),
          ),
        ],
      ),
    );
    final reason = reasonCtrl.text.trim();
    reasonCtrl.dispose();
    if (ok != true) return;
    await BookingRepository().adminRejectDeposit(b, reason);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã gửi thông báo chưa nhận cọc cho đơn $code.'),
        ),
      );
    }
  }

  void _openContractModal(BookingModel b) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (ctx, scrollCtrl) {
          return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            future: FirebaseFirestore.instance
                .collection(AppConstants.colUsers)
                .doc(b.customerId)
                .get(),
            builder: (context, userSnap) {
              final customer = userSnap.data?.data() != null
                  ? UserModel.fromMap(
                      userSnap.data!.data()!,
                      userSnap.data!.id,
                    )
                  : null;
              final code = AppUtils.bookingCode(b.id);
              return ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(18),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: AppColors.borderStrong,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Hợp đồng điện tử · $code',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 10),
                  const Center(
                    child: Column(
                      children: [
                        Text(
                          'CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Độc lập - Tự do - Hạnh phúc',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: b.contractSigned
                          ? AppColors.successBg
                          : AppColors.warningBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: b.contractSigned
                            ? AppColors.successBorder
                            : AppColors.warningBorder,
                      ),
                    ),
                    child: Text(
                      b.contractSigned
                          ? 'Đã ký điện tử bởi "${b.signatureName}" lúc ${b.contractSignedAt != null ? AppUtils.formatDateTime(b.contractSignedAt!) : "đã xác thực"}'
                          : 'Khách hàng chưa ký hợp đồng điện tử.',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: b.contractSigned
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _InfoKv('Bên cho thuê', AppConstants.companyName),
                        _InfoKv('Khách hàng', b.customerName),
                        _InfoKv(
                          'Số điện thoại',
                          customer?.phone ?? b.customerPhone,
                        ),
                        _InfoKv('Số CCCD', customer?.cccdNumber ?? '—'),
                        _InfoKv('Số GPLX', customer?.gplxNumber ?? '—'),
                        _InfoKv('Hạng bằng', customer?.gplxClass ?? '—'),
                        const Divider(height: 20),
                        _InfoKv('Phương tiện', b.vehicleName),
                        _InfoKv(
                          'Biển số',
                          b.vehiclePlate.isEmpty
                              ? 'Theo hồ sơ'
                              : b.vehiclePlate,
                        ),
                        _InfoKv('Nhận xe', AppUtils.formatDateTime(b.startDate)),
                        _InfoKv('Trả xe', AppUtils.formatDateTime(b.endDate)),
                        _InfoKv('Hình thức giao nhận', b.pickupMethod),
                        _InfoKv(
                          'Tổng giá trị',
                          AppUtils.formatVnd(b.totalPrice),
                        ),
                        _InfoKv(
                          'Đặt cọc (30%)',
                          AppUtils.formatVnd(b.depositAmount),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _openHandoverComparisonModal(BookingModel b) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        maxChildSize: 0.96,
        builder: (ctx, scrollCtrl) {
          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection(AppConstants.colHandovers)
                .where('bookingId', isEqualTo: b.id)
                .snapshots(),
            builder: (context, snap) {
              final records = snap.data?.docs
                      .map((d) => HandoverRecordModel.fromMap(d.data(), d.id))
                      .toList() ??
                  [];
              final pickup =
                  records.where((r) => r.type == 'pickup').firstOrNull;
              final ret = records.where((r) => r.type == 'return').firstOrNull;
              final distance = (pickup != null && ret != null)
                  ? ret.odometerKm - pickup.odometerKm
                  : null;

              return ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(18),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: AppColors.borderStrong,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Đối chiếu Biên bản 2 chiều · ${AppUtils.bookingCode(b.id)}',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${b.vehicleName} · ${b.customerName}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 10),
                  if (distance != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.heroStart, AppColors.heroEnd],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.heroBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tổng quãng đường đã chạy:',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '$distance km (${pickup!.odometerKm} → ${ret!.odometerKm} km)',
                            style: AppTheme.tabularNumber.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  _HandoverSectionCard(
                    title: '1. Biên bản Giao xe (Nhận xe)',
                    accent: AppColors.primary,
                    bg: AppColors.primaryLight,
                    record: pickup,
                    onZoomPhoto: (label, url) =>
                        _zoomNetworkImage(context, label, url),
                  ),
                  const SizedBox(height: 12),
                  _HandoverSectionCard(
                    title: '2. Biên bản Nhận lại xe (Trả xe)',
                    accent: AppColors.success,
                    bg: AppColors.successBg,
                    record: ret,
                    onZoomPhoto: (label, url) =>
                        _zoomNetworkImage(context, label, url),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _zoomNetworkImage(BuildContext context, String title, String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            const Divider(),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4,
                child: Image.network(url, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(AppConstants.colBookings)
          .snapshots(),
      builder: (context, snap) {
        final all = (snap.data?.docs
                    .map((d) => BookingModel.fromMap(d.data(), d.id))
                    .toList() ??
                [])
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final list = all.where((b) {
          switch (_filter) {
            case 'pending':
              return b.status == BookingStatus.pending;
            case 'deposit_pending':
              return b.status == BookingStatus.approved && b.depositSubmitted;
            case 'approved':
              return b.status == BookingStatus.approved;
            case 'paid':
              return b.status == BookingStatus.paid;
            case 'active':
              return b.status == BookingStatus.active;
            case 'completed':
              return b.status == BookingStatus.completed;
            case 'cancelled':
              return b.status == BookingStatus.cancelled ||
                  b.status == BookingStatus.rejected;
            default:
              return true;
          }
        }).toList();

        return SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quản lý đơn thuê (${all.length})',
                      style: AppTheme.tabularNumber.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Text(
                      'Duyệt đơn, xem hợp đồng & đối chiếu biên bản 5 ảnh',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _tabs.map((t) {
                          final selected = _filter == t.key;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(t.label),
                              selected: selected,
                              showCheckmark: false,
                              selectedColor: AppColors.primary,
                              backgroundColor: AppColors.surfaceSoft,
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 12.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                              onSelected: (_) =>
                                  setState(() => _filter = t.key),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: !snap.hasData
                    ? const Center(child: CircularProgressIndicator())
                    : list.isEmpty
                        ? const Center(
                            child: Text(
                              'Không có đơn thuê nào trong mục này.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: list.length,
                            itemBuilder: (_, i) {
                              final b = list[i];
                              final statusColor = AppUtils.bookingStatusColor(
                                b.status,
                                depositSubmitted: b.depositSubmitted,
                              );
                              final statusBg = AppUtils.bookingStatusBg(
                                b.status,
                                depositSubmitted: b.depositSubmitted,
                              );

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.border),
                                  boxShadow: AppColors.cardShadow,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Mã đơn: ${AppUtils.bookingCode(b.id)}',
                                          style:
                                              AppTheme.tabularNumber.copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusBg,
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                          child: Text(
                                            AppUtils.bookingStatusLabel(
                                              b.status,
                                              contractSigned: b.contractSigned,
                                              depositSubmitted:
                                                  b.depositSubmitted,
                                            ),
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: statusColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${b.vehicleName} · ${b.customerName}',
                                      style: const TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(11),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceSoft,
                                        borderRadius: BorderRadius.circular(12),
                                        border:
                                            Border.all(color: AppColors.border),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${AppUtils.formatDateTime(b.startDate)} → ${AppUtils.formatDateTime(b.endDate)} (${b.totalDays} ngày)',
                                            style:
                                                AppTheme.tabularNumber.copyWith(
                                              fontSize: 12.5,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Tổng: ${AppUtils.formatVnd(b.totalPrice)} · Cọc 30%: ${AppUtils.formatVnd(b.depositAmount)} · ${b.contractSigned ? "Đã ký HĐ ✓" : "Chưa ký HĐ"}',
                                            style:
                                                AppTheme.tabularNumber.copyWith(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (b.status == BookingStatus.approved &&
                                        b.depositSubmitted) ...[
                                      const SizedBox(height: 10),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.warningBg,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: AppColors.warningBorder,
                                          ),
                                        ),
                                        child: Text(
                                          'Khách báo đã chuyển cọc ${AppUtils.formatVnd(b.depositAmount)} (VietQR MBBank · ND: COC ${AppUtils.bookingCode(b.id)}) — Cần Admin đối soát và xác nhận để mở khóa nhận xe.',
                                          style: AppTheme.tabularNumber
                                              .copyWith(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.warning,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        if (b.status ==
                                                BookingStatus.approved &&
                                            b.depositSubmitted) ...[
                                          OutlinedButton.icon(
                                            onPressed: () => _rejectDeposit(b),
                                            style: OutlinedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.errorBg,
                                              foregroundColor: AppColors.error,
                                              side: const BorderSide(
                                                color: AppColors.errorBorder,
                                              ),
                                              minimumSize: const Size(0, 44),
                                            ),
                                            icon: const Icon(
                                              Icons.close,
                                              size: 17,
                                            ),
                                            label: const Text('Chưa nhận cọc'),
                                          ),
                                          ElevatedButton.icon(
                                            onPressed: () => _confirmDeposit(b),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.success,
                                              minimumSize: const Size(0, 44),
                                            ),
                                            icon: const Icon(
                                              Icons.verified_outlined,
                                              size: 17,
                                            ),
                                            label: const Text('Xác nhận cọc'),
                                          ),
                                        ],
                                        if (b.status ==
                                            BookingStatus.pending) ...[
                                          OutlinedButton.icon(
                                            onPressed: () => _reject(b),
                                            style: OutlinedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.errorBg,
                                              foregroundColor: AppColors.error,
                                              side: const BorderSide(
                                                color: AppColors.errorBorder,
                                              ),
                                              minimumSize: const Size(0, 44),
                                            ),
                                            icon: const Icon(
                                              Icons.close,
                                              size: 17,
                                            ),
                                            label: const Text('Từ chối'),
                                          ),
                                          ElevatedButton.icon(
                                            onPressed: () => _approve(b),
                                            style: ElevatedButton.styleFrom(
                                              minimumSize: const Size(0, 44),
                                            ),
                                            icon: const Icon(
                                              Icons.check,
                                              size: 17,
                                            ),
                                            label: const Text('Duyệt đơn'),
                                          ),
                                        ],
                                        OutlinedButton.icon(
                                          onPressed: () =>
                                              _openContractModal(b),
                                          style: OutlinedButton.styleFrom(
                                            minimumSize: const Size(0, 44),
                                          ),
                                          icon: const Icon(
                                            Icons.description_outlined,
                                            size: 17,
                                            color: AppColors.primary,
                                          ),
                                          label: const Text('Xem hợp đồng'),
                                        ),
                                        OutlinedButton.icon(
                                          onPressed: () =>
                                              _openHandoverComparisonModal(b),
                                          style: OutlinedButton.styleFrom(
                                            minimumSize: const Size(0, 44),
                                          ),
                                          icon: const Icon(
                                            Icons.compare_arrows_rounded,
                                            size: 17,
                                            color: AppColors.primary,
                                          ),
                                          label: const Text(
                                            'Đối chiếu biên bản',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoKv extends StatelessWidget {
  final String k;
  final String v;

  const _InfoKv(this.k, this.v);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              '$k:',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: AppTheme.tabularNumber.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HandoverSectionCard extends StatelessWidget {
  final String title;
  final Color accent;
  final Color bg;
  final HandoverRecordModel? record;
  final void Function(String label, String url) onZoomPhoto;

  const _HandoverSectionCard({
    required this.title,
    required this.accent,
    required this.bg,
    required this.record,
    required this.onZoomPhoto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              title,
              style: TextStyle(fontWeight: FontWeight.w800, color: accent),
            ),
          ),
          const SizedBox(height: 10),
          if (record == null)
            const Text(
              'Chưa có dữ liệu biên bản cho lượt này.',
              style: TextStyle(color: AppColors.textSecondary),
            )
          else ...[
            _InfoKv('Số ODO', '${record!.odometerKm} km'),
            _InfoKv('Nhiên liệu / Pin', record!.fuelLevel),
            _InfoKv('Thời gian lập', AppUtils.formatDateTime(record!.createdAt)),
            _InfoKv(
              'Ghi chú',
              record!.notes.isEmpty ? 'Không có ghi chú' : record!.notes,
            ),
            const SizedBox(height: 10),
            const Text(
              '5 khung ảnh kiểm tra (chạm để phóng to):',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.02,
              ),
              itemBuilder: (_, idx) {
                final url = idx < record!.imageUrls.length
                    ? record!.imageUrls[idx]
                    : '';
                final label = AppConstants.handoverPhotoLabels[idx];
                return GestureDetector(
                  onTap: url.isNotEmpty ? () => onZoomPhoto(label, url) : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Expanded(
                          child: url.isNotEmpty
                              ? Image.network(
                                  url,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                )
                              : const Center(
                                  child: Icon(
                                    Icons.image_not_supported_outlined,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 3,
                          ),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

enum _StatsPeriod {
  today('Hôm nay', 1),
  days7('7 ngày', 7),
  month1('1 tháng', 30),
  month3('3 tháng', 90),
  month6('6 tháng', 180),
  year1('1 năm', 365);

  final String label;
  final int days;
  const _StatsPeriod(this.label, this.days);
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  _StatsPeriod _period = _StatsPeriod.month1;

  bool _isRevenueStatus(String status) {
    return status == BookingStatus.paid ||
        status == BookingStatus.active ||
        status == BookingStatus.completed;
  }

  List<({String label, int revenue})> _buildChartBuckets(
    List<BookingModel> bookings,
    DateTime now,
  ) {
    final buckets = <({String label, int revenue})>[];
    if (_period == _StatsPeriod.today) {
      const slices = [
        (label: '0-6h', startH: 0, endH: 6),
        (label: '6-12h', startH: 6, endH: 12),
        (label: '12-18h', startH: 12, endH: 18),
        (label: '18-24h', startH: 18, endH: 24),
      ];
      final dayStart = DateTime(now.year, now.month, now.day);
      for (final s in slices) {
        final from = dayStart.add(Duration(hours: s.startH));
        final to = dayStart.add(Duration(hours: s.endH));
        final rev = bookings
            .where(
              (b) =>
                  _isRevenueStatus(b.status) &&
                  !b.createdAt.isBefore(from) &&
                  b.createdAt.isBefore(to),
            )
            .fold<int>(0, (acc, b) => acc + b.totalPrice);
        buckets.add((label: s.label, revenue: rev));
      }
      return buckets;
    }

    const numBars = 6;
    final totalDays = _period.days;
    final stepDays = math.max(1, (totalDays / numBars).ceil());
    final periodStart = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: totalDays - 1));

    for (int i = 0; i < numBars; i++) {
      final from = periodStart.add(Duration(days: i * stepDays));
      final to = i == numBars - 1
          ? now.add(const Duration(days: 1))
          : periodStart.add(Duration(days: (i + 1) * stepDays));
      final rev = bookings
          .where(
            (b) =>
                _isRevenueStatus(b.status) &&
                !b.createdAt.isBefore(from) &&
                b.createdAt.isBefore(to),
          )
          .fold<int>(0, (acc, b) => acc + b.totalPrice);
      final label = '${from.day}/${from.month}';
      buckets.add((label: label, revenue: rev));
    }
    return buckets;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final currentStart = _period == _StatsPeriod.today
        ? DateTime(now.year, now.month, now.day)
        : DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: _period.days - 1));
    final prevStart = currentStart.subtract(Duration(days: _period.days));

    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection(AppConstants.colBookings)
            .snapshots(),
        builder: (context, bookSnap) {
          final allBookings = bookSnap.data?.docs
                  .map((d) => BookingModel.fromMap(d.data(), d.id))
                  .toList() ??
              [];

          final inPeriod = allBookings
              .where((b) => !b.createdAt.isBefore(currentStart))
              .toList();
          final prevPeriod = allBookings
              .where(
                (b) =>
                    !b.createdAt.isBefore(prevStart) &&
                    b.createdAt.isBefore(currentStart),
              )
              .toList();

          final revenueBookings =
              inPeriod.where((b) => _isRevenueStatus(b.status)).toList();
          final totalRevenue = revenueBookings.fold<int>(
            0,
            (acc, b) => acc + b.totalPrice,
          );

          final prevRevenue = prevPeriod
              .where((b) => _isRevenueStatus(b.status))
              .fold<int>(0, (acc, b) => acc + b.totalPrice);

          final double growthPct;
          if (prevRevenue == 0) {
            growthPct = totalRevenue > 0 ? 100.0 : 0.0;
          } else {
            growthPct = ((totalRevenue - prevRevenue) / prevRevenue) * 100;
          }

          final completedCount = inPeriod
              .where((b) => b.status == BookingStatus.completed)
              .length;
          final completionRate = inPeriod.isEmpty
              ? 0.0
              : (completedCount / inPeriod.length) * 100;
          final avgPerTrip = revenueBookings.isEmpty
              ? 0
              : (totalRevenue / revenueBookings.length).round();

          final chartBuckets = _buildChartBuckets(inPeriod, now);

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection(AppConstants.colVehicles)
                .snapshots(),
            builder: (context, vehSnap) {
              final vehicles = vehSnap.data?.docs
                      .map((d) => VehicleModel.fromMap(d.data(), d.id))
                      .toList() ??
                  [];
              final activeVehIds = allBookings
                  .where((b) => b.status == BookingStatus.active)
                  .map((b) => b.vehicleId)
                  .toSet();

              final rentedCount = vehicles
                  .where(
                    (v) =>
                        v.status == VehicleStatus.rented ||
                        activeVehIds.contains(v.id),
                  )
                  .length;
              final maintCount = vehicles
                  .where((v) => v.status == VehicleStatus.maintenance)
                  .length;
              final readyCount =
                  math.max(0, vehicles.length - rentedCount - maintCount);

              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(
                        bottom: BorderSide(color: AppColors.border),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Thống kê kinh doanh',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Text(
                          'Doanh thu, tăng trưởng đa kỳ & cơ cấu trạng thái đội xe',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _StatsPeriod.values.map((p) {
                              final selected = _period == p;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(p.label),
                                  selected: selected,
                                  showCheckmark: false,
                                  selectedColor: AppColors.primary,
                                  backgroundColor: AppColors.surfaceSoft,
                                  side: BorderSide(
                                    color: selected
                                        ? AppColors.primary
                                        : AppColors.border,
                                  ),
                                  labelStyle: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                  onSelected: (_) =>
                                      setState(() => _period = p),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Thẻ tổng doanh thu nền gradient Sky Blue (mẫu Trang 7 trên)
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.heroStart, AppColors.heroEnd],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.heroBorder),
                            boxShadow: AppColors.cardShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Tổng doanh thu (${_period.label})',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: growthPct >= 0
                                          ? AppColors.successBg
                                          : AppColors.errorBg,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '${growthPct >= 0 ? "+" : ""}${growthPct.toStringAsFixed(1)}% so với kỳ trước',
                                      style: AppTheme.tabularNumber.copyWith(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: growthPct >= 0
                                            ? AppColors.success
                                            : AppColors.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                AppUtils.formatVnd(totalRevenue),
                                style: AppTheme.tabularNumber.copyWith(
                                  fontSize: 27,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 3 chỉ số KPI
                        Row(
                          children: [
                            Expanded(
                              child: _KpiTile(
                                label: 'Tổng lượt thuê',
                                value: '${inPeriod.length}',
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _KpiTile(
                                label: 'Tỉ lệ hoàn thành',
                                value: '${completionRate.toStringAsFixed(0)}%',
                                color: AppColors.success,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _KpiTile(
                                label: 'TB / chuyến',
                                value: AppUtils.formatVnd(avgPerTrip),
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Biểu đồ cột động kiểu Trang 7 trên
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppColors.cardShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Biểu đồ doanh thu (${_period.label})',
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _RevenueBarChart(buckets: chartBuckets),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Cơ cấu trạng thái đội xe
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppColors.cardShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cơ cấu trạng thái đội xe (${vehicles.length} xe)',
                                style: AppTheme.tabularNumber.copyWith(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              _FleetStatusRow(
                                label: 'Sẵn sàng',
                                count: readyCount,
                                total: vehicles.length,
                                color: AppColors.success,
                              ),
                              const SizedBox(height: 10),
                              _FleetStatusRow(
                                label: 'Đang thuê',
                                count: rentedCount,
                                total: vehicles.length,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: 10),
                              _FleetStatusRow(
                                label: 'Bảo trì',
                                count: maintCount,
                                total: vehicles.length,
                                color: AppColors.warning,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.tabularNumber.copyWith(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenueBarChart extends StatelessWidget {
  final List<({String label, int revenue})> buckets;

  const _RevenueBarChart({required this.buckets});

  @override
  Widget build(BuildContext context) {
    final maxRev = buckets.fold<int>(
      0,
      (prev, e) => e.revenue > prev ? e.revenue : prev,
    );

    if (maxRev == 0) {
      return Container(
        height: 150,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'Chưa phát sinh doanh thu trong kỳ này.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return SizedBox(
      height: 175,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: buckets.map((b) {
          final isPeak = b.revenue == maxRev && maxRev > 0;
          final ratio = b.revenue / maxRev;
          final barHeight = math.max(8.0, ratio * 115.0);
          final shortLabel = b.revenue >= 1000000
              ? '${(b.revenue / 1000000).toStringAsFixed(1)}tr'
              : b.revenue > 0
                  ? '${(b.revenue / 1000).round()}k'
                  : '0';

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    shortLabel,
                    style: AppTheme.tabularNumber.copyWith(
                      fontSize: 10.5,
                      fontWeight: isPeak ? FontWeight.w800 : FontWeight.w600,
                      color: isPeak
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    height: barHeight,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: b.revenue == 0
                          ? AppColors.border
                          : isPeak
                              ? AppColors.primary
                              : AppColors.heroBorder,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    b.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.tabularNumber.copyWith(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FleetStatusRow extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _FleetStatusRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : count / total;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              '$count / $total xe (${(pct * 100).round()}%)',
              style: AppTheme.tabularNumber.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 9,
            backgroundColor: AppColors.surfaceSoft,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
