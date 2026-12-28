import 'package:cloud_firestore/cloud_firestore.dart';

class HomeBannerModel {
  final String id;
  final String title;
  final String badge;
  final String subtitle;
  final String imageUrl;
  final int order;
  final bool isActive;
  final DateTime updatedAt;

  HomeBannerModel({
    required this.id,
    required this.title,
    required this.badge,
    required this.subtitle,
    this.imageUrl = '',
    this.order = 0,
    this.isActive = true,
    required this.updatedAt,
  });

  static List<HomeBannerModel> get defaultBanners {
    final now = DateTime.now();
    return [
      HomeBannerModel(
        id: 'default_1',
        title: 'Thuê xe tự lái TP. Vĩnh Long',
        badge: 'Giao nhận linh hoạt',
        subtitle:
            'Kiểm tra trùng lịch tự động, ký hợp đồng điện tử & cọc VietQR nhanh chóng.',
        imageUrl:
            'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=700&q=80',
        order: 0,
        isActive: true,
        updatedAt: now,
      ),
      HomeBannerModel(
        id: 'default_2',
        title: 'Biên bản 5 ảnh minh bạch',
        badge: 'An tâm trọn chuyến',
        subtitle:
            'Ghi nhận rõ số ODO, mức nhiên liệu & 5 góc ảnh xe trước và sau khi nhận trả.',
        imageUrl:
            'https://images.unsplash.com/photo-1519641471654-76ce0107ad1b?auto=format&fit=crop&w=700&q=80',
        order: 1,
        isActive: true,
        updatedAt: now,
      ),
      HomeBannerModel(
        id: 'default_3',
        title: 'Hỗ trợ cứu hộ & GPS 24/7',
        badge: 'Hotline 0334695903',
        subtitle:
            'Báo sự cố kèm tọa độ GPS & nhắn tin trực tiếp với đội ngũ quản trị DriveVN.',
        imageUrl:
            'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=700&q=80',
        order: 2,
        isActive: true,
        updatedAt: now,
      ),
    ];
  }

  factory HomeBannerModel.fromMap(Map<String, dynamic> map, String id) {
    return HomeBannerModel(
      id: id,
      title: map['title'] ?? '',
      badge: map['badge'] ?? '',
      subtitle: map['subtitle'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      order: (map['order'] ?? 0) as int,
      isActive: map['isActive'] ?? true,
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'badge': badge,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'order': order,
      'isActive': isActive,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
