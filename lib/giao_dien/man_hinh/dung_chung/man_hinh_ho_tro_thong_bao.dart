import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/don_dat_xe_model.dart';
import '../../../du_lieu/mo_hinh/tin_nhan_model.dart';
import '../../../du_lieu/mo_hinh/thong_bao_model.dart';
import '../../../du_lieu/dich_vu/dich_vu_thong_bao.dart';
import '../../quan_ly_trang_thai/bo_quan_ly_xac_thuc.dart';

class NutChuongThongBao extends StatelessWidget {
  final String uid;

  const NutChuongThongBao({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(HangSoUngDung.bangThongBao)
          .where('ma_nguoi_dung', isEqualTo: uid)
          .where('da_doc', isEqualTo: false)
          .snapshots(),
      builder: (context, snap) {
        final unread = snap.data?.docs.length ?? 0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: MauSacUngDung.surface,
              shape: const CircleBorder(
                side: BorderSide(color: MauSacUngDung.border),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ManHinhThongBao(),
                  ),
                ),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.notifications_outlined,
                    color: MauSacUngDung.textPrimary,
                    size: 22,
                  ),
                ),
              ),
            ),
            if (unread > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.primary,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    unread > 9 ? '9+' : '$unread',
                    style: GiaoDienUngDung.tabularNumber.copyWith(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class ManHinhChatHoTro extends StatefulWidget {
  final String maPhongChat;
  final DonDatXeModel? initialBooking;

  const ManHinhChatHoTro({
    super.key,
    required this.maPhongChat,
    this.initialBooking,
  });

  @override
  State<ManHinhChatHoTro> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<ManHinhChatHoTro> {
  final _msgCtrl = TextEditingController();
  DonDatXeModel? _attachedBooking;

  @override
  void initState() {
    super.initState();
    _attachedBooking = widget.initialBooking;
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();

    final user = context.read<BoQuanLyXacThuc>().nguoiDungHienTai!;
    final nhanDon = _attachedBooking != null
        ? '${TienIchUngDung.maDonRutGon(_attachedBooking!.id)} · ${_attachedBooking!.tenXe}'
        : '';

    await FirebaseFirestore.instance.collection(HangSoUngDung.bangTinNhan).add({
      'ma_phong_chat': widget.maPhongChat,
      'ma_nguoi_gui': user.uid,
      'ten_nguoi_gui': user.hoTen,
      'vai_tro_gui': user.role,
      'noi_dung': text,
      'ma_don': _attachedBooking?.id ?? '',
      'nhan_don': nhanDon,
      'ngay_tao': FieldValue.serverTimestamp(),
    });

    if (user.laQuanTri) {
      await DichVuThongBao.guiChoNguoiDung(
        userId: widget.maPhongChat,
        title: 'Tin nhắn mới từ Admin DriveVN',
        body: text,
        type: LoaiThongBao.tinNhan,
      );
    } else {
      await DichVuThongBao.thongBaoQuanTri(
        title: 'Tin nhắn hỗ trợ từ ${user.hoTen}',
        body: nhanDon.isNotEmpty ? '[$nhanDon] $text' : text,
        type: LoaiThongBao.tinNhan,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<BoQuanLyXacThuc>().nguoiDungHienTai!;

    return Scaffold(
      backgroundColor: MauSacUngDung.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: MauSacUngDung.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: MauSacUngDung.primary,
                size: 21,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hỗ trợ DriveVN',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Đồng bộ trực tiếp với Admin',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: MauSacUngDung.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Gọi Hotline',
            icon: const Icon(Icons.phone_outlined, color: MauSacUngDung.primary),
            onPressed: () =>
                launchUrl(Uri.parse('tel:${HangSoUngDung.supportPhone}')),
          ),
          IconButton(
            tooltip: 'Mở Zalo hỗ trợ',
            icon: const Icon(Icons.chat_outlined, color: MauSacUngDung.primary),
            onPressed: () => launchUrl(
              Uri.parse(HangSoUngDung.supportZaloUrl),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Thanh ghim ngữ cảnh đơn hàng đang mở
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection(HangSoUngDung.bangDonDatXe)
                .where('ma_khach_hang', isEqualTo: widget.maPhongChat)
                .snapshots(),
            builder: (context, snap) {
              final openBookings = (snap.data?.docs
                          .map((d) => DonDatXeModel.tuMap(d.data(), d.id))
                          .where(
                            (b) =>
                                b.status == TrangThaiDon.choDuyet ||
                                b.status == TrangThaiDon.daDuyet ||
                                b.status == TrangThaiDon.daCoc ||
                                b.status == TrangThaiDon.dangThue,
                          )
                          .toList() ??
                      [])
                  ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

              if (openBookings.isEmpty) return const SizedBox.shrink();

              _attachedBooking ??= openBookings.first;

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: const BoxDecoration(
                  color: MauSacUngDung.reminderBg,
                  border: Border(
                    bottom: BorderSide(color: MauSacUngDung.heroBorder),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Đính kèm ngữ cảnh đơn hàng đang mở:',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: MauSacUngDung.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: openBookings.map((b) {
                          final selected = _attachedBooking?.id == b.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(
                                '${TienIchUngDung.maDonRutGon(b.id)} · ${b.tenXe}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              selected: selected,
                              selectedColor: MauSacUngDung.primary,
                              backgroundColor: MauSacUngDung.surface,
                              showCheckmark: false,
                              side: BorderSide(
                                color: selected
                                    ? MauSacUngDung.primary
                                    : MauSacUngDung.heroBorder,
                              ),
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : MauSacUngDung.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                              onSelected: (_) => setState(
                                () => _attachedBooking = selected ? null : b,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(HangSoUngDung.bangTinNhan)
                  .where('ma_phong_chat', isEqualTo: widget.maPhongChat)
                  .snapshots(),
              builder: (context, snap) {
                final messages = snap.data?.docs
                        .map((d) => TinNhanModel.tuMap(d.data(), d.id))
                        .toList() ??
                    [];
                messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));

                if (messages.isEmpty) {
                  return Center(
                    child: Container(
                      margin: const EdgeInsets.all(24),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: MauSacUngDung.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: MauSacUngDung.border),
                      ),
                      child: const Text(
                        'Hãy gửi tin nhắn để được Quản trị viên DriveVN hỗ trợ nhanh chóng.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: MauSacUngDung.textSecondary),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: messages.length,
                  itemBuilder: (_, i) {
                    final m = messages[i];
                    final isMe = m.maNguoiGui == user.uid;
                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: isMe ? MauSacUngDung.skyButtonGradient : null,
                          color: isMe ? null : MauSacUngDung.surface,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(isMe ? 16 : 4),
                            bottomRight: Radius.circular(isMe ? 4 : 16),
                          ),
                          border: isMe
                              ? null
                              : Border.all(color: MauSacUngDung.border),
                          boxShadow: isMe ? null : MauSacUngDung.cardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (m.nhanDon.isNotEmpty) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                margin: const EdgeInsets.only(bottom: 6),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? Colors.white.withValues(alpha: 0.2)
                                      : MauSacUngDung.primaryLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  m.nhanDon,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        isMe ? Colors.white : MauSacUngDung.primary,
                                  ),
                                ),
                              ),
                            ],
                            Text(
                              m.content,
                              style: TextStyle(
                                fontSize: 14,
                                color:
                                    isMe ? Colors.white : MauSacUngDung.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              TienIchUngDung.dinhDangGio(m.createdAt),
                              style: GiaoDienUngDung.tabularNumber.copyWith(
                                fontSize: 10.5,
                                color: isMe
                                    ? Colors.white70
                                    : MauSacUngDung.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: const BoxDecoration(
                color: MauSacUngDung.surface,
                border: Border(top: BorderSide(color: MauSacUngDung.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Nhập tin nhắn...',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: MauSacUngDung.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: MauSacUngDung.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                            color: MauSacUngDung.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: MauSacUngDung.primary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _send,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 46,
                        height: 46,
                        child: Icon(
                          Icons.send_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ManHinhThongBao extends StatelessWidget {
  const ManHinhThongBao({super.key});

  Future<void> _markAllRead(List<ThongBaoModel> list) async {
    final unread = list.where((n) => !n.daDoc).toList();
    if (unread.isEmpty) return;
    final batch = FirebaseFirestore.instance.batch();
    for (final n in unread) {
      batch.update(
        FirebaseFirestore.instance
            .collection(HangSoUngDung.bangThongBao)
            .doc(n.id),
        {'da_doc': true},
      );
    }
    await batch.commit();
  }

  Future<void> _deleteOldRead(
    BuildContext context,
    List<ThongBaoModel> list,
  ) async {
    final readItems = list.where((n) => n.daDoc).toList();
    if (readItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không có thông báo đã đọc nào để xóa.')),
      );
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa thông báo cũ?'),
        content: Text(
          'Xóa ${readItems.length} thông báo đã đọc khỏi danh sách?',
        ),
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
      final batch = FirebaseFirestore.instance.batch();
      for (final n in readItems) {
        batch.delete(
          FirebaseFirestore.instance
              .collection(HangSoUngDung.bangThongBao)
              .doc(n.id),
        );
      }
      await batch.commit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<BoQuanLyXacThuc>().nguoiDungHienTai!.uid;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(HangSoUngDung.bangThongBao)
          .where('ma_nguoi_dung', isEqualTo: uid)
          .snapshots(),
      builder: (context, snap) {
        final items = snap.data?.docs
                .map((d) => ThongBaoModel.tuMap(d.data(), d.id))
                .toList() ??
            [];
        items.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return Scaffold(
          backgroundColor: MauSacUngDung.background,
          appBar: AppBar(
            title: const Text('Thông báo'),
            actions: [
              if (items.any((n) => !n.daDoc))
                TextButton(
                  onPressed: () => _markAllRead(items),
                  child: const Text('Đọc tất cả'),
                ),
              if (items.any((n) => n.daDoc))
                TextButton(
                  onPressed: () => _deleteOldRead(context, items),
                  child: const Text(
                    'Xóa thông báo cũ',
                    style: TextStyle(color: MauSacUngDung.error),
                  ),
                ),
            ],
          ),
          body: !snap.hasData
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? const Center(
                      child: Text(
                        'Chưa có thông báo nào.',
                        style: TextStyle(color: MauSacUngDung.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final n = items[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: n.daDoc
                                ? MauSacUngDung.surface
                                : MauSacUngDung.reminderBg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: n.daDoc
                                  ? MauSacUngDung.border
                                  : MauSacUngDung.heroBorder,
                            ),
                            boxShadow: MauSacUngDung.cardShadow,
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            leading: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  backgroundColor: n.daDoc
                                      ? MauSacUngDung.surfaceSoft
                                      : MauSacUngDung.primaryLight,
                                  child: Icon(
                                    Icons.notifications_rounded,
                                    color: n.daDoc
                                        ? MauSacUngDung.textMuted
                                        : MauSacUngDung.primary,
                                  ),
                                ),
                                if (!n.daDoc)
                                  Positioned(
                                    top: -1,
                                    right: -1,
                                    child: Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: MauSacUngDung.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            title: Text(
                              n.title,
                              style: TextStyle(
                                fontWeight: n.daDoc
                                    ? FontWeight.w600
                                    : FontWeight.w800,
                                color: MauSacUngDung.textPrimary,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 3),
                                Text(
                                  n.body,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: MauSacUngDung.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  TienIchUngDung.dinhDangNgayGio(n.createdAt),
                                  style: GiaoDienUngDung.tabularNumber.copyWith(
                                    fontSize: 11.5,
                                    color: MauSacUngDung.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              tooltip: 'Xóa thông báo',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: MauSacUngDung.textMuted,
                              ),
                              onPressed: () => FirebaseFirestore.instance
                                  .collection(HangSoUngDung.bangThongBao)
                                  .doc(n.id)
                                  .delete(),
                            ),
                            onTap: () {
                              if (!n.daDoc) {
                                FirebaseFirestore.instance
                                    .collection(HangSoUngDung.bangThongBao)
                                    .doc(n.id)
                                    .update({'da_doc': true});
                              }
                            },
                          ),
                        );
                      },
                    ),
        );
      },
    );
  }
}
