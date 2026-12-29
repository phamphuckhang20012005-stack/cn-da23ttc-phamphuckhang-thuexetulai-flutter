import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/don_dat_xe_model.dart';
import '../../../du_lieu/kho_du_lieu/kho_don_dat_xe.dart';
import '../../quan_ly_trang_thai/bo_quan_ly_xac_thuc.dart';

class ManHinhHopDong extends StatefulWidget {
  final DonDatXeModel booking;

  const ManHinhHopDong({super.key, required this.booking});

  @override
  State<ManHinhHopDong> createState() => _ContractScreenState();
}

class _ContractScreenState extends State<ManHinhHopDong> {
  late final TextEditingController _sigCtrl;
  bool _agree = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<BoQuanLyXacThuc>().nguoiDungHienTai;
    _sigCtrl = TextEditingController(
      text: widget.booking.tenChuKy.isNotEmpty
          ? widget.booking.tenChuKy
          : (user?.hoTen ?? widget.booking.tenKhachHang),
    );
    _agree = widget.booking.daKyHopDong;
  }

  @override
  void dispose() {
    _sigCtrl.dispose();
    super.dispose();
  }

  Future<void> _signAndContinue() async {
    if (_sigCtrl.text.trim().length < 3 || !_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Vui lòng nhập họ tên chữ ký điện tử và tick đồng ý điều khoản.',
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await KhoDonDatXe().kyHopDong(
        maDon: widget.booking.id,
        tenChuKy: _sigCtrl.text.trim(),
      );

      final updatedBooking = DonDatXeModel(
        id: widget.booking.id,
        maXe: widget.booking.maXe,
        tenXe: widget.booking.tenXe,
        anhXe: widget.booking.anhXe,
        bienSoXe: widget.booking.bienSoXe,
        maKhachHang: widget.booking.maKhachHang,
        tenKhachHang: widget.booking.tenKhachHang,
        soDienThoaiKhach: widget.booking.soDienThoaiKhach,
        ngayNhanXe: widget.booking.ngayNhanXe,
        ngayTraXe: widget.booking.ngayTraXe,
        soNgayThue: widget.booking.soNgayThue,
        giaThueNgay: widget.booking.giaThueNgay,
        tongTien: widget.booking.tongTien,
        tienCoc: widget.booking.tienCoc,
        status: widget.booking.status,
        phuongThucThanhToan: HangSoUngDung.paymentMethods.first,
        hinhThucNhanXe: widget.booking.hinhThucNhanXe,
        diaChiGiaoXe: widget.booking.diaChiGiaoXe,
        notes: widget.booking.notes,
        daKyHopDong: true,
        tenChuKy: _sigCtrl.text.trim(),
        ngayKyHopDong: DateTime.now(),
        lyDoTuChoi: widget.booking.lyDoTuChoi,
        daGuiCoc: widget.booking.daGuiCoc,
        ngayGuiCoc: widget.booking.ngayGuiCoc,
        ngayXacNhanCoc: widget.booking.ngayXacNhanCoc,
        lyDoTuChoiCoc: widget.booking.lyDoTuChoiCoc,
        daDanhGia: widget.booking.daDanhGia,
        createdAt: widget.booking.createdAt,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã ký hợp đồng điện tử! Chuyển sang thanh toán cọc.'),
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ManHinhThanhToanCoc(booking: updatedBooking),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi ký hợp đồng: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<BoQuanLyXacThuc>().nguoiDungHienTai!;
    final b = widget.booking;
    final code = TienIchUngDung.maDonRutGon(b.id);

    return Scaffold(
      backgroundColor: MauSacUngDung.background,
      appBar: AppBar(title: Text('Hợp đồng điện tử $code')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: MauSacUngDung.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: MauSacUngDung.border),
              boxShadow: MauSacUngDung.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quốc hiệu & Tiêu ngữ chuẩn hành chính Việt Nam
                const Center(
                  child: Column(
                    children: [
                      Text(
                        'CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: MauSacUngDung.textPrimary,
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Độc lập - Tự do - Hạnh phúc',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: MauSacUngDung.textPrimary,
                        ),
                      ),
                      SizedBox(height: 6),
                      SizedBox(
                        width: 150,
                        child: Divider(
                          color: MauSacUngDung.textPrimary,
                          thickness: 1.2,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'HỢP ĐỒNG THUÊ XE TỰ LÁI ĐIỆN TỬ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: MauSacUngDung.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: MauSacUngDung.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Mã hợp đồng: HD-$code · Ngày lập: ${TienIchUngDung.dinhDangNgay(DateTime.now())}',
                      style: GiaoDienUngDung.tabularNumber.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MauSacUngDung.primaryDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                _ContractGroupBox(
                  title: 'BÊN A (BÊN CHO THUÊ)',
                  child: const Text(
                    'Đơn vị: ${HangSoUngDung.companyName}\n'
                    'Địa chỉ: ${HangSoUngDung.companyAddress}\n'
                    'Điện thoại: ${HangSoUngDung.supportPhone}',
                    style: TextStyle(
                      fontSize: 13,
                      color: MauSacUngDung.textPrimary,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                _ContractGroupBox(
                  title: 'BÊN B (BÊN THUÊ XE)',
                  child: Column(
                    children: [
                      _ContractLine('Họ và tên', user.hoTen),
                      _ContractLine('Số điện thoại', user.phone),
                      _ContractLine(
                        'Số CCCD',
                        user.soCccd.isEmpty
                            ? 'Đã đối chiếu trên hệ thống'
                            : user.soCccd,
                      ),
                      _ContractLine(
                        'Số GPLX',
                        user.soGplx.isEmpty
                            ? 'Đã đối chiếu trên hệ thống'
                            : user.soGplx,
                      ),
                      _ContractLine('Hạng bằng GPLX', 'Hạng ${user.hangGplx}'),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                _ContractGroupBox(
                  title: 'NỘI DUNG PHƯƠNG TIỆN & THỜI GIAN THUÊ',
                  child: Column(
                    children: [
                      _ContractLine('Phương tiện', b.tenXe),
                      _ContractLine(
                        'Biển kiểm soát',
                        b.bienSoXe.isEmpty
                            ? 'Theo hồ sơ xe'
                            : b.bienSoXe,
                      ),
                      _ContractLine(
                        'Thời gian nhận xe',
                        TienIchUngDung.dinhDangNgayGio(b.ngayNhanXe),
                      ),
                      _ContractLine(
                        'Thời gian trả xe',
                        TienIchUngDung.dinhDangNgayGio(b.ngayTraXe),
                      ),
                      _ContractLine('Số ngày thuê', '${b.soNgayThue} ngày'),
                      _ContractLine('Hình thức giao nhận', b.hinhThucNhanXe),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Divider(),
                      ),
                      _ContractLine(
                        'Tổng giá trị hợp đồng',
                        TienIchUngDung.dinhDangTienVnd(b.tongTien),
                        highlight: true,
                      ),
                      _ContractLine(
                        'Tiền đặt cọc (30%)',
                        TienIchUngDung.dinhDangTienVnd(b.tienCoc),
                        highlight: true,
                      ),
                      _ContractLine(
                        'Thanh toán khi nhận xe (70%)',
                        TienIchUngDung.dinhDangTienVnd(b.soTienConLai),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                const Text(
                  'ĐIỀU KHOẢN QUYỀN VÀ NGHĨA VỤ',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '1. Bên A cam kết giao xe đúng chủng loại, đủ giấy tờ hợp lệ, đảm bảo an toàn kỹ thuật và lập biên bản bàn giao 5 ảnh.\n'
                  '2. Bên B cam kết điều khiển xe đúng quy định Luật Giao thông đường bộ, không sử dụng xe vào mục đích phi pháp hoặc cho thuê lại.\n'
                  '3. Bên B thực hiện đặt cọc 30% qua VietQR MBBank sau khi ký hợp đồng này, chờ Bên A xác nhận cọc trước khi nhận xe và thanh toán 70% còn lại khi nhận xe.\n'
                  '4. Khi xảy ra sự cố trên đường, Bên B thông báo ngay qua chức năng Báo sự cố GPS hoặc Hotline để phối hợp xử lý.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: MauSacUngDung.textSecondary,
                    height: 1.5,
                  ),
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Chữ ký điện tử Bên B',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _sigCtrl,
                  enabled: !b.daKyHopDong,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nhập đầy đủ họ tên để ký xác nhận',
                    prefixIcon: Icon(
                      Icons.draw_outlined,
                      color: MauSacUngDung.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                CheckboxListTile(
                  value: _agree,
                  contentPadding: EdgeInsets.zero,
                  activeColor: MauSacUngDung.primary,
                  title: const Text(
                    'Tôi đã đọc kỹ và đồng ý toàn bộ điều khoản trong hợp đồng điện tử này.',
                    style: TextStyle(fontSize: 13),
                  ),
                  onChanged: b.daKyHopDong
                      ? null
                      : (v) => setState(() => _agree = v ?? false),
                ),
                const SizedBox(height: 8),
                if (b.daKyHopDong)
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ManHinhThanhToanCoc(booking: b),
                        ),
                      );
                    },
                    icon: const Icon(Icons.qr_code_2_rounded),
                    label: const Text('Đã ký · Chuyển sang Thanh toán cọc'),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _signAndContinue,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.verified_outlined),
                    label: Text(
                      _saving
                          ? 'Đang lưu chữ ký...'
                          : 'Ký hợp đồng & Thanh toán cọc',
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

class _ContractGroupBox extends StatelessWidget {
  final String title;
  final Widget child;

  const _ContractGroupBox({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MauSacUngDung.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MauSacUngDung.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: MauSacUngDung.primary,
            ),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _ContractLine extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _ContractLine(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 13,
                color: MauSacUngDung.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GiaoDienUngDung.tabularNumber.copyWith(
                fontSize: 13,
                fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                color: highlight ? MauSacUngDung.primary : MauSacUngDung.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ManHinhThanhToanCoc extends StatefulWidget {
  final DonDatXeModel booking;

  const ManHinhThanhToanCoc({super.key, required this.booking});

  @override
  State<ManHinhThanhToanCoc> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<ManHinhThanhToanCoc> {
  bool _confirming = false;

  void _copy(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã sao chép $label: $text')),
    );
  }

  Future<void> _submitTransferred(DonDatXeModel b) async {
    setState(() => _confirming = true);
    try {
      await KhoDonDatXe().guiThongBaoChuyenCoc(b);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Đã gửi báo chuyển khoản cọc! Chờ Admin xác nhận để mở khóa nhận xe.',
            ),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi gửi xác nhận chuyển khoản: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(HangSoUngDung.bangDonDatXe)
          .doc(widget.booking.id)
          .snapshots(),
      builder: (context, snap) {
        final b = (snap.data != null && snap.data!.data() != null)
            ? DonDatXeModel.tuMap(snap.data!.data()!, snap.data!.id)
            : widget.booking;
        final code = TienIchUngDung.maDonRutGon(b.id);
        final transferContent = 'COC $code';

        if (b.status == TrangThaiDon.daCoc) {
          return Scaffold(
            backgroundColor: MauSacUngDung.background,
            appBar: AppBar(title: Text('Đặt cọc VietQR · $code')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: MauSacUngDung.successBorder),
                    boxShadow: MauSacUngDung.cardShadow,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: MauSacUngDung.successBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
                          size: 32,
                          color: MauSacUngDung.success,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Admin đã xác nhận tiền cọc!',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: MauSacUngDung.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Khoản cọc ${TienIchUngDung.dinhDangTienVnd(b.tienCoc)} cho ${b.tenXe} đã được xác nhận. Bạn đã có thể lập biên bản nhận xe.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: MauSacUngDung.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Quay lại chuyến thuê'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final canPay = b.status == TrangThaiDon.daDuyet && b.daKyHopDong;

        if (!canPay) {
          return Scaffold(
            backgroundColor: MauSacUngDung.background,
            appBar: AppBar(title: const Text('Thanh toán đặt cọc VietQR')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: MauSacUngDung.border),
                    boxShadow: MauSacUngDung.cardShadow,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: MauSacUngDung.warningBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_outline_rounded,
                          size: 32,
                          color: MauSacUngDung.warning,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Chưa đủ điều kiện thanh toán cọc',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Đơn thuê phải được Admin duyệt và khách hàng phải ký Hợp đồng điện tử trước khi đặt cọc.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: MauSacUngDung.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ManHinhHopDong(booking: b),
                            ),
                          );
                        },
                        child: const Text('Đi tới Ký hợp đồng điện tử'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final qrUrl = TienIchUngDung.taoUrlVietQr(
          amount: b.tienCoc,
          addInfo: transferContent,
        );

        return Scaffold(
          backgroundColor: MauSacUngDung.background,
          appBar: AppBar(title: Text('Đặt cọc VietQR · $code')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [MauSacUngDung.heroStart, MauSacUngDung.heroEnd],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: MauSacUngDung.heroBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: MauSacUngDung.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.verified_outlined,
                        color: MauSacUngDung.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${b.tenXe} · ${b.soNgayThue} ngày',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Hợp đồng đã ký bởi ${b.tenChuKy}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: MauSacUngDung.success,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (b.daGuiCoc) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.warningBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: MauSacUngDung.warningBorder),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.hourglass_top_rounded,
                        color: MauSacUngDung.warning,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Đã gửi xác nhận chuyển khoản cọc! Vui lòng chờ Admin đối soát tài khoản và xác nhận để mở khóa nhận xe.',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: MauSacUngDung.warning,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (b.lyDoTuChoiCoc.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.errorBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: MauSacUngDung.errorBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: MauSacUngDung.error,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Admin chưa xác nhận cọc: ${b.lyDoTuChoiCoc}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: MauSacUngDung.error,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: MauSacUngDung.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: MauSacUngDung.border),
                  boxShadow: MauSacUngDung.cardShadow,
                ),
                child: Column(
                  children: [
                    const Text(
                      'Quét mã VietQR MBBank',
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        color: MauSacUngDung.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: MauSacUngDung.primaryLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Đặt cọc 30%: ${TienIchUngDung.dinhDangTienVnd(b.tienCoc)}',
                        style: GiaoDienUngDung.tabularNumber.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: MauSacUngDung.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: MauSacUngDung.surface,
                        borderRadius: BorderRadius.circular(18),
                        border:
                            Border.all(color: MauSacUngDung.heroBorder, width: 1.5),
                      ),
                      child: Image.network(
                        qrUrl,
                        height: 240,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox(
                          height: 200,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.qr_code_2_rounded,
                                  size: 72,
                                  color: MauSacUngDung.primary,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Vui lòng chuyển khoản theo thông tin bên dưới',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: MauSacUngDung.surfaceSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: MauSacUngDung.border),
                      ),
                      child: Column(
                        children: [
                          const _BankInfoRow(
                            label: 'Ngân hàng',
                            value: HangSoUngDung.vietQrBankName,
                          ),
                          const _BankInfoRow(
                            label: 'Chủ tài khoản',
                            value: HangSoUngDung.vietQrAccountName,
                          ),
                          _BankInfoRow(
                            label: 'Số tài khoản',
                            value: HangSoUngDung.vietQrAccountNumber,
                            onCopy: () => _copy(
                              HangSoUngDung.vietQrAccountNumber,
                              'Số tài khoản',
                            ),
                          ),
                          _BankInfoRow(
                            label: 'Nội dung CK',
                            value: transferContent,
                            onCopy: () =>
                                _copy(transferContent, 'Nội dung CK'),
                          ),
                          _BankInfoRow(
                            label: 'Số tiền cọc',
                            value: TienIchUngDung.dinhDangTienVnd(b.tienCoc),
                            highlight: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!b.daGuiCoc) ...[
                const SizedBox(height: 12),
                const Text(
                  'Sau khi chuyển khoản thành công, bấm nút bên dưới để gửi thông báo cho Admin kiểm tra và xác nhận cọc trước khi nhận xe.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: MauSacUngDung.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: (b.daGuiCoc || _confirming)
                    ? null
                    : () => _submitTransferred(b),
                icon: b.daGuiCoc
                    ? const Icon(Icons.hourglass_top_rounded)
                    : _confirming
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
                  b.daGuiCoc
                      ? 'Đang chờ Admin xác nhận cọc...'
                      : _confirming
                          ? 'Đang gửi xác nhận...'
                          : 'Tôi đã chuyển khoản',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BankInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onCopy;
  final bool highlight;

  const _BankInfoRow({
    required this.label,
    required this.value,
    this.onCopy,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: MauSacUngDung.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GiaoDienUngDung.tabularNumber.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: highlight ? MauSacUngDung.primary : MauSacUngDung.textPrimary,
              ),
            ),
          ),
          if (onCopy != null)
            Material(
              color: MauSacUngDung.primaryLight,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: onCopy,
                borderRadius: BorderRadius.circular(16),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.copy_rounded,
                        size: 14,
                        color: MauSacUngDung.primary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Sao chép',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: MauSacUngDung.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
