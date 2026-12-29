import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/phuong_tien_model.dart';
import '../../quan_ly_trang_thai/bo_quan_ly_xac_thuc.dart';
import 'man_hinh_chi_tiet_xe.dart';

class ManHinhXeYeuThich extends StatelessWidget {
  const ManHinhXeYeuThich({super.key});

  Future<void> _confirmRemove(
    BuildContext context,
    String docId,
    String tenXe,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bỏ khỏi xe yêu thích?'),
        content: Text('Bạn muốn xóa "$tenXe" khỏi danh sách yêu thích?'),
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
          .collection(HangSoUngDung.bangXeYeuThich)
          .doc(docId)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<BoQuanLyXacThuc>().nguoiDungHienTai!.uid;

    return Scaffold(
      backgroundColor: MauSacUngDung.background,
      appBar: AppBar(title: const Text('Xe yêu thích')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection(HangSoUngDung.bangXeYeuThich)
            .where('ma_nguoi_dung', isEqualTo: uid)
            .snapshots(),
        builder: (context, favSnap) {
          if (!favSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final favDocs = favSnap.data!.docs;
          if (favDocs.isEmpty) {
            return Center(
              child: Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: MauSacUngDung.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: MauSacUngDung.border),
                  boxShadow: MauSacUngDung.cardShadow,
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 52,
                      color: MauSacUngDung.textMuted,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Bạn chưa lưu xe yêu thích nào.',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: MauSacUngDung.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final favMap = {
            for (final d in favDocs) (d.data()['ma_xe'] as String): d.id,
          };

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection(HangSoUngDung.bangPhuongTien)
                .snapshots(),
            builder: (context, vehSnap) {
              if (!vehSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final vehicles = vehSnap.data!.docs
                  .map((d) => PhuongTienModel.tuMap(d.data(), d.id))
                  .where((v) => favMap.containsKey(v.id))
                  .toList();

              if (vehicles.isEmpty) {
                return const Center(
                  child: Text('Không tìm thấy thông tin xe đã lưu.'),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: vehicles.length,
                itemBuilder: (context, i) {
                  final v = vehicles[i];
                  final isReady = v.status == TrangThaiXe.sanSang &&
                      v.hienThiChoThue;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: MauSacUngDung.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: MauSacUngDung.border),
                      boxShadow: MauSacUngDung.cardShadow,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ManHinhChiTietXe(vehicle: v),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: v.imageUrls.isNotEmpty
                                    ? Image.network(
                                        v.imageUrls.first,
                                        headers: TienIchUngDung.headerAnhMang,
                                        width: 102,
                                        height: 74,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          width: 102,
                                          height: 74,
                                          color: MauSacUngDung.surfaceSoft,
                                          child:
                                              const Icon(Icons.directions_car),
                                        ),
                                      )
                                    : Container(
                                        width: 102,
                                        height: 74,
                                        color: MauSacUngDung.surfaceSoft,
                                        child: const Icon(Icons.directions_car),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      v.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: MauSacUngDung.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isReady
                                            ? MauSacUngDung.successBg
                                            : MauSacUngDung.warningBg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        isReady ? 'Sẵn sàng' : 'Đang bận',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isReady
                                              ? MauSacUngDung.success
                                              : MauSacUngDung.warning,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${TienIchUngDung.dinhDangTienVnd(v.giaThueNgay)} / ngày',
                                      style: GiaoDienUngDung.tabularNumber.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: MauSacUngDung.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Xóa khỏi yêu thích',
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: MauSacUngDung.error,
                                ),
                                onPressed: () => _confirmRemove(
                                  context,
                                  favMap[v.id]!,
                                  v.name,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
