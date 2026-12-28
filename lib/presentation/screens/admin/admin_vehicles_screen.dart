import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/seeds/vehicle_seed_data.dart';
import 'admin_vehicle_form_screen.dart';

class AdminVehiclesScreen extends StatefulWidget {
  const AdminVehiclesScreen({super.key});

  @override
  State<AdminVehiclesScreen> createState() => _AdminVehiclesScreenState();
}

class _AdminVehiclesScreenState extends State<AdminVehiclesScreen> {
  String _statusFilter = 'all';
  bool _seeding = false;

  Future<void> _confirmResetAndSeed30(
    BuildContext context,
    int existingCount,
    int rentedCount,
  ) async {
    bool forceDeleteAll = false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('Làm mới 30 xe chuẩn?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Thao tác này sẽ xóa dữ liệu xe cũ ($existingCount xe hiện tại) và nạp mới 30 dòng xe phổ biến tại Việt Nam (VinFast, Toyota, Hyundai, Mitsubishi, Kia, Honda, Mazda, Ford) ở khu vực TP. Vĩnh Long.',
                style: const TextStyle(fontSize: 13.5, height: 1.4),
              ),
              if (rentedCount > 0) ...[
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.warningBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.warningBorder),
                  ),
                  child: CheckboxListTile(
                    value: forceDeleteAll,
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                    dense: true,
                    activeColor: AppColors.error,
                    title: Text(
                      'Xóa luôn $rentedCount xe đang ở trạng thái thuê (dọn sạch dữ liệu test)',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    onChanged: (v) =>
                        setSt(() => forceDeleteAll = v ?? false),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Xóa cũ & Nạp 30 xe'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _seeding = true);
    try {
      final result = await VehicleSeedData.resetAndSeed30Vehicles(
        forceDeleteAll: forceDeleteAll,
      );
      if (context.mounted) {
        final keptText = result.keptRented > 0
            ? ' (giữ lại ${result.keptRented} xe đang thuê)'
            : '';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.success,
            content: Text(
              'Đã xóa ${result.deleted} xe cũ$keptText và nạp ${result.created} xe chuẩn!',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.error,
            content: Text('Lỗi làm mới đội xe: $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  void _showLockedNotice(BuildContext context, VehicleModel v) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.error,
        content: Text(
          'Xe ${v.name} (${v.licensePlate}) đang có chuyến thuê hoạt động. Đã khóa chỉnh sửa, tạm ngưng và xóa!',
        ),
      ),
    );
  }

  Future<void> _togglePause(BuildContext context, VehicleModel v) async {
    final isPaused =
        !v.visibleForRent || v.status == VehicleStatus.maintenance;
    await FirebaseFirestore.instance
        .collection(AppConstants.colVehicles)
        .doc(v.id)
        .update(
      isPaused
          ? {
              'visibleForRent': true,
              'status': VehicleStatus.available,
            }
          : {
              'visibleForRent': false,
              'status': VehicleStatus.maintenance,
            },
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPaused
                ? 'Đã mở lại cho thuê ${v.name}.'
                : 'Đã tạm ngưng cho thuê ${v.name}.',
          ),
        ),
      );
    }
  }

  void _openVehicleForm(BuildContext context, {VehicleModel? existing}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminVehicleFormScreen(existing: existing),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, VehicleModel v) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa xe khỏi đội xe?'),
        content: Text(
          'Bạn chắc chắn muốn xóa ${v.name} (${v.licensePlate})? Thao tác này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa xe'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await FirebaseFirestore.instance
          .collection(AppConstants.colVehicles)
          .doc(v.id)
          .delete();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã xóa ${v.name} khỏi đội xe.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(AppConstants.colBookings)
              .where('status', isEqualTo: BookingStatus.active)
              .snapshots(),
          builder: (context, activeBookSnap) {
            final activeByVehicle = <String, BookingModel>{};
            for (final doc in activeBookSnap.data?.docs ?? const []) {
              final b = BookingModel.fromMap(doc.data(), doc.id);
              activeByVehicle[b.vehicleId] = b;
            }
            final activeVehicleIds = activeByVehicle.keys.toSet();

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(AppConstants.colVehicles)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final all = snap.data!.docs
                    .map((d) => VehicleModel.fromMap(d.data(), d.id))
                    .toList();

                final list = all.where((v) {
                  final rented = v.status == VehicleStatus.rented ||
                      activeVehicleIds.contains(v.id);
                  final paused = !v.visibleForRent ||
                      v.status == VehicleStatus.maintenance;
                  switch (_statusFilter) {
                    case 'available':
                      return !rented && !paused;
                    case 'rented':
                      return rented;
                    case 'maintenance':
                      return !rented && paused;
                    default:
                      return true;
                  }
                }).toList();

                final readyCount = all
                    .where(
                      (v) =>
                          v.status != VehicleStatus.rented &&
                          !activeVehicleIds.contains(v.id) &&
                          v.visibleForRent &&
                          v.status != VehicleStatus.maintenance,
                    )
                    .length;
                final rentedCount = all
                    .where(
                      (v) =>
                          v.status == VehicleStatus.rented ||
                          activeVehicleIds.contains(v.id),
                    )
                    .length;
                final pausedCount = all
                    .where(
                      (v) =>
                          v.status != VehicleStatus.rented &&
                          !activeVehicleIds.contains(v.id) &&
                          (!v.visibleForRent ||
                              v.status == VehicleStatus.maintenance),
                    )
                    .length;

                return Column(
                  children: [
                    // Header có nút pill "+ Thêm xe" ngay góc phải (mẫu Trang 7 dưới)
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        border: Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Đội xe (${all.length})',
                                      style: AppTheme.tabularNumber.copyWith(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const Text(
                                      'Khóa tự động khi xe đang cho thuê',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton.outlined(
                                tooltip: 'Xóa xe cũ & nạp 30 xe chuẩn',
                                onPressed: _seeding
                                    ? null
                                    : () => _confirmResetAndSeed30(
                                          context,
                                          all.length,
                                          rentedCount,
                                        ),
                                style: IconButton.styleFrom(
                                  minimumSize: const Size(44, 44),
                                  side: const BorderSide(
                                    color: AppColors.borderStrong,
                                  ),
                                ),
                                icon: _seeding
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.auto_fix_high_rounded,
                                        size: 20,
                                        color: AppColors.primary,
                                      ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: () => _openVehicleForm(context),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                ),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Thêm xe'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _tabChip('all', 'Tất cả (${all.length})'),
                                const SizedBox(width: 8),
                                _tabChip('available', 'Sẵn sàng ($readyCount)'),
                                const SizedBox(width: 8),
                                _tabChip('rented', 'Đang thuê ($rentedCount)'),
                                const SizedBox(width: 8),
                                _tabChip(
                                  'maintenance',
                                  'Tạm ngưng ($pausedCount)',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: list.isEmpty
                          ? const Center(
                              child: Text(
                                'Không có xe nào trong mục này.',
                                style:
                                    TextStyle(color: AppColors.textSecondary),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: list.length,
                              itemBuilder: (context, i) {
                                final v = list[i];
                                final isLocked =
                                    v.status == VehicleStatus.rented ||
                                    activeVehicleIds.contains(v.id);

                                return _AdminVehicleCard(
                                  vehicle: v,
                                  activeBooking: activeByVehicle[v.id],
                                  isLocked: isLocked,
                                  onEdit: () {
                                    if (isLocked) {
                                      _showLockedNotice(context, v);
                                      return;
                                    }
                                    _openVehicleForm(context, existing: v);
                                  },
                                  onTogglePause: () {
                                    if (isLocked) {
                                      _showLockedNotice(context, v);
                                      return;
                                    }
                                    _togglePause(context, v);
                                  },
                                  onDelete: () {
                                    if (isLocked) {
                                      _showLockedNotice(context, v);
                                      return;
                                    }
                                    _confirmDelete(context, v);
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _tabChip(String key, String label) {
    final selected = _statusFilter == key;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surfaceSoft,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      labelStyle: AppTheme.tabularNumber.copyWith(
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        color: selected ? Colors.white : AppColors.textSecondary,
      ),
      onSelected: (_) => setState(() => _statusFilter = key),
    );
  }
}

class _AdminVehicleCard extends StatelessWidget {
  final VehicleModel vehicle;
  final BookingModel? activeBooking;
  final bool isLocked;
  final VoidCallback onEdit;
  final VoidCallback onTogglePause;
  final VoidCallback onDelete;

  const _AdminVehicleCard({
    required this.vehicle,
    required this.activeBooking,
    required this.isLocked,
    required this.onEdit,
    required this.onTogglePause,
    required this.onDelete,
  });

  String _shortDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m';
  }

  @override
  Widget build(BuildContext context) {
    final v = vehicle;
    final isPaused =
        !isLocked && (!v.visibleForRent || v.status == VehicleStatus.maintenance);

    final Color pillBg;
    final Color pillFg;
    final IconData pillIcon;
    final String pillText;

    if (isLocked) {
      pillBg = AppColors.successBg;
      pillFg = AppColors.success;
      pillIcon = Icons.event_available_outlined;
      pillText = activeBooking != null
          ? 'Đang cho thuê (${_shortDate(activeBooking!.startDate)} - ${_shortDate(activeBooking!.endDate)})'
          : 'Đang cho thuê';
    } else if (isPaused) {
      pillBg = AppColors.warningBg;
      pillFg = AppColors.warning;
      pillIcon = Icons.pause_circle_outline_rounded;
      pillText = 'Đang tạm ngưng';
    } else {
      pillBg = AppColors.heroStart;
      pillFg = AppColors.primary;
      pillIcon = Icons.check_circle_outline_rounded;
      pillText = 'Sẵn sàng cho thuê';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: v.imageUrls.isNotEmpty
                    ? Image.network(
                        v.imageUrls.first,
                        width: 96,
                        height: 68,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 96,
                          height: 68,
                          color: AppColors.surfaceSoft,
                          child: const Icon(
                            Icons.directions_car,
                            color: AppColors.textMuted,
                          ),
                        ),
                      )
                    : Container(
                        width: 96,
                        height: 68,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      v.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSoft,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            v.licensePlate,
                            style: AppTheme.tabularNumber.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: AppColors.starAmber,
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            '${v.ratingAvg.toStringAsFixed(1)} (${v.tripCount} chuyến)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.tabularNumber.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${v.seats} chỗ · ${v.fuelType} · ${v.legalDocCount}/3 giấy tờ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.tabularNumber.copyWith(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(pillIcon, size: 15, color: pillFg),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            pillText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.tabularNumber.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: pillFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: AppUtils.formatVnd(v.pricePerDay),
                      style: AppTheme.tabularNumber.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const TextSpan(
                      text: ' / ngày',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onEdit,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    foregroundColor:
                        isLocked ? AppColors.textMuted : AppColors.textPrimary,
                    side: BorderSide(
                      color: isLocked
                          ? AppColors.border
                          : AppColors.borderStrong,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isLocked) ...[
                        const Icon(Icons.lock_outline, size: 14),
                        const SizedBox(width: 4),
                      ],
                      const Flexible(
                        child: Text(
                          'Chỉnh sửa',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: onTogglePause,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: !isLocked && isPaused
                        ? AppColors.heroStart
                        : AppColors.surface,
                    foregroundColor: isLocked
                        ? AppColors.textMuted
                        : isPaused
                            ? AppColors.primary
                            : AppColors.textPrimary,
                    side: BorderSide(
                      color: isLocked
                          ? AppColors.border
                          : isPaused
                              ? AppColors.primary
                              : AppColors.borderStrong,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isLocked) ...[
                        const Icon(Icons.lock_outline, size: 14),
                        const SizedBox(width: 4),
                      ],
                      Flexible(
                        child: Text(
                          isPaused ? 'Mở lại' : 'Tạm ngưng',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: onDelete,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    foregroundColor:
                        isLocked ? AppColors.textMuted : AppColors.error,
                    side: BorderSide(
                      color:
                          isLocked ? AppColors.border : AppColors.errorBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isLocked) ...[
                        const Icon(Icons.lock_outline, size: 14),
                        const SizedBox(width: 4),
                      ],
                      const Flexible(
                        child: Text(
                          'Xóa',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
