import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/vehicle_model.dart';
import 'admin_chat_screen.dart';

class AdminTrackingScreen extends StatefulWidget {
  const AdminTrackingScreen({super.key});

  @override
  State<AdminTrackingScreen> createState() => _AdminTrackingScreenState();
}

class _AdminTrackingScreenState extends State<AdminTrackingScreen> {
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
          .collection(AppConstants.colVehicles)
          .snapshots(),
      builder: (context, vehSnap) {
        if (!vehSnap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final vehicles = vehSnap.data!.docs
            .map((d) => VehicleModel.fromMap(d.data(), d.id))
            .toList();

        if (vehicles.isEmpty) {
          return const Center(child: Text('Đội xe chưa có phương tiện nào.'));
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(AppConstants.colBookings)
              .where('status', isEqualTo: BookingStatus.active)
              .snapshots(),
          builder: (context, activeBookSnap) {
            final activeBookings = activeBookSnap.data?.docs
                    .map((d) => BookingModel.fromMap(d.data(), d.id))
                    .toList() ??
                [];

            final activeByVehicle = {
              for (final b in activeBookings) b.vehicleId: b,
            };

            _selectedVehicleId ??= vehicles
                    .where(
                      (v) =>
                          v.status == VehicleStatus.rented ||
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
                selected.status == VehicleStatus.rented || activeBooking != null;

            final telemetry = _routePoints[_tick];
            final liveLat = isRentedNow ? telemetry.lat : selected.lat;
            final liveLng = isRentedNow ? telemetry.lng : selected.lng;

            return SafeArea(
              child: Column(
                children: [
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
                        const Text(
                          'Theo dõi GPS Đội xe',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Text(
                          'Chỉ bật luồng bản đồ GPS khi xe đang trong chuyến thuê',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: vehicles.map((v) {
                              final running = v.status == VehicleStatus.rented ||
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
                                          ? AppColors.success
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                  label: Text(
                                    '${v.name} · ${v.licensePlate}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  selected: isSel,
                                  selectedColor: AppColors.primaryLight,
                                  backgroundColor: AppColors.surfaceSoft,
                                  side: BorderSide(
                                    color: isSel
                                        ? AppColors.primary
                                        : AppColors.border,
                                  ),
                                  labelStyle: TextStyle(
                                    color: isSel
                                        ? AppColors.primaryDark
                                        : AppColors.textPrimary,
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
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.border),
                                  boxShadow: AppColors.cardShadow,
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 68,
                                      height: 68,
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceSoft,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.gps_off_rounded,
                                        size: 34,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    const Text(
                                      'Xe chưa được thuê · Tạm tắt GPS',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Phương tiện ${selected.name} (${selected.licensePlate}) đang ở trạng thái "${AppUtils.vehicleStatusLabel(selected.status)}".\n\n'
                                      'Hệ thống tự động ngắt luồng bản đồ & định vị GPS trực tiếp để tiết kiệm pin thiết bị, băng thông mạng và tài nguyên máy chủ.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        color: AppColors.textSecondary,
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
                                            AppColors.heroStart,
                                            AppColors.heroEnd,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: AppColors.heroBorder,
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
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            selected.address,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Tọa độ bãi đỗ: ${selected.lat.toStringAsFixed(5)}, ${selected.lng.toStringAsFixed(5)}',
                                            style: AppTheme.tabularNumber
                                                .copyWith(
                                              fontSize: 12.5,
                                              color: AppColors.textSecondary,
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
                                                  gradient: AppColors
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
                                                  '${selected.licensePlate} · ${telemetry.speed} km/h',
                                                  style: AppTheme.tabularNumber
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
                                                color: AppColors.primary,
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
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.border),
                                    boxShadow: AppColors.cardShadow,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.success,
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
                                            color: AppColors.textPrimary,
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
                                          color: AppColors.primary,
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
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(24),
                                    ),
                                    border: Border(
                                      top: BorderSide(color: AppColors.border),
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
                                                  AppColors.primaryLight,
                                              child: const Icon(
                                                Icons.person_rounded,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Đang cho thuê: ${activeBooking.customerName}',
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
                                                    'Đơn ${AppUtils.bookingCode(activeBooking.id)} · ${AppUtils.formatDate(activeBooking.startDate)} → ${AppUtils.formatDate(activeBooking.endDate)}',
                                                    style: AppTheme
                                                        .tabularNumber
                                                        .copyWith(
                                                      fontSize: 11.5,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            if (activeBooking
                                                .customerPhone.isNotEmpty)
                                              IconButton(
                                                tooltip: 'Gọi khách',
                                                icon: const Icon(
                                                  Icons.phone_outlined,
                                                  color: AppColors.success,
                                                ),
                                                onPressed: () => launchUrl(
                                                  Uri.parse(
                                                    'tel:${activeBooking.customerPhone}',
                                                  ),
                                                ),
                                              ),
                                            IconButton(
                                              tooltip: 'Nhắn tin khách',
                                              icon: const Icon(
                                                Icons
                                                    .chat_bubble_outline_rounded,
                                                color: AppColors.primary,
                                              ),
                                              onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      AdminChatScreen(
                                                    initialRoomId:
                                                        activeBooking
                                                            .customerId,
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
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Expanded(
                                            child: _TelemetryStatTile(
                                              label: 'Trạng thái',
                                              value: 'Trực tuyến',
                                              color: AppColors.success,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: _TelemetryStatTile(
                                              label: 'Tọa độ GPS',
                                              value:
                                                  '${liveLat.toStringAsFixed(3)}, ${liveLng.toStringAsFixed(3)}',
                                              color: AppColors.textPrimary,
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
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.tabularNumber.copyWith(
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
