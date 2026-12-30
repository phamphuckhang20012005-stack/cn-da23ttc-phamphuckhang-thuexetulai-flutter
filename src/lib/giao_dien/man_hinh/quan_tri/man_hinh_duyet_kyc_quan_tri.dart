import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/nguoi_dung_model.dart';
import '../../../du_lieu/dich_vu/dich_vu_thong_bao.dart';

class ManHinhDuyetKycQuanTri extends StatefulWidget {
  const ManHinhDuyetKycQuanTri({super.key});

  @override
  State<ManHinhDuyetKycQuanTri> createState() => _AdminKycScreenState();
}

class _AdminKycScreenState extends State<ManHinhDuyetKycQuanTri> {
  String _statusFilter = TrangThaiKyc.choDuyet;

  Future<void> _updateKyc(
    NguoiDungModel user,
    String status, {
    String note = '',
  }) async {
    await FirebaseFirestore.instance
        .collection(HangSoUngDung.bangNguoiDung)
        .doc(user.uid)
        .update({
      'trang_thai_kyc': status,
      'ghi_chu_kyc': note,
    });

    await DichVuThongBao.guiChoNguoiDung(
      userId: user.uid,
      title: status == TrangThaiKyc.daDuyet
          ? 'Hồ sơ KYC đã được duyệt'
          : 'Hồ sơ KYC bị từ chối',
      body: status == TrangThaiKyc.daDuyet
          ? 'CCCD & GPLX hạng ${user.hangGplx} của bạn đã được xác thực. Bạn có thể đặt xe ngay!'
          : 'Lý do từ chối: $note. Vui lòng cập nhật lại giấy tờ.',
      type: LoaiThongBao.xacThucKyc,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == TrangThaiKyc.daDuyet
                ? 'Đã duyệt hồ sơ KYC của ${user.hoTen}!'
                : 'Đã từ chối hồ sơ của ${user.hoTen}.',
          ),
        ),
      );
    }
  }

  void _showRejectDialog(NguoiDungModel user) {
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
            style: ElevatedButton.styleFrom(backgroundColor: MauSacUngDung.error),
            onPressed: () async {
              Navigator.pop(ctx);
              await _updateKyc(
                user,
                TrangThaiKyc.tuChoi,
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
          color: MauSacUngDung.surfaceSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: MauSacUngDung.border),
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
                  child: Icon(Icons.badge_outlined, color: MauSacUngDung.textMuted),
                ),
              )
            else
              const Center(
                child: Icon(Icons.badge_outlined, color: MauSacUngDung.textMuted),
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
                    color: MauSacUngDung.primary,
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
                    : MauSacUngDung.surface,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: url.isNotEmpty ? Colors.white : MauSacUngDung.textPrimary,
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
      selectedColor: MauSacUngDung.primary,
      backgroundColor: MauSacUngDung.surfaceSoft,
      side: BorderSide(
        color: selected ? MauSacUngDung.primary : MauSacUngDung.border,
      ),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        color: selected ? Colors.white : MauSacUngDung.textSecondary,
      ),
      onSelected: (_) => setState(() => _statusFilter = status),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MauSacUngDung.background,
      appBar: AppBar(title: const Text('Duyệt hồ sơ KYC')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: MauSacUngDung.surface,
              border: Border(bottom: BorderSide(color: MauSacUngDung.border)),
            ),
            child: Wrap(
              spacing: 8,
              children: [
                _filterChip(TrangThaiKyc.choDuyet, 'Chờ duyệt'),
                _filterChip(TrangThaiKyc.daDuyet, 'Đã duyệt'),
                _filterChip(TrangThaiKyc.tuChoi, 'Từ chối'),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(HangSoUngDung.bangNguoiDung)
                  .where('trang_thai_kyc', isEqualTo: _statusFilter)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final users = snap.data!.docs
                    .map((d) => NguoiDungModel.tuMap(d.data(), d.id))
                    .where((u) => !u.laQuanTri)
                    .toList();

                if (users.isEmpty) {
                  return Center(
                    child: Text(
                      'Không có hồ sơ ở trạng thái "${TienIchUngDung.nhanTrangThaiKyc(_statusFilter)}".',
                      style: const TextStyle(color: MauSacUngDung.textSecondary),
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
                        color: MauSacUngDung.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: MauSacUngDung.border),
                        boxShadow: MauSacUngDung.cardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${u.hoTen} · ${u.phone}',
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
                                  color: TienIchUngDung.nenTrangThaiKyc(u.trangThaiKyc),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  TienIchUngDung.nhanTrangThaiKyc(u.trangThaiKyc),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: TienIchUngDung.mauTrangThaiKyc(u.trangThaiKyc),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            u.email,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: MauSacUngDung.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  MauSacUngDung.heroStart,
                                  MauSacUngDung.heroEnd,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: MauSacUngDung.heroBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Số CCCD: ${u.soCccd.isEmpty ? "Chưa nhập" : u.soCccd}',
                                  style: GiaoDienUngDung.tabularNumber.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Số GPLX: ${u.soGplx.isEmpty ? "Chưa nhập" : u.soGplx}   |   Hạng bằng: ${u.hangGplx}',
                                  style: GiaoDienUngDung.tabularNumber.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: MauSacUngDung.primaryDark,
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
                              color: MauSacUngDung.textSecondary,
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
                              _imgGridBox('CCCD Mặt trước', u.anhCccdTruoc),
                              _imgGridBox('CCCD Mặt sau', u.anhCccdSau),
                              _imgGridBox('GPLX Mặt trước', u.anhGplxTruoc),
                              _imgGridBox('GPLX Mặt sau', u.anhGplxSau),
                            ],
                          ),
                          if (u.ghiChuKyc.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Ghi chú: ${u.ghiChuKyc}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: MauSacUngDung.error,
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
                                    backgroundColor: MauSacUngDung.errorBg,
                                    foregroundColor: MauSacUngDung.error,
                                    side: const BorderSide(
                                      color: MauSacUngDung.errorBorder,
                                    ),
                                  ),
                                  child: const Text('Từ chối'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: u.trangThaiKyc == TrangThaiKyc.daDuyet
                                      ? null
                                      : () => _updateKyc(
                                            u,
                                            TrangThaiKyc.daDuyet,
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
