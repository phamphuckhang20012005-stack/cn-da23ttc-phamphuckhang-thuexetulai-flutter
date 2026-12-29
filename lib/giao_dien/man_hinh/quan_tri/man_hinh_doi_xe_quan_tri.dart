import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/don_dat_xe_model.dart';
import '../../../du_lieu/mo_hinh/phuong_tien_model.dart';
import 'man_hinh_form_xe_quan_tri.dart';

class ManHinhDoiXeQuanTri extends StatefulWidget {
  const ManHinhDoiXeQuanTri({super.key});

  @override
  State<ManHinhDoiXeQuanTri> createState() => _AdminVehiclesScreenState();
}

class _AdminVehiclesScreenState extends State<ManHinhDoiXeQuanTri> {
  String _statusFilter = 'all';

  void _showLockedNotice(BuildContext context, PhuongTienModel v) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: MauSacUngDung.error,
        content: Text(
          'Xe ${v.name} (${v.bienSo}) đang có chuyến thuê hoạt động. Đã khóa chỉnh sửa, tạm ngưng và xóa!',
        ),
      ),
    );
  }

  Future<void> _togglePause(BuildContext context, PhuongTienModel v) async {
    final isPaused =
        !v.hienThiChoThue || v.status == TrangThaiXe.tamNgung;
    await FirebaseFirestore.instance
        .collection(HangSoUngDung.bangPhuongTien)
        .doc(v.id)
        .update(
      isPaused
          ? {
              'hien_thi_cho_thue': true,
              'trang_thai': TrangThaiXe.sanSang,
            }
          : {
              'hien_thi_cho_thue': false,
              'trang_thai': TrangThaiXe.tamNgung,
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

  void _openVehicleForm(BuildContext context, {PhuongTienModel? existing}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ManHinhFormXeQuanTri(existing: existing),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, PhuongTienModel v) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa xe khỏi đội xe?'),
        content: Text(
          'Bạn chắc chắn muốn xóa ${v.name} (${v.bienSo})? Thao tác này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: MauSacUngDung.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa xe'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await FirebaseFirestore.instance
          .collection(HangSoUngDung.bangPhuongTien)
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
      backgroundColor: MauSacUngDung.background,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(HangSoUngDung.bangDonDatXe)
              .where('trang_thai', isEqualTo: TrangThaiDon.dangThue)
              .snapshots(),
          builder: (context, activeBookSnap) {
            final activeByVehicle = <String, DonDatXeModel>{};
            for (final doc in activeBookSnap.data?.docs ?? const []) {
              final b = DonDatXeModel.tuMap(doc.data(), doc.id);
              activeByVehicle[b.maXe] = b;
            }
            final activeVehicleIds = activeByVehicle.keys.toSet();

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(HangSoUngDung.bangPhuongTien)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final all = snap.data!.docs
                    .map((d) => PhuongTienModel.tuMap(d.data(), d.id))
                    .toList();

                final list = all.where((v) {
                  final rented = v.status == TrangThaiXe.dangChoThue ||
                      activeVehicleIds.contains(v.id);
                  final paused = !v.hienThiChoThue ||
                      v.status == TrangThaiXe.tamNgung;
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
                          v.status != TrangThaiXe.dangChoThue &&
                          !activeVehicleIds.contains(v.id) &&
                          v.hienThiChoThue &&
                          v.status != TrangThaiXe.tamNgung,
                    )
                    .length;
                final rentedCount = all
                    .where(
                      (v) =>
                          v.status == TrangThaiXe.dangChoThue ||
                          activeVehicleIds.contains(v.id),
                    )
                    .length;
                final pausedCount = all
                    .where(
                      (v) =>
                          v.status != TrangThaiXe.dangChoThue &&
                          !activeVehicleIds.contains(v.id) &&
                          (!v.hienThiChoThue ||
                              v.status == TrangThaiXe.tamNgung),
                    )
                    .length;

                return Column(
                  children: [
                    // Header có nút pill "+ Thêm xe" ngay góc phải (mẫu Trang 7 dưới)
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      decoration: const BoxDecoration(
                        color: MauSacUngDung.surface,
                        border: Border(
                          bottom: BorderSide(color: MauSacUngDung.border),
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
                                      style: GiaoDienUngDung.tabularNumber.copyWith(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800,
                                        color: MauSacUngDung.textPrimary,
                                      ),
                                    ),
                                    const Text(
                                      'Khóa tự động khi xe đang cho thuê',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: MauSacUngDung.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
                                    TextStyle(color: MauSacUngDung.textSecondary),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: list.length,
                              itemBuilder: (context, i) {
                                final v = list[i];
                                final isLocked =
                                    v.status == TrangThaiXe.dangChoThue ||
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
      selectedColor: MauSacUngDung.primary,
      backgroundColor: MauSacUngDung.surfaceSoft,
      side: BorderSide(
        color: selected ? MauSacUngDung.primary : MauSacUngDung.border,
      ),
      labelStyle: GiaoDienUngDung.tabularNumber.copyWith(
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        color: selected ? Colors.white : MauSacUngDung.textSecondary,
      ),
      onSelected: (_) => setState(() => _statusFilter = key),
    );
  }
}

class _AdminVehicleCard extends StatelessWidget {
  final PhuongTienModel vehicle;
  final DonDatXeModel? activeBooking;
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
        !isLocked && (!v.hienThiChoThue || v.status == TrangThaiXe.tamNgung);

    final Color pillBg;
    final Color pillFg;
    final IconData pillIcon;
    final String pillText;

    if (isLocked) {
      pillBg = MauSacUngDung.successBg;
      pillFg = MauSacUngDung.success;
      pillIcon = Icons.event_available_outlined;
      pillText = activeBooking != null
          ? 'Đang cho thuê (${_shortDate(activeBooking!.ngayNhanXe)} - ${_shortDate(activeBooking!.ngayTraXe)})'
          : 'Đang cho thuê';
    } else if (isPaused) {
      pillBg = MauSacUngDung.warningBg;
      pillFg = MauSacUngDung.warning;
      pillIcon = Icons.pause_circle_outline_rounded;
      pillText = 'Đang tạm ngưng';
    } else {
      pillBg = MauSacUngDung.heroStart;
      pillFg = MauSacUngDung.primary;
      pillIcon = Icons.check_circle_outline_rounded;
      pillText = 'Sẵn sàng cho thuê';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MauSacUngDung.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MauSacUngDung.border),
        boxShadow: MauSacUngDung.cardShadow,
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
                        headers: TienIchUngDung.headerAnhMang,
                        width: 96,
                        height: 68,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 96,
                          height: 68,
                          color: MauSacUngDung.surfaceSoft,
                          child: const Icon(
                            Icons.directions_car,
                            color: MauSacUngDung.textMuted,
                          ),
                        ),
                      )
                    : Container(
                        width: 96,
                        height: 68,
                        color: MauSacUngDung.surfaceSoft,
                        child: const Icon(
                          Icons.directions_car,
                          color: MauSacUngDung.textMuted,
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
                        color: MauSacUngDung.textPrimary,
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
                            color: MauSacUngDung.surfaceSoft,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: MauSacUngDung.border),
                          ),
                          child: Text(
                            v.bienSo,
                            style: GiaoDienUngDung.tabularNumber.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: MauSacUngDung.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: MauSacUngDung.starAmber,
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            '${v.diemDanhGia.toStringAsFixed(1)} (${v.soChuyen} chuyến)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GiaoDienUngDung.tabularNumber.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: MauSacUngDung.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${v.seats} chỗ · ${v.loaiNhienLieu} · ${v.soGiayToPhapLy}/3 giấy tờ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GiaoDienUngDung.tabularNumber.copyWith(
                        fontSize: 11.5,
                        color: MauSacUngDung.textMuted,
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
                            style: GiaoDienUngDung.tabularNumber.copyWith(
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
                      text: TienIchUngDung.dinhDangTienVnd(v.giaThueNgay),
                      style: GiaoDienUngDung.tabularNumber.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: MauSacUngDung.textPrimary,
                      ),
                    ),
                    const TextSpan(
                      text: ' / ngày',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: MauSacUngDung.textSecondary,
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
                        isLocked ? MauSacUngDung.textMuted : MauSacUngDung.textPrimary,
                    side: BorderSide(
                      color: isLocked
                          ? MauSacUngDung.border
                          : MauSacUngDung.borderStrong,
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
                        ? MauSacUngDung.heroStart
                        : MauSacUngDung.surface,
                    foregroundColor: isLocked
                        ? MauSacUngDung.textMuted
                        : isPaused
                            ? MauSacUngDung.primary
                            : MauSacUngDung.textPrimary,
                    side: BorderSide(
                      color: isLocked
                          ? MauSacUngDung.border
                          : isPaused
                              ? MauSacUngDung.primary
                              : MauSacUngDung.borderStrong,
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
                        isLocked ? MauSacUngDung.textMuted : MauSacUngDung.error,
                    side: BorderSide(
                      color:
                          isLocked ? MauSacUngDung.border : MauSacUngDung.errorBorder,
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
