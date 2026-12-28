import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String roomId; // Dùng customerId làm roomId chat với Admin
  final String senderId;
  final String senderName;
  final String senderRole; // 'customer' | 'admin'
  final String content;
  final String bookingId;
  final String bookingLabel;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.roomId,
    required this.senderId,
    this.senderName = '',
    required this.senderRole,
    required this.content,
    this.bookingId = '',
    this.bookingLabel = '',
    required this.createdAt,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map, String docId) {
    return MessageModel(
      id: docId,
      roomId: map['roomId'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      senderRole: map['senderRole'] ?? 'customer',
      content: map['content'] ?? '',
      bookingId: map['bookingId'] ?? '',
      bookingLabel: map['bookingLabel'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomId': roomId,
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole,
      'content': content,
      'bookingId': bookingId,
      'bookingLabel': bookingLabel,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
