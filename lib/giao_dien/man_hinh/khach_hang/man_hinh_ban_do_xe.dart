import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/phuong_tien_model.dart';
import 'man_hinh_chi_tiet_xe.dart';

class ManHinhBanDoXe extends StatefulWidget {
  final PhuongTienModel? focusVehicle;

  const ManHinhBanDoXe({super.key, this.focusVehicle});

  @override
  State<ManHinhBanDoXe> createState() => _VehicleMapScreenState();
}

class _VehicleMapScreenState extends State<ManHinhBanDoXe> {
  String _filter = 'Tất cả';
  String? _selectedVehicleId;

  static const List<String> _filters = [
    'Tất cả',
    '4 chỗ',
    '5 chỗ',
    '7 chỗ',
    'Xe điện',
  ];

  @override
  void initState() {
    super.initState();
    _selectedVehicleId = widget.focusVehicle?.id;
  }

  String _shortPrice(int price) {
    if (price >= 1000000) {
      final millions = price / 1000000;
      final formatted = millions == millions.roundToDouble()
          ? millions.toStringAsFixed(0)
          : millions.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '');
      return '${formatted}tr';
    }
    return '${(price / 1000).round()}k';
  }

  bool _matchesFilter(PhuongTienModel v) {
    switch (_filter) {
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
    final center = widget.focusVehicle != null
        ? LatLng(widget.focusVehicle!.lat, widget.focusVehicle!.lng)
        : const LatLng(HangSoUngDung.defaultLat, HangSoUngDung.defaultLng);

    return Scaffold(
      backgroundColor: MauSacUngDung.background,
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection(HangSoUngDung.bangPhuongTien)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final allVehicles = snap.data!.docs
              .map((d) => PhuongTienModel.tuMap(d.data(), d.id))
              .where((v) => v.hienThiChoThue)
              .toList();
          final vehicles = allVehicles.where(_matchesFilter).toList();

          PhuongTienModel? selected;
          if (vehicles.isNotEmpty) {
            selected = vehicles
                .where((v) => v.id == _selectedVehicleId)
                .firstOrNull ??
                vehicles.first;
          }

          return Stack(
            children: [
              // Bản đồ tràn khung nền
              FlutterMap(
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: widget.focusVehicle != null ? 15 : 13.5,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.phamphuckhang.app_thue_xe',
                  ),
                  MarkerLayer(
                    markers: vehicles.map((v) {
                      final isSel = selected?.id == v.id;
                      return Marker(
                        point: LatLng(v.lat, v.lng),
                        width: isSel ? 112 : 76,
                        height: isSel ? 48 : 36,
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedVehicleId = v.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: EdgeInsets.symmetric(
                              horizontal: isSel ? 10 : 8,
                              vertical: isSel ? 6 : 4,
                            ),
                            decoration: BoxDecoration(
                              gradient:
                                  isSel ? MauSacUngDung.skyButtonGradient : null,
                              color: isSel ? null : MauSacUngDung.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: isSel
                                    ? Colors.white
                                    : MauSacUngDung.borderStrong,
                                width: isSel ? 2 : 1,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x240F172A),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (isSel) ...[
                                  const Icon(
                                    Icons.directions_car_filled_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Flexible(
                                  child: Text(
                                    _shortPrice(v.giaThueNgay),
                                    overflow: TextOverflow.ellipsis,
                                    style: GiaoDienUngDung.tabularNumber.copyWith(
                                      color: isSel
                                          ? Colors.white
                                          : MauSacUngDung.textPrimary,
                                      fontSize: isSel ? 12.5 : 11.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),

              // Thanh trắng nổi + chip lọc nổi phía trên
              SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: MauSacUngDung.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: MauSacUngDung.border),
                          boxShadow: MauSacUngDung.cardShadow,
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: MauSacUngDung.textPrimary,
                              ),
                              tooltip: 'Quay lại',
                            ),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bản đồ điểm nhận xe',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: MauSacUngDung.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Khu vực TP. Vĩnh Long',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: MauSacUngDung.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: MauSacUngDung.primaryLight,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                '${vehicles.length} xe',
                                style: GiaoDienUngDung.tabularNumber.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: MauSacUngDung.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: _filters.map((label) {
                          final isSel = _filter == label;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: isSel,
                              showCheckmark: false,
                              selectedColor: MauSacUngDung.primary,
                              backgroundColor: MauSacUngDung.surface,
                              elevation: 1,
                              side: BorderSide(
                                color: isSel
                                    ? MauSacUngDung.primary
                                    : MauSacUngDung.border,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSel
                                    ? Colors.white
                                    : MauSacUngDung.textPrimary,
                              ),
                              onSelected: (_) =>
                                  setState(() => _filter = label),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              // Thẻ preview nổi phía dưới cùng
              if (selected != null)
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: MauSacUngDung.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: MauSacUngDung.border),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1F0F172A),
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: selected.imageUrls.isNotEmpty
                                    ? Image.network(
                                        selected.imageUrls.first,
                                        headers: TienIchUngDung.headerAnhMang,
                                        width: 96,
                                        height: 68,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          width: 96,
                                          height: 68,
                                          color: MauSacUngDung.surfaceSoft,
                                          child:
                                              const Icon(Icons.directions_car),
                                        ),
                                      )
                                    : Container(
                                        width: 96,
                                        height: 68,
                                        color: MauSacUngDung.surfaceSoft,
                                        child: const Icon(Icons.directions_car),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      selected.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: MauSacUngDung.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${selected.bienSo} · ${selected.hopSo} · ${selected.loaiNhienLieu}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GiaoDienUngDung.tabularNumber.copyWith(
                                        fontSize: 12,
                                        color: MauSacUngDung.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 15,
                                          color: MauSacUngDung.starAmber,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          '${selected.diemDanhGia.toStringAsFixed(1)} (${selected.soChuyen} chuyến)',
                                          style:
                                              GiaoDienUngDung.tabularNumber.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: MauSacUngDung.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: TienIchUngDung.dinhDangTienVnd(
                                          selected.giaThueNgay,
                                        ),
                                        style: GiaoDienUngDung.tabularNumber.copyWith(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                          color: MauSacUngDung.textPrimary,
                                        ),
                                      ),
                                      const TextSpan(
                                        text: ' / ngày',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: MauSacUngDung.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  final v = selected!;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ManHinhChiTietXe(vehicle: v),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 17,
                                ),
                                label: const Text('Xem xe'),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
