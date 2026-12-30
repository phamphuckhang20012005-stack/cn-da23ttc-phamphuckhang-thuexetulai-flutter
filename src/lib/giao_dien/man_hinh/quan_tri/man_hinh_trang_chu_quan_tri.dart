import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/don_dat_xe_model.dart';
import '../../../du_lieu/mo_hinh/bao_cao_su_co_model.dart';
import '../../../du_lieu/mo_hinh/tin_nhan_model.dart';
import '../../../du_lieu/mo_hinh/nguoi_dung_model.dart';
import '../../../du_lieu/mo_hinh/phuong_tien_model.dart';
import '../../../du_lieu/kho_du_lieu/kho_don_dat_xe.dart';
import '../../../du_lieu/dich_vu/dich_vu_thong_bao.dart';
import '../../quan_ly_trang_thai/bo_quan_ly_xac_thuc.dart';
import '../dung_chung/man_hinh_ho_tro_thong_bao.dart';
import 'man_hinh_banner_quan_tri.dart';
import 'man_hinh_chat_quan_tri.dart';
import 'man_hinh_su_co_quan_tri.dart';
import 'man_hinh_duyet_kyc_quan_tri.dart';

class ManHinhTrangChuQuanTri extends StatelessWidget {
  final ValueChanged<int> onSwitchTab;

  const ManHinhTrangChuQuanTri({super.key, required this.onSwitchTab});

  Future<void> _approveBooking(
    BuildContext context,
    DonDatXeModel b,
  ) async {
    await FirebaseFirestore.instance
        .collection(HangSoUngDung.bangDonDatXe)
        .doc(b.id)
        .update({'trang_thai': TrangThaiDon.daDuyet});

    await DichVuThongBao.guiChoNguoiDung(
      userId: b.maKhachHang,
      title: 'Đơn thuê ${TienIchUngDung.maDonRutGon(b.id)} đã được duyệt',
      body:
          'Yêu cầu thuê ${b.tenXe} đã được Admin xác nhận. Vui lòng ký hợp đồng điện tử và đặt cọc 30%.',
      type: LoaiThongBao.donThue,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã xác nhận đơn ${TienIchUngDung.maDonRutGon(b.id)}!'),
        ),
      );
    }
  }

  Future<void> _rejectBooking(
    BuildContext context,
    DonDatXeModel b,
  ) async {
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Từ chối đơn ${TienIchUngDung.maDonRutGon(b.id)}?'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Lý do từ chối (tùy chọn)',
            hintText: 'Ví dụ: Xe trùng lịch bảo dưỡng đột xuất...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: MauSacUngDung.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xác nhận từ chối'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final reason = reasonCtrl.text.trim().isEmpty
        ? 'Đơn thuê không phù hợp lịch vận hành hiện tại'
        : reasonCtrl.text.trim();

    await FirebaseFirestore.instance
        .collection(HangSoUngDung.bangDonDatXe)
        .doc(b.id)
        .update({
      'trang_thai': TrangThaiDon.tuChoi,
      'ly_do_tu_choi': reason,
    });

    await DichVuThongBao.guiChoNguoiDung(
      userId: b.maKhachHang,
      title: 'Đơn thuê ${TienIchUngDung.maDonRutGon(b.id)} bị từ chối',
      body: 'Đơn ${b.tenXe} chưa được duyệt. Lý do: $reason',
      type: LoaiThongBao.donThue,
    );
  }

  Future<void> _confirmDepositQuick(
    BuildContext context,
    DonDatXeModel b,
  ) async {
    final code = TienIchUngDung.maDonRutGon(b.id);
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Đối soát tiền cọc $code'),
        content: Text(
          'Khách hàng: ${b.tenKhachHang}\n'
          'Phương tiện: ${b.tenXe}\n'
          'Số tiền cọc: ${TienIchUngDung.dinhDangTienVnd(b.tienCoc)}\n'
          'Nội dung CK: COC $code\n\n'
          'Xác nhận đã nhận đúng số tiền chuyển khoản VietQR MBBank?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: MauSacUngDung.error),
            onPressed: () => Navigator.pop(ctx, 'reject'),
            child: const Text('Chưa nhận cọc'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: MauSacUngDung.success),
            onPressed: () => Navigator.pop(ctx, 'confirm'),
            child: const Text('Xác nhận đã nhận cọc'),
          ),
        ],
      ),
    );
    if (action == 'confirm') {
      await KhoDonDatXe().adminXacNhanCoc(b);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã xác nhận cọc $code! Đã mở khóa nhận xe cho khách.',
            ),
          ),
        );
      }
    } else if (action == 'reject') {
      await KhoDonDatXe().adminTuChoiCoc(b, '');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã gửi thông báo chưa nhận cọc cho đơn $code.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminUser = context.watch<BoQuanLyXacThuc>().nguoiDungHienTai!;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(HangSoUngDung.bangPhuongTien)
          .snapshots(),
      builder: (context, vehSnap) {
        final vehicles = vehSnap.data?.docs
                .map((d) => PhuongTienModel.tuMap(d.data(), d.id))
                .toList() ??
            [];

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(HangSoUngDung.bangDonDatXe)
              .snapshots(),
          builder: (context, bookSnap) {
            final bookings = (bookSnap.data?.docs
                        .map((d) => DonDatXeModel.tuMap(d.data(), d.id))
                        .toList() ??
                    [])
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

            final pendingBookings = bookings
                .where((b) => b.status == TrangThaiDon.choDuyet)
                .toList();
            final waitingDepositBookings = bookings
                .where(
                  (b) =>
                      b.status == TrangThaiDon.daDuyet &&
                      b.daKyHopDong &&
                      b.daGuiCoc,
                )
                .toList();
            final activeVehicleIds = bookings
                .where((b) => b.status == TrangThaiDon.dangThue)
                .map((b) => b.maXe)
                .toSet();
            final rentedCount = vehicles
                .where(
                  (v) =>
                      v.status == TrangThaiXe.dangChoThue ||
                      activeVehicleIds.contains(v.id),
                )
                .length;
            final readyCount = vehicles
                .where(
                  (v) =>
                      v.status == TrangThaiXe.sanSang &&
                      v.hienThiChoThue &&
                      !activeVehicleIds.contains(v.id),
                )
                .length;

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(HangSoUngDung.bangBaoCaoSuCo)
                  .snapshots(),
              builder: (context, emerSnap) {
                final emergencies = (emerSnap.data?.docs
                            .map(
                              (d) =>
                                  BaoCaoSuCoModel.tuMap(d.data(), d.id),
                            )
                            .toList() ??
                        [])
                    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
                final pendingEmergencies = emergencies
                    .where((e) => e.status == TrangThaiSuCo.choXuLy)
                    .toList();

                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection(HangSoUngDung.bangNguoiDung)
                      .where('trang_thai_kyc', isEqualTo: TrangThaiKyc.choDuyet)
                      .snapshots(),
                  builder: (context, kycSnap) {
                    final pendingKyc = kycSnap.data?.docs
                            .map((d) => NguoiDungModel.tuMap(d.data(), d.id))
                            .toList() ??
                        [];

                    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection(HangSoUngDung.bangTinNhan)
                          .snapshots(),
                      builder: (context, msgSnap) {
                        final allMessages = (msgSnap.data?.docs
                                    .map(
                                      (d) =>
                                          TinNhanModel.tuMap(d.data(), d.id),
                                    )
                                    .toList() ??
                                [])
                            ..sort(
                              (a, b) => b.createdAt.compareTo(a.createdAt),
                            );
                        final roomIds =
                            allMessages.map((m) => m.maPhongChat).toSet();
                        final customerMessages = allMessages
                            .where((m) => m.vaiTroGui == VaiTroNguoiDung.khachHang)
                            .toList();
                        final latestCustomerMsg = customerMessages.isNotEmpty
                            ? customerMessages.first
                            : null;

                        return StreamBuilder<
                            QuerySnapshot<Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance
                              .collection(HangSoUngDung.bangThongBao)
                              .where('ma_nguoi_dung', isEqualTo: adminUser.uid)
                              .where('da_doc', isEqualTo: false)
                              .snapshots(),
                          builder: (context, notifSnap) {
                            final unreadNotifs =
                                notifSnap.data?.docs.length ?? 0;

                            return SafeArea(
                              child: Column(
                                children: [
                                  // Top bar gọn gàng: CHỈ tiêu đề + phụ đề trái & 1 nút "Thoát" phải
                                  _AdminTopBar(
                                    onLogout: () =>
                                        context.read<BoQuanLyXacThuc>().logout(),
                                  ),
                                  Expanded(
                                    child: ListView(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        14,
                                        16,
                                        24,
                                      ),
                                      children: [
                                        // 1. Thẻ tổng quan điều hành nền gradient Sky Blue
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
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                              color: MauSacUngDung.heroBorder,
                                            ),
                                            boxShadow: MauSacUngDung.cardShadow,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  const Expanded(
                                                    child: Text(
                                                      'Trung tâm điều hành · TP. Vĩnh Long',
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color:
                                                            MauSacUngDung.primary,
                                                      ),
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 5,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: MauSacUngDung.surface,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        20,
                                                      ),
                                                      border: Border.all(
                                                        color: MauSacUngDung
                                                            .heroBorder,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      '$rentedCount/${vehicles.length} đang chạy',
                                                      style: GiaoDienUngDung
                                                          .tabularNumber
                                                          .copyWith(
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color:
                                                            MauSacUngDung.primaryDark,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                pendingBookings.isEmpty &&
                                                        pendingEmergencies
                                                            .isEmpty &&
                                                        waitingDepositBookings
                                                            .isEmpty
                                                    ? 'Hệ thống đang vận hành ổn định'
                                                    : waitingDepositBookings
                                                            .isEmpty
                                                        ? 'Có ${pendingBookings.length} đơn thuê & ${pendingEmergencies.length} sự cố cần xử lý'
                                                        : 'Có ${pendingBookings.length} đơn duyệt, ${waitingDepositBookings.length} cọc & ${pendingEmergencies.length} sự cố chờ xử lý',
                                                style: const TextStyle(
                                                  fontSize: 18.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: MauSacUngDung.textPrimary,
                                                  height: 1.25,
                                                ),
                                              ),
                                              const SizedBox(height: 14),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .assignment_outlined,
                                                      count: pendingBookings
                                                          .length,
                                                      label: 'Đơn chờ duyệt',
                                                      color: MauSacUngDung.warning,
                                                      onTap: () =>
                                                          onSwitchTab(3),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .verified_user_outlined,
                                                      count: pendingKyc.length,
                                                      label: 'KYC chờ duyệt',
                                                      color: MauSacUngDung.success,
                                                      onTap: () =>
                                                          Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              const ManHinhDuyetKycQuanTri(),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .directions_car_outlined,
                                                      count: readyCount,
                                                      label: 'Xe sẵn sàng',
                                                      color: MauSacUngDung.primary,
                                                      onTap: () =>
                                                          onSwitchTab(1),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .warning_amber_rounded,
                                                      count: pendingEmergencies
                                                          .length,
                                                      label: 'Sự cố',
                                                      color: MauSacUngDung.error,
                                                      onTap: () =>
                                                          Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              const ManHinhSuCoQuanTri(),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .chat_bubble_outline_rounded,
                                                      count: roomIds.length,
                                                      label: 'Chat khách',
                                                      color: MauSacUngDung.primary,
                                                      onTap: () =>
                                                          Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              const ManHinhChatQuanTri(),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: _MetricChipBox(
                                                      icon: Icons
                                                          .notifications_none_rounded,
                                                      count: unreadNotifs,
                                                      label: 'Thông báo',
                                                      color: MauSacUngDung.warning,
                                                      onTap: () =>
                                                          Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              const ManHinhThongBao(),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),

                                        const SizedBox(height: 18),
                                        // 2. Danh sách "Đơn thuê mới cần duyệt"
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Đơn thuê mới cần duyệt (${pendingBookings.length})',
                                              style: GiaoDienUngDung.tabularNumber
                                                  .copyWith(
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w800,
                                                color: MauSacUngDung.textPrimary,
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () => onSwitchTab(3),
                                              child: Text(
                                                'Tất cả (${bookings.length})',
                                                style: GiaoDienUngDung.tabularNumber,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (pendingBookings.isEmpty)
                                          Container(
                                            padding: const EdgeInsets.all(14),
                                            decoration: BoxDecoration(
                                              color: MauSacUngDung.surface,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                color: MauSacUngDung.border,
                                              ),
                                            ),
                                            child: const Text(
                                              'Hiện không có đơn thuê nào đang chờ duyệt.',
                                              style: TextStyle(
                                                color: MauSacUngDung.textSecondary,
                                              ),
                                            ),
                                          )
                                        else
                                          ...pendingBookings.take(3).map(
                                                (b) => _PendingBookingQuickCard(
                                                  booking: b,
                                                  onReject: () =>
                                                      _rejectBooking(
                                                    context,
                                                    b,
                                                  ),
                                                  onApprove: () =>
                                                      _approveBooking(
                                                    context,
                                                    b,
                                                  ),
                                                ),
                                              ),

                                        const SizedBox(height: 18),
                                        // 4. Khối "Việc cần xử lý ngay"
                                        const Text(
                                          'Việc cần xử lý ngay',
                                          style: TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            color: MauSacUngDung.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        if (pendingEmergencies.isEmpty &&
                                            waitingDepositBookings.isEmpty &&
                                            pendingKyc.isEmpty &&
                                            latestCustomerMsg == null)
                                          Container(
                                            padding: const EdgeInsets.all(14),
                                            decoration: BoxDecoration(
                                              color: MauSacUngDung.surface,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                color: MauSacUngDung.border,
                                              ),
                                            ),
                                            child: const Text(
                                              'Tất cả sự cố, hồ sơ KYC và tin nhắn đã được xử lý.',
                                              style: TextStyle(
                                                color: MauSacUngDung.textSecondary,
                                              ),
                                            ),
                                          )
                                        else ...[
                                          if (waitingDepositBookings
                                              .isNotEmpty) ...[
                                            _UrgentActionBanner(
                                              bgColor: MauSacUngDung.warningBg,
                                              borderColor:
                                                  MauSacUngDung.warningBorder,
                                              icon: Icons.qr_code_2_rounded,
                                              accentColor: MauSacUngDung.warning,
                                              title:
                                                  'Xác nhận cọc ${TienIchUngDung.maDonRutGon(waitingDepositBookings.first.id)} · ${TienIchUngDung.dinhDangTienVnd(waitingDepositBookings.first.tienCoc)}',
                                              subtitle:
                                                  '${waitingDepositBookings.first.tenKhachHang} · ${waitingDepositBookings.first.tenXe} (${waitingDepositBookings.length} đơn chờ cọc)',
                                              buttonLabel: 'Xác nhận cọc',
                                              onPressed: () =>
                                                  _confirmDepositQuick(
                                                context,
                                                waitingDepositBookings.first,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                          ],
                                          if (pendingEmergencies.isNotEmpty)
                                            _UrgentActionBanner(
                                              bgColor: MauSacUngDung.errorBg,
                                              borderColor:
                                                  MauSacUngDung.errorBorder,
                                              icon: Icons
                                                  .warning_amber_rounded,
                                              accentColor: MauSacUngDung.error,
                                              title:
                                                  '${pendingEmergencies.first.loaiSuCo} · ${TienIchUngDung.maDonRutGon(pendingEmergencies.first.maDon)}',
                                              subtitle:
                                                  '${pendingEmergencies.first.tenKhachHang} · ${pendingEmergencies.first.tenXe}',
                                              buttonLabel: 'Xử lý ngay',
                                              onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const ManHinhSuCoQuanTri(),
                                                ),
                                              ),
                                            ),
                                          if (pendingKyc.isNotEmpty) ...[
                                            const SizedBox(height: 8),
                                            _UrgentActionBanner(
                                              bgColor: MauSacUngDung.warningBg,
                                              borderColor:
                                                  MauSacUngDung.warningBorder,
                                              icon: Icons
                                                  .verified_user_outlined,
                                              accentColor: MauSacUngDung.warning,
                                              title:
                                                  'KYC chờ duyệt: ${pendingKyc.first.hoTen}',
                                              subtitle:
                                                  'GPLX ${pendingKyc.first.soGplx.isEmpty ? "chưa nhập" : pendingKyc.first.soGplx} · Hạng ${pendingKyc.first.hangGplx}',
                                              buttonLabel: 'Duyệt KYC',
                                              onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const ManHinhDuyetKycQuanTri(),
                                                ),
                                              ),
                                            ),
                                          ],
                                          if (latestCustomerMsg != null) ...[
                                            const SizedBox(height: 8),
                                            _UrgentActionBanner(
                                              bgColor: MauSacUngDung.reminderBg,
                                              borderColor:
                                                  MauSacUngDung.heroBorder,
                                              icon: Icons
                                                  .chat_bubble_outline_rounded,
                                              accentColor: MauSacUngDung.primary,
                                              title:
                                                  'Tin nhắn từ ${latestCustomerMsg.tenNguoiGui.isEmpty ? "Khách hàng" : latestCustomerMsg.tenNguoiGui}',
                                              subtitle:
                                                  '"${latestCustomerMsg.content}"',
                                              buttonLabel: 'Trả lời',
                                              onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      ManHinhChatQuanTri(
                                                    initialRoomId:
                                                        latestCustomerMsg
                                                            .maPhongChat,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],

                                        const SizedBox(height: 18),
                                        // 5. Lưới "Chức năng vận hành"
                                        const Text(
                                          'Chức năng vận hành',
                                          style: TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            color: MauSacUngDung.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        GridView.count(
                                          crossAxisCount: 2,
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          mainAxisSpacing: 10,
                                          crossAxisSpacing: 10,
                                          childAspectRatio: 2.3,
                                          children: [
                                            _OpShortcutTile(
                                              icon: Icons.assignment_outlined,
                                              color: MauSacUngDung.primary,
                                              bg: MauSacUngDung.primaryLight,
                                              title: 'Đơn thuê',
                                              subtitle:
                                                  '${pendingBookings.length} đơn chờ duyệt',
                                              onTap: () => onSwitchTab(3),
                                            ),
                                            _OpShortcutTile(
                                              icon: Icons
                                                  .directions_car_outlined,
                                              color: MauSacUngDung.primary,
                                              bg: MauSacUngDung.primaryLight,
                                              title: 'Đội xe',
                                              subtitle:
                                                  '${vehicles.length} xe trong bãi',
                                              onTap: () => onSwitchTab(1),
                                            ),
                                            _OpShortcutTile(
                                              icon: Icons.near_me_outlined,
                                              color: MauSacUngDung.primary,
                                              bg: MauSacUngDung.primaryLight,
                                              title: 'Theo dõi GPS',
                                              subtitle:
                                                  '$rentedCount xe đang chạy',
                                              onTap: () => onSwitchTab(2),
                                            ),
                                            _OpShortcutTile(
                                              icon: Icons.bar_chart_rounded,
                                              color: MauSacUngDung.success,
                                              bg: MauSacUngDung.successBg,
                                              title: 'Thống kê',
                                              subtitle: 'Doanh thu đa kỳ',
                                              onTap: () => onSwitchTab(4),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        GridView.count(
                                          crossAxisCount: 2,
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          mainAxisSpacing: 10,
                                          crossAxisSpacing: 10,
                                          childAspectRatio: 2.3,
                                          children: [
                                            _OpShortcutTile(
                                              icon:
                                                  Icons.verified_user_outlined,
                                              color: MauSacUngDung.success,
                                              bg: MauSacUngDung.successBg,
                                              title: 'Duyệt hồ sơ KYC',
                                              subtitle:
                                                  '${pendingKyc.length} hồ sơ chờ xác thực',
                                              onTap: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const ManHinhDuyetKycQuanTri(),
                                                ),
                                              ),
                                            ),
                                            _OpShortcutTile(
                                              icon:
                                                  Icons.view_carousel_outlined,
                                              color: MauSacUngDung.primary,
                                              bg: MauSacUngDung.primaryLight,
                                              title: 'Banner trang chủ',
                                              subtitle:
                                                  'Cập nhật nội dung nổi bật',
                                              onTap: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const ManHinhBannerQuanTri(),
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
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

class _AdminTopBar extends StatelessWidget {
  final VoidCallback onLogout;

  const _AdminTopBar({required this.onLogout});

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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: MauSacUngDung.skyButtonGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.admin_panel_settings_outlined,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trang chủ Quản trị',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
                Text(
                  'Tin chính & Điều phối hệ thống DriveVN',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: MauSacUngDung.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: onLogout,
            style: OutlinedButton.styleFrom(
              backgroundColor: MauSacUngDung.errorBg,
              foregroundColor: MauSacUngDung.error,
              side: const BorderSide(color: MauSacUngDung.errorBorder),
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            icon: const Icon(Icons.logout_rounded, size: 17),
            label: const Text('Thoát'),
          ),
        ],
      ),
    );
  }
}

class _MetricChipBox extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MetricChipBox({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MauSacUngDung.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: MauSacUngDung.border),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 5),
                  Text(
                    '$count',
                    style: GiaoDienUngDung.tabularNumber.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: MauSacUngDung.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PendingBookingQuickCard extends StatelessWidget {
  final DonDatXeModel booking;
  final VoidCallback onReject;
  final VoidCallback onApprove;

  const _PendingBookingQuickCard({
    required this.booking,
    required this.onReject,
    required this.onApprove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MauSacUngDung.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: MauSacUngDung.warningBorder, width: 1.2),
        boxShadow: MauSacUngDung.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${TienIchUngDung.maDonRutGon(booking.id)} · ${booking.tenXe}',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                TienIchUngDung.dinhDangTienVnd(booking.tongTien),
                style: GiaoDienUngDung.tabularNumber.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: MauSacUngDung.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Khách: ${booking.tenKhachHang} · ${TienIchUngDung.dinhDangNgay(booking.ngayNhanXe)} → ${TienIchUngDung.dinhDangNgay(booking.ngayTraXe)}',
            style: GiaoDienUngDung.tabularNumber.copyWith(
              fontSize: 12.5,
              color: MauSacUngDung.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReject,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: MauSacUngDung.errorBg,
                    foregroundColor: MauSacUngDung.error,
                    side: const BorderSide(color: MauSacUngDung.errorBorder),
                    minimumSize: const Size(0, 44),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 17),
                  label: const Text('Từ chối'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onApprove,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 17),
                  label: const Text('Xác nhận đơn'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UrgentActionBanner extends StatelessWidget {
  final Color bgColor;
  final Color borderColor;
  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _UrgentActionBanner({
    required this.bgColor,
    required this.borderColor,
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: MauSacUngDung.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: accentColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: MauSacUngDung.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}

class _OpShortcutTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OpShortcutTile({
    required this.icon,
    required this.color,
    required this.bg,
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
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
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
                        style: GiaoDienUngDung.tabularNumber.copyWith(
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
