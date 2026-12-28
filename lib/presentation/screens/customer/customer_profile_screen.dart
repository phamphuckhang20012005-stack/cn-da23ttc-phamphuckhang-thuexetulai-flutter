import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/services/cloudinary_service.dart';
import '../../providers/auth_provider.dart';
import '../shared/support_notifications.dart';
import 'favorites_screen.dart';
import 'kyc_upload_screen.dart';
import 'vehicle_map_screen.dart';

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  Future<void> _editProfile() async {
    final user = context.read<AuthProvider>().currentUser!;
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.phone);
    bool saving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('Cập nhật thông tin cá nhân'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Họ và tên'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      setSt(() => saving = true);
                      final ok =
                          await context.read<AuthProvider>().updateProfile(
                                fullName: nameCtrl.text,
                                phone: phoneCtrl.text,
                              );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted && ok) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đã cập nhật hồ sơ cá nhân.'),
                          ),
                        );
                      }
                    },
              child: Text(saving ? 'Đang lưu...' : 'Lưu'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeAvatar() async {
    final user = context.read<AuthProvider>().currentUser!;
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (x == null) return;
    final url = await CloudinaryService.uploadXFile(
      x,
      folder: 'avatars/${user.uid}',
    );
    if (url != null && mounted) {
      await context.read<AuthProvider>().updateProfile(
            fullName: user.fullName,
            phone: user.phone,
            avatarUrl: url,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã cập nhật ảnh đại diện!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;
    final kycColor = AppUtils.kycColor(user.kycStatus);
    final kycBg = AppUtils.kycBgColor(user.kycStatus);

    return SafeArea(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tài khoản',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Quản lý thông tin cá nhân, KYC & hỗ trợ',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                NotificationBellButton(uid: user.uid),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Thẻ hồ sơ đầu trang nền gradient Sky Blue (mẫu Trang 4 dưới)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.heroStart, AppColors.heroEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.heroBorder),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _changeAvatar,
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor: AppColors.surface,
                              backgroundImage: user.avatarUrl.isNotEmpty
                                  ? NetworkImage(user.avatarUrl)
                                  : null,
                              child: user.avatarUrl.isEmpty
                                  ? const Icon(
                                      Icons.person_rounded,
                                      size: 34,
                                      color: AppColors.primary,
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.fullName,
                              style: const TextStyle(
                                fontSize: 17.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.phone.isEmpty
                                  ? user.email
                                  : '${user.phone} · ${user.email}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.tabularNumber.copyWith(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: kycBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                AppUtils.kycLabel(user.kycStatus),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: kycColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Sửa thông tin',
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: AppColors.primary,
                        ),
                        onPressed: _editProfile,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    'Thông tin & Xác thực',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: _MenuIconBox(
                          icon: Icons.person_outline_rounded,
                          color: AppColors.primary,
                          bg: AppColors.primaryLight,
                        ),
                        title: const Text(
                          'Thông tin cá nhân',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          user.phone.isEmpty
                              ? 'Chạm để cập nhật SĐT'
                              : '${user.fullName} · ${user.phone}',
                          style: AppTheme.tabularNumber.copyWith(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _editProfile,
                      ),
                      const Divider(),
                      ListTile(
                        leading: _MenuIconBox(
                          icon: Icons.badge_outlined,
                          color: kycColor,
                          bg: kycBg,
                        ),
                        title: const Text(
                          'Giấy tờ xác thực (KYC)',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'CCCD: ${user.cccdNumber.isEmpty ? "Chưa nhập" : user.cccdNumber}\n'
                          'GPLX: ${user.gplxNumber.isEmpty ? "Chưa nhập" : user.gplxNumber} · Hạng ${user.gplxClass}',
                          style: AppTheme.tabularNumber.copyWith(fontSize: 12),
                        ),
                        isThreeLine: true,
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: kycBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            user.isKycApproved
                                ? 'Đã duyệt'
                                : user.kycStatus == KycStatus.pending
                                    ? 'Chờ duyệt'
                                    : user.kycStatus == KycStatus.rejected
                                        ? 'Từ chối'
                                        : 'Nộp ngay',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: kycColor,
                            ),
                          ),
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const KycUploadScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    'Tiện ích & Hỗ trợ',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const _MenuIconBox(
                          icon: Icons.favorite_outline_rounded,
                          color: AppColors.error,
                          bg: AppColors.errorBg,
                        ),
                        title: const Text(
                          'Xe yêu thích',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FavoritesScreen(),
                          ),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const _MenuIconBox(
                          icon: Icons.map_outlined,
                          color: AppColors.primary,
                          bg: AppColors.primaryLight,
                        ),
                        title: const Text(
                          'Bản đồ điểm nhận xe TP. Vĩnh Long',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const VehicleMapScreen(),
                          ),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const _MenuIconBox(
                          icon: Icons.chat_bubble_outline_rounded,
                          color: AppColors.primary,
                          bg: AppColors.primaryLight,
                        ),
                        title: const Text(
                          'Chat hỗ trợ với Admin',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SupportChatScreen(roomId: user.uid),
                          ),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const _MenuIconBox(
                          icon: Icons.phone_outlined,
                          color: AppColors.success,
                          bg: AppColors.successBg,
                        ),
                        title: const Text(
                          'Gọi Hotline (${AppConstants.supportPhone})',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => launchUrl(
                          Uri.parse('tel:${AppConstants.supportPhone}'),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const _MenuIconBox(
                          icon: Icons.message_outlined,
                          color: AppColors.primary,
                          bg: AppColors.primaryLight,
                        ),
                        title: const Text(
                          'Liên hệ Zalo hỗ trợ',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => launchUrl(
                          Uri.parse(AppConstants.supportZaloUrl),
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () => context.read<AuthProvider>().logout(),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.errorBg,
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.errorBorder),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Đăng xuất tài khoản'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuIconBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;

  const _MenuIconBox({
    required this.icon,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
