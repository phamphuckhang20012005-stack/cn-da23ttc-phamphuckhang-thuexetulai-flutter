import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/don_dat_xe_model.dart';
import '../../../du_lieu/mo_hinh/banner_trang_chu_model.dart';
import '../../../du_lieu/mo_hinh/phuong_tien_model.dart';
import '../../quan_ly_trang_thai/bo_quan_ly_xac_thuc.dart';
import '../dung_chung/man_hinh_ho_tro_thong_bao.dart';
import 'man_hinh_hop_dong_thanh_toan.dart';
import 'man_hinh_xe_yeu_thich.dart';
import 'man_hinh_ban_giao_su_co.dart';
import 'man_hinh_xac_thuc_kyc.dart';
import 'man_hinh_chi_tiet_xe.dart';
import 'man_hinh_ban_do_xe.dart';

class ManHinhTrangChuKhach extends StatefulWidget {
  final VoidCallback onOpenExplore;
  final VoidCallback onOpenBookings;

  const ManHinhTrangChuKhach({
    super.key,
    required this.onOpenExplore,
    required this.onOpenBookings,
  });

  @override
  State<ManHinhTrangChuKhach> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<ManHinhTrangChuKhach> {
  String _quickFilter = 'Tất cả';

  static const List<String> _quickFilters = [
    'Tất cả',
    '4 chỗ',
    '5 chỗ',
    '7 chỗ',
    'Xe điện',
  ];

  DonDatXeModel? _pickAttentionBooking(List<DonDatXeModel> bookings) {
    final sorted = [...bookings]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    for (final status in [
      TrangThaiDon.daDuyet,
      TrangThaiDon.daCoc,
      TrangThaiDon.dangThue,
      TrangThaiDon.choDuyet,
    ]) {
      final found = sorted.where((b) => b.status == status).toList();
      if (found.isNotEmpty) return found.first;
    }
    return null;
  }

  void _openEmergencyFlow(BuildContext context, List<DonDatXeModel> bookings) {
    final activeOrPaid = bookings
        .where(
          (b) =>
              b.status == TrangThaiDon.dangThue ||
              b.status == TrangThaiDon.daCoc,
        )
        .toList();
    if (activeOrPaid.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ManHinhBaoSuCo(booking: activeOrPaid.first),
        ),
      );
      return;
    }
    if (bookings.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ManHinhBaoSuCo(booking: bookings.first),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ManHinhBaoSuCo()),
    );
  }

  bool _matchesQuickFilter(PhuongTienModel v) {
    switch (_quickFilter) {
      case '4 chỗ':
        return v.seats == 4;
      case '5 chỗ':
        return v.seats == 5;
      case '7 chỗ':
        return v.seats == 7;
      case 'Xe điện':
        return v.loaiNhienLieu.toLowerCase().contains('điện');
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<BoQuanLyXacThuc>().nguoiDungHienTai!;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(HangSoUngDung.bangPhuongTien)
          .snapshots(),
      builder: (context, vehicleSnap) {
        final allVehicles = vehicleSnap.data?.docs
                .map((d) => PhuongTienModel.tuMap(d.data(), d.id))
                .toList() ??
            [];
        final visibleVehicles = allVehicles
            .where(
              (v) =>
                  v.hienThiChoThue && v.status != TrangThaiXe.tamNgung,
            )
            .toList();
        final availableCount = visibleVehicles
            .where((v) => v.status == TrangThaiXe.sanSang)
            .length;
        final featuredVehicles =
            visibleVehicles.where(_matchesQuickFilter).toList();

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(HangSoUngDung.bangDonDatXe)
              .where('ma_khach_hang', isEqualTo: user.uid)
              .snapshots(),
          builder: (context, bookingSnap) {
            final bookings = bookingSnap.data?.docs
                    .map((d) => DonDatXeModel.tuMap(d.data(), d.id))
                    .toList() ??
                [];
            final openBookingsCount = bookings
                .where(
                  (b) =>
                      b.status == TrangThaiDon.choDuyet ||
                      b.status == TrangThaiDon.daDuyet ||
                      b.status == TrangThaiDon.daCoc ||
                      b.status == TrangThaiDon.dangThue,
                )
                .length;
            final attention = _pickAttentionBooking(bookings);

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(HangSoUngDung.bangXeYeuThich)
                  .where('ma_nguoi_dung', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, favSnap) {
                final favCount = favSnap.data?.docs.length ?? 0;

                return SafeArea(
                  child: Column(
                    children: [
                      _HomeTopBar(
                        hoTen: user.hoTen,
                        anhDaiDien: user.anhDaiDien,
                        trangThaiKyc: user.trangThaiKyc,
                        uid: user.uid,
                      ),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                          children: [
                            // Hero Card nền Sky Blue sáng dịu
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    MauSacUngDung.heroStart,
                                    MauSacUngDung.heroEnd,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: MauSacUngDung.heroBorder),
                                boxShadow: MauSacUngDung.cardShadow,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: MauSacUngDung.surface,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: MauSacUngDung.heroBorder,
                                      ),
                                    ),
                                    child: Text(
                                      '${TienIchUngDung.nhanTrangThaiKyc(user.trangThaiKyc)} · TP. Vĩnh Long',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: user.daDuyetKyc
                                            ? MauSacUngDung.primary
                                            : TienIchUngDung.mauTrangThaiKyc(user.trangThaiKyc),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Thuê xe tự lái nhanh tại TP. Vĩnh Long',
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: MauSacUngDung.textPrimary,
                                      height: 1.25,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    'Kiểm tra trùng lịch tự động, ký hợp đồng điện tử và đặt cọc qua VietQR.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: MauSacUngDung.textSecondary,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: widget.onOpenExplore,
                                          icon: const Icon(
                                            Icons.search_rounded,
                                            size: 18,
                                          ),
                                          label: const Text('Tìm xe ngay'),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      OutlinedButton(
                                        onPressed: widget.onOpenBookings,
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(
                                            color: MauSacUngDung.heroBorder,
                                          ),
                                        ),
                                        child: const Text('Chuyến thuê'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),
                            const _HomeBannerCarousel(),

                            if (attention != null) ...[
                              const SizedBox(height: 12),
                              _AttentionBookingCard(
                                booking: attention,
                                onTapBookings: widget.onOpenBookings,
                              ),
                            ],

                            const SizedBox(height: 18),
                            const Text(
                              'Chuyển nhanh chức năng',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: MauSacUngDung.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 2.3,
                              children: [
                                _QuickTile(
                                  icon: Icons.search_rounded,
                                  iconColor: MauSacUngDung.primary,
                                  iconBg: MauSacUngDung.primaryLight,
                                  title: 'Tìm xe tự lái',
                                  subtitle: '$availableCount xe sẵn có',
                                  onTap: widget.onOpenExplore,
                                ),
                                _QuickTile(
                                  icon: Icons.receipt_long_rounded,
                                  iconColor: MauSacUngDung.primary,
                                  iconBg: MauSacUngDung.primaryLight,
                                  title: 'Chuyến thuê',
                                  subtitle: '$openBookingsCount đơn đang mở',
                                  onTap: widget.onOpenBookings,
                                ),
                                _QuickTile(
                                  icon: Icons.favorite_border_rounded,
                                  iconColor: MauSacUngDung.error,
                                  iconBg: MauSacUngDung.errorBg,
                                  title: 'Xe yêu thích',
                                  subtitle: '$favCount xe đã lưu',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ManHinhXeYeuThich(),
                                    ),
                                  ),
                                ),
                                _QuickTile(
                                  icon: Icons.verified_user_outlined,
                                  iconColor: TienIchUngDung.mauTrangThaiKyc(user.trangThaiKyc),
                                  iconBg: TienIchUngDung.nenTrangThaiKyc(user.trangThaiKyc),
                                  title: 'Xác thực KYC',
                                  subtitle: user.daDuyetKyc
                                      ? 'Đã duyệt'
                                      : user.trangThaiKyc == TrangThaiKyc.choDuyet
                                          ? 'Chờ duyệt'
                                          : user.trangThaiKyc == TrangThaiKyc.tuChoi
                                              ? 'Bị từ chối'
                                              : 'Chưa xác thực',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ManHinhXacThucKyc(),
                                    ),
                                  ),
                                ),
                                _QuickTile(
                                  icon: Icons.chat_bubble_outline_rounded,
                                  iconColor: MauSacUngDung.primary,
                                  iconBg: MauSacUngDung.primaryLight,
                                  title: 'Chat hỗ trợ',
                                  subtitle: 'Nhắn với Admin',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ManHinhChatHoTro(maPhongChat: user.uid),
                                    ),
                                  ),
                                ),
                                _QuickTile(
                                  icon: Icons.gpp_maybe_outlined,
                                  iconColor: MauSacUngDung.warning,
                                  iconBg: MauSacUngDung.warningBg,
                                  title: 'Báo sự cố',
                                  subtitle: 'Cứu hộ 24/7',
                                  onTap: () =>
                                      _openEmergencyFlow(context, bookings),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Xe nổi bật dành cho bạn',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: MauSacUngDung.textPrimary,
                                  ),
                                ),
                                TextButton(
                                  onPressed: widget.onOpenExplore,
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('Xem thêm'),
                                      SizedBox(width: 2),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _quickFilters.map((label) {
                                  final selected = _quickFilter == label;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(label),
                                      selected: selected,
                                      showCheckmark: false,
                                      selectedColor: MauSacUngDung.primary,
                                      backgroundColor: MauSacUngDung.surface,
                                      side: BorderSide(
                                        color: selected
                                            ? MauSacUngDung.primary
                                            : MauSacUngDung.border,
                                      ),
                                      labelStyle: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? Colors.white
                                            : MauSacUngDung.textSecondary,
                                      ),
                                      onSelected: (_) => setState(
                                        () => _quickFilter = label,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (!vehicleSnap.hasData)
                              const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (featuredVehicles.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: MauSacUngDung.surface,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: MauSacUngDung.border),
                                ),
                                child: const Text(
                                  'Chưa có xe phù hợp với bộ lọc nhanh này.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: MauSacUngDung.textSecondary,
                                  ),
                                ),
                              )
                            else
                              ...featuredVehicles.take(6).map(
                                    (v) => _FeaturedVehicleCard(
                                      vehicle: v,
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ManHinhChiTietXe(vehicle: v),
                                        ),
                                      ),
                                    ),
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
  }
}

class _HomeBannerCarousel extends StatefulWidget {
  const _HomeBannerCarousel();

  @override
  State<_HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<_HomeBannerCarousel> {
  final PageController _pageCtrl = PageController();
  int _currentIndex = 0;
  int _bannerCount = 3;
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    _autoTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_pageCtrl.hasClients || _bannerCount <= 1) return;
      final next = (_currentIndex + 1) % _bannerCount;
      _pageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(HangSoUngDung.bangBannerTrangChu)
          .snapshots(),
      builder: (context, snap) {
        final List<BannerTrangChuModel> items;
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          items = BannerTrangChuModel.bannerMacDinh;
        } else {
          items = snap.data!.docs
              .map((d) => BannerTrangChuModel.tuMap(d.data(), d.id))
              .where((b) => b.isActive)
              .toList()
            ..sort((a, b) => a.order.compareTo(b.order));
        }

        if (items.isEmpty) return const SizedBox.shrink();

        _bannerCount = items.length;
        final safeIndex = _currentIndex >= items.length ? 0 : _currentIndex;

        return Column(
          children: [
            SizedBox(
              height: 148,
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: items.length,
                onPageChanged: (i) => setState(() => _currentIndex = i),
                itemBuilder: (_, i) {
                  final b = items[i];
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFF0F9FF),
                          Color(0xFFE0F2FE),
                          Color(0xFFBAE6FD),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: MauSacUngDung.heroBorder),
                      boxShadow: MauSacUngDung.cardShadow,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                b.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: MauSacUngDung.textPrimary,
                                  height: 1.2,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              if (b.badge.isNotEmpty) ...[
                                const SizedBox(height: 7),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: MauSacUngDung.heroBorder,
                                    ),
                                  ),
                                  child: Text(
                                    b.badge,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: MauSacUngDung.primaryDark,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 7),
                              Text(
                                b.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: MauSacUngDung.textSecondary,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: b.imageUrl.isNotEmpty
                                ? Image.network(
                                    b.imageUrl,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: Colors.white70,
                                      child: const Icon(
                                        Icons.directions_car_rounded,
                                        color: MauSacUngDung.primary,
                                        size: 36,
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: Colors.white70,
                                    child: const Icon(
                                      Icons.directions_car_rounded,
                                      color: MauSacUngDung.primary,
                                      size: 36,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (items.length > 1) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(items.length, (i) {
                  final active = i == safeIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active ? MauSacUngDung.primary : MauSacUngDung.borderStrong,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  );
                }),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  final String hoTen;
  final String anhDaiDien;
  final String trangThaiKyc;
  final String uid;

  const _HomeTopBar({
    required this.hoTen,
    required this.anhDaiDien,
    required this.trangThaiKyc,
    required this.uid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: MauSacUngDung.surface,
        border: Border(bottom: BorderSide(color: MauSacUngDung.border)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: MauSacUngDung.primaryLight,
            backgroundImage:
                anhDaiDien.isNotEmpty ? NetworkImage(anhDaiDien) : null,
            child: anhDaiDien.isEmpty
                ? const Icon(
                    Icons.person_rounded,
                    color: MauSacUngDung.primary,
                    size: 22,
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin chào, $hoTen',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13.5,
                      color: MauSacUngDung.primary,
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        'TP. Vĩnh Long · ${TienIchUngDung.nhanTrangThaiKyc(trangThaiKyc)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: MauSacUngDung.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Material(
            color: MauSacUngDung.primaryLight,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManHinhBanDoXe()),
              ),
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.map_outlined,
                      size: 15,
                      color: MauSacUngDung.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Bản đồ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MauSacUngDung.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          NutChuongThongBao(uid: uid),
        ],
      ),
    );
  }
}

class _AttentionBookingCard extends StatelessWidget {
  final DonDatXeModel booking;
  final VoidCallback onTapBookings;

  const _AttentionBookingCard({
    required this.booking,
    required this.onTapBookings,
  });

  @override
  Widget build(BuildContext context) {
    String buttonLabel = 'Xem đơn';
    VoidCallback onAction = onTapBookings;

    if (booking.status == TrangThaiDon.daDuyet && !booking.daKyHopDong) {
      buttonLabel = 'Ký hợp đồng';
      onAction = () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ManHinhHopDong(booking: booking)),
          );
    } else if (booking.status == TrangThaiDon.daDuyet &&
        booking.daKyHopDong &&
        booking.daGuiCoc) {
      buttonLabel = 'Chờ xác nhận';
      onAction = () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ManHinhThanhToanCoc(booking: booking)),
          );
    } else if (booking.status == TrangThaiDon.daDuyet &&
        booking.daKyHopDong) {
      buttonLabel = 'Thanh toán cọc';
      onAction = () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ManHinhThanhToanCoc(booking: booking)),
          );
    } else if (booking.status == TrangThaiDon.daCoc) {
      buttonLabel = 'Nhận xe';
      onAction = () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ManHinhBienBanBanGiao(booking: booking, type: LoaiBienBan.nhanXe),
            ),
          );
    } else if (booking.status == TrangThaiDon.dangThue) {
      buttonLabel = 'Trả xe';
      onAction = () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ManHinhBienBanBanGiao(booking: booking, type: LoaiBienBan.traXe),
            ),
          );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MauSacUngDung.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: MauSacUngDung.reminderBorder, width: 1.2),
        boxShadow: MauSacUngDung.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: MauSacUngDung.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: MauSacUngDung.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cần chú ý · ${TienIchUngDung.maDonRutGon(booking.id)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: MauSacUngDung.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  booking.tenXe,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${TienIchUngDung.dinhDangNgay(booking.ngayNhanXe)} → ${TienIchUngDung.dinhDangNgay(booking.ngayTraXe)} · ${TienIchUngDung.nhanTrangThaiDon(booking.status, daKyHopDong: booking.daKyHopDong, daGuiCoc: booking.daGuiCoc)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GiaoDienUngDung.tabularNumber.copyWith(
                    fontSize: 12,
                    color: MauSacUngDung.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onAction,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            ),
            child: Text(buttonLabel, style: const TextStyle(fontSize: 12.5)),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: MauSacUngDung.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MauSacUngDung.border),
        boxShadow: MauSacUngDung.cardShadow,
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
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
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
                          color: MauSacUngDung.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: MauSacUngDung.textSecondary,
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

class _FeaturedVehicleCard extends StatelessWidget {
  final PhuongTienModel vehicle;
  final VoidCallback onTap;

  const _FeaturedVehicleCard({required this.vehicle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: MauSacUngDung.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: MauSacUngDung.border),
        boxShadow: MauSacUngDung.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: vehicle.imageUrls.isNotEmpty
                      ? Image.network(
                          vehicle.imageUrls.first,
                          headers: TienIchUngDung.headerAnhMang,
                          width: 108,
                          height: 78,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 108,
                            height: 78,
                            color: MauSacUngDung.surfaceSoft,
                            child: const Icon(
                              Icons.directions_car,
                              color: MauSacUngDung.textMuted,
                            ),
                          ),
                        )
                      : Container(
                          width: 108,
                          height: 78,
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              vehicle.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: MauSacUngDung.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: MauSacUngDung.starAmber,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${vehicle.diemDanhGia.toStringAsFixed(1)} (${vehicle.soChuyen})',
                            style: GiaoDienUngDung.tabularNumber.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: MauSacUngDung.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${vehicle.hopSo} · ${vehicle.loaiNhienLieu} · ${vehicle.seats} chỗ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: MauSacUngDung.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: TienIchUngDung.dinhDangTienVnd(
                                      vehicle.giaThueNgay,
                                    ),
                                    style: GiaoDienUngDung.tabularNumber.copyWith(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: MauSacUngDung.primary,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: ' / ngày',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: MauSacUngDung.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              gradient: MauSacUngDung.skyButtonGradient,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Đặt xe',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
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
          ),
        ),
      ),
    );
  }
}
