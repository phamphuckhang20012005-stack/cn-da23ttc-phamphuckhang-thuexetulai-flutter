import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/vehicle_model.dart';
import '../../providers/auth_provider.dart';
import 'vehicle_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  Future<void> _confirmRemove(
    BuildContext context,
    String docId,
    String vehicleName,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bỏ khỏi xe yêu thích?'),
        content: Text('Bạn muốn xóa "$vehicleName" khỏi danh sách yêu thích?'),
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
          .collection(AppConstants.colFavorites)
          .doc(docId)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().currentUser!.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Xe yêu thích')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection(AppConstants.colFavorites)
            .where('userId', isEqualTo: uid)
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
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.cardShadow,
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 52,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Bạn chưa lưu xe yêu thích nào.',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final favMap = {
            for (final d in favDocs) (d.data()['vehicleId'] as String): d.id,
          };

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection(AppConstants.colVehicles)
                .snapshots(),
            builder: (context, vehSnap) {
              if (!vehSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final vehicles = vehSnap.data!.docs
                  .map((d) => VehicleModel.fromMap(d.data(), d.id))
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
                  final isReady = v.status == VehicleStatus.available &&
                      v.visibleForRent;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VehicleDetailScreen(vehicle: v),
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
                                        width: 102,
                                        height: 74,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          width: 102,
                                          height: 74,
                                          color: AppColors.surfaceSoft,
                                          child:
                                              const Icon(Icons.directions_car),
                                        ),
                                      )
                                    : Container(
                                        width: 102,
                                        height: 74,
                                        color: AppColors.surfaceSoft,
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
                                        color: AppColors.textPrimary,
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
                                            ? AppColors.successBg
                                            : AppColors.warningBg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        isReady ? 'Sẵn sàng' : 'Đang bận',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isReady
                                              ? AppColors.success
                                              : AppColors.warning,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${AppUtils.formatVnd(v.pricePerDay)} / ngày',
                                      style: AppTheme.tabularNumber.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Xóa khỏi yêu thích',
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.error,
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
