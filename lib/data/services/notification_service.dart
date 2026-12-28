import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';

class NotificationService {
  static final _db = FirebaseFirestore.instance;

  /// Gửi thông báo cho 1 người dùng cụ thể
  static Future<void> sendToUser({
    required String userId,
    required String title,
    required String body,
    String type = 'system',
  }) async {
    await _db.collection(AppConstants.colNotifications).add({
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Gửi thông báo cho tất cả Admin trong hệ thống
  static Future<void> notifyAdmins({
    required String title,
    required String body,
    String type = 'system',
  }) async {
    final admins = await _db
        .collection(AppConstants.colUsers)
        .where('role', isEqualTo: UserRole.admin)
        .get();

    if (admins.docs.isEmpty) return;
    final batch = _db.batch();
    for (final doc in admins.docs) {
      final ref = _db.collection(AppConstants.colNotifications).doc();
      batch.set(ref, {
        'userId': doc.id,
        'title': title,
        'body': body,
        'type': type,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}
