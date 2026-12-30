import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/don_dat_xe_model.dart';
import '../../../du_lieu/mo_hinh/tin_nhan_model.dart';
import '../../../du_lieu/mo_hinh/nguoi_dung_model.dart';
import '../../../du_lieu/dich_vu/dich_vu_thong_bao.dart';
import '../../quan_ly_trang_thai/bo_quan_ly_xac_thuc.dart';

class ManHinhChatQuanTri extends StatefulWidget {
  final String? initialRoomId;

  const ManHinhChatQuanTri({super.key, this.initialRoomId});

  @override
  State<ManHinhChatQuanTri> createState() => _AdminChatScreenState();
}

class _AdminChatScreenState extends State<ManHinhChatQuanTri> {
  String? _activeRoomId;

  @override
  void initState() {
    super.initState();
    _activeRoomId = widget.initialRoomId;
  }

  @override
  Widget build(BuildContext context) {
    if (_activeRoomId != null) {
      return _AdminChatRoomView(
        maPhongChat: _activeRoomId!,
        onBackToList: widget.initialRoomId == null
            ? () => setState(() => _activeRoomId = null)
            : null,
      );
    }

    return Scaffold(
      backgroundColor: MauSacUngDung.background,
      appBar: AppBar(title: const Text('Hội thoại với Khách hàng')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection(HangSoUngDung.bangTinNhan)
            .snapshots(),
        builder: (context, msgSnap) {
          final messages = msgSnap.data?.docs
                  .map((d) => TinNhanModel.tuMap(d.data(), d.id))
                  .toList() ??
              [];
          messages.sort((a, b) => b.createdAt.compareTo(a.createdAt));

          final latestByRoom = <String, TinNhanModel>{};
          for (final m in messages) {
            latestByRoom.putIfAbsent(m.maPhongChat, () => m);
          }

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection(HangSoUngDung.bangNguoiDung)
                .where('vai_tro', isEqualTo: VaiTroNguoiDung.khachHang)
                .snapshots(),
            builder: (context, userSnap) {
              final customers = userSnap.data?.docs
                      .map((d) => NguoiDungModel.tuMap(d.data(), d.id))
                      .toList() ??
                  [];
              final customerById = {for (final c in customers) c.uid: c};

              final roomIds = <String>{
                ...latestByRoom.keys,
                ...customerById.keys,
              }.toList();

              roomIds.sort((a, b) {
                final ma = latestByRoom[a];
                final mb = latestByRoom[b];
                if (ma != null && mb != null) {
                  return mb.createdAt.compareTo(ma.createdAt);
                }
                if (ma != null) return -1;
                if (mb != null) return 1;
                return (customerById[a]?.hoTen ?? '')
                    .compareTo(customerById[b]?.hoTen ?? '');
              });

              if (roomIds.isEmpty) {
                return const Center(
                  child: Text(
                    'Chưa có hội thoại nào với khách hàng.',
                    style: TextStyle(color: MauSacUngDung.textSecondary),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: roomIds.length,
                itemBuilder: (_, i) {
                  final rid = roomIds[i];
                  final c = customerById[rid];
                  final last = latestByRoom[rid];
                  final name = c?.hoTen ??
                      (last?.tenNguoiGui.isNotEmpty == true
                          ? last!.tenNguoiGui
                          : 'Khách hàng');

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: MauSacUngDung.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: MauSacUngDung.border),
                      boxShadow: MauSacUngDung.cardShadow,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: MauSacUngDung.primaryLight,
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'K',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: MauSacUngDung.primary,
                          ),
                        ),
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        last != null
                            ? '${last.vaiTroGui == VaiTroNguoiDung.quanTri ? "Admin: " : ""}${last.content}'
                            : 'Chưa có tin nhắn · Nhấn để nhắn khách',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: last != null
                          ? Text(
                              TienIchUngDung.dinhDangGio(last.createdAt),
                              style: GiaoDienUngDung.tabularNumber.copyWith(
                                fontSize: 12,
                                color: MauSacUngDung.textMuted,
                              ),
                            )
                          : const Icon(
                              Icons.chevron_right_rounded,
                              color: MauSacUngDung.textMuted,
                            ),
                      onTap: () => setState(() => _activeRoomId = rid),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _AdminChatRoomView extends StatefulWidget {
  final String maPhongChat;
  final VoidCallback? onBackToList;

  const _AdminChatRoomView({
    required this.maPhongChat,
    this.onBackToList,
  });

  @override
  State<_AdminChatRoomView> createState() => _AdminChatRoomViewState();
}

class _AdminChatRoomViewState extends State<_AdminChatRoomView> {
  final _ctrl = TextEditingController();

  static const List<String> _quickReplies = [
    'Đã tiếp nhận, Admin đang kiểm tra cho bạn ạ.',
    'Hồ sơ KYC của bạn đã được duyệt!',
    'Mời bạn ký hợp đồng điện tử để đặt cọc VietQR.',
    'Đội kỹ thuật đang di chuyển tới hỗ trợ bạn.',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _sendText(String raw, {DonDatXeModel? pinnedBooking}) async {
    final text = raw.trim();
    if (text.isEmpty) return;
    _ctrl.clear();

    final admin = context.read<BoQuanLyXacThuc>().nguoiDungHienTai!;
    final nhanDon = pinnedBooking != null
        ? '${TienIchUngDung.maDonRutGon(pinnedBooking.id)} · ${pinnedBooking.tenXe}'
        : '';

    await FirebaseFirestore.instance.collection(HangSoUngDung.bangTinNhan).add({
      'ma_phong_chat': widget.maPhongChat,
      'ma_nguoi_gui': admin.uid,
      'ten_nguoi_gui': 'Admin DriveVN',
      'vai_tro_gui': VaiTroNguoiDung.quanTri,
      'noi_dung': text,
      'ma_don': pinnedBooking?.id ?? '',
      'nhan_don': nhanDon,
      'ngay_tao': FieldValue.serverTimestamp(),
    });

    await DichVuThongBao.guiChoNguoiDung(
      userId: widget.maPhongChat,
      title: 'Tin nhắn mới từ Admin DriveVN',
      body: text,
      type: LoaiThongBao.tinNhan,
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminUid = context.watch<BoQuanLyXacThuc>().nguoiDungHienTai!.uid;

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection(HangSoUngDung.bangNguoiDung)
          .doc(widget.maPhongChat)
          .get(),
      builder: (context, userSnap) {
        final customer = userSnap.data?.data() != null
            ? NguoiDungModel.tuMap(userSnap.data!.data()!, userSnap.data!.id)
            : null;

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(HangSoUngDung.bangDonDatXe)
              .where('ma_khach_hang', isEqualTo: widget.maPhongChat)
              .snapshots(),
          builder: (context, bookSnap) {
            final openBookings = (bookSnap.data?.docs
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
            final pinned = openBookings.firstOrNull;

            return Scaffold(
              backgroundColor: MauSacUngDung.background,
              appBar: AppBar(
                leading: widget.onBackToList != null
                    ? IconButton(
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: widget.onBackToList,
                      )
                    : null,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer?.hoTen ?? 'Hội thoại khách hàng',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (customer != null)
                      Text(
                        '${customer.phone} · ${TienIchUngDung.nhanTrangThaiKyc(customer.trangThaiKyc)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: MauSacUngDung.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              body: Column(
                children: [
                  if (pinned != null)
                    Container(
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
                      child: Row(
                        children: [
                          const Icon(
                            Icons.push_pin_outlined,
                            size: 16,
                            color: MauSacUngDung.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Đơn đang mở: ${TienIchUngDung.maDonRutGon(pinned.id)} · ${pinned.tenXe} (${TienIchUngDung.nhanTrangThaiDon(pinned.status, daKyHopDong: pinned.daKyHopDong)})',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: MauSacUngDung.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection(HangSoUngDung.bangTinNhan)
                          .where('ma_phong_chat', isEqualTo: widget.maPhongChat)
                          .snapshots(),
                      builder: (context, snap) {
                        final messages = snap.data?.docs
                                .map(
                                  (d) => TinNhanModel.tuMap(d.data(), d.id),
                                )
                                .toList() ??
                            [];
                        messages
                            .sort((a, b) => a.createdAt.compareTo(b.createdAt));

                        if (messages.isEmpty) {
                          return const Center(
                            child: Text(
                              'Chưa có tin nhắn nào trong hội thoại này.',
                              style: TextStyle(color: MauSacUngDung.textSecondary),
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.all(14),
                          itemCount: messages.length,
                          itemBuilder: (_, i) {
                            final m = messages[i];
                            final laQuanTri = m.vaiTroGui == VaiTroNguoiDung.quanTri ||
                                m.maNguoiGui == adminUid;
                            return Align(
                              alignment: laQuanTri
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.78,
                                ),
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  gradient: laQuanTri
                                      ? MauSacUngDung.skyButtonGradient
                                      : null,
                                  color: laQuanTri ? null : MauSacUngDung.surface,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(16),
                                    topRight: const Radius.circular(16),
                                    bottomLeft:
                                        Radius.circular(laQuanTri ? 16 : 4),
                                    bottomRight:
                                        Radius.circular(laQuanTri ? 4 : 16),
                                  ),
                                  border: laQuanTri
                                      ? null
                                      : Border.all(color: MauSacUngDung.border),
                                  boxShadow:
                                      laQuanTri ? null : MauSacUngDung.cardShadow,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (m.nhanDon.isNotEmpty)
                                      Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 5),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: laQuanTri
                                              ? Colors.white
                                                  .withValues(alpha: 0.2)
                                              : MauSacUngDung.primaryLight,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          m.nhanDon,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: laQuanTri
                                                ? Colors.white
                                                : MauSacUngDung.primary,
                                          ),
                                        ),
                                      ),
                                    Text(
                                      m.content,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: laQuanTri
                                            ? Colors.white
                                            : MauSacUngDung.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      TienIchUngDung.dinhDangGio(m.createdAt),
                                      style: GiaoDienUngDung.tabularNumber.copyWith(
                                        fontSize: 10.5,
                                        color: laQuanTri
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
                  Container(
                    color: MauSacUngDung.surface,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _quickReplies.map((qr) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              label: Text(
                                qr,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: MauSacUngDung.primaryDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              backgroundColor: MauSacUngDung.reminderBg,
                              side: const BorderSide(
                                color: MauSacUngDung.heroBorder,
                              ),
                              onPressed: () =>
                                  _sendText(qr, pinnedBooking: pinned),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                      decoration: const BoxDecoration(
                        color: MauSacUngDung.surface,
                        border: Border(
                          top: BorderSide(color: MauSacUngDung.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _ctrl,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (v) =>
                                  _sendText(v, pinnedBooking: pinned),
                              decoration: InputDecoration(
                                hintText: 'Nhắn tin trả lời khách hàng...',
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: const BorderSide(
                                    color: MauSacUngDung.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: const BorderSide(
                                    color: MauSacUngDung.border,
                                  ),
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
                              onTap: () =>
                                  _sendText(_ctrl.text, pinnedBooking: pinned),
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
          },
        );
      },
    );
  }
}
