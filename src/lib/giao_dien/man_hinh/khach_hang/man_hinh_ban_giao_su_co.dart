import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/don_dat_xe_model.dart';
import '../../../du_lieu/mo_hinh/bao_cao_su_co_model.dart';
import '../../../du_lieu/mo_hinh/bien_ban_ban_giao_model.dart';
import '../../../du_lieu/dich_vu/dich_vu_cloudinary.dart';
import '../../../du_lieu/dich_vu/dich_vu_thong_bao.dart';
import '../../quan_ly_trang_thai/bo_quan_ly_xac_thuc.dart';

class ManHinhBienBanBanGiao extends StatefulWidget {
  final DonDatXeModel booking;
  final String type; // 'pickup' | 'return'

  const ManHinhBienBanBanGiao({super.key, required this.booking, required this.type});

  @override
  State<ManHinhBienBanBanGiao> createState() => _HandoverScreenState();
}

class _HandoverScreenState extends State<ManHinhBienBanBanGiao> {
  final _picker = ImagePicker();
  final _kmCtrl = TextEditingController();
  final _fuelCtrl = TextEditingController(text: '100% (Đầy)');
  final _noteCtrl = TextEditingController();

  final List<XFile?> _slotFiles = List<XFile?>.filled(5, null);
  final List<Uint8List?> _slotBytes = List<Uint8List?>.filled(5, null);

  BienBanBanGiaoModel? _pickupRecord;
  bool _loadingPickup = false;
  bool _saving = false;

  bool get _isReturn => widget.type == LoaiBienBan.traXe;

  @override
  void initState() {
    super.initState();
    if (_isReturn) {
      _loadPickupRecord();
    }
  }

  @override
  void dispose() {
    _kmCtrl.dispose();
    _fuelCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPickupRecord() async {
    setState(() => _loadingPickup = true);
    try {
      final snap = await FirebaseFirestore.instance
          .collection(HangSoUngDung.bangBienBanBanGiao)
          .where('ma_don', isEqualTo: widget.booking.id)
          .where('loai_bien_ban', isEqualTo: LoaiBienBan.nhanXe)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty && mounted) {
        setState(() {
          _pickupRecord = BienBanBanGiaoModel.tuMap(
            snap.docs.first.data(),
            snap.docs.first.id,
          );
        });
      }
    } finally {
      if (mounted) setState(() => _loadingPickup = false);
    }
  }

  Future<void> _pickSlotImage(int index) async {
    final x = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (mounted) {
      setState(() {
        _slotFiles[index] = x;
        _slotBytes[index] = bytes;
      });
    }
  }

  void _zoomBytes(String title, Uint8List bytes) {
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
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int? get _distanceTraveled {
    if (!_isReturn || _pickupRecord == null) return null;
    final currentKm = int.tryParse(_kmCtrl.text.trim());
    if (currentKm == null) return null;
    return currentKm - _pickupRecord!.soKmOdo;
  }

  Future<void> _save() async {
    final odo = int.tryParse(_kmCtrl.text.trim());
    if (odo == null || odo < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập số ODO (km) hợp lệ.')),
      );
      return;
    }
    if (_isReturn &&
        _pickupRecord != null &&
        odo < _pickupRecord!.soKmOdo) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Số ODO trả xe ($odo km) không thể nhỏ hơn ODO nhận xe (${_pickupRecord!.soKmOdo} km).',
          ),
        ),
      );
      return;
    }
    if (_fuelCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn hoặc nhập mức nhiên liệu / pin.'),
        ),
      );
      return;
    }
    if (_slotBytes.any((b) => b == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đính kèm đủ 5 ảnh kiểm tra bắt buộc.'),
        ),
      );
      return;
    }

    final uid = context.read<BoQuanLyXacThuc>().nguoiDungHienTai!.uid;
    setState(() => _saving = true);
    try {
      if (!_isReturn) {
        final bookingDoc = await FirebaseFirestore.instance
            .collection(HangSoUngDung.bangDonDatXe)
            .doc(widget.booking.id)
            .get();
        final currentStatus = bookingDoc.data()?['trang_thai'];
        if (currentStatus != TrangThaiDon.daCoc) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                backgroundColor: MauSacUngDung.error,
                content: Text(
                  'Đơn chưa được Admin xác nhận tiền cọc, chưa thể lập biên bản nhận xe!',
                ),
              ),
            );
          }
          return;
        }
      }

      final urls = <String>[];
      for (int i = 0; i < 5; i++) {
        final u = await DichVuCloudinary.taiLenBytes(
          _slotBytes[i]!,
          filename: _slotFiles[i]?.name ?? 'handover_$i.jpg',
          folder: 'handovers/${widget.booking.id}/${widget.type}',
        );
        if (u == null) {
          throw Exception('Upload ảnh thứ ${i + 1} thất bại.');
        }
        urls.add(u);
      }

      final db = FirebaseFirestore.instance;

      await db.collection(HangSoUngDung.bangBienBanBanGiao).add({
        'ma_don': widget.booking.id,
        'loai_bien_ban': widget.type,
        'danh_sach_anh': urls,
        'so_km_odo': odo,
        'muc_nhien_lieu': _fuelCtrl.text.trim(),
        'ghi_chu': _noteCtrl.text.trim(),
        'nguoi_lap': uid,
        'ngay_tao': FieldValue.serverTimestamp(),
      });

      final nextBookingStatus =
          _isReturn ? TrangThaiDon.hoanThanh : TrangThaiDon.dangThue;
      await db
          .collection(HangSoUngDung.bangDonDatXe)
          .doc(widget.booking.id)
          .update({'trang_thai': nextBookingStatus});

      await db
          .collection(HangSoUngDung.bangPhuongTien)
          .doc(widget.booking.maXe)
          .update({
        'trang_thai': _isReturn ? TrangThaiXe.sanSang : TrangThaiXe.dangChoThue,
      });

      await DichVuThongBao.thongBaoQuanTri(
        title: _isReturn
            ? 'Khách đã trả xe ${TienIchUngDung.maDonRutGon(widget.booking.id)}'
            : 'Khách đã nhận xe ${TienIchUngDung.maDonRutGon(widget.booking.id)}',
        body:
            '${widget.booking.tenKhachHang} đã lập biên bản ${_isReturn ? "trả" : "nhận"} ${widget.booking.tenXe} (ODO: $odo km, Nhiên liệu: ${_fuelCtrl.text.trim()}).',
        type: LoaiThongBao.banGiao,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isReturn
                  ? 'Đã hoàn tất biên bản trả xe & kết thúc chuyến!'
                  : 'Đã lưu biên bản nhận xe! Chúc bạn thượng lộ bình an.',
            ),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi lưu biên bản: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final code = TienIchUngDung.maDonRutGon(b.id);
    final distance = _distanceTraveled;
    final uploadedCount = _slotBytes.where((e) => e != null).length;

    return Scaffold(
      backgroundColor: MauSacUngDung.background,
      appBar: AppBar(
        title: Text(
          _isReturn
              ? 'Biên bản trả xe · $code'
              : 'Biên bản nhận xe · $code',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          // Banner thông tin xe nền gradient Sky Blue
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [MauSacUngDung.heroStart, MauSacUngDung.heroEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: MauSacUngDung.heroBorder),
              boxShadow: MauSacUngDung.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b.tenXe,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${TienIchUngDung.dinhDangNgayGio(b.ngayNhanXe)} → ${TienIchUngDung.dinhDangNgayGio(b.ngayTraXe)}',
                  style: GiaoDienUngDung.tabularNumber.copyWith(
                    fontSize: 12.5,
                    color: MauSacUngDung.textSecondary,
                  ),
                ),
                if (_isReturn && _loadingPickup) ...[
                  const SizedBox(height: 10),
                  const LinearProgressIndicator(),
                ] else if (_isReturn && _pickupRecord != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: MauSacUngDung.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: MauSacUngDung.heroBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ODO lúc nhận: ${_pickupRecord!.soKmOdo} km',
                          style: GiaoDienUngDung.tabularNumber.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Mức: ${_pickupRecord!.mucNhienLieu}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: MauSacUngDung.primaryDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Thẻ Tình trạng kỹ thuật (mẫu Trang 3 phải)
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
                  'Tình trạng kỹ thuật',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                // 2 ô tổng quan 2 cột
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: MauSacUngDung.surfaceSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: MauSacUngDung.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.local_gas_station_outlined,
                                  size: 16,
                                  color: MauSacUngDung.primary,
                                ),
                                SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Nhiên liệu / Pin',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: MauSacUngDung.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _fuelCtrl.text.trim().isEmpty
                                  ? 'Chưa nhập'
                                  : _fuelCtrl.text.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GiaoDienUngDung.tabularNumber.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: MauSacUngDung.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: MauSacUngDung.surfaceSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: MauSacUngDung.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.speed_rounded,
                                  size: 16,
                                  color: MauSacUngDung.primary,
                                ),
                                SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Số ODO hiện tại',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: MauSacUngDung.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _kmCtrl.text.trim().isEmpty
                                  ? '0 km'
                                  : '${_kmCtrl.text.trim()} km',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GiaoDienUngDung.tabularNumber.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: MauSacUngDung.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _kmCtrl,
                  keyboardType: TextInputType.number,
                  style: GiaoDienUngDung.tabularNumber,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: _isReturn
                        ? 'Số ODO khi trả xe (km)'
                        : 'Số ODO khi nhận xe (km)',
                    hintText: 'Ví dụ: 24580',
                    prefixIcon: const Icon(
                      Icons.speed_rounded,
                      color: MauSacUngDung.primary,
                    ),
                  ),
                ),
                if (distance != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: distance >= 0
                          ? MauSacUngDung.successBg
                          : MauSacUngDung.errorBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      distance >= 0
                          ? 'Quãng đường đã di chuyển: $distance km'
                          : 'Số ODO trả xe nhỏ hơn ODO lúc nhận xe!',
                      style: GiaoDienUngDung.tabularNumber.copyWith(
                        fontWeight: FontWeight.w700,
                        color:
                            distance >= 0 ? MauSacUngDung.success : MauSacUngDung.error,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                const Text(
                  'Mức nhiên liệu / Pin (chọn nhanh hoặc tự nhập)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: MauSacUngDung.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: HangSoUngDung.quickFuelPresets.map((preset) {
                    final selected = _fuelCtrl.text.trim() == preset;
                    return ChoiceChip(
                      label: Text(preset),
                      selected: selected,
                      selectedColor: MauSacUngDung.primaryLight,
                      checkmarkColor: MauSacUngDung.primary,
                      side: BorderSide(
                        color: selected ? MauSacUngDung.primary : MauSacUngDung.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? MauSacUngDung.primaryDark
                            : MauSacUngDung.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (_) => setState(() => _fuelCtrl.text = preset),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _fuelCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Giá trị mức nhiên liệu / Pin tùy chỉnh',
                    hintText: 'Ví dụ: 68%, Pin 82%, Đầy bình...',
                    prefixIcon: Icon(
                      Icons.local_gas_station_outlined,
                      color: MauSacUngDung.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Ghi chú tình trạng xe (trầy xước, phụ kiện...)',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Lưới 2 cột 5 ảnh kiểm tra bắt buộc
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
                      'Hình ảnh tình trạng xe (5 góc)',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: uploadedCount == 5
                            ? MauSacUngDung.successBg
                            : MauSacUngDung.warningBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '$uploadedCount/5 hình ảnh',
                        style: GiaoDienUngDung.tabularNumber.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: uploadedCount == 5
                              ? MauSacUngDung.success
                              : MauSacUngDung.warning,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 5,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.2,
                  ),
                  itemBuilder: (_, i) {
                    final bytes = _slotBytes[i];
                    final label = HangSoUngDung.handoverPhotoLabels[i];
                    return GestureDetector(
                      onTap: () => _pickSlotImage(i),
                      child: Container(
                        decoration: BoxDecoration(
                          color: MauSacUngDung.surfaceSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: bytes != null
                                ? MauSacUngDung.successBorder
                                : MauSacUngDung.borderStrong,
                            width: bytes != null ? 1.5 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (bytes != null)
                              Image.memory(bytes, fit: BoxFit.cover)
                            else
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      color: MauSacUngDung.primaryLight,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_outlined,
                                      color: MauSacUngDung.primary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Chạm để chọn ảnh',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: MauSacUngDung.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            if (bytes != null) ...[
                              Positioned(
                                top: 6,
                                left: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: MauSacUngDung.success,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'Đã chọn ✓',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Material(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () => _zoomBytes(label, bytes),
                                    child: const Padding(
                                      padding: EdgeInsets.all(6),
                                      child: Icon(
                                        Icons.zoom_in_rounded,
                                        size: 16,
                                        color: MauSacUngDung.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                color: bytes != null
                                    ? const Color(0xAA0F172A)
                                    : MauSacUngDung.surface,
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: bytes != null
                                        ? Colors.white
                                        : MauSacUngDung.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_circle_outline_rounded),
            label: Text(
              _saving
                  ? 'Đang tải 5 ảnh & lưu biên bản...'
                  : _isReturn
                      ? 'Hoàn tất & Xác nhận trả xe'
                      : 'Hoàn tất & Xác nhận nhận xe',
            ),
          ),
        ],
      ),
    );
  }
}

class ManHinhBaoSuCo extends StatefulWidget {
  final DonDatXeModel? booking;

  const ManHinhBaoSuCo({super.key, this.booking});

  @override
  State<ManHinhBaoSuCo> createState() => _EmergencyReportScreenState();
}

class _EmergencyReportScreenState extends State<ManHinhBaoSuCo> {
  final _issueCtrl = TextEditingController(
    text: HangSoUngDung.emergencyIssueTypes.first,
  );
  final _descCtrl = TextEditingController();
  XFile? _image;
  Uint8List? _imageBytes;

  double _lat = HangSoUngDung.defaultLat;
  double _lng = HangSoUngDung.defaultLng;
  String _locationLabel = 'Khu vực TP. Vĩnh Long / Cầu Mỹ Thuận';
  bool _locating = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _detectGps(silent: true);
  }

  @override
  void dispose() {
    _issueCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _detectGps({bool silent = false}) async {
    setState(() => _locating = true);
    try {
      final perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 6),
          ),
        );
        if (mounted) {
          setState(() {
            _lat = pos.latitude;
            _lng = pos.longitude;
            _locationLabel = 'Tọa độ GPS thực tế đã cập nhật';
          });
        }
      }
    } catch (_) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Không lấy được GPS trực tiếp, đang dùng tọa độ mặc định TP. Vĩnh Long.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _pickPhoto() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (mounted) {
      setState(() {
        _image = x;
        _imageBytes = bytes;
      });
    }
  }

  Future<void> _send() async {
    final loaiSuCo = _issueCtrl.text.trim();
    if (loaiSuCo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn hoặc nhập loại sự cố.')),
      );
      return;
    }

    final user = context.read<BoQuanLyXacThuc>().nguoiDungHienTai!;
    setState(() => _sending = true);
    try {
      String? imgUrl;
      if (_imageBytes != null) {
        imgUrl = await DichVuCloudinary.taiLenBytes(
          _imageBytes!,
          filename: _image?.name ?? 'emergency.jpg',
          folder: 'emergencies',
        );
      }

      await FirebaseFirestore.instance
          .collection(HangSoUngDung.bangBaoCaoSuCo)
          .add({
        'ma_don': widget.booking?.id ?? '',
        'ten_xe': widget.booking?.tenXe ?? 'Chuyến thuê hiện tại',
        'ma_khach_hang': user.uid,
        'ten_khach_hang': user.hoTen,
        'loai_su_co': loaiSuCo,
        'mo_ta': _descCtrl.text.trim(),
        'danh_sach_anh': imgUrl != null ? [imgUrl] : [],
        'vi_do': _lat,
        'kinh_do': _lng,
        'ten_vi_tri': _locationLabel,
        'trang_thai': TrangThaiSuCo.choXuLy,
        'ngay_tao': FieldValue.serverTimestamp(),
      });

      await DichVuThongBao.thongBaoQuanTri(
        title: 'Báo cáo sự cố khẩn cấp!',
        body:
            '${user.hoTen} báo sự cố "$loaiSuCo" tại ${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)}.',
        type: LoaiThongBao.suCo,
      );

      if (mounted) {
        _descCtrl.clear();
        setState(() {
          _image = null;
          _imageBytes = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã gửi báo cáo sự cố kèm tọa độ GPS cho Admin!'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi gửi báo cáo: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _deleteReport(BaoCaoSuCoModel report) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa báo cáo sự cố?'),
        content: Text('Xóa báo cáo "${report.loaiSuCo}" đã xử lý này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: MauSacUngDung.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await FirebaseFirestore.instance
          .collection(HangSoUngDung.bangBaoCaoSuCo)
          .doc(report.id)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<BoQuanLyXacThuc>().nguoiDungHienTai!.uid;

    return Scaffold(
      backgroundColor: MauSacUngDung.background,
      appBar: AppBar(title: const Text('Báo cáo sự cố khẩn cấp')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Thẻ Hotline cứu hộ 24/7
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: MauSacUngDung.errorBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: MauSacUngDung.errorBorder),
              boxShadow: MauSacUngDung.cardShadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.phone_in_talk_rounded,
                    color: MauSacUngDung.error,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cứu hộ khẩn cấp 24/7',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: MauSacUngDung.error,
                        ),
                      ),
                      Text(
                        'Hotline: ${HangSoUngDung.supportPhone}',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: MauSacUngDung.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse('tel:${HangSoUngDung.supportPhone}'),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MauSacUngDung.error,
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: const Icon(Icons.call, size: 17),
                  label: const Text('Gọi cứu hộ'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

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
                  'Loại sự cố (chọn nhanh hoặc tự nhập)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: HangSoUngDung.emergencyIssueTypes.map((t) {
                    final selected = _issueCtrl.text.trim() == t;
                    return ChoiceChip(
                      label: Text(t),
                      selected: selected,
                      selectedColor: MauSacUngDung.errorBg,
                      checkmarkColor: MauSacUngDung.error,
                      side: BorderSide(
                        color: selected
                            ? MauSacUngDung.error
                            : MauSacUngDung.border,
                      ),
                      labelStyle: TextStyle(
                        color:
                            selected ? MauSacUngDung.error : MauSacUngDung.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (_) {
                        setState(() {
                          if (t == 'Khác') {
                            _issueCtrl.clear();
                          } else {
                            _issueCtrl.text = t;
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _issueCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Loại sự cố cụ thể',
                    hintText: 'Ví dụ: Thủng lốp sau bên phải, hết ắc quy...',
                    prefixIcon: Icon(
                      Icons.warning_amber_rounded,
                      color: MauSacUngDung.error,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả chi tiết tình trạng',
                    hintText: 'Vị trí dễ nhận biết, tình trạng xe hiện tại...',
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.heroEnd,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: MauSacUngDung.heroBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.my_location_rounded,
                        color: MauSacUngDung.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _locationLabel,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'GPS: ${_lat.toStringAsFixed(5)}, ${_lng.toStringAsFixed(5)}',
                              style: GiaoDienUngDung.tabularNumber.copyWith(
                                fontSize: 12,
                                color: MauSacUngDung.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _locating ? null : () => _detectGps(),
                        child: Text(_locating ? 'Đang lấy...' : 'Cập nhật GPS'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (_imageBytes != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          _imageBytes!,
                          width: 68,
                          height: 52,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickPhoto,
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: Text(
                          _imageBytes == null
                              ? 'Đính kèm ảnh hiện trường'
                              : 'Đổi ảnh hiện trường',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _sending ? null : _send,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MauSacUngDung.error,
                    ),
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded),
                    label: Text(
                      _sending ? 'Đang gửi báo cáo...' : 'Gửi báo cáo sự cố',
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          const Text(
            'Lịch sử báo cáo sự cố của bạn',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: MauSacUngDung.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection(HangSoUngDung.bangBaoCaoSuCo)
                .where('ma_khach_hang', isEqualTo: uid)
                .snapshots(),
            builder: (context, snap) {
              final reports = snap.data?.docs
                      .map((d) => BaoCaoSuCoModel.tuMap(d.data(), d.id))
                      .toList() ??
                  [];
              reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));

              if (reports.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: MauSacUngDung.border),
                  ),
                  child: const Text(
                    'Bạn chưa gửi báo cáo sự cố nào.',
                    style: TextStyle(color: MauSacUngDung.textSecondary),
                  ),
                );
              }

              return Column(
                children: reports.map((r) {
                  final resolved = r.status == TrangThaiSuCo.daXuLy;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: MauSacUngDung.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: MauSacUngDung.border),
                      boxShadow: MauSacUngDung.cardShadow,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            resolved ? MauSacUngDung.successBg : MauSacUngDung.errorBg,
                        child: Icon(
                          resolved
                              ? Icons.check_circle_outline
                              : Icons.warning_amber_rounded,
                          color: resolved ? MauSacUngDung.success : MauSacUngDung.error,
                        ),
                      ),
                      title: Text(
                        r.loaiSuCo,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${resolved ? "Đã xử lý" : "Đang chờ hỗ trợ"} · ${TienIchUngDung.dinhDangNgayGio(r.createdAt)}\n'
                        'GPS: ${r.lat.toStringAsFixed(4)}, ${r.lng.toStringAsFixed(4)}'
                        '${r.description.isNotEmpty ? "\n${r.description}" : ""}',
                        style: GiaoDienUngDung.tabularNumber.copyWith(fontSize: 12.5),
                      ),
                      trailing: resolved
                          ? IconButton(
                              tooltip: 'Xóa báo cáo đã xử lý',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: MauSacUngDung.error,
                              ),
                              onPressed: () => _deleteReport(r),
                            )
                          : null,
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
