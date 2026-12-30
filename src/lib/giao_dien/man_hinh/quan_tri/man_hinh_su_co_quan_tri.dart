import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/bao_cao_su_co_model.dart';
import '../../../du_lieu/dich_vu/dich_vu_thong_bao.dart';
import 'man_hinh_chat_quan_tri.dart';

class ManHinhSuCoQuanTri extends StatefulWidget {
  const ManHinhSuCoQuanTri({super.key});

  @override
  State<ManHinhSuCoQuanTri> createState() => _AdminEmergenciesScreenState();
}

class _AdminEmergenciesScreenState extends State<ManHinhSuCoQuanTri> {
  String _filter = 'all';

  Future<void> _markResolved(BaoCaoSuCoModel report) async {
    await FirebaseFirestore.instance
        .collection(HangSoUngDung.bangBaoCaoSuCo)
        .doc(report.id)
        .update({'trang_thai': TrangThaiSuCo.daXuLy});

    await DichVuThongBao.guiChoNguoiDung(
      userId: report.maKhachHang,
      title: 'Sự cố "${report.loaiSuCo}" đã được hỗ trợ xong',
      body:
          'Quản trị viên đã hoàn tất xử lý báo cáo sự cố cho ${report.tenXe.isEmpty ? "chuyến thuê" : report.tenXe}.',
      type: LoaiThongBao.suCo,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã đánh dấu sự cố hoàn tất hỗ trợ!')),
      );
    }
  }

  Future<void> _deleteReport(BaoCaoSuCoModel report) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa báo cáo sự cố?'),
        content: Text(
          'Xóa báo cáo "${report.loaiSuCo}" của ${report.tenKhachHang}?',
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
      await FirebaseFirestore.instance
          .collection(HangSoUngDung.bangBaoCaoSuCo)
          .doc(report.id)
          .delete();
    }
  }

  void _zoomImage(String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4,
          child: Image.network(url, fit: BoxFit.contain),
        ),
      ),
    );
  }

  Widget _filterChip(String key, String label, Color activeColor) {
    final selected = _filter == key;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: activeColor,
      backgroundColor: MauSacUngDung.surfaceSoft,
      side: BorderSide(color: selected ? activeColor : MauSacUngDung.border),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        color: selected ? Colors.white : MauSacUngDung.textSecondary,
      ),
      onSelected: (_) => setState(() => _filter = key),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MauSacUngDung.background,
      appBar: AppBar(title: const Text('Quản lý Sự cố khẩn cấp')),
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
                _filterChip('all', 'Tất cả', MauSacUngDung.primary),
                _filterChip(TrangThaiSuCo.choXuLy, 'Chờ hỗ trợ', MauSacUngDung.error),
                _filterChip(TrangThaiSuCo.daXuLy, 'Đã xử lý', MauSacUngDung.success),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(HangSoUngDung.bangBaoCaoSuCo)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final reports = snap.data!.docs
                    .map((d) => BaoCaoSuCoModel.tuMap(d.data(), d.id))
                    .where((r) => _filter == 'all' || r.status == _filter)
                    .toList()
                  ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

                if (reports.isEmpty) {
                  return const Center(
                    child: Text(
                      'Không có báo cáo sự cố nào trong mục này.',
                      style: TextStyle(color: MauSacUngDung.textSecondary),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reports.length,
                  itemBuilder: (_, i) {
                    final r = reports[i];
                    final resolved = r.status == TrangThaiSuCo.daXuLy;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: MauSacUngDung.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: resolved
                              ? MauSacUngDung.border
                              : MauSacUngDung.errorBorder,
                        ),
                        boxShadow: MauSacUngDung.cardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: resolved
                                      ? MauSacUngDung.successBg
                                      : MauSacUngDung.errorBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  resolved
                                      ? Icons.check_circle_outline
                                      : Icons.warning_amber_rounded,
                                  size: 19,
                                  color: resolved
                                      ? MauSacUngDung.success
                                      : MauSacUngDung.error,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${r.loaiSuCo} · ${TienIchUngDung.maDonRutGon(r.maDon)}',
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: resolved
                                      ? MauSacUngDung.successBg
                                      : MauSacUngDung.errorBg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  resolved ? 'Đã xử lý' : 'Chờ hỗ trợ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: resolved
                                        ? MauSacUngDung.success
                                        : MauSacUngDung.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Khách: ${r.tenKhachHang.isEmpty ? r.maKhachHang : r.tenKhachHang} · Xe: ${r.tenXe.isEmpty ? "Chuyến thuê" : r.tenXe}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: MauSacUngDung.textPrimary,
                            ),
                          ),
                          if (r.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              r.description,
                              style: const TextStyle(
                                color: MauSacUngDung.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: MauSacUngDung.reminderBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: MauSacUngDung.heroBorder),
                            ),
                            child: Text(
                              'GPS: ${r.lat.toStringAsFixed(5)}, ${r.lng.toStringAsFixed(5)} · ${TienIchUngDung.dinhDangNgayGio(r.createdAt)}',
                              style: GiaoDienUngDung.tabularNumber.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: MauSacUngDung.primaryDark,
                              ),
                            ),
                          ),
                          if (r.imageUrls.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () => _zoomImage(r.imageUrls.first),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.network(
                                  r.imageUrls.first,
                                  height: 145,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    height: 100,
                                    color: MauSacUngDung.surfaceSoft,
                                    child: const Center(
                                      child: Icon(Icons.broken_image_outlined),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (!resolved)
                                ElevatedButton.icon(
                                  onPressed: () => _markResolved(r),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: MauSacUngDung.success,
                                    minimumSize: const Size(0, 44),
                                  ),
                                  icon: const Icon(Icons.check, size: 17),
                                  label: const Text('Đánh dấu đã hỗ trợ xong'),
                                ),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ManHinhChatQuanTri(
                                      initialRoomId: r.maKhachHang,
                                    ),
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                ),
                                icon: const Icon(
                                  Icons.chat_bubble_outline,
                                  size: 17,
                                  color: MauSacUngDung.primary,
                                ),
                                label: const Text('Nhắn khách'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => _deleteReport(r),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: MauSacUngDung.error,
                                  side: const BorderSide(
                                    color: MauSacUngDung.errorBorder,
                                  ),
                                  minimumSize: const Size(0, 44),
                                ),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 17,
                                ),
                                label: const Text('Xóa'),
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
