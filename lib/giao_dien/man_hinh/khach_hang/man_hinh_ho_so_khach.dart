import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/dich_vu/dich_vu_cloudinary.dart';
import '../../quan_ly_trang_thai/bo_quan_ly_xac_thuc.dart';
import '../dung_chung/man_hinh_ho_tro_thong_bao.dart';
import 'man_hinh_xe_yeu_thich.dart';
import 'man_hinh_xac_thuc_kyc.dart';
import 'man_hinh_ban_do_xe.dart';

class ManHinhHoSoKhach extends StatefulWidget {
  const ManHinhHoSoKhach({super.key});

  @override
  State<ManHinhHoSoKhach> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<ManHinhHoSoKhach> {
  Future<void> _editProfile() async {
    final user = context.read<BoQuanLyXacThuc>().nguoiDungHienTai!;
    final nameCtrl = TextEditingController(text: user.hoTen);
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
                          await context.read<BoQuanLyXacThuc>().capNhatHoSo(
                                hoTen: nameCtrl.text,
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
    final user = context.read<BoQuanLyXacThuc>().nguoiDungHienTai!;
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (x == null) return;
    final url = await DichVuCloudinary.taiLenXFile(
      x,
      folder: 'avatars/${user.uid}',
    );
    if (url != null && mounted) {
      await context.read<BoQuanLyXacThuc>().capNhatHoSo(
            hoTen: user.hoTen,
            phone: user.phone,
            anhDaiDien: url,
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
    final user = context.watch<BoQuanLyXacThuc>().nguoiDungHienTai!;
    final mauTrangThaiKyc = TienIchUngDung.mauTrangThaiKyc(user.trangThaiKyc);
    final kycBg = TienIchUngDung.nenTrangThaiKyc(user.trangThaiKyc);

    return SafeArea(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: MauSacUngDung.surface,
              border: Border(bottom: BorderSide(color: MauSacUngDung.border)),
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
                          color: MauSacUngDung.textPrimary,
                        ),
                      ),
                      Text(
                        'Quản lý thông tin cá nhân, KYC & hỗ trợ',
                        style: TextStyle(
                          fontSize: 12,
                          color: MauSacUngDung.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                NutChuongThongBao(uid: user.uid),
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
                      colors: [MauSacUngDung.heroStart, MauSacUngDung.heroEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: MauSacUngDung.heroBorder),
                    boxShadow: MauSacUngDung.cardShadow,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _changeAvatar,
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor: MauSacUngDung.surface,
                              backgroundImage: user.anhDaiDien.isNotEmpty
                                  ? NetworkImage(user.anhDaiDien)
                                  : null,
                              child: user.anhDaiDien.isEmpty
                                  ? const Icon(
                                      Icons.person_rounded,
                                      size: 34,
                                      color: MauSacUngDung.primary,
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: MauSacUngDung.primary,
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
                              user.hoTen,
                              style: const TextStyle(
                                fontSize: 17.5,
                                fontWeight: FontWeight.w800,
                                color: MauSacUngDung.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.phone.isEmpty
                                  ? user.email
                                  : '${user.phone} · ${user.email}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GiaoDienUngDung.tabularNumber.copyWith(
                                fontSize: 12.5,
                                color: MauSacUngDung.textSecondary,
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
                                TienIchUngDung.nhanTrangThaiKyc(user.trangThaiKyc),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: mauTrangThaiKyc,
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
                          color: MauSacUngDung.primary,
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
                      color: MauSacUngDung.textSecondary,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: MauSacUngDung.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: MauSacUngDung.border),
                    boxShadow: MauSacUngDung.cardShadow,
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: _MenuIconBox(
                          icon: Icons.person_outline_rounded,
                          color: MauSacUngDung.primary,
                          bg: MauSacUngDung.primaryLight,
                        ),
                        title: const Text(
                          'Thông tin cá nhân',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          user.phone.isEmpty
                              ? 'Chạm để cập nhật SĐT'
                              : '${user.hoTen} · ${user.phone}',
                          style: GiaoDienUngDung.tabularNumber.copyWith(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _editProfile,
                      ),
                      const Divider(),
                      ListTile(
                        leading: _MenuIconBox(
                          icon: Icons.badge_outlined,
                          color: mauTrangThaiKyc,
                          bg: kycBg,
                        ),
                        title: const Text(
                          'Giấy tờ xác thực (KYC)',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'CCCD: ${user.soCccd.isEmpty ? "Chưa nhập" : user.soCccd}\n'
                          'GPLX: ${user.soGplx.isEmpty ? "Chưa nhập" : user.soGplx} · Hạng ${user.hangGplx}',
                          style: GiaoDienUngDung.tabularNumber.copyWith(fontSize: 12),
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
                            user.daDuyetKyc
                                ? 'Đã duyệt'
                                : user.trangThaiKyc == TrangThaiKyc.choDuyet
                                    ? 'Chờ duyệt'
                                    : user.trangThaiKyc == TrangThaiKyc.tuChoi
                                        ? 'Từ chối'
                                        : 'Nộp ngay',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: mauTrangThaiKyc,
                            ),
                          ),
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ManHinhXacThucKyc(),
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
                      color: MauSacUngDung.textSecondary,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: MauSacUngDung.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: MauSacUngDung.border),
                    boxShadow: MauSacUngDung.cardShadow,
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const _MenuIconBox(
                          icon: Icons.favorite_outline_rounded,
                          color: MauSacUngDung.error,
                          bg: MauSacUngDung.errorBg,
                        ),
                        title: const Text(
                          'Xe yêu thích',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ManHinhXeYeuThich(),
                          ),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const _MenuIconBox(
                          icon: Icons.map_outlined,
                          color: MauSacUngDung.primary,
                          bg: MauSacUngDung.primaryLight,
                        ),
                        title: const Text(
                          'Bản đồ điểm nhận xe TP. Vĩnh Long',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ManHinhBanDoXe(),
                          ),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const _MenuIconBox(
                          icon: Icons.chat_bubble_outline_rounded,
                          color: MauSacUngDung.primary,
                          bg: MauSacUngDung.primaryLight,
                        ),
                        title: const Text(
                          'Chat hỗ trợ với Admin',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ManHinhChatHoTro(maPhongChat: user.uid),
                          ),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const _MenuIconBox(
                          icon: Icons.phone_outlined,
                          color: MauSacUngDung.success,
                          bg: MauSacUngDung.successBg,
                        ),
                        title: const Text(
                          'Gọi Hotline (${HangSoUngDung.supportPhone})',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => launchUrl(
                          Uri.parse('tel:${HangSoUngDung.supportPhone}'),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const _MenuIconBox(
                          icon: Icons.message_outlined,
                          color: MauSacUngDung.primary,
                          bg: MauSacUngDung.primaryLight,
                        ),
                        title: const Text(
                          'Liên hệ Zalo hỗ trợ',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => launchUrl(
                          Uri.parse(HangSoUngDung.supportZaloUrl),
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () => context.read<BoQuanLyXacThuc>().logout(),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: MauSacUngDung.errorBg,
                    foregroundColor: MauSacUngDung.error,
                    side: const BorderSide(color: MauSacUngDung.errorBorder),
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
