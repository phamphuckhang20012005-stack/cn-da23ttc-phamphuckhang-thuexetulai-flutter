import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/services/cloudinary_service.dart';
import '../../../data/services/notification_service.dart';
import '../../providers/auth_provider.dart';

class KycUploadScreen extends StatefulWidget {
  final bool fromBookingFlow;

  const KycUploadScreen({super.key, this.fromBookingFlow = false});

  @override
  State<KycUploadScreen> createState() => _KycUploadScreenState();
}

class _KycUploadScreenState extends State<KycUploadScreen> {
  final _picker = ImagePicker();
  final _cccdCtrl = TextEditingController();
  final _gplxCtrl = TextEditingController();

  String _gplxClass = 'B2';
  XFile? _cccdFront, _cccdBack, _gplxFront, _gplxBack;
  Uint8List? _cccdFrontBytes, _cccdBackBytes, _gplxFrontBytes, _gplxBackBytes;
  bool _uploading = false;
  bool _acceptedCommitment = false;
  bool _submittedFromBooking = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      _cccdCtrl.text = user.cccdNumber;
      _gplxCtrl.text = user.gplxNumber;
      if (user.gplxClass.isNotEmpty) {
        _gplxClass = user.gplxClass;
      }
      if (user.kycStatus == KycStatus.pending ||
          user.kycStatus == KycStatus.approved) {
        _acceptedCommitment = true;
      }
    }
  }

  @override
  void dispose() {
    _cccdCtrl.dispose();
    _gplxCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(
    void Function(XFile file, Uint8List bytes) onPicked,
  ) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 78,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      if (mounted) {
        setState(() => onPicked(picked, bytes));
      }
    }
  }

  void _showZoomPreview({
    required String title,
    Uint8List? bytes,
    String? networkUrl,
  }) {
    if (bytes == null && (networkUrl == null || networkUrl.isEmpty)) return;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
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
                maxScale: 4.0,
                child: bytes != null
                    ? Image.memory(bytes, fit: BoxFit.contain)
                    : Image.network(networkUrl!, fit: BoxFit.contain),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(10),
              child: Text(
                'Chạm 2 ngón hoặc kéo để phóng to kiểm tra chữ rõ nét',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final user = context.read<AuthProvider>().currentUser!;
    final cccdNum = _cccdCtrl.text.trim();
    final gplxNum = _gplxCtrl.text.trim();

    if (cccdNum.length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập Số CCCD hợp lệ (từ 9-12 số).'),
        ),
      );
      return;
    }
    if (gplxNum.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập Số GPLX hợp lệ.')),
      );
      return;
    }

    final hasAllPhotos =
        (_cccdFront != null || user.cccdFrontUrl.isNotEmpty) &&
        (_cccdBack != null || user.cccdBackUrl.isNotEmpty) &&
        (_gplxFront != null || user.gplxFrontUrl.isNotEmpty) &&
        (_gplxBack != null || user.gplxBackUrl.isNotEmpty);

    if (!hasAllPhotos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng tải đủ 4 ảnh: CCCD 2 mặt & GPLX 2 mặt.'),
        ),
      );
      return;
    }

    if (!_acceptedCommitment) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Vui lòng tích chọn ô cam kết giấy tờ chính chủ trước khi gửi xác thực.',
          ),
        ),
      );
      return;
    }

    setState(() => _uploading = true);
    try {
      final uid = user.uid;
      final cccdFrontUrl = _cccdFrontBytes != null
          ? await CloudinaryService.uploadBytes(
              _cccdFrontBytes!,
              filename: _cccdFront!.name,
              folder: 'kyc/$uid',
            )
          : user.cccdFrontUrl;
      final cccdBackUrl = _cccdBackBytes != null
          ? await CloudinaryService.uploadBytes(
              _cccdBackBytes!,
              filename: _cccdBack!.name,
              folder: 'kyc/$uid',
            )
          : user.cccdBackUrl;
      final gplxFrontUrl = _gplxFrontBytes != null
          ? await CloudinaryService.uploadBytes(
              _gplxFrontBytes!,
              filename: _gplxFront!.name,
              folder: 'kyc/$uid',
            )
          : user.gplxFrontUrl;
      final gplxBackUrl = _gplxBackBytes != null
          ? await CloudinaryService.uploadBytes(
              _gplxBackBytes!,
              filename: _gplxBack!.name,
              folder: 'kyc/$uid',
            )
          : user.gplxBackUrl;

      if ([cccdFrontUrl, cccdBackUrl, gplxFrontUrl, gplxBackUrl]
          .any((u) => u == null || u.isEmpty)) {
        throw Exception('Upload ảnh lên Cloudinary thất bại.');
      }

      await FirebaseFirestore.instance
          .collection(AppConstants.colUsers)
          .doc(uid)
          .update({
        'cccdNumber': cccdNum,
        'gplxNumber': gplxNum,
        'gplxClass': _gplxClass,
        'cccdFrontUrl': cccdFrontUrl,
        'cccdBackUrl': cccdBackUrl,
        'gplxFrontUrl': gplxFrontUrl,
        'gplxBackUrl': gplxBackUrl,
        'cccdUploaded': true,
        'gplxUploaded': true,
        'kycCommitted': true,
        'kycCommittedAt': FieldValue.serverTimestamp(),
        'kycStatus': KycStatus.pending,
        'kycNote': '',
      });

      await NotificationService.notifyAdmins(
        title: 'Hồ sơ KYC mới cần duyệt',
        body:
            '${user.fullName} vừa gửi CCCD ($cccdNum) & GPLX hạng $_gplxClass.',
        type: 'kyc',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã gửi hồ sơ KYC! Admin sẽ xét duyệt sớm nhất.'),
          ),
        );
        if (widget.fromBookingFlow) {
          setState(() => _submittedFromBooking = true);
        } else {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi gửi hồ sơ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Widget _photoGridBox({
    required String label,
    required Uint8List? bytes,
    required String existingUrl,
    required void Function(XFile, Uint8List) onPicked,
  }) {
    final hasImage = bytes != null || existingUrl.isNotEmpty;
    return GestureDetector(
      onTap: () => _pickImage(onPicked),
      child: Container(
        height: 122,
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: hasImage ? AppColors.successBorder : AppColors.borderStrong,
            width: hasImage ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (bytes != null)
              Image.memory(bytes, fit: BoxFit.cover)
            else if (existingUrl.isNotEmpty)
              Image.network(
                existingUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(Icons.badge_outlined, color: AppColors.textMuted),
                ),
              )
            else
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_a_photo_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Text(
                    'Chạm để tải ảnh',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            if (hasImage) ...[
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Đã tải lên ✓',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _showZoomPreview(
                      title: label,
                      bytes: bytes,
                      networkUrl: existingUrl,
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.zoom_in_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  color: const Color(0xAA0F172A),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Xác thực giấy tờ'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.successBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.successBorder),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 14,
                  color: AppColors.success,
                ),
                SizedBox(width: 4),
                Text(
                  'Bảo mật thông tin',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          // Hộp thông báo bảo mật + trạng thái KYC
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.heroStart, AppColors.heroEnd],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.heroBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.lock_outline_rounded,
                    size: 20,
                    color: AppUtils.kycColor(user.kycStatus),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppUtils.kycLabel(user.kycStatus),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: AppUtils.kycColor(user.kycStatus),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.kycStatus == KycStatus.rejected &&
                                user.kycNote.isNotEmpty
                            ? 'Lý do từ chối: ${user.kycNote}'
                            : 'Thông tin được bảo mật và chỉ dùng để xác minh thuê xe tự lái.',
                        style: TextStyle(
                          fontSize: 12,
                          color: user.kycStatus == KycStatus.rejected
                              ? AppColors.error
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (_submittedFromBooking ||
              (widget.fromBookingFlow &&
                  user.kycStatus != KycStatus.unverified)) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary, width: 1.2),
                boxShadow: AppColors.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _submittedFromBooking
                        ? 'Hồ sơ KYC đã được gửi thành công!'
                        : 'Bạn đang trong luồng Đặt xe',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Nhấn nút bên dưới để quay lại màn hình Đặt xe ngay lập tức.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context, true),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Tiếp tục đặt xe'),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),
          // 1. Thông tin CCCD & GPLX
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: AppColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '1. Thông tin CCCD & GPLX',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _cccdCtrl,
                  keyboardType: TextInputType.number,
                  style: AppTheme.tabularNumber,
                  decoration: const InputDecoration(
                    labelText: 'Số CCCD / CMND',
                    hintText: 'Ví dụ: 086205001234',
                    prefixIcon: Icon(
                      Icons.credit_card_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _gplxCtrl,
                  keyboardType: TextInputType.number,
                  style: AppTheme.tabularNumber,
                  decoration: const InputDecoration(
                    labelText: 'Số Giấy phép lái xe (GPLX)',
                    hintText: 'Ví dụ: 860241009876',
                    prefixIcon: Icon(
                      Icons.directions_car_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Hạng bằng lái xe',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: AppConstants.gplxClasses.map((cls) {
                    final selected = _gplxClass == cls;
                    return ChoiceChip(
                      label: Text('Hạng $cls'),
                      selected: selected,
                      selectedColor: AppColors.primaryLight,
                      checkmarkColor: AppColors.primary,
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (_) => setState(() => _gplxClass = cls),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          // 2. Căn cước công dân (2 cột)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: AppColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '2. Căn cước công dân (CCCD)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _photoGridBox(
                        label: 'Mặt trước CCCD',
                        bytes: _cccdFrontBytes,
                        existingUrl: user.cccdFrontUrl,
                        onPicked: (f, b) {
                          _cccdFront = f;
                          _cccdFrontBytes = b;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _photoGridBox(
                        label: 'Mặt sau CCCD',
                        bytes: _cccdBackBytes,
                        existingUrl: user.cccdBackUrl,
                        onPicked: (f, b) {
                          _cccdBack = f;
                          _cccdBackBytes = b;
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          // 3. Giấy phép lái xe (2 cột)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: AppColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '3. Giấy phép lái xe (GPLX)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _photoGridBox(
                        label: 'Mặt trước GPLX',
                        bytes: _gplxFrontBytes,
                        existingUrl: user.gplxFrontUrl,
                        onPicked: (f, b) {
                          _gplxFront = f;
                          _gplxFrontBytes = b;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _photoGridBox(
                        label: 'Mặt sau GPLX',
                        bytes: _gplxBackBytes,
                        existingUrl: user.gplxBackUrl,
                        onPicked: (f, b) {
                          _gplxBack = f;
                          _gplxBackBytes = b;
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          // Lưu ý khi chụp ảnh
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.warningBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.warningBorder),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lưu ý khi chụp ảnh',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.warning,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '• Ảnh rõ nét, không bị lóa sáng hoặc che mờ chữ.\n'
                  '• Chụp đầy đủ 4 góc của thẻ CCCD và GPLX.\n'
                  '• Chạm biểu tượng kính lúp trên ảnh để phóng to kiểm tra.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textPrimary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: _acceptedCommitment
                  ? AppColors.reminderBg
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _acceptedCommitment
                    ? AppColors.primary
                    : AppColors.borderStrong,
                width: _acceptedCommitment ? 1.3 : 1,
              ),
            ),
            child: CheckboxListTile(
              value: _acceptedCommitment,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.primary,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              title: const Text(
                'Cam kết tính xác thực của giấy tờ',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: const Padding(
                padding: EdgeInsets.only(top: 3),
                child: Text(
                  'Tôi cam kết CCCD và GPLX cung cấp là giấy tờ chính chủ, còn hiệu lực, thông tin hoàn toàn chính xác và chịu trách nhiệm trước pháp luật nếu có sai sót.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
              onChanged: _uploading
                  ? null
                  : (val) => setState(() => _acceptedCommitment = val ?? false),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _uploading ? null : _submit,
            icon: _uploading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.verified_outlined),
            label: Text(_uploading ? 'Đang tải hồ sơ...' : 'Gửi xác thực'),
          ),
          if (widget.fromBookingFlow && _submittedFromBooking) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Tiếp tục đặt xe'),
            ),
          ],
        ],
      ),
    );
  }
}
