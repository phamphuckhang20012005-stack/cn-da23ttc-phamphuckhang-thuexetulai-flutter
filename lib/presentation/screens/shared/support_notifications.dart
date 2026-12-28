import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/message_model.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/services/notification_service.dart';
import '../../providers/auth_provider.dart';

class NotificationBellButton extends StatelessWidget {
  final String uid;

  const NotificationBellButton({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(AppConstants.colNotifications)
          .where('userId', isEqualTo: uid)
          .where('isRead', isEqualTo: false)
          .snapshots(),
      builder: (context, snap) {
        final unread = snap.data?.docs.length ?? 0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: AppColors.surface,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.border),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.notifications_outlined,
                    color: AppColors.textPrimary,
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
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    unread > 9 ? '9+' : '$unread',
                    style: AppTheme.tabularNumber.copyWith(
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

class SupportChatScreen extends StatefulWidget {
  final String roomId;
  final BookingModel? initialBooking;

  const SupportChatScreen({
    super.key,
    required this.roomId,
    this.initialBooking,
  });

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  final _msgCtrl = TextEditingController();
  BookingModel? _attachedBooking;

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

    final user = context.read<AuthProvider>().currentUser!;
    final bookingLabel = _attachedBooking != null
        ? '${AppUtils.bookingCode(_attachedBooking!.id)} · ${_attachedBooking!.vehicleName}'
        : '';

    await FirebaseFirestore.instance.collection(AppConstants.colMessages).add({
      'roomId': widget.roomId,
      'senderId': user.uid,
      'senderName': user.fullName,
      'senderRole': user.role,
      'content': text,
      'bookingId': _attachedBooking?.id ?? '',
      'bookingLabel': bookingLabel,
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (user.isAdmin) {
      await NotificationService.sendToUser(
        userId: widget.roomId,
        title: 'Tin nhắn mới từ Admin DriveVN',
        body: text,
        type: 'chat',
      );
    } else {
      await NotificationService.notifyAdmins(
        title: 'Tin nhắn hỗ trợ từ ${user.fullName}',
        body: bookingLabel.isNotEmpty ? '[$bookingLabel] $text' : text,
        type: 'chat',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: AppColors.primary,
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
                      color: AppColors.textSecondary,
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
            icon: const Icon(Icons.phone_outlined, color: AppColors.primary),
            onPressed: () =>
                launchUrl(Uri.parse('tel:${AppConstants.supportPhone}')),
          ),
          IconButton(
            tooltip: 'Mở Zalo hỗ trợ',
            icon: const Icon(Icons.chat_outlined, color: AppColors.primary),
            onPressed: () => launchUrl(
              Uri.parse(AppConstants.supportZaloUrl),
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
                .collection(AppConstants.colBookings)
                .where('customerId', isEqualTo: widget.roomId)
                .snapshots(),
            builder: (context, snap) {
              final openBookings = (snap.data?.docs
                          .map((d) => BookingModel.fromMap(d.data(), d.id))
                          .where(
                            (b) =>
                                b.status == BookingStatus.pending ||
                                b.status == BookingStatus.approved ||
                                b.status == BookingStatus.paid ||
                                b.status == BookingStatus.active,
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
                  color: AppColors.reminderBg,
                  border: Border(
                    bottom: BorderSide(color: AppColors.heroBorder),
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
                        color: AppColors.primaryDark,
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
                                '${AppUtils.bookingCode(b.id)} · ${b.vehicleName}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              selected: selected,
                              selectedColor: AppColors.primary,
                              backgroundColor: AppColors.surface,
                              showCheckmark: false,
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.heroBorder,
                              ),
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : AppColors.primaryDark,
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
                  .collection(AppConstants.colMessages)
                  .where('roomId', isEqualTo: widget.roomId)
                  .snapshots(),
              builder: (context, snap) {
                final messages = snap.data?.docs
                        .map((d) => MessageModel.fromMap(d.data(), d.id))
                        .toList() ??
                    [];
                messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));

                if (messages.isEmpty) {
                  return Center(
                    child: Container(
                      margin: const EdgeInsets.all(24),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        'Hãy gửi tin nhắn để được Quản trị viên DriveVN hỗ trợ nhanh chóng.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: messages.length,
                  itemBuilder: (_, i) {
                    final m = messages[i];
                    final isMe = m.senderId == user.uid;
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
                          gradient: isMe ? AppColors.skyButtonGradient : null,
                          color: isMe ? null : AppColors.surface,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(isMe ? 16 : 4),
                            bottomRight: Radius.circular(isMe ? 4 : 16),
                          ),
                          border: isMe
                              ? null
                              : Border.all(color: AppColors.border),
                          boxShadow: isMe ? null : AppColors.cardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (m.bookingLabel.isNotEmpty) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                margin: const EdgeInsets.only(bottom: 6),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? Colors.white.withValues(alpha: 0.2)
                                      : AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  m.bookingLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        isMe ? Colors.white : AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                            Text(
                              m.content,
                              style: TextStyle(
                                fontSize: 14,
                                color:
                                    isMe ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppUtils.formatTime(m.createdAt),
                              style: AppTheme.tabularNumber.copyWith(
                                fontSize: 10.5,
                                color: isMe
                                    ? Colors.white70
                                    : AppColors.textMuted,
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
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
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
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.primary,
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

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  Future<void> _markAllRead(List<NotificationModel> list) async {
    final unread = list.where((n) => !n.isRead).toList();
    if (unread.isEmpty) return;
    final batch = FirebaseFirestore.instance.batch();
    for (final n in unread) {
      batch.update(
        FirebaseFirestore.instance
            .collection(AppConstants.colNotifications)
            .doc(n.id),
        {'isRead': true},
      );
    }
    await batch.commit();
  }

  Future<void> _deleteOldRead(
    BuildContext context,
    List<NotificationModel> list,
  ) async {
    final readItems = list.where((n) => n.isRead).toList();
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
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
              .collection(AppConstants.colNotifications)
              .doc(n.id),
        );
      }
      await batch.commit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().currentUser!.uid;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(AppConstants.colNotifications)
          .where('userId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snap) {
        final items = snap.data?.docs
                .map((d) => NotificationModel.fromMap(d.data(), d.id))
                .toList() ??
            [];
        items.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Thông báo'),
            actions: [
              if (items.any((n) => !n.isRead))
                TextButton(
                  onPressed: () => _markAllRead(items),
                  child: const Text('Đọc tất cả'),
                ),
              if (items.any((n) => n.isRead))
                TextButton(
                  onPressed: () => _deleteOldRead(context, items),
                  child: const Text(
                    'Xóa thông báo cũ',
                    style: TextStyle(color: AppColors.error),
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
                        style: TextStyle(color: AppColors.textSecondary),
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
                            color: n.isRead
                                ? AppColors.surface
                                : AppColors.reminderBg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: n.isRead
                                  ? AppColors.border
                                  : AppColors.heroBorder,
                            ),
                            boxShadow: AppColors.cardShadow,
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
                                  backgroundColor: n.isRead
                                      ? AppColors.surfaceSoft
                                      : AppColors.primaryLight,
                                  child: Icon(
                                    Icons.notifications_rounded,
                                    color: n.isRead
                                        ? AppColors.textMuted
                                        : AppColors.primary,
                                  ),
                                ),
                                if (!n.isRead)
                                  Positioned(
                                    top: -1,
                                    right: -1,
                                    child: Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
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
                                fontWeight: n.isRead
                                    ? FontWeight.w600
                                    : FontWeight.w800,
                                color: AppColors.textPrimary,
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
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppUtils.formatDateTime(n.createdAt),
                                  style: AppTheme.tabularNumber.copyWith(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              tooltip: 'Xóa thông báo',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.textMuted,
                              ),
                              onPressed: () => FirebaseFirestore.instance
                                  .collection(AppConstants.colNotifications)
                                  .doc(n.id)
                                  .delete(),
                            ),
                            onTap: () {
                              if (!n.isRead) {
                                FirebaseFirestore.instance
                                    .collection(AppConstants.colNotifications)
                                    .doc(n.id)
                                    .update({'isRead': true});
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
