import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/don_dat_xe_model.dart';
import '../../../du_lieu/mo_hinh/phuong_tien_model.dart';
import 'man_hinh_chat_quan_tri.dart';

class ManHinhTheoDoiGpsQuanTri extends StatefulWidget {
  const ManHinhTheoDoiGpsQuanTri({super.key});

  @override
  State<ManHinhTheoDoiGpsQuanTri> createState() => _AdminTrackingScreenState();
}

class _AdminTrackingScreenState extends State<ManHinhTheoDoiGpsQuanTri> {
  String? _selectedVehicleId;
  int _tick = 0;
  Timer? _timer;

  static const List<({double lat, double lng, String street, int speed})>
      _routePoints = [
    (
      lat: 10.2537,
      lng: 105.9722,
      street: 'Đường Nguyễn Huệ, Phường 2, TP. Vĩnh Long',
      speed: 38,
    ),
    (
      lat: 10.2512,
      lng: 105.9665,
      street: 'Đường Phạm Hùng, Phường 9, TP. Vĩnh Long',
      speed: 44,
    ),
    (
      lat: 10.2568,
      lng: 105.9614,
      street: 'Đường Trần Đại Nghĩa, TP. Vĩnh Long',
      speed: 41,
    ),
    (
      lat: 10.2610,
      lng: 105.9530,
      street: 'Quốc lộ 1A · Hướng Cầu Mỹ Thuận, TP. Vĩnh Long',
      speed: 52,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) setState(() => _tick = (_tick + 1) % _routePoints.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(HangSoUngDung.bangPhuongTien)
          .snapshots(),
      builder: (context, vehSnap) {
        if (!vehSnap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final vehicles = vehSnap.data!.docs
            .map((d) => PhuongTienModel.tuMap(d.data(), d.id))
            .toList();

        if (vehicles.isEmpty) {
          return const Center(child: Text('Đội xe chưa có phương tiện nào.'));
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(HangSoUngDung.bangDonDatXe)
              .where('trang_thai', isEqualTo: TrangThaiDon.dangThue)
              .snapshots(),
          builder: (context, activeBookSnap) {
            final activeBookings = activeBookSnap.data?.docs
                    .map((d) => DonDatXeModel.tuMap(d.data(), d.id))
                    .toList() ??
                [];

            final activeByVehicle = {
              for (final b in activeBookings) b.maXe: b,
            };

            _selectedVehicleId ??= vehicles
                    .where(
                      (v) =>
                          v.status == TrangThaiXe.dangChoThue ||
                          activeByVehicle.containsKey(v.id),
                    )
                    .map((v) => v.id)
                    .firstOrNull ??
                vehicles.first.id;

            final selected = vehicles.firstWhere(
              (v) => v.id == _selectedVehicleId,
              orElse: () => vehicles.first,
            );
            final activeBooking = activeByVehicle[selected.id];
            final isRentedNow =
                selected.status == TrangThaiXe.dangChoThue || activeBooking != null;

            final telemetry = _routePoints[_tick];
            final liveLat = isRentedNow ? telemetry.lat : selected.lat;
            final liveLng = isRentedNow ? telemetry.lng : selected.lng;

            return SafeArea(
              child: Column(
                children: [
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
                        const Text(
                          'Theo dõi GPS Đội xe',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: MauSacUngDung.textPrimary,
                          ),
                        ),
                        const Text(
                          'Chỉ bật luồng bản đồ GPS khi xe đang trong chuyến thuê',
                          style: TextStyle(
                            fontSize: 12,
                            color: MauSacUngDung.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: vehicles.map((v) {
                              final running = v.status == TrangThaiXe.dangChoThue ||
                                  activeByVehicle.containsKey(v.id);
                              final isSel = v.id == selected.id;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  showCheckmark: false,
                                  avatar: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: running
                                          ? MauSacUngDung.success
                                          : MauSacUngDung.textMuted,
                                    ),
                                  ),
                                  label: Text(
                                    '${v.name} · ${v.bienSo}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  selected: isSel,
                                  selectedColor: MauSacUngDung.primaryLight,
                                  backgroundColor: MauSacUngDung.surfaceSoft,
                                  side: BorderSide(
                                    color: isSel
                                        ? MauSacUngDung.primary
                                        : MauSacUngDung.border,
                                  ),
                                  labelStyle: TextStyle(
                                    color: isSel
                                        ? MauSacUngDung.primaryDark
                                        : MauSacUngDung.textPrimary,
                                    fontWeight: isSel
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                  onSelected: (_) => setState(
                                    () => _selectedVehicleId = v.id,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: !isRentedNow
                        // Xe chưa thuê: KHÔNG bật bản đồ GPS trực tiếp
                        ? ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              Container(
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  color: MauSacUngDung.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: MauSacUngDung.border),
                                  boxShadow: MauSacUngDung.cardShadow,
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 68,
                                      height: 68,
                                      decoration: BoxDecoration(
                                        color: MauSacUngDung.surfaceSoft,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: MauSacUngDung.border,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.gps_off_rounded,
                                        size: 34,
                                        color: MauSacUngDung.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    const Text(
                                      'Xe chưa được thuê · Tạm tắt GPS',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: MauSacUngDung.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Phương tiện ${selected.name} (${selected.bienSo}) đang ở trạng thái "${TienIchUngDung.nhanTrangThaiXe(selected.status)}".\n\n'
                                      'Hệ thống tự động ngắt luồng bản đồ & định vị GPS trực tiếp để tiết kiệm pin thiết bị, băng thông mạng và tài nguyên máy chủ.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        color: MauSacUngDung.textSecondary,
                                        height: 1.45,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            MauSacUngDung.heroStart,
                                            MauSacUngDung.heroEnd,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: MauSacUngDung.heroBorder,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Vị trí bãi đỗ gần nhất',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: MauSacUngDung.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            selected.address,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: MauSacUngDung.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Tọa độ bãi đỗ: ${selected.lat.toStringAsFixed(5)}, ${selected.lng.toStringAsFixed(5)}',
                                            style: GiaoDienUngDung.tabularNumber
                                                .copyWith(
                                              fontSize: 12.5,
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
                          )
                        // Xe đang trong chuyến thuê: Bật FlutterMap trực tiếp (mẫu Trang 8 trên)
                        : Stack(
                            children: [
                              Positioned.fill(
                                bottom: 185,
                                child: FlutterMap(
                                  options: MapOptions(
                                    initialCenter: LatLng(liveLat, liveLng),
                                    initialZoom: 15,
                                  ),
                                  children: [
                                    TileLayer(
                                      urlTemplate:
                                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      userAgentPackageName:
                                          'com.phamphuckhang.app_thue_xe',
                                    ),
                                    MarkerLayer(
                                      markers: [
                                        Marker(
                                          point: LatLng(liveLat, liveLng),
                                          width: 160,
                                          height: 68,
                                          child: Column(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  gradient: MauSacUngDung
                                                      .skyButtonGradient,
                                                  borderRadius:
                                                      BorderRadius.circular(18),
                                                  border: Border.all(
                                                    color: Colors.white,
                                                    width: 2,
                                                  ),
                                                  boxShadow: const [
                                                    BoxShadow(
                                                      color: Color(0x330F172A),
                                                      blurRadius: 8,
                                                      offset: Offset(0, 3),
                                                    ),
                                                  ],
                                                ),
                                                child: Text(
                                                  '${selected.bienSo} · ${telemetry.speed} km/h',
                                                  style: GiaoDienUngDung.tabularNumber
                                                      .copyWith(
                                                    color: Colors.white,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                              const Icon(
                                                Icons
                                                    .directions_car_filled_rounded,
                                                color: MauSacUngDung.primary,
                                                size: 30,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Thanh nổi trên bản đồ
                              Positioned(
                                top: 12,
                                left: 14,
                                right: 14,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: MauSacUngDung.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: MauSacUngDung.border),
                                    boxShadow: MauSacUngDung.cardShadow,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: MauSacUngDung.success,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          telemetry.street,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: MauSacUngDung.textPrimary,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () => setState(
                                          () => _tick = (_tick + 1) %
                                              _routePoints.length,
                                        ),
                                        icon: const Icon(
                                          Icons.refresh_rounded,
                                          size: 20,
                                          color: MauSacUngDung.primary,
                                        ),
                                        tooltip: 'Cập nhật vị trí',
                                        constraints: const BoxConstraints(
                                          minWidth: 36,
                                          minHeight: 36,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // Bảng thông số trắng nổi phía dưới
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    14,
                                    16,
                                    14,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: MauSacUngDung.surface,
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(24),
                                    ),
                                    border: Border(
                                      top: BorderSide(color: MauSacUngDung.border),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(0x140F172A),
                                        blurRadius: 16,
                                        offset: Offset(0, -4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (activeBooking != null) ...[
                                        Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 20,
                                              backgroundColor:
                                                  MauSacUngDung.primaryLight,
                                              child: const Icon(
                                                Icons.person_rounded,
                                                color: MauSacUngDung.primary,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Đang cho thuê: ${activeBooking.tenKhachHang}',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                  Text(
                                                    'Đơn ${TienIchUngDung.maDonRutGon(activeBooking.id)} · ${TienIchUngDung.dinhDangNgay(activeBooking.ngayNhanXe)} → ${TienIchUngDung.dinhDangNgay(activeBooking.ngayTraXe)}',
                                                    style: GiaoDienUngDung
                                                        .tabularNumber
                                                        .copyWith(
                                                      fontSize: 11.5,
                                                      color: MauSacUngDung
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            if (activeBooking
                                                .soDienThoaiKhach.isNotEmpty)
                                              IconButton(
                                                tooltip: 'Gọi khách',
                                                icon: const Icon(
                                                  Icons.phone_outlined,
                                                  color: MauSacUngDung.success,
                                                ),
                                                onPressed: () => launchUrl(
                                                  Uri.parse(
                                                    'tel:${activeBooking.soDienThoaiKhach}',
                                                  ),
                                                ),
                                              ),
                                            IconButton(
                                              tooltip: 'Nhắn tin khách',
                                              icon: const Icon(
                                                Icons
                                                    .chat_bubble_outline_rounded,
                                                color: MauSacUngDung.primary,
                                              ),
                                              onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      ManHinhChatQuanTri(
                                                    initialRoomId:
                                                        activeBooking
                                                            .maKhachHang,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                      ],
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _TelemetryStatTile(
                                              label: 'Tốc độ',
                                              value: '${telemetry.speed} km/h',
                                              color: MauSacUngDung.primary,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Expanded(
                                            child: _TelemetryStatTile(
                                              label: 'Trạng thái',
                                              value: 'Trực tuyến',
                                              color: MauSacUngDung.success,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: _TelemetryStatTile(
                                              label: 'Tọa độ GPS',
                                              value:
                                                  '${liveLat.toStringAsFixed(3)}, ${liveLng.toStringAsFixed(3)}',
                                              color: MauSacUngDung.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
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
  }
}

class _TelemetryStatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _TelemetryStatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: MauSacUngDung.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MauSacUngDung.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: MauSacUngDung.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GiaoDienUngDung.tabularNumber.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
