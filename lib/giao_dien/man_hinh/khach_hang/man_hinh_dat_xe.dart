import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/don_dat_xe_model.dart';
import '../../../du_lieu/mo_hinh/phuong_tien_model.dart';
import '../../../du_lieu/kho_du_lieu/kho_don_dat_xe.dart';
import '../../quan_ly_trang_thai/bo_quan_ly_xac_thuc.dart';
import 'man_hinh_xac_thuc_kyc.dart';

class ManHinhDatXe extends StatefulWidget {
  final PhuongTienModel vehicle;
  final DateTime? initialStart;
  final DateTime? initialEnd;

  const ManHinhDatXe({
    super.key,
    required this.vehicle,
    this.initialStart,
    this.initialEnd,
  });

  @override
  State<ManHinhDatXe> createState() => _BookingCheckoutScreenState();
}

class _BookingCheckoutScreenState extends State<ManHinhDatXe> {
  late DateTime _startDateTime;
  late DateTime _endDateTime;
  String _pickupMethod = HangSoUngDung.pickupMethods.first;
  final String _paymentMethod = HangSoUngDung.paymentMethods.first;
  final _deliveryAddressCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _acceptedTerms = true;
  bool _submitting = false;

  bool get _isDelivery => _pickupMethod == HangSoUngDung.pickupMethods[1];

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

  @override
  void dispose() {
    _deliveryAddressCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final current = isStart ? _startDateTime : _endDateTime;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: current.isBefore(today) ? today : current,
      firstDate: today,
      lastDate: today.add(const Duration(days: 180)),
      helpText: isStart ? 'Chọn ngày nhận xe' : 'Chọn ngày trả xe',
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
      helpText: isStart ? 'Chọn giờ nhận xe' : 'Chọn giờ trả xe',
    );
    if (!mounted) return;

    final time =
        pickedTime ?? TimeOfDay(hour: current.hour, minute: current.minute);
    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      time.hour,
      time.minute,
    );

    setState(() {
      if (isStart) {
        _startDateTime = combined;
        if (!_endDateTime.isAfter(_startDateTime)) {
          _endDateTime = _startDateTime.add(const Duration(days: 1));
        }
      } else {
        _endDateTime = combined;
      }
    });
  }

  Future<void> _openKycGate() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const ManHinhXacThucKyc(fromBookingFlow: true),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _submitBooking(bool hasConflict) async {
    final user = context.read<BoQuanLyXacThuc>().nguoiDungHienTai!;
    if (!user.daDuyetKyc) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hồ sơ KYC của bạn cần được duyệt trước khi đặt xe.'),
        ),
      );
      return;
    }
    if (!_endDateTime.isAfter(_startDateTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thời gian trả xe phải sau thời gian nhận xe.'),
        ),
      );
      return;
    }
    if (hasConflict) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Khoảng thời gian này bị trùng lịch. Vui lòng chọn ngày khác.',
          ),
        ),
      );
      return;
    }
    if (_isDelivery && _deliveryAddressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập địa chỉ giao xe tận nơi.')),
      );
      return;
    }
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng xác nhận đồng ý điều khoản đặt xe.'),
        ),
      );
      return;
    }

    final days = TienIchUngDung.tinhSoNgayThue(_startDateTime, _endDateTime);
    final total = days * widget.vehicle.giaThueNgay;
    final deposit = (total * 0.3).round();

    setState(() => _submitting = true);
    try {
      final booking = DonDatXeModel(
        id: '',
        maXe: widget.vehicle.id,
        tenXe: widget.vehicle.name,
        anhXe: widget.vehicle.imageUrls.isNotEmpty
            ? widget.vehicle.imageUrls.first
            : '',
        bienSoXe: widget.vehicle.bienSo,
        maKhachHang: user.uid,
        tenKhachHang: user.hoTen,
        soDienThoaiKhach: user.phone,
        ngayNhanXe: _startDateTime,
        ngayTraXe: _endDateTime,
        soNgayThue: days,
        giaThueNgay: widget.vehicle.giaThueNgay,
        tongTien: total,
        tienCoc: deposit,
        status: TrangThaiDon.choDuyet,
        phuongThucThanhToan: _paymentMethod,
        hinhThucNhanXe: _pickupMethod,
        diaChiGiaoXe: _isDelivery
            ? _deliveryAddressCtrl.text.trim()
            : widget.vehicle.address,
        notes: _noteCtrl.text.trim(),
        createdAt: DateTime.now(),
      );
      await KhoDonDatXe().taoDonDatXe(booking);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã gửi yêu cầu đặt xe! Chờ Admin duyệt đơn.'),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể đặt xe: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<BoQuanLyXacThuc>().nguoiDungHienTai!;
    final v = widget.vehicle;
    final days = TienIchUngDung.tinhSoNgayThue(_startDateTime, _endDateTime);
    final total = days * v.giaThueNgay;
    final deposit = (total * 0.3).round();
    final remaining = total - deposit;

    return StreamBuilder<List<DonDatXeModel>>(
      stream: KhoDonDatXe().theoDoiLichDaKhoaCuaXe(v.id),
      builder: (context, lockedSnap) {
        final locked = lockedSnap.data ?? [];
        final hasConflict = locked.any(
          (b) => TienIchUngDung.kiemTraTrungKhoangNgay(
            _startDateTime,
            _endDateTime,
            b.ngayNhanXe,
            b.ngayTraXe,
          ),
        );

        return Scaffold(
          backgroundColor: MauSacUngDung.background,
          appBar: AppBar(title: const Text('Xác nhận & Đặt xe')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 112),
            children: [
              // Cổng kiểm tra KYC
              if (!user.daDuyetKyc)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: user.trangThaiKyc == TrangThaiKyc.tuChoi
                        ? MauSacUngDung.errorBg
                        : MauSacUngDung.warningBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: user.trangThaiKyc == TrangThaiKyc.tuChoi
                          ? MauSacUngDung.errorBorder
                          : MauSacUngDung.warningBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: user.trangThaiKyc == TrangThaiKyc.tuChoi
                                ? MauSacUngDung.error
                                : MauSacUngDung.warning,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              user.trangThaiKyc == TrangThaiKyc.choDuyet
                                  ? 'Hồ sơ CCCD/GPLX đang chờ Admin duyệt'
                                  : user.trangThaiKyc == TrangThaiKyc.tuChoi
                                      ? 'Hồ sơ KYC bị từ chối · Cần nộp lại'
                                      : 'Yêu cầu xác thực CCCD & GPLX trước khi đặt xe',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: user.trangThaiKyc == TrangThaiKyc.tuChoi
                                    ? MauSacUngDung.error
                                    : MauSacUngDung.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        user.trangThaiKyc == TrangThaiKyc.choDuyet
                            ? 'Bạn đã nộp hồ sơ (${user.soCccd} · GPLX ${user.soGplx} hạng ${user.hangGplx}). Vui lòng chờ Admin duyệt hoặc kiểm tra lại giấy tờ.'
                            : 'Vui lòng tải ảnh CCCD, Số GPLX và Hạng bằng. Sau khi nộp xong, bấm "Tiếp tục đặt xe" để quay lại trang này.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: MauSacUngDung.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _openKycGate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: user.trangThaiKyc == TrangThaiKyc.tuChoi
                              ? MauSacUngDung.error
                              : MauSacUngDung.warning,
                        ),
                        icon: const Icon(Icons.badge_outlined, size: 18),
                        label: Text(
                          user.trangThaiKyc == TrangThaiKyc.choDuyet
                              ? 'Xem lại hồ sơ KYC'
                              : 'Xác thực ngay',
                        ),
                      ),
                    ],
                  ),
                ),

              // Thẻ tóm tắt xe nhỏ gọn
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: MauSacUngDung.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: MauSacUngDung.border),
                  boxShadow: MauSacUngDung.cardShadow,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: v.imageUrls.isNotEmpty
                          ? Image.network(
                              v.imageUrls.first,
                              headers: TienIchUngDung.headerAnhMang,
                              width: 88,
                              height: 64,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 88,
                                height: 64,
                                color: MauSacUngDung.surfaceSoft,
                                child: const Icon(Icons.directions_car),
                              ),
                            )
                          : Container(
                              width: 88,
                              height: 64,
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
                            v.name,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: MauSacUngDung.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Biển số ${v.bienSo} · ${v.seats} chỗ · ${v.hopSo}',
                            style: GiaoDienUngDung.tabularNumber.copyWith(
                              fontSize: 12,
                              color: MauSacUngDung.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${TienIchUngDung.dinhDangTienVnd(v.giaThueNgay)} / ngày',
                            style: GiaoDienUngDung.tabularNumber.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: MauSacUngDung.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Thông tin chuyến đi
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: MauSacUngDung.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: MauSacUngDung.border),
                  boxShadow: MauSacUngDung.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin chuyến đi',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: MauSacUngDung.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _DateRowTile(
                      icon: Icons.login_rounded,
                      label: 'Nhận xe',
                      value: TienIchUngDung.dinhDangNgayGio(_startDateTime),
                      onTap: () => _pickDateTime(isStart: true),
                    ),
                    const SizedBox(height: 8),
                    _DateRowTile(
                      icon: Icons.logout_rounded,
                      label: 'Trả xe',
                      value: TienIchUngDung.dinhDangNgayGio(_endDateTime),
                      onTap: () => _pickDateTime(isStart: false),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Thời gian thuê: $days ngày',
                      style: GiaoDienUngDung.tabularNumber.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: MauSacUngDung.primary,
                      ),
                    ),
                    if (hasConflict) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: MauSacUngDung.errorBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: MauSacUngDung.errorBorder),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: MauSacUngDung.error,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Lịch chọn bị trùng với đơn đặt khác. Hãy đổi giờ/ngày nhận trả.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: MauSacUngDung.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Giao xe tận nơi',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: MauSacUngDung.textPrimary,
                                ),
                              ),
                              Text(
                                _isDelivery
                                    ? 'Nhập địa chỉ giao xe bên dưới'
                                    : 'Nhận tại bãi: ${v.address}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: MauSacUngDung.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _isDelivery,
                          onChanged: (val) => setState(() {
                            _pickupMethod = val
                                ? HangSoUngDung.pickupMethods[1]
                                : HangSoUngDung.pickupMethods[0];
                          }),
                        ),
                      ],
                    ),
                    if (_isDelivery) ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: _deliveryAddressCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Địa chỉ giao xe tận nơi (TP. Vĩnh Long)',
                          hintText: 'Số nhà, tên đường, phường/xã...',
                          prefixIcon: Icon(
                            Icons.home_outlined,
                            color: MauSacUngDung.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Chi tiết giá
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: MauSacUngDung.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: MauSacUngDung.border),
                  boxShadow: MauSacUngDung.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Chi tiết giá',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: MauSacUngDung.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SummaryRow(
                      'Đơn giá thuê (${TienIchUngDung.dinhDangTienVnd(v.giaThueNgay)} × $days ngày)',
                      TienIchUngDung.dinhDangTienVnd(total),
                    ),
                    const SizedBox(height: 8),
                    _SummaryRow(
                      'Thanh toán khi nhận xe (70%)',
                      TienIchUngDung.dinhDangTienVnd(remaining),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(),
                    ),
                    _SummaryRow(
                      'Đặt cọc 30% (sau khi duyệt & ký HĐ)',
                      TienIchUngDung.dinhDangTienVnd(deposit),
                      color: MauSacUngDung.primary,
                      bold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Phương thức thanh toán cọc (chỉ VietQR MBBank)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: MauSacUngDung.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: MauSacUngDung.border),
                  boxShadow: MauSacUngDung.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Phương thức thanh toán cọc',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: MauSacUngDung.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: MauSacUngDung.reminderBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: MauSacUngDung.primary,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.qr_code_2_rounded,
                            color: MauSacUngDung.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _paymentMethod,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: MauSacUngDung.primaryDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Quét mã QR chuyển khoản cọc 30% · Admin xác nhận trước khi nhận xe',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: MauSacUngDung.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.check_circle_rounded,
                            color: MauSacUngDung.primary,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _noteCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Ghi chú cho chủ xe (tùy chọn)',
                        hintText:
                            'Ví dụ: Cần thêm giá đỡ điện thoại, nhận đúng 08:00...',
                      ),
                    ),
                    const SizedBox(height: 6),
                    CheckboxListTile(
                      value: _acceptedTerms,
                      contentPadding: EdgeInsets.zero,
                      activeColor: MauSacUngDung.primary,
                      title: const Text(
                        'Tôi cam kết thông tin chính xác và đồng ý ký hợp đồng điện tử sau khi đơn được duyệt.',
                        style: TextStyle(fontSize: 12.5),
                      ),
                      onChanged: (val) =>
                          setState(() => _acceptedTerms = val ?? false),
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
              child: ElevatedButton(
                onPressed: (_submitting || !user.daDuyetKyc || hasConflict)
                    ? null
                    : () => _submitBooking(hasConflict),
                child: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        !user.daDuyetKyc
                            ? 'Cần duyệt KYC để đặt xe'
                            : 'Xác nhận đặt xe (${TienIchUngDung.dinhDangTienVnd(total)})',
                        style: GiaoDienUngDung.tabularNumber,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DateRowTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateRowTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MauSacUngDung.surfaceSoft,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: MauSacUngDung.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: MauSacUngDung.primary),
              const SizedBox(width: 10),
              Text(
                '$label:',
                style: const TextStyle(
                  fontSize: 13,
                  color: MauSacUngDung.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  value,
                  style: GiaoDienUngDung.tabularNumber.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
              ),
              const Icon(
                Icons.edit_calendar_outlined,
                size: 17,
                color: MauSacUngDung.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final bool bold;

  const _SummaryRow(
    this.label,
    this.value, {
    this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: bold ? MauSacUngDung.textPrimary : MauSacUngDung.textSecondary,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: GiaoDienUngDung.tabularNumber.copyWith(
            fontSize: bold ? 15.5 : 13.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            color: color ?? MauSacUngDung.textPrimary,
          ),
        ),
      ],
    );
  }
}
