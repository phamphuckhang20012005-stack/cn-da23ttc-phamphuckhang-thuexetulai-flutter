import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../du_lieu/mo_hinh/phuong_tien_model.dart';

void hienThiPhongToGiayTo(
  BuildContext context, {
  required String title,
  required String imageUrl,
}) {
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
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: MauSacUngDung.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 440),
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.broken_image_outlined,
                        size: 40,
                        color: MauSacUngDung.textMuted,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Không thể tải ảnh giấy tờ.',
                        style: TextStyle(color: MauSacUngDung.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(10),
            child: Text(
              'Chạm 2 ngón hoặc kéo để phóng to kiểm tra thông tin',
              style: TextStyle(fontSize: 12, color: MauSacUngDung.textSecondary),
            ),
          ),
        ],
      ),
    ),
  );
}

void hienThiGiayToPhapLyXe(
  BuildContext context, {
  required String maXe,
  required String tenXe,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.92,
      minChildSize: 0.45,
      builder: (ctx, scrollCtrl) {
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(HangSoUngDung.bangPhuongTien)
              .doc(maXe)
              .snapshots(),
          builder: (context, snap) {
            final data = snap.data?.data();
            final v =
                data != null ? PhuongTienModel.tuMap(data, snap.data!.id) : null;

            final docs = <({String title, IconData icon, String url})>[
              (
                title: 'Giấy đăng ký xe (Cà vẹt)',
                icon: Icons.description_outlined,
                url: v?.anhCaVet ?? '',
              ),
              (
                title: 'Giấy chứng nhận đăng kiểm',
                icon: Icons.fact_check_outlined,
                url: v?.anhDangKiem ?? '',
              ),
              (
                title: 'Bảo hiểm dân sự bắt buộc',
                icon: Icons.policy_outlined,
                url: v?.anhBaoHiem ?? '',
              ),
            ];

            return ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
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
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Giấy tờ pháp lý xe',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: MauSacUngDung.textPrimary,
                            ),
                          ),
                          Text(
                            tenXe,
                            style: const TextStyle(
                              fontSize: 13,
                              color: MauSacUngDung.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [MauSacUngDung.heroStart, MauSacUngDung.heroEnd],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: MauSacUngDung.heroBorder),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        color: MauSacUngDung.primary,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tài liệu bảo mật · Chỉ mở cho khách hàng đang thuê xe này.',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: MauSacUngDung.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (!snap.hasData)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  ...docs.map((doc) {
                    final hasUrl = doc.url.trim().isNotEmpty;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: MauSacUngDung.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: MauSacUngDung.border),
                        boxShadow: MauSacUngDung.cardShadow,
                      ),
                      child: hasUrl
                          ? InkWell(
                              onTap: () => hienThiPhongToGiayTo(
                                context,
                                title: doc.title,
                                imageUrl: doc.url,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      doc.url,
                                      width: 72,
                                      height: 54,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        width: 72,
                                        height: 54,
                                        color: MauSacUngDung.surfaceSoft,
                                        child: Icon(
                                          doc.icon,
                                          color: MauSacUngDung.textMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          doc.title,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: MauSacUngDung.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        const Text(
                                          'Chạm để phóng to',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: MauSacUngDung.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: MauSacUngDung.successBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      'Có sẵn',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: MauSacUngDung.success,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: MauSacUngDung.surfaceSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    doc.icon,
                                    color: MauSacUngDung.textMuted,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        doc.title,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: MauSacUngDung.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Admin chưa cập nhật ảnh giấy tờ này',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: MauSacUngDung.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                    );
                  }),
              ],
            );
          },
        );
      },
    ),
  );
}
