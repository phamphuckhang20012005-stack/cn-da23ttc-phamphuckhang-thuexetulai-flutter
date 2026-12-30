import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/don_dat_xe_model.dart';
import '../../../du_lieu/mo_hinh/danh_gia_model.dart';
import '../../../du_lieu/mo_hinh/phuong_tien_model.dart';
import '../../../du_lieu/kho_du_lieu/kho_don_dat_xe.dart';
import '../../quan_ly_trang_thai/bo_quan_ly_xac_thuc.dart';
import 'man_hinh_dat_xe.dart';
import 'hop_thoai_giay_to_xe.dart';
import 'man_hinh_ban_do_xe.dart';

class ManHinhChiTietXe extends StatefulWidget {
  final PhuongTienModel vehicle;
  final DateTime? initialStart;
  final DateTime? initialEnd;

  const ManHinhChiTietXe({
    super.key,
    required this.vehicle,
    this.initialStart,
    this.initialEnd,
  });

  @override
  State<ManHinhChiTietXe> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<ManHinhChiTietXe> {
  late DateTime _startDateTime;
  late DateTime _endDateTime;
  int _currentImage = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day, 8, 0)
        .add(const Duration(days: 1));
    _startDateTime = widget.initialStart ?? tomorrow;
    _endDateTime =
        widget.initialEnd ?? _startDateTime.add(const Duration(days: 2));
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 180)),
      initialDateRange: DateTimeRange(
        start: DateTime(
          _startDateTime.year,
          _startDateTime.month,
          _startDateTime.day,
        ),
        end: DateTime(
          _endDateTime.year,
          _endDateTime.month,
          _endDateTime.day,
        ),
      ),
    );
    if (picked == null) return;
    setState(() {
      _startDateTime = DateTime(
        picked.start.year,
        picked.start.month,
        picked.start.day,
        _startDateTime.hour,
        _startDateTime.minute,
      );
      var end = DateTime(
        picked.end.year,
        picked.end.month,
        picked.end.day,
        _endDateTime.hour,
        _endDateTime.minute,
      );
      if (!end.isAfter(_startDateTime)) {
        end = _startDateTime.add(const Duration(days: 1));
      }
      _endDateTime = end;
    });
  }

  Future<void> _toggleFavorite(String uid, bool isFav) async {
    final ref = FirebaseFirestore.instance
        .collection(HangSoUngDung.bangXeYeuThich)
        .doc('${uid}_${widget.vehicle.id}');
    if (isFav) {
      await ref.delete();
    } else {
      await ref.set({
        'ma_nguoi_dung': uid,
        'ma_xe': widget.vehicle.id,
        'ngay_tao': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<BoQuanLyXacThuc>().nguoiDungHienTai!.uid;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(HangSoUngDung.bangPhuongTien)
          .doc(widget.vehicle.id)
          .snapshots(),
      builder: (context, vehSnap) {
        final v = (vehSnap.data != null && vehSnap.data!.data() != null)
            ? PhuongTienModel.tuMap(vehSnap.data!.data()!, vehSnap.data!.id)
            : widget.vehicle;
        final days = TienIchUngDung.tinhSoNgayThue(_startDateTime, _endDateTime);
        final total = days * v.giaThueNgay;
        final deposit = (total * 0.3).round();
        final remaining = total - deposit;
        final images = v.imageUrls;

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(HangSoUngDung.bangXeYeuThich)
              .doc('${uid}_${v.id}')
              .snapshots(),
          builder: (context, favSnap) {
            final isFav = favSnap.data?.exists ?? false;

            return StreamBuilder<List<DonDatXeModel>>(
              stream: KhoDonDatXe().theoDoiLichDaKhoaCuaXe(v.id),
              builder: (context, lockedSnap) {
                final lockedList = lockedSnap.data ?? [];
                final canViewLegalDocs = lockedList.any(
                  (b) =>
                      b.maKhachHang == uid &&
                      (b.status == TrangThaiDon.daCoc ||
                          b.status == TrangThaiDon.dangThue),
                );
                final hasConflict = lockedList.any(
                  (b) => TienIchUngDung.kiemTraTrungKhoangNgay(
                    _startDateTime,
                    _endDateTime,
                    b.ngayNhanXe,
                    b.ngayTraXe,
                  ),
                );

                return Scaffold(
              backgroundColor: MauSacUngDung.background,
              appBar: AppBar(
                title: const Text('Chi tiết xe'),
                actions: [
                  IconButton(
                    tooltip: 'Yêu thích',
                    onPressed: () => _toggleFavorite(uid, isFav),
                    icon: Icon(
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFav ? MauSacUngDung.error : MauSacUngDung.textPrimary,
                    ),
                  ),
                ],
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
                children: [
                  // Carousel ảnh bo góc lớn + badge đếm 1/N
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox(
                      height: 230,
                      child: Stack(
                        children: [
                          if (images.isNotEmpty)
                            PageView.builder(
                              itemCount: images.length,
                              onPageChanged: (i) =>
                                  setState(() => _currentImage = i),
                              itemBuilder: (_, i) => Image.network(
                                images[i],
                                headers: TienIchUngDung.headerAnhMang,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  color: MauSacUngDung.surfaceSoft,
                                  child: const Icon(
                                    Icons.directions_car,
                                    size: 56,
                                    color: MauSacUngDung.textMuted,
                                  ),
                                ),
                              ),
                            )
                          else
                            Container(
                              color: MauSacUngDung.surface,
                              child: const Center(
                                child: Icon(
                                  Icons.directions_car,
                                  size: 56,
                                  color: MauSacUngDung.textMuted,
                                ),
                              ),
                            ),
                          if (images.length > 1)
                            Positioned(
                              bottom: 12,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  images.length,
                                  (i) => Container(
                                    width: i == _currentImage ? 18 : 7,
                                    height: 7,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: i == _currentImage
                                          ? Colors.white
                                          : Colors.white60,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            bottom: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                '${images.isEmpty ? 0 : _currentImage + 1}/${images.length}',
                                style: GiaoDienUngDung.tabularNumber.copyWith(
                                  color: MauSacUngDung.textPrimary,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Thẻ tên xe + sao + địa điểm + lưới 2 cột thông số
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: MauSacUngDung.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: MauSacUngDung.border),
                      boxShadow: MauSacUngDung.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          v.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: MauSacUngDung.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 17,
                              color: MauSacUngDung.starAmber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${v.diemDanhGia.toStringAsFixed(1)} (${v.soChuyen} chuyến)',
                              style: GiaoDienUngDung.tabularNumber.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: MauSacUngDung.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: MauSacUngDung.primaryLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${TienIchUngDung.dinhDangTienVnd(v.giaThueNgay)} / ngày',
                                style: GiaoDienUngDung.tabularNumber.copyWith(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: MauSacUngDung.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ManHinhBanDoXe(focusVehicle: v),
                            ),
                          ),
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 18,
                                  color: MauSacUngDung.primary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    v.address,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: MauSacUngDung.textSecondary,
                                    ),
                                  ),
                                ),
                                const Text(
                                  'Xem bản đồ',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: MauSacUngDung.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 12),
                        // Lưới 2 cột thông số kỹ thuật theo mẫu Trang 2 trái
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 2.8,
                          children: [
                            _SpecTile(
                              icon: Icons.settings_outlined,
                              label: 'Hộp số',
                              value: v.hopSo,
                            ),
                            _SpecTile(
                              icon: Icons.event_seat_outlined,
                              label: 'Số chỗ',
                              value: '${v.seats} chỗ',
                            ),
                            _SpecTile(
                              icon: Icons.local_gas_station_outlined,
                              label: 'Nhiên liệu',
                              value: v.loaiNhienLieu,
                            ),
                            _SpecTile(
                              icon: Icons.speed_outlined,
                              label: 'Mức tiêu thụ',
                              value: v.mucTieuThu,
                            ),
                            _SpecTile(
                              icon: Icons.confirmation_number_outlined,
                              label: 'Biển số',
                              value: v.bienSo,
                            ),
                          ],
                        ),
                        if (v.description.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          const Text(
                            'Mô tả xe',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: MauSacUngDung.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            v.description,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: MauSacUngDung.textSecondary,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (v.amenities.isNotEmpty || v.rules.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: MauSacUngDung.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: MauSacUngDung.border),
                        boxShadow: MauSacUngDung.cardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (v.amenities.isNotEmpty) ...[
                            const Text(
                              'Tiện nghi xe',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: MauSacUngDung.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: v.amenities
                                  .map(
                                    (item) => _FeatureChip(
                                      icon: _amenityIcon(item),
                                      label: item,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          if (v.amenities.isNotEmpty &&
                              v.rules.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            const Divider(),
                            const SizedBox(height: 12),
                          ],
                          if (v.rules.isNotEmpty) ...[
                            const Text(
                              'Quy định sử dụng xe',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: MauSacUngDung.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: v.rules
                                  .map(
                                    (item) => _FeatureChip(
                                      icon: _ruleIcon(item),
                                      label: item,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Giấy tờ pháp lý xe (chỉ mở cho khách đã thuê)
                  Container(
                    padding: const EdgeInsets.all(16),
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
                          children: [
                            const Expanded(
                              child: Text(
                                'Giấy tờ pháp lý xe',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: MauSacUngDung.textPrimary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: canViewLegalDocs
                                    ? MauSacUngDung.successBg
                                    : MauSacUngDung.surfaceSoft,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: canViewLegalDocs
                                      ? MauSacUngDung.successBorder
                                      : MauSacUngDung.border,
                                ),
                              ),
                              child: Text(
                                canViewLegalDocs ? 'Đã mở khóa' : 'Bảo mật',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: canViewLegalDocs
                                      ? MauSacUngDung.success
                                      : MauSacUngDung.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (!canViewLegalDocs)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: MauSacUngDung.surfaceSoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: MauSacUngDung.border),
                            ),
                            child: const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.lock_outline_rounded,
                                  size: 19,
                                  color: MauSacUngDung.textSecondary,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Giấy đăng ký xe (Cà vẹt), Đăng kiểm và Bảo hiểm dân sự chỉ hiển thị khi bạn đã hoàn tất đặt cọc và thuê xe này.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: MauSacUngDung.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          _LegalDocViewRow(
                            icon: Icons.description_outlined,
                            title: 'Giấy đăng ký xe (Cà vẹt)',
                            url: v.anhCaVet,
                          ),
                          const SizedBox(height: 8),
                          _LegalDocViewRow(
                            icon: Icons.fact_check_outlined,
                            title: 'Giấy chứng nhận đăng kiểm',
                            url: v.anhDangKiem,
                          ),
                          const SizedBox(height: 8),
                          _LegalDocViewRow(
                            icon: Icons.policy_outlined,
                            title: 'Bảo hiểm dân sự bắt buộc',
                            url: v.anhBaoHiem,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Lịch xe đã được đặt & Kiểm tra trùng lịch
                  Container(
                    padding: const EdgeInsets.all(16),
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Lịch xe đã được đặt',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: MauSacUngDung.textPrimary,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _pickDateRange,
                              icon: const Icon(Icons.date_range, size: 17),
                              label: const Text('Đổi ngày'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (lockedList.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: MauSacUngDung.successBg,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: MauSacUngDung.successBorder),
                            ),
                            child: const Text(
                              'Xe hiện chưa có lịch đặt nào bị khóa.',
                              style: TextStyle(
                                fontSize: 13,
                                color: MauSacUngDung.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: lockedList.map((b) {
                              final overlap = TienIchUngDung.kiemTraTrungKhoangNgay(
                                _startDateTime,
                                _endDateTime,
                                b.ngayNhanXe,
                                b.ngayTraXe,
                              );
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: overlap
                                      ? MauSacUngDung.errorBg
                                      : MauSacUngDung.surfaceSoft,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: overlap
                                        ? MauSacUngDung.errorBorder
                                        : MauSacUngDung.border,
                                  ),
                                ),
                                child: Text(
                                  '${TienIchUngDung.dinhDangNgay(b.ngayNhanXe)} → ${TienIchUngDung.dinhDangNgay(b.ngayTraXe)}',
                                  style: GiaoDienUngDung.tabularNumber.copyWith(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: overlap
                                        ? MauSacUngDung.error
                                        : MauSacUngDung.textPrimary,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: hasConflict
                                ? MauSacUngDung.errorBg
                                : MauSacUngDung.heroEnd,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: hasConflict
                                  ? MauSacUngDung.errorBorder
                                  : MauSacUngDung.heroBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                hasConflict
                                    ? Icons.event_busy_rounded
                                    : Icons.event_available_rounded,
                                color: hasConflict
                                    ? MauSacUngDung.error
                                    : MauSacUngDung.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      hasConflict
                                          ? 'Trùng lịch với đơn đã được duyệt/đang chạy'
                                          : 'Lịch của bạn hợp lệ & sẵn sàng đặt',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: hasConflict
                                            ? MauSacUngDung.error
                                            : MauSacUngDung.primaryDark,
                                      ),
                                    ),
                                    Text(
                                      '${TienIchUngDung.dinhDangNgayGio(_startDateTime)} → ${TienIchUngDung.dinhDangNgayGio(_endDateTime)} ($days ngày)',
                                      style: GiaoDienUngDung.tabularNumber.copyWith(
                                        fontSize: 12,
                                        color: MauSacUngDung.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Bảng tính tiền chi tiết
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: MauSacUngDung.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: MauSacUngDung.border),
                      boxShadow: MauSacUngDung.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bảng tính chi phí dự kiến',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: MauSacUngDung.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _PriceRow(
                          label:
                              '${TienIchUngDung.dinhDangTienVnd(v.giaThueNgay)} × $days ngày',
                          value: TienIchUngDung.dinhDangTienVnd(total),
                          bold: true,
                        ),
                        const SizedBox(height: 8),
                        _PriceRow(
                          label: 'Tiền đặt cọc (30%)',
                          value: TienIchUngDung.dinhDangTienVnd(deposit),
                          valueColor: MauSacUngDung.primary,
                          bold: true,
                        ),
                        const SizedBox(height: 8),
                        _PriceRow(
                          label: 'Thanh toán khi nhận xe (70%)',
                          value: TienIchUngDung.dinhDangTienVnd(remaining),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Đánh giá khách thuê
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: MauSacUngDung.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: MauSacUngDung.border),
                      boxShadow: MauSacUngDung.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Đánh giá từ khách thuê',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: MauSacUngDung.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance
                              .collection(HangSoUngDung.bangDanhGia)
                              .where('ma_xe', isEqualTo: v.id)
                              .snapshots(),
                          builder: (context, snap) {
                            final reviews = snap.data?.docs
                                    .map(
                                      (d) =>
                                          DanhGiaModel.tuMap(d.data(), d.id),
                                    )
                                    .toList() ??
                                [];
                            reviews.sort(
                              (a, b) => b.createdAt.compareTo(a.createdAt),
                            );
                            if (reviews.isEmpty) {
                              return const Text(
                                'Chưa có đánh giá nào cho xe này.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: MauSacUngDung.textSecondary,
                                ),
                              );
                            }
                            return Column(
                              children: reviews.map((r) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: MauSacUngDung.surfaceSoft,
                                      borderRadius: BorderRadius.circular(14),
                                      border:
                                          Border.all(color: MauSacUngDung.border),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                r.tenKhachHang,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: MauSacUngDung.textPrimary,
                                                ),
                                              ),
                                            ),
                                            Row(
                                              children: List.generate(
                                                r.rating,
                                                (_) => const Icon(
                                                  Icons.star_rounded,
                                                  size: 15,
                                                  color: MauSacUngDung.starAmber,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (r.comment.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            r.comment,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: MauSacUngDung.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: SafeArea(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: const BoxDecoration(
                    color: MauSacUngDung.surface,
                    border: Border(top: BorderSide(color: MauSacUngDung.border)),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x0F0F172A),
                        blurRadius: 12,
                        offset: Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tổng ($days ngày)',
                              style: const TextStyle(
                                fontSize: 12,
                                color: MauSacUngDung.textSecondary,
                              ),
                            ),
                            Text(
                              TienIchUngDung.dinhDangTienVnd(total),
                              style: GiaoDienUngDung.tabularNumber.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: MauSacUngDung.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: hasConflict
                              ? null
                              : () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ManHinhDatXe(
                                        vehicle: v,
                                        initialStart: _startDateTime,
                                        initialEnd: _endDateTime,
                                      ),
                                    ),
                                  ),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: Text(
                            hasConflict ? 'Đang trùng lịch' : 'Đặt xe ngay',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
              },
            );
          },
        );
      },
    );
  }
}

IconData _amenityIcon(String label) {
  final lower = label.toLowerCase();
  if (lower.contains('gps') || lower.contains('bản đồ')) {
    return Icons.location_on_outlined;
  }
  if (lower.contains('360')) return Icons.threesixty_rounded;
  if (lower.contains('etc') || lower.contains('thu phí')) {
    return Icons.credit_card_outlined;
  }
  if (lower.contains('bluetooth')) return Icons.bluetooth_rounded;
  if (lower.contains('sạc')) return Icons.power_outlined;
  if (lower.contains('camera') || lower.contains('hành trình')) {
    return Icons.videocam_outlined;
  }
  if (lower.contains('cảm biến')) return Icons.sensors_rounded;
  if (lower.contains('carplay') ||
      lower.contains('android') ||
      lower.contains('màn hình')) {
    return Icons.smartphone_rounded;
  }
  if (lower.contains('cửa sổ')) return Icons.wb_sunny_outlined;
  if (lower.contains('lốp')) return Icons.tire_repair_outlined;
  return Icons.check_circle_outline_rounded;
}

IconData _ruleIcon(String label) {
  final lower = label.toLowerCase();
  if (lower.contains('hút thuốc') || lower.contains('thuốc lá')) {
    return Icons.smoke_free_rounded;
  }
  if (lower.contains('thú cưng') || lower.contains('vật nuôi')) {
    return Icons.pets_rounded;
  }
  if (lower.contains('ăn') || lower.contains('uống') || lower.contains('mùi')) {
    return Icons.no_food_outlined;
  }
  if (lower.contains('vệ sinh') || lower.contains('sạch')) {
    return Icons.cleaning_services_outlined;
  }
  if (lower.contains('tải') || lower.contains('hàng')) {
    return Icons.luggage_outlined;
  }
  if (lower.contains('sửa')) return Icons.build_outlined;
  return Icons.info_outline_rounded;
}

class _LegalDocViewRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String url;

  const _LegalDocViewRow({
    required this.icon,
    required this.title,
    required this.url,
  });

  @override
  Widget build(BuildContext context) {
    final hasUrl = url.trim().isNotEmpty;
    return Material(
      color: MauSacUngDung.surfaceSoft,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: hasUrl
            ? () => hienThiPhongToGiayTo(
                  context,
                  title: title,
                  imageUrl: url,
                )
            : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasUrl ? MauSacUngDung.heroBorder : MauSacUngDung.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: hasUrl ? MauSacUngDung.primary : MauSacUngDung.textMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
              ),
              if (hasUrl)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Xem ảnh',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: MauSacUngDung.primaryDark,
                    ),
                  ),
                )
              else
                const Text(
                  'Chưa cập nhật',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: MauSacUngDung.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: MauSacUngDung.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MauSacUngDung.borderStrong),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: MauSacUngDung.textPrimary),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: MauSacUngDung.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SpecTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: MauSacUngDung.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MauSacUngDung.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: MauSacUngDung.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: MauSacUngDung.textMuted,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GiaoDienUngDung.tabularNumber.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _PriceRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            color: bold ? MauSacUngDung.textPrimary : MauSacUngDung.textSecondary,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: GiaoDienUngDung.tabularNumber.copyWith(
            fontSize: 14.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor ?? MauSacUngDung.textPrimary,
          ),
        ),
      ],
    );
  }
}
