import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/emergency_report_model.dart';
import '../../../data/services/notification_service.dart';
import 'admin_chat_screen.dart';

class AdminEmergenciesScreen extends StatefulWidget {
  const AdminEmergenciesScreen({super.key});

  @override
  State<AdminEmergenciesScreen> createState() => _AdminEmergenciesScreenState();
}

class _AdminEmergenciesScreenState extends State<AdminEmergenciesScreen> {
  String _filter = 'all';

  Future<void> _markResolved(EmergencyReportModel report) async {
    await FirebaseFirestore.instance
        .collection(AppConstants.colEmergencies)
        .doc(report.id)
        .update({'status': 'resolved'});

    await NotificationService.sendToUser(
      userId: report.customerId,
      title: 'Sự cố "${report.issueType}" đã được hỗ trợ xong',
      body:
          'Quản trị viên đã hoàn tất xử lý báo cáo sự cố cho ${report.vehicleName.isEmpty ? "chuyến thuê" : report.vehicleName}.',
      type: 'emergency',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã đánh dấu sự cố hoàn tất hỗ trợ!')),
      );
    }
  }

  Future<void> _deleteReport(EmergencyReportModel report) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa báo cáo sự cố?'),
        content: Text(
          'Xóa báo cáo "${report.issueType}" của ${report.customerName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await FirebaseFirestore.instance
          .collection(AppConstants.colEmergencies)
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
      backgroundColor: AppColors.surfaceSoft,
      side: BorderSide(color: selected ? activeColor : AppColors.border),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        color: selected ? Colors.white : AppColors.textSecondary,
      ),
      onSelected: (_) => setState(() => _filter = key),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Quản lý Sự cố khẩn cấp')),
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
                _filterChip('all', 'Tất cả', AppColors.primary),
                _filterChip('pending', 'Chờ hỗ trợ', AppColors.error),
                _filterChip('resolved', 'Đã xử lý', AppColors.success),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(AppConstants.colEmergencies)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final reports = snap.data!.docs
                    .map((d) => EmergencyReportModel.fromMap(d.data(), d.id))
                    .where((r) => _filter == 'all' || r.status == _filter)
                    .toList()
                  ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

                if (reports.isEmpty) {
                  return const Center(
                    child: Text(
                      'Không có báo cáo sự cố nào trong mục này.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reports.length,
                  itemBuilder: (_, i) {
                    final r = reports[i];
                    final resolved = r.status == 'resolved';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: resolved
                              ? AppColors.border
                              : AppColors.errorBorder,
                        ),
                        boxShadow: AppColors.cardShadow,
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
                                      ? AppColors.successBg
                                      : AppColors.errorBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  resolved
                                      ? Icons.check_circle_outline
                                      : Icons.warning_amber_rounded,
                                  size: 19,
                                  color: resolved
                                      ? AppColors.success
                                      : AppColors.error,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${r.issueType} · ${AppUtils.bookingCode(r.bookingId)}',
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
                                      ? AppColors.successBg
                                      : AppColors.errorBg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  resolved ? 'Đã xử lý' : 'Chờ hỗ trợ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: resolved
                                        ? AppColors.success
                                        : AppColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Khách: ${r.customerName.isEmpty ? r.customerId : r.customerName} · Xe: ${r.vehicleName.isEmpty ? "Chuyến thuê" : r.vehicleName}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (r.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              r.description,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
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
                              color: AppColors.reminderBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.heroBorder),
                            ),
                            child: Text(
                              'GPS: ${r.lat.toStringAsFixed(5)}, ${r.lng.toStringAsFixed(5)} · ${AppUtils.formatDateTime(r.createdAt)}',
                              style: AppTheme.tabularNumber.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryDark,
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
                                    color: AppColors.surfaceSoft,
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
                                    backgroundColor: AppColors.success,
                                    minimumSize: const Size(0, 44),
                                  ),
                                  icon: const Icon(Icons.check, size: 17),
                                  label: const Text('Đánh dấu đã hỗ trợ xong'),
                                ),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AdminChatScreen(
                                      initialRoomId: r.customerId,
                                    ),
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                ),
                                icon: const Icon(
                                  Icons.chat_bubble_outline,
                                  size: 17,
                                  color: AppColors.primary,
                                ),
                                label: const Text('Nhắn khách'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => _deleteReport(r),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.error,
                                  side: const BorderSide(
                                    color: AppColors.errorBorder,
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
