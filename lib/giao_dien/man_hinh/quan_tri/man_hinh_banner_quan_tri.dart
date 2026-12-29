import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../du_lieu/mo_hinh/banner_trang_chu_model.dart';
import '../../../du_lieu/dich_vu/dich_vu_cloudinary.dart';

class ManHinhBannerQuanTri extends StatefulWidget {
  const ManHinhBannerQuanTri({super.key});

  @override
  State<ManHinhBannerQuanTri> createState() => _AdminBannersScreenState();
}

class _AdminBannersScreenState extends State<ManHinhBannerQuanTri> {
  bool _seededChecked = false;
  bool _seeding = false;

  Future<void> _seedDefaults({bool force = false}) async {
    if (_seeding) return;
    setState(() => _seeding = true);
    try {
      final col =
          FirebaseFirestore.instance.collection(HangSoUngDung.bangBannerTrangChu);
      if (!force) {
        final existing = await col.limit(1).get();
        if (existing.docs.isNotEmpty) return;
      }
      final batch = FirebaseFirestore.instance.batch();
      for (final b in BannerTrangChuModel.bannerMacDinh) {
        final ref = col.doc();
        batch.set(ref, {
          'tieu_de': b.title,
          'nhan_noi_bat': b.badge,
          'mo_ta_ngan': b.subtitle,
          'anh_banner': b.imageUrl,
          'thu_tu': b.order,
          'dang_hien_thi': b.isActive,
          'ngay_cap_nhat': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      if (mounted && force) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã khởi tạo 3 nội dung mẫu cho Trang chủ Khách!'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  void _openForm({BannerTrangChuModel? existing, int nextOrder = 0}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _BannerFormSheet(
        existing: existing,
        nextOrder: nextOrder,
      ),
    );
  }

  Future<void> _confirmDelete(BannerTrangChuModel b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa nội dung nổi bật?'),
        content: Text('Bạn chắc chắn muốn xóa banner "${b.title}"?'),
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
          .collection(HangSoUngDung.bangBannerTrangChu)
          .doc(b.id)
          .delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa banner trang chủ.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MauSacUngDung.background,
      appBar: AppBar(
        title: const Text('Nội dung Trang chủ Khách'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => _openForm(),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Thêm'),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection(HangSoUngDung.bangBannerTrangChu)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final banners = snap.data!.docs
              .map((d) => BannerTrangChuModel.tuMap(d.data(), d.id))
              .toList()
            ..sort((a, b) => a.order.compareTo(b.order));

          if (banners.isEmpty && !_seededChecked) {
            _seededChecked = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _seedDefaults();
            });
          }

          if (banners.isEmpty) {
            return Center(
              child: Container(
                margin: const EdgeInsets.all(24),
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
                    const Icon(
                      Icons.view_carousel_outlined,
                      size: 46,
                      color: MauSacUngDung.primary,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Chưa có nội dung banner nào',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Nhấn nút bên dưới để tạo nhanh 3 nội dung mẫu cho Trang chủ Khách hàng.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: MauSacUngDung.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed:
                          _seeding ? null : () => _seedDefaults(force: true),
                      icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                      label: const Text('Khởi tạo 3 mẫu'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: banners.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.reminderBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: MauSacUngDung.heroBorder),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.sync_rounded,
                        color: MauSacUngDung.primary,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Thay đổi sẽ đồng bộ tức thì lên carousel Trang chủ Khách hàng qua Firestore.',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: MauSacUngDung.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final b = banners[i - 1];
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: MauSacUngDung.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: MauSacUngDung.border),
                  boxShadow: MauSacUngDung.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Xem trước banner giống hệt bên Khách hàng
                    Container(
                      height: 130,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFF0F9FF),
                            Color(0xFFE0F2FE),
                            Color(0xFFBAE6FD),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: MauSacUngDung.heroBorder),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  b.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: MauSacUngDung.textPrimary,
                                    height: 1.2,
                                  ),
                                ),
                                if (b.badge.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: MauSacUngDung.heroBorder,
                                      ),
                                    ),
                                    child: Text(
                                      b.badge,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: MauSacUngDung.primaryDark,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Text(
                                  b.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: MauSacUngDung.textSecondary,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 4,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: b.imageUrl.isNotEmpty
                                  ? Image.network(
                                      b.imageUrl,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        color: Colors.white70,
                                        child: const Icon(
                                          Icons.directions_car_rounded,
                                          color: MauSacUngDung.primary,
                                          size: 32,
                                        ),
                                      ),
                                    )
                                  : Container(
                                      color: Colors.white70,
                                      child: const Icon(
                                        Icons.directions_car_rounded,
                                        color: MauSacUngDung.primary,
                                        size: 32,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: MauSacUngDung.surfaceSoft,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: MauSacUngDung.border),
                          ),
                          child: Text(
                            'Thứ tự: ${b.order}',
                            style: GiaoDienUngDung.tabularNumber.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: MauSacUngDung.textSecondary,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          b.isActive ? 'Đang hiển thị' : 'Đang ẩn',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: b.isActive
                                ? MauSacUngDung.success
                                : MauSacUngDung.textMuted,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Switch(
                          value: b.isActive,
                          onChanged: (val) => FirebaseFirestore.instance
                              .collection(HangSoUngDung.bangBannerTrangChu)
                              .doc(b.id)
                              .update({
                            'dang_hien_thi': val,
                            'ngay_cap_nhat': FieldValue.serverTimestamp(),
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openForm(
                              existing: b,
                              nextOrder: banners.length,
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              foregroundColor: MauSacUngDung.primary,
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text('Sửa nội dung'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _confirmDelete(b),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              foregroundColor: MauSacUngDung.error,
                              side: const BorderSide(
                                color: MauSacUngDung.errorBorder,
                              ),
                            ),
                            icon: const Icon(Icons.delete_outline, size: 17),
                            label: const Text('Xóa'),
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
    );
  }
}

class _BannerFormSheet extends StatefulWidget {
  final BannerTrangChuModel? existing;
  final int nextOrder;

  const _BannerFormSheet({this.existing, required this.nextOrder});

  @override
  State<_BannerFormSheet> createState() => _BannerFormSheetState();
}

class _BannerFormSheetState extends State<_BannerFormSheet> {
  final _titleCtrl = TextEditingController();
  final _badgeCtrl = TextEditingController();
  final _subtitleCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();
  final _orderCtrl = TextEditingController();
  bool _isActive = true;
  XFile? _pickedFile;
  Uint8List? _pickedBytes;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    if (b != null) {
      _titleCtrl.text = b.title;
      _badgeCtrl.text = b.badge;
      _subtitleCtrl.text = b.subtitle;
      _imageUrlCtrl.text = b.imageUrl;
      _orderCtrl.text = '${b.order}';
      _isActive = b.isActive;
    } else {
      _orderCtrl.text = '${widget.nextOrder}';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _badgeCtrl.dispose();
    _subtitleCtrl.dispose();
    _imageUrlCtrl.dispose();
    _orderCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) {
      setState(() {
        _pickedFile = file;
        _pickedBytes = bytes;
      });
    }
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tiêu đề nổi bật.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      String imgUrl = _imageUrlCtrl.text.trim();
      if (_pickedBytes != null) {
        final uploaded = await DichVuCloudinary.taiLenBytes(
          _pickedBytes!,
          filename: _pickedFile?.name ?? 'banner.jpg',
          folder: 'banners',
        );
        if (uploaded != null) {
          imgUrl = uploaded;
        }
      }

      final payload = {
        'tieu_de': title,
        'nhan_noi_bat': _badgeCtrl.text.trim(),
        'mo_ta_ngan': _subtitleCtrl.text.trim(),
        'anh_banner': imgUrl,
        'thu_tu': int.tryParse(_orderCtrl.text.trim()) ?? widget.nextOrder,
        'dang_hien_thi': _isActive,
        'ngay_cap_nhat': FieldValue.serverTimestamp(),
      };

      final col =
          FirebaseFirestore.instance.collection(HangSoUngDung.bangBannerTrangChu);
      if (widget.existing == null) {
        await col.add(payload);
      } else {
        await col.doc(widget.existing!.id).update(payload);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existing == null
                  ? 'Đã thêm nội dung banner mới!'
                  : 'Đã cập nhật banner trang chủ!',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi lưu banner: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          MediaQuery.of(context).viewInsets.bottom + 18,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.borderStrong,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Text(
                isEdit ? 'Sửa nội dung banner' : 'Thêm nội dung banner mới',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề nổi bật',
                  hintText: 'VD: Thuê xe tự lái TP. Vĩnh Long',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _badgeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nhãn nhấn (badge)',
                  hintText: 'VD: Giao nhận linh hoạt / Hotline 0334695903',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _subtitleCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Nội dung mô tả ngắn',
                  hintText: 'VD: Kiểm tra trùng lịch tự động, ký HĐ điện tử...',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _orderCtrl,
                keyboardType: TextInputType.number,
                style: GiaoDienUngDung.tabularNumber,
                decoration: const InputDecoration(
                  labelText: 'Thứ tự hiển thị (0, 1, 2...)',
                ),
              ),
              const SizedBox(height: 12),
              if (_pickedBytes != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.memory(
                    _pickedBytes!,
                    height: 110,
                    fit: BoxFit.cover,
                  ),
                )
              else if (_imageUrlCtrl.text.trim().isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    _imageUrlCtrl.text.trim(),
                    height: 110,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  _pickedBytes != null
                      ? 'Đã chọn ảnh mới (bấm để đổi)'
                      : 'Chọn ảnh banner từ thư viện',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _imageUrlCtrl,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Hoặc nhập URL ảnh (HTTPS)',
                  hintText: 'https://...',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                value: _isActive,
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Hiển thị trên Trang chủ Khách',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onChanged: (v) => setState(() => _isActive = v),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(isEdit ? 'Lưu thay đổi' : 'Đăng banner'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
