import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/message_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/notification_service.dart';
import '../../providers/auth_provider.dart';

class AdminChatScreen extends StatefulWidget {
  final String? initialRoomId;

  const AdminChatScreen({super.key, this.initialRoomId});

  @override
  State<AdminChatScreen> createState() => _AdminChatScreenState();
}

class _AdminChatScreenState extends State<AdminChatScreen> {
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
        roomId: _activeRoomId!,
        onBackToList: widget.initialRoomId == null
            ? () => setState(() => _activeRoomId = null)
            : null,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Hội thoại với Khách hàng')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection(AppConstants.colMessages)
            .snapshots(),
        builder: (context, msgSnap) {
          final messages = msgSnap.data?.docs
                  .map((d) => MessageModel.fromMap(d.data(), d.id))
                  .toList() ??
              [];
          messages.sort((a, b) => b.createdAt.compareTo(a.createdAt));

          final latestByRoom = <String, MessageModel>{};
          for (final m in messages) {
            latestByRoom.putIfAbsent(m.roomId, () => m);
          }

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection(AppConstants.colUsers)
                .where('role', isEqualTo: UserRole.customer)
                .snapshots(),
            builder: (context, userSnap) {
              final customers = userSnap.data?.docs
                      .map((d) => UserModel.fromMap(d.data(), d.id))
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
                return (customerById[a]?.fullName ?? '')
                    .compareTo(customerById[b]?.fullName ?? '');
              });

              if (roomIds.isEmpty) {
                return const Center(
                  child: Text(
                    'Chưa có hội thoại nào với khách hàng.',
                    style: TextStyle(color: AppColors.textSecondary),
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
                  final name = c?.fullName ??
                      (last?.senderName.isNotEmpty == true
                          ? last!.senderName
                          : 'Khách hàng');

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primaryLight,
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'K',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        last != null
                            ? '${last.senderRole == UserRole.admin ? "Admin: " : ""}${last.content}'
                            : 'Chưa có tin nhắn · Nhấn để nhắn khách',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: last != null
                          ? Text(
                              AppUtils.formatTime(last.createdAt),
                              style: AppTheme.tabularNumber.copyWith(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            )
                          : const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textMuted,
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
  final String roomId;
  final VoidCallback? onBackToList;

  const _AdminChatRoomView({
    required this.roomId,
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

  Future<void> _sendText(String raw, {BookingModel? pinnedBooking}) async {
    final text = raw.trim();
    if (text.isEmpty) return;
    _ctrl.clear();

    final admin = context.read<AuthProvider>().currentUser!;
    final bookingLabel = pinnedBooking != null
        ? '${AppUtils.bookingCode(pinnedBooking.id)} · ${pinnedBooking.vehicleName}'
        : '';

    await FirebaseFirestore.instance.collection(AppConstants.colMessages).add({
      'roomId': widget.roomId,
      'senderId': admin.uid,
      'senderName': 'Admin DriveVN',
      'senderRole': UserRole.admin,
      'content': text,
      'bookingId': pinnedBooking?.id ?? '',
      'bookingLabel': bookingLabel,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await NotificationService.sendToUser(
      userId: widget.roomId,
      title: 'Tin nhắn mới từ Admin DriveVN',
      body: text,
      type: 'chat',
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminUid = context.watch<AuthProvider>().currentUser!.uid;

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection(AppConstants.colUsers)
          .doc(widget.roomId)
          .get(),
      builder: (context, userSnap) {
        final customer = userSnap.data?.data() != null
            ? UserModel.fromMap(userSnap.data!.data()!, userSnap.data!.id)
            : null;

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(AppConstants.colBookings)
              .where('customerId', isEqualTo: widget.roomId)
              .snapshots(),
          builder: (context, bookSnap) {
            final openBookings = (bookSnap.data?.docs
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
            final pinned = openBookings.firstOrNull;

            return Scaffold(
              backgroundColor: AppColors.background,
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
                      customer?.fullName ?? 'Hội thoại khách hàng',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (customer != null)
                      Text(
                        '${customer.phone} · ${AppUtils.kycLabel(customer.kycStatus)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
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
                        color: AppColors.reminderBg,
                        border: Border(
                          bottom: BorderSide(color: AppColors.heroBorder),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.push_pin_outlined,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Đơn đang mở: ${AppUtils.bookingCode(pinned.id)} · ${pinned.vehicleName} (${AppUtils.bookingStatusLabel(pinned.status, contractSigned: pinned.contractSigned)})',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection(AppConstants.colMessages)
                          .where('roomId', isEqualTo: widget.roomId)
                          .snapshots(),
                      builder: (context, snap) {
                        final messages = snap.data?.docs
                                .map(
                                  (d) => MessageModel.fromMap(d.data(), d.id),
                                )
                                .toList() ??
                            [];
                        messages
                            .sort((a, b) => a.createdAt.compareTo(b.createdAt));

                        if (messages.isEmpty) {
                          return const Center(
                            child: Text(
                              'Chưa có tin nhắn nào trong hội thoại này.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.all(14),
                          itemCount: messages.length,
                          itemBuilder: (_, i) {
                            final m = messages[i];
                            final isAdmin = m.senderRole == UserRole.admin ||
                                m.senderId == adminUid;
                            return Align(
                              alignment: isAdmin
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
                                  gradient: isAdmin
                                      ? AppColors.skyButtonGradient
                                      : null,
                                  color: isAdmin ? null : AppColors.surface,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(16),
                                    topRight: const Radius.circular(16),
                                    bottomLeft:
                                        Radius.circular(isAdmin ? 16 : 4),
                                    bottomRight:
                                        Radius.circular(isAdmin ? 4 : 16),
                                  ),
                                  border: isAdmin
                                      ? null
                                      : Border.all(color: AppColors.border),
                                  boxShadow:
                                      isAdmin ? null : AppColors.cardShadow,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (m.bookingLabel.isNotEmpty)
                                      Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 5),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isAdmin
                                              ? Colors.white
                                                  .withValues(alpha: 0.2)
                                              : AppColors.primaryLight,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          m.bookingLabel,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: isAdmin
                                                ? Colors.white
                                                : AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    Text(
                                      m.content,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: isAdmin
                                            ? Colors.white
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppUtils.formatTime(m.createdAt),
                                      style: AppTheme.tabularNumber.copyWith(
                                        fontSize: 10.5,
                                        color: isAdmin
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
                  Container(
                    color: AppColors.surface,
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
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              backgroundColor: AppColors.reminderBg,
                              side: const BorderSide(
                                color: AppColors.heroBorder,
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
                        color: AppColors.surface,
                        border: Border(
                          top: BorderSide(color: AppColors.border),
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
                                    color: AppColors.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                  ),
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
