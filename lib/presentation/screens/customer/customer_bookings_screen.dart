import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../providers/auth_provider.dart';
import '../shared/support_notifications.dart';
import 'contract_payment_screens.dart';
import 'handover_emergency_screens.dart';
import 'vehicle_legal_docs_sheet.dart';

enum _BookingSort { newest, oldest, highestValue }

class CustomerBookingsScreen extends StatefulWidget {
  const CustomerBookingsScreen({super.key});

  @override
  State<CustomerBookingsScreen> createState() => _CustomerBookingsScreenState();
}

class _CustomerBookingsScreenState extends State<CustomerBookingsScreen> {
  String _selectedTab = 'all';
  _BookingSort _sort = _BookingSort.newest;

  static const List<({String key, String label})> _tabs = [
    (key: 'all', label: 'Tất cả'),
    (key: 'pending', label: 'Chờ duyệt'),
    (key: 'approved', label: 'Đã duyệt'),
    (key: 'active', label: 'Đang thuê'),
    (key: 'completed', label: 'Hoàn thành'),
    (key: 'cancelled', label: 'Đã hủy'),
  ];

  static const List<String> _reviewQuickTags = [
    'Xe sạch sẽ, thơm tho',
    'Giao xe đúng giờ',
    'Hỗ trợ nhiệt tình',
    'Xe vận hành êm ái',
    'Tiết kiệm nhiên liệu',
    'Thủ tục nhanh gọn',
  ];

  List<BookingModel> _filterAndSort(List<BookingModel> list) {
    final filtered = list.where((b) {
      switch (_selectedTab) {
        case 'pending':
          return b.status == BookingStatus.pending;
        case 'approved':
          return b.status == BookingStatus.approved ||
              b.status == BookingStatus.paid;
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

    filtered.sort((a, b) {
      switch (_sort) {
        case _BookingSort.newest:
          return b.createdAt.compareTo(a.createdAt);
        case _BookingSort.oldest:
          return a.createdAt.compareTo(b.createdAt);
        case _BookingSort.highestValue:
          return b.totalPrice.compareTo(a.totalPrice);
      }
    });
    return filtered;
  }

  Future<void> _cancelBooking(BookingModel b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hủy yêu cầu đặt xe?'),
        content: Text(
          'Bạn chắc chắn muốn hủy đơn ${AppUtils.bookingCode(b.id)} (${b.vehicleName})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xác nhận hủy'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await BookingRepository().cancelBooking(b);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã hủy yêu cầu đặt xe.')),
        );
      }
    }
  }

  Future<void> _deleteSingleBooking(BookingModel b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa đơn khỏi lịch sử?'),
        content: Text(
          'Xóa đơn ${AppUtils.bookingCode(b.id)} (${b.vehicleName}) khỏi danh sách của bạn?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa đơn'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await BookingRepository().deleteBooking(b.id);
    }
  }

  Future<void> _clearHistory(List<BookingModel> all) async {
    final removable = all
        .where(
          (b) =>
              b.status == BookingStatus.completed ||
              b.status == BookingStatus.cancelled ||
              b.status == BookingStatus.rejected,
        )
        .toList();
    if (removable.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không có đơn đã hoàn thành/hủy nào để xóa.'),
        ),
      );
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa lịch sử chuyến thuê?'),
        content: Text(
          'Thao tác này sẽ xóa ${removable.length} đơn đã hoàn thành, bị từ chối hoặc đã hủy.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa lịch sử'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await BookingRepository().clearHistoryBookings(removable);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã xóa ${removable.length} đơn lịch sử.')),
        );
      }
    }
  }

  String _ratingText(int stars) {
    switch (stars) {
      case 5:
        return 'Tuyệt vời (5/5)';
      case 4:
        return 'Rất hài lòng (4/5)';
      case 3:
        return 'Bình thường (3/5)';
      case 2:
        return 'Chưa tốt (2/5)';
      default:
        return 'Cần cải thiện (1/5)';
    }
  }

  Future<void> _openReviewDialog(BookingModel b) async {
    int rating = 5;
    final selectedTags = <String>{};
    final ctrl = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Đánh giá chuyến đi',
                        style: TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      if (b.vehicleImage.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            b.vehicleImage,
                            width: 64,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 64,
                              height: 48,
                              color: AppColors.border,
                              child: const Icon(Icons.directions_car, size: 22),
                            ),
                          ),
                        )
                      else
                        Container(
                          width: 64,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.directions_car,
                            color: AppColors.primary,
                          ),
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.vehicleName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${AppUtils.formatDate(b.startDate)} → ${AppUtils.formatDate(b.endDate)}',
                              style: AppTheme.tabularNumber.copyWith(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Trải nghiệm chuyến đi của bạn thế nào?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    return IconButton(
                      icon: Icon(
                        i < rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: AppColors.starAmber,
                        size: 36,
                      ),
                      onPressed: () => setSt(() => rating = i + 1),
                    );
                  }),
                ),
                Text(
                  _ratingText(rating),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Điểm cộng nổi bật',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _reviewQuickTags.map((tag) {
                    final selected = selectedTags.contains(tag);
                    return ChoiceChip(
                      label: Text(tag, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surfaceSoft,
                      checkmarkColor: Colors.white,
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setSt(() {
                          if (selected) {
                            selectedTags.remove(tag);
                          } else {
                            selectedTags.add(tag);
                            final current = ctrl.text.trim();
                            if (!current.contains(tag)) {
                              ctrl.text =
                                  current.isEmpty ? tag : '$current, $tag';
                            }
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Chia sẻ cảm nhận của bạn',
                    hintText: 'Xe sạch sẽ, độ êm ái, thời gian giao nhận...',
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Gửi đánh giá'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (submitted == true) {
      await BookingRepository().submitReview(
        booking: b,
        rating: rating,
        comment: ctrl.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cảm ơn bạn đã gửi đánh giá!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().currentUser!.uid;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(AppConstants.colBookings)
          .where('customerId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snap) {
        final allBookings = snap.data?.docs
                .map((d) => BookingModel.fromMap(d.data(), d.id))
                .toList() ??
            [];
        final list = _filterAndSort(allBookings);
        final hasHistory = allBookings.any(
          (b) =>
              b.status == BookingStatus.completed ||
              b.status == BookingStatus.cancelled ||
              b.status == BookingStatus.rejected,
        );

        return SafeArea(
          child: Column(
            children: [
              // Header trắng sạch theo mẫu Trang 3 trái
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Chuyến đi của tôi',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Theo dõi trạng thái, ký hợp đồng & giao nhận xe',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        NotificationBellButton(uid: uid),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _tabs.map((t) {
                          final selected = _selectedTab == t.key;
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
                                color: selected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedTab = t.key),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.sort_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<_BookingSort>(
                            value: _sort,
                            isDense: true,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: _BookingSort.newest,
                                child: Text('Sắp xếp: Mới nhất'),
                              ),
                              DropdownMenuItem(
                                value: _BookingSort.oldest,
                                child: Text('Sắp xếp: Cũ nhất'),
                              ),
                              DropdownMenuItem(
                                value: _BookingSort.highestValue,
                                child: Text('Sắp xếp: Giá trị đơn'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _sort = v);
                            },
                          ),
                        ),
                        const Spacer(),
                        if (hasHistory)
                          TextButton.icon(
                            onPressed: () => _clearHistory(allBookings),
                            icon: const Icon(
                              Icons.delete_sweep_outlined,
                              size: 18,
                              color: AppColors.error,
                            ),
                            label: const Text(
                              'Xóa lịch sử',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: !snap.hasData
                    ? const Center(child: CircularProgressIndicator())
                    : list.isEmpty
                        ? Center(
                            child: Container(
                              margin: const EdgeInsets.all(24),
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.border),
                                boxShadow: AppColors.cardShadow,
                              ),
                              child: const Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    size: 46,
                                    color: AppColors.textMuted,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Không có chuyến thuê nào trong mục này.',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: list.length,
                            itemBuilder: (context, i) {
                              final b = list[i];
                              final statusColor = AppUtils.bookingStatusColor(
                                b.status,
                                depositSubmitted: b.depositSubmitted,
                              );
                              final statusBg = AppUtils.bookingStatusBg(
                                b.status,
                                depositSubmitted: b.depositSubmitted,
                              );
                              final code = AppUtils.bookingCode(b.id);

                              return Container(
                                margin: const EdgeInsets.only(bottom: 14),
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
                                    Row(
                                      children: [
                                        Text(
                                          'Mã đơn: $code',
                                          style:
                                              AppTheme.tabularNumber.copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusBg,
                                            borderRadius:
                                                BorderRadius.circular(20),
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
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          child: b.vehicleImage.isNotEmpty
                                              ? Image.network(
                                                  b.vehicleImage,
                                                  width: 88,
                                                  height: 62,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, _, _) =>
                                                      Container(
                                                    width: 88,
                                                    height: 62,
                                                    color:
                                                        AppColors.surfaceSoft,
                                                    child: const Icon(
                                                      Icons.directions_car,
                                                      color:
                                                          AppColors.textMuted,
                                                    ),
                                                  ),
                                                )
                                              : Container(
                                                  width: 88,
                                                  height: 62,
                                                  color: AppColors.surfaceSoft,
                                                  child: const Icon(
                                                    Icons.directions_car,
                                                    color: AppColors.textMuted,
                                                  ),
                                                ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                b.vehicleName,
                                                style: const TextStyle(
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              if (b
                                                  .vehiclePlate.isNotEmpty) ...[
                                                const SizedBox(height: 4),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        AppColors.surfaceSoft,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      8,
                                                    ),
                                                    border: Border.all(
                                                      color: AppColors.border,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    b.vehiclePlate,
                                                    style: AppTheme
                                                        .tabularNumber
                                                        .copyWith(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    // Hộp lịch trình Nhận xe -> Trả xe nền #F8FAFC
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceSoft,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    const Text(
                                                      'Nhận xe',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color:
                                                            AppColors.textMuted,
                                                      ),
                                                    ),
                                                    Text(
                                                      AppUtils.formatDateTime(
                                                        b.startDate,
                                                      ),
                                                      style: AppTheme
                                                          .tabularNumber
                                                          .copyWith(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 16,
                                                color: AppColors.primary,
                                              ),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    const Text(
                                                      'Trả xe',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color:
                                                            AppColors.textMuted,
                                                      ),
                                                    ),
                                                    Text(
                                                      AppUtils.formatDateTime(
                                                        b.endDate,
                                                      ),
                                                      style: AppTheme
                                                          .tabularNumber
                                                          .copyWith(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryLight,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  '${b.totalDays} ngày thuê',
                                                  style: AppTheme.tabularNumber
                                                      .copyWith(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        AppColors.primaryDark,
                                                  ),
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                AppUtils.formatVnd(
                                                  b.totalPrice,
                                                ),
                                                style: AppTheme.tabularNumber
                                                    .copyWith(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: Text(
                                              'Tiền cọc 30%: ${AppUtils.formatVnd(b.depositAmount)}',
                                              style: AppTheme.tabularNumber
                                                  .copyWith(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (b.status == BookingStatus.approved &&
                                        b.contractSigned &&
                                        b.depositSubmitted) ...[
                                      const SizedBox(height: 8),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.warningBg,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: AppColors.warningBorder,
                                          ),
                                        ),
                                        child: const Text(
                                          'Đã gửi xác nhận chuyển khoản VietQR MBBank. Đang chờ Admin đối soát để mở khóa nút nhận xe.',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.warning,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ] else if (b.status ==
                                            BookingStatus.approved &&
                                        b.contractSigned &&
                                        !b.depositSubmitted &&
                                        b.depositRejectionReason
                                            .isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.errorBg,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: AppColors.errorBorder,
                                          ),
                                        ),
                                        child: Text(
                                          'Admin chưa xác nhận cọc: ${b.depositRejectionReason}',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.error,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                    if (b.status == BookingStatus.rejected &&
                                        b.rejectionReason.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.errorBg,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          'Lý do từ chối: ${b.rejectionReason}',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.error,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        if (b.status == BookingStatus.pending)
                                          OutlinedButton.icon(
                                            onPressed: () => _cancelBooking(b),
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                color: AppColors.errorBorder,
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.cancel_outlined,
                                              size: 18,
                                              color: AppColors.error,
                                            ),
                                            label: const Text(
                                              'Hủy yêu cầu',
                                              style: TextStyle(
                                                color: AppColors.error,
                                              ),
                                            ),
                                          ),
                                        if (b.status ==
                                                BookingStatus.approved &&
                                            !b.contractSigned) ...[
                                          ElevatedButton.icon(
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    ContractScreen(booking: b),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.draw_outlined,
                                              size: 18,
                                            ),
                                            label: const Text(
                                              'Xem & Ký hợp đồng',
                                            ),
                                          ),
                                          OutlinedButton.icon(
                                            onPressed: null,
                                            icon: const Icon(
                                              Icons.lock_outline,
                                              size: 17,
                                            ),
                                            label: const Text(
                                              'Thanh toán cọc 30%',
                                            ),
                                          ),
                                        ],
                                        if (b.status ==
                                                BookingStatus.approved &&
                                            b.contractSigned &&
                                            b.depositSubmitted) ...[
                                          OutlinedButton.icon(
                                            onPressed: null,
                                            icon: const Icon(
                                              Icons.lock_clock_outlined,
                                              size: 17,
                                            ),
                                            label: const Text(
                                              'Chờ Admin xác nhận cọc',
                                            ),
                                          ),
                                          OutlinedButton(
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    PaymentScreen(booking: b),
                                              ),
                                            ),
                                            child: const Text('Xem mã QR'),
                                          ),
                                          OutlinedButton(
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    ContractScreen(booking: b),
                                              ),
                                            ),
                                            child: const Text('Xem hợp đồng'),
                                          ),
                                        ],
                                        if (b.status ==
                                                BookingStatus.approved &&
                                            b.contractSigned &&
                                            !b.depositSubmitted) ...[
                                          ElevatedButton.icon(
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    PaymentScreen(booking: b),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.qr_code_2_rounded,
                                              size: 18,
                                            ),
                                            label: const Text(
                                              'Thanh toán cọc 30%',
                                            ),
                                          ),
                                          OutlinedButton(
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    ContractScreen(booking: b),
                                              ),
                                            ),
                                            child: const Text('Xem hợp đồng'),
                                          ),
                                        ],
                                        if (b.status == BookingStatus.paid) ...[
                                          ElevatedButton.icon(
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => HandoverScreen(
                                                  booking: b,
                                                  type: 'pickup',
                                                ),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.car_rental_rounded,
                                              size: 18,
                                            ),
                                            label: const Text(
                                              'Lập biên bản nhận xe',
                                            ),
                                          ),
                                          OutlinedButton.icon(
                                            onPressed: () =>
                                                showVehicleLegalDocsModal(
                                              context,
                                              vehicleId: b.vehicleId,
                                              vehicleName: b.vehicleName,
                                            ),
                                            icon: const Icon(
                                              Icons.description_outlined,
                                              size: 18,
                                              color: AppColors.primary,
                                            ),
                                            label: const Text('Giấy tờ xe'),
                                          ),
                                        ],
                                        if (b.status ==
                                            BookingStatus.active) ...[
                                          ElevatedButton.icon(
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => HandoverScreen(
                                                  booking: b,
                                                  type: 'return',
                                                ),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons
                                                  .assignment_turned_in_outlined,
                                              size: 18,
                                            ),
                                            label: const Text('Trả xe'),
                                          ),
                                          OutlinedButton.icon(
                                            onPressed: () =>
                                                showVehicleLegalDocsModal(
                                              context,
                                              vehicleId: b.vehicleId,
                                              vehicleName: b.vehicleName,
                                            ),
                                            icon: const Icon(
                                              Icons.description_outlined,
                                              size: 18,
                                              color: AppColors.primary,
                                            ),
                                            label: const Text('Giấy tờ xe'),
                                          ),
                                          OutlinedButton.icon(
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    EmergencyReportScreen(
                                                  booking: b,
                                                ),
                                              ),
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                color: AppColors.errorBorder,
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.gpp_maybe_outlined,
                                              size: 18,
                                              color: AppColors.error,
                                            ),
                                            label: const Text(
                                              'Báo sự cố',
                                              style: TextStyle(
                                                color: AppColors.error,
                                              ),
                                            ),
                                          ),
                                        ],
                                        if (b.status ==
                                            BookingStatus.completed) ...[
                                          if (!b.hasReviewed)
                                            OutlinedButton.icon(
                                              onPressed: () =>
                                                  _openReviewDialog(b),
                                              icon: const Icon(
                                                Icons.star_outline_rounded,
                                                size: 18,
                                                color: AppColors.starAmber,
                                              ),
                                              label: const Text('Đánh giá xe'),
                                            ),
                                          OutlinedButton.icon(
                                            onPressed: () =>
                                                _deleteSingleBooking(b),
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                color: AppColors.errorBorder,
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              size: 18,
                                              color: AppColors.error,
                                            ),
                                            label: const Text(
                                              'Xóa đơn',
                                              style: TextStyle(
                                                color: AppColors.error,
                                              ),
                                            ),
                                          ),
                                        ],
                                        if (b.status ==
                                                BookingStatus.cancelled ||
                                            b.status == BookingStatus.rejected)
                                          OutlinedButton.icon(
                                            onPressed: () =>
                                                _deleteSingleBooking(b),
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                color: AppColors.errorBorder,
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              size: 18,
                                              color: AppColors.error,
                                            ),
                                            label: const Text(
                                              'Xóa đơn',
                                              style: TextStyle(
                                                color: AppColors.error,
                                              ),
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
