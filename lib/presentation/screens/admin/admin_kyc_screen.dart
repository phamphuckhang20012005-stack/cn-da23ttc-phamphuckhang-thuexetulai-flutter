import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/notification_service.dart';

class AdminKycScreen extends StatefulWidget {
  const AdminKycScreen({super.key});

  @override
  State<AdminKycScreen> createState() => _AdminKycScreenState();
}

class _AdminKycScreenState extends State<AdminKycScreen> {
  String _statusFilter = KycStatus.pending;

  Future<void> _updateKyc(
    UserModel user,
    String status, {
    String note = '',
  }) async {
    await FirebaseFirestore.instance
        .collection(AppConstants.colUsers)
        .doc(user.uid)
        .update({
      'kycStatus': status,
      'kycNote': note,
    });

    await NotificationService.sendToUser(
      userId: user.uid,
      title: status == KycStatus.approved
          ? 'Hồ sơ KYC đã được duyệt'
          : 'Hồ sơ KYC bị từ chối',
      body: status == KycStatus.approved
          ? 'CCCD & GPLX hạng ${user.gplxClass} của bạn đã được xác thực. Bạn có thể đặt xe ngay!'
          : 'Lý do từ chối: $note. Vui lòng cập nhật lại giấy tờ.',
      type: 'kyc',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == KycStatus.approved
                ? 'Đã duyệt hồ sơ KYC của ${user.fullName}!'
                : 'Đã từ chối hồ sơ của ${user.fullName}.',
          ),
        ),
      );
    }
  }

  void _showRejectDialog(UserModel user) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lý do từ chối hồ sơ KYC'),
        content: TextField(
          controller: ctrl,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'Ví dụ: Ảnh mặt trước GPLX bị mờ hoặc hết hạn',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              await _updateKyc(
                user,
                KycStatus.rejected,
                note: ctrl.text.trim().isEmpty
                    ? 'Giấy tờ chưa hợp lệ'
                    : ctrl.text.trim(),
              );
            },
            child: const Text('Xác nhận từ chối'),
          ),
        ],
      ),
    );
  }

  void _zoomDoc(String title, String url) {
    if (url.isEmpty) return;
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
                child: Image.network(url, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imgGridBox(String label, String url) {
    return GestureDetector(
      onTap: url.isNotEmpty ? () => _zoomDoc(label, url) : null,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url.isNotEmpty)
              Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(Icons.badge_outlined, color: AppColors.textMuted),
                ),
              )
            else
              const Center(
                child: Icon(Icons.badge_outlined, color: AppColors.textMuted),
              ),
            if (url.isNotEmpty)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.zoom_in_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                color: url.isNotEmpty
                    ? const Color(0xAA0F172A)
                    : AppColors.surface,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: url.isNotEmpty ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String status, String label) {
    final selected = _statusFilter == status;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surfaceSoft,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        color: selected ? Colors.white : AppColors.textSecondary,
      ),
      onSelected: (_) => setState(() => _statusFilter = status),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Duyệt hồ sơ KYC')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Wrap(
              spacing: 8,
              children: [
                _filterChip(KycStatus.pending, 'Chờ duyệt'),
                _filterChip(KycStatus.approved, 'Đã duyệt'),
                _filterChip(KycStatus.rejected, 'Từ chối'),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(AppConstants.colUsers)
                  .where('kycStatus', isEqualTo: _statusFilter)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final users = snap.data!.docs
                    .map((d) => UserModel.fromMap(d.data(), d.id))
                    .where((u) => !u.isAdmin)
                    .toList();

                if (users.isEmpty) {
                  return Center(
                    child: Text(
                      'Không có hồ sơ ở trạng thái "${AppUtils.kycLabel(_statusFilter)}".',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  itemBuilder: (context, i) {
                    final u = users[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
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
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${u.fullName} · ${u.phone}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15.5,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppUtils.kycBgColor(u.kycStatus),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  AppUtils.kycLabel(u.kycStatus),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppUtils.kycColor(u.kycStatus),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            u.email,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.heroStart,
                                  AppColors.heroEnd,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.heroBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Số CCCD: ${u.cccdNumber.isEmpty ? "Chưa nhập" : u.cccdNumber}',
                                  style: AppTheme.tabularNumber.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Số GPLX: ${u.gplxNumber.isEmpty ? "Chưa nhập" : u.gplxNumber}   |   Hạng bằng: ${u.gplxClass}',
                                  style: AppTheme.tabularNumber.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Ảnh giấy tờ (chạm để phóng to):',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 1.45,
                            children: [
                              _imgGridBox('CCCD Mặt trước', u.cccdFrontUrl),
                              _imgGridBox('CCCD Mặt sau', u.cccdBackUrl),
                              _imgGridBox('GPLX Mặt trước', u.gplxFrontUrl),
                              _imgGridBox('GPLX Mặt sau', u.gplxBackUrl),
                            ],
                          ),
                          if (u.kycNote.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Ghi chú: ${u.kycNote}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _showRejectDialog(u),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: AppColors.errorBg,
                                    foregroundColor: AppColors.error,
                                    side: const BorderSide(
                                      color: AppColors.errorBorder,
                                    ),
                                  ),
                                  child: const Text('Từ chối'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: u.kycStatus == KycStatus.approved
                                      ? null
                                      : () => _updateKyc(
                                            u,
                                            KycStatus.approved,
                                          ),
                                  child: const Text('Duyệt hồ sơ'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
