import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../providers/auth_provider.dart';

class ContractScreen extends StatefulWidget {
  final BookingModel booking;

  const ContractScreen({super.key, required this.booking});

  @override
  State<ContractScreen> createState() => _ContractScreenState();
}

class _ContractScreenState extends State<ContractScreen> {
  late final TextEditingController _sigCtrl;
  bool _agree = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _sigCtrl = TextEditingController(
      text: widget.booking.signatureName.isNotEmpty
          ? widget.booking.signatureName
          : (user?.fullName ?? widget.booking.customerName),
    );
    _agree = widget.booking.contractSigned;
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
      await BookingRepository().signContract(
        bookingId: widget.booking.id,
        signatureName: _sigCtrl.text.trim(),
      );

      final updatedBooking = BookingModel(
        id: widget.booking.id,
        vehicleId: widget.booking.vehicleId,
        vehicleName: widget.booking.vehicleName,
        vehicleImage: widget.booking.vehicleImage,
        vehiclePlate: widget.booking.vehiclePlate,
        customerId: widget.booking.customerId,
        customerName: widget.booking.customerName,
        customerPhone: widget.booking.customerPhone,
        startDate: widget.booking.startDate,
        endDate: widget.booking.endDate,
        totalDays: widget.booking.totalDays,
        pricePerDay: widget.booking.pricePerDay,
        totalPrice: widget.booking.totalPrice,
        depositAmount: widget.booking.depositAmount,
        status: widget.booking.status,
        paymentMethod: AppConstants.paymentMethods.first,
        pickupMethod: widget.booking.pickupMethod,
        deliveryAddress: widget.booking.deliveryAddress,
        notes: widget.booking.notes,
        contractSigned: true,
        signatureName: _sigCtrl.text.trim(),
        contractSignedAt: DateTime.now(),
        rejectionReason: widget.booking.rejectionReason,
        depositSubmitted: widget.booking.depositSubmitted,
        depositSubmittedAt: widget.booking.depositSubmittedAt,
        depositConfirmedAt: widget.booking.depositConfirmedAt,
        depositRejectionReason: widget.booking.depositRejectionReason,
        hasReviewed: widget.booking.hasReviewed,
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
            builder: (_) => PaymentScreen(booking: updatedBooking),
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
    final user = context.watch<AuthProvider>().currentUser!;
    final b = widget.booking;
    final code = AppUtils.bookingCode(b.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Hợp đồng điện tử $code')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: AppColors.cardShadow,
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
                          color: AppColors.textPrimary,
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
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 6),
                      SizedBox(
                        width: 150,
                        child: Divider(
                          color: AppColors.textPrimary,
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
                          color: AppColors.primary,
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
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Mã hợp đồng: HD-$code · Ngày lập: ${AppUtils.formatDate(DateTime.now())}',
                      style: AppTheme.tabularNumber.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                _ContractGroupBox(
                  title: 'BÊN A (BÊN CHO THUÊ)',
                  child: const Text(
                    'Đơn vị: ${AppConstants.companyName}\n'
                    'Địa chỉ: ${AppConstants.companyAddress}\n'
                    'Điện thoại: ${AppConstants.supportPhone}',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                _ContractGroupBox(
                  title: 'BÊN B (BÊN THUÊ XE)',
                  child: Column(
                    children: [
                      _ContractLine('Họ và tên', user.fullName),
                      _ContractLine('Số điện thoại', user.phone),
                      _ContractLine(
                        'Số CCCD',
                        user.cccdNumber.isEmpty
                            ? 'Đã đối chiếu trên hệ thống'
                            : user.cccdNumber,
                      ),
                      _ContractLine(
                        'Số GPLX',
                        user.gplxNumber.isEmpty
                            ? 'Đã đối chiếu trên hệ thống'
                            : user.gplxNumber,
                      ),
                      _ContractLine('Hạng bằng GPLX', 'Hạng ${user.gplxClass}'),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                _ContractGroupBox(
                  title: 'NỘI DUNG PHƯƠNG TIỆN & THỜI GIAN THUÊ',
                  child: Column(
                    children: [
                      _ContractLine('Phương tiện', b.vehicleName),
                      _ContractLine(
                        'Biển kiểm soát',
                        b.vehiclePlate.isEmpty
                            ? 'Theo hồ sơ xe'
                            : b.vehiclePlate,
                      ),
                      _ContractLine(
                        'Thời gian nhận xe',
                        AppUtils.formatDateTime(b.startDate),
                      ),
                      _ContractLine(
                        'Thời gian trả xe',
                        AppUtils.formatDateTime(b.endDate),
                      ),
                      _ContractLine('Số ngày thuê', '${b.totalDays} ngày'),
                      _ContractLine('Hình thức giao nhận', b.pickupMethod),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Divider(),
                      ),
                      _ContractLine(
                        'Tổng giá trị hợp đồng',
                        AppUtils.formatVnd(b.totalPrice),
                        highlight: true,
                      ),
                      _ContractLine(
                        'Tiền đặt cọc (30%)',
                        AppUtils.formatVnd(b.depositAmount),
                        highlight: true,
                      ),
                      _ContractLine(
                        'Thanh toán khi nhận xe (70%)',
                        AppUtils.formatVnd(b.remainingAmount),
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
                    color: AppColors.textPrimary,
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
                    color: AppColors.textSecondary,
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
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: AppColors.cardShadow,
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
                  enabled: !b.contractSigned,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nhập đầy đủ họ tên để ký xác nhận',
                    prefixIcon: Icon(
                      Icons.draw_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                CheckboxListTile(
                  value: _agree,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primary,
                  title: const Text(
                    'Tôi đã đọc kỹ và đồng ý toàn bộ điều khoản trong hợp đồng điện tử này.',
                    style: TextStyle(fontSize: 13),
                  ),
                  onChanged: b.contractSigned
                      ? null
                      : (v) => setState(() => _agree = v ?? false),
                ),
                const SizedBox(height: 8),
                if (b.contractSigned)
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentScreen(booking: b),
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
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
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
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.tabularNumber.copyWith(
                fontSize: 13,
                fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                color: highlight ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentScreen extends StatefulWidget {
  final BookingModel booking;

  const PaymentScreen({super.key, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _confirming = false;

  void _copy(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã sao chép $label: $text')),
    );
  }

  Future<void> _submitTransferred(BookingModel b) async {
    setState(() => _confirming = true);
    try {
      await BookingRepository().submitDepositTransfer(b);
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
          .collection(AppConstants.colBookings)
          .doc(widget.booking.id)
          .snapshots(),
      builder: (context, snap) {
        final b = (snap.data != null && snap.data!.data() != null)
            ? BookingModel.fromMap(snap.data!.data()!, snap.data!.id)
            : widget.booking;
        final code = AppUtils.bookingCode(b.id);
        final transferContent = 'COC $code';

        if (b.status == BookingStatus.paid) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: Text('Đặt cọc VietQR · $code')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.successBorder),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: AppColors.successBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
                          size: 32,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Admin đã xác nhận tiền cọc!',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Khoản cọc ${AppUtils.formatVnd(b.depositAmount)} cho ${b.vehicleName} đã được xác nhận. Bạn đã có thể lập biên bản nhận xe.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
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

        final canPay = b.status == BookingStatus.approved && b.contractSigned;

        if (!canPay) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: const Text('Thanh toán đặt cọc VietQR')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: AppColors.warningBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_outline_rounded,
                          size: 32,
                          color: AppColors.warning,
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
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ContractScreen(booking: b),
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

        final qrUrl = AppUtils.buildVietQrUrl(
          amount: b.depositAmount,
          addInfo: transferContent,
        );

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: Text('Đặt cọc VietQR · $code')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.heroStart, AppColors.heroEnd],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.heroBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.verified_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${b.vehicleName} · ${b.totalDays} ngày',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Hợp đồng đã ký bởi ${b.signatureName}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.success,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (b.depositSubmitted) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: AppColors.warningBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.warningBorder),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.hourglass_top_rounded,
                        color: AppColors.warning,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Đã gửi xác nhận chuyển khoản cọc! Vui lòng chờ Admin đối soát tài khoản và xác nhận để mở khóa nhận xe.',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warning,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (b.depositRejectionReason.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: AppColors.errorBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.errorBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Admin chưa xác nhận cọc: ${b.depositRejectionReason}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.error,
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
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Column(
                  children: [
                    const Text(
                      'Quét mã VietQR MBBank',
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Đặt cọc 30%: ${AppUtils.formatVnd(b.depositAmount)}',
                        style: AppTheme.tabularNumber.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border:
                            Border.all(color: AppColors.heroBorder, width: 1.5),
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
                                  color: AppColors.primary,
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
                        color: AppColors.surfaceSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          const _BankInfoRow(
                            label: 'Ngân hàng',
                            value: AppConstants.vietQrBankName,
                          ),
                          const _BankInfoRow(
                            label: 'Chủ tài khoản',
                            value: AppConstants.vietQrAccountName,
                          ),
                          _BankInfoRow(
                            label: 'Số tài khoản',
                            value: AppConstants.vietQrAccountNumber,
                            onCopy: () => _copy(
                              AppConstants.vietQrAccountNumber,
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
                            value: AppUtils.formatVnd(b.depositAmount),
                            highlight: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!b.depositSubmitted) ...[
                const SizedBox(height: 12),
                const Text(
                  'Sau khi chuyển khoản thành công, bấm nút bên dưới để gửi thông báo cho Admin kiểm tra và xác nhận cọc trước khi nhận xe.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: (b.depositSubmitted || _confirming)
                    ? null
                    : () => _submitTransferred(b),
                icon: b.depositSubmitted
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
                  b.depositSubmitted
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
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.tabularNumber.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: highlight ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
          if (onCopy != null)
            Material(
              color: AppColors.primaryLight,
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
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Sao chép',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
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
