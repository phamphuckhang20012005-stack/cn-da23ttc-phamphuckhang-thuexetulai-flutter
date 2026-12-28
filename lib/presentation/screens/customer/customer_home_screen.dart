import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/home_banner_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../providers/auth_provider.dart';
import '../shared/support_notifications.dart';
import 'contract_payment_screens.dart';
import 'favorites_screen.dart';
import 'handover_emergency_screens.dart';
import 'kyc_upload_screen.dart';
import 'vehicle_detail_screen.dart';
import 'vehicle_map_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  final VoidCallback onOpenExplore;
  final VoidCallback onOpenBookings;

  const CustomerHomeScreen({
    super.key,
    required this.onOpenExplore,
    required this.onOpenBookings,
  });

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  String _quickFilter = 'Tất cả';

  static const List<String> _quickFilters = [
    'Tất cả',
    '4 chỗ',
    '5 chỗ',
    '7 chỗ',
    'Xe điện',
  ];

  BookingModel? _pickAttentionBooking(List<BookingModel> bookings) {
    final sorted = [...bookings]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    for (final status in [
      BookingStatus.approved,
      BookingStatus.paid,
      BookingStatus.active,
      BookingStatus.pending,
    ]) {
      final found = sorted.where((b) => b.status == status).toList();
      if (found.isNotEmpty) return found.first;
    }
    return null;
  }

  void _openEmergencyFlow(BuildContext context, List<BookingModel> bookings) {
    final activeOrPaid = bookings
        .where(
          (b) =>
              b.status == BookingStatus.active ||
              b.status == BookingStatus.paid,
        )
        .toList();
    if (activeOrPaid.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EmergencyReportScreen(booking: activeOrPaid.first),
        ),
      );
      return;
    }
    if (bookings.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EmergencyReportScreen(booking: bookings.first),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EmergencyReportScreen()),
    );
  }

  bool _matchesQuickFilter(VehicleModel v) {
    switch (_quickFilter) {
      case '4 chỗ':
        return v.seats == 4;
      case '5 chỗ':
        return v.seats == 5;
      case '7 chỗ':
        return v.seats == 7;
      case 'Xe điện':
        return v.fuelType.toLowerCase().contains('điện');
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(AppConstants.colVehicles)
          .snapshots(),
      builder: (context, vehicleSnap) {
        final allVehicles = vehicleSnap.data?.docs
                .map((d) => VehicleModel.fromMap(d.data(), d.id))
                .toList() ??
            [];
        final visibleVehicles = allVehicles
            .where(
              (v) =>
                  v.visibleForRent && v.status != VehicleStatus.maintenance,
            )
            .toList();
        final availableCount = visibleVehicles
            .where((v) => v.status == VehicleStatus.available)
            .length;
        final featuredVehicles =
            visibleVehicles.where(_matchesQuickFilter).toList();

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(AppConstants.colBookings)
              .where('customerId', isEqualTo: user.uid)
              .snapshots(),
          builder: (context, bookingSnap) {
            final bookings = bookingSnap.data?.docs
                    .map((d) => BookingModel.fromMap(d.data(), d.id))
                    .toList() ??
                [];
            final openBookingsCount = bookings
                .where(
                  (b) =>
                      b.status == BookingStatus.pending ||
                      b.status == BookingStatus.approved ||
                      b.status == BookingStatus.paid ||
                      b.status == BookingStatus.active,
                )
                .length;
            final attention = _pickAttentionBooking(bookings);

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(AppConstants.colFavorites)
                  .where('userId', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, favSnap) {
                final favCount = favSnap.data?.docs.length ?? 0;

                return SafeArea(
                  child: Column(
                    children: [
                      _HomeTopBar(
                        fullName: user.fullName,
                        avatarUrl: user.avatarUrl,
                        kycStatus: user.kycStatus,
                        uid: user.uid,
                      ),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                          children: [
                            // Hero Card nền Sky Blue sáng dịu
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.heroStart,
                                    AppColors.heroEnd,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.heroBorder),
                                boxShadow: AppColors.cardShadow,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.heroBorder,
                                      ),
                                    ),
                                    child: Text(
                                      '${AppUtils.kycLabel(user.kycStatus)} · TP. Vĩnh Long',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: user.isKycApproved
                                            ? AppColors.primary
                                            : AppUtils.kycColor(user.kycStatus),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Thuê xe tự lái nhanh tại TP. Vĩnh Long',
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                      height: 1.25,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    'Kiểm tra trùng lịch tự động, ký hợp đồng điện tử và đặt cọc qua VietQR.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: widget.onOpenExplore,
                                          icon: const Icon(
                                            Icons.search_rounded,
                                            size: 18,
                                          ),
                                          label: const Text('Tìm xe ngay'),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      OutlinedButton(
                                        onPressed: widget.onOpenBookings,
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(
                                            color: AppColors.heroBorder,
                                          ),
                                        ),
                                        child: const Text('Chuyến thuê'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),
                            const _HomeBannerCarousel(),

                            if (attention != null) ...[
                              const SizedBox(height: 12),
                              _AttentionBookingCard(
                                booking: attention,
                                onTapBookings: widget.onOpenBookings,
                              ),
                            ],

                            const SizedBox(height: 18),
                            const Text(
                              'Chuyển nhanh chức năng',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 2.3,
                              children: [
                                _QuickTile(
                                  icon: Icons.search_rounded,
                                  iconColor: AppColors.primary,
                                  iconBg: AppColors.primaryLight,
                                  title: 'Tìm xe tự lái',
                                  subtitle: '$availableCount xe sẵn có',
                                  onTap: widget.onOpenExplore,
                                ),
                                _QuickTile(
                                  icon: Icons.receipt_long_rounded,
                                  iconColor: AppColors.primary,
                                  iconBg: AppColors.primaryLight,
                                  title: 'Chuyến thuê',
                                  subtitle: '$openBookingsCount đơn đang mở',
                                  onTap: widget.onOpenBookings,
                                ),
                                _QuickTile(
                                  icon: Icons.favorite_border_rounded,
                                  iconColor: AppColors.error,
                                  iconBg: AppColors.errorBg,
                                  title: 'Xe yêu thích',
                                  subtitle: '$favCount xe đã lưu',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const FavoritesScreen(),
                                    ),
                                  ),
                                ),
                                _QuickTile(
                                  icon: Icons.verified_user_outlined,
                                  iconColor: AppUtils.kycColor(user.kycStatus),
                                  iconBg: AppUtils.kycBgColor(user.kycStatus),
                                  title: 'Xác thực KYC',
                                  subtitle: user.isKycApproved
                                      ? 'Đã duyệt'
                                      : user.kycStatus == KycStatus.pending
                                          ? 'Chờ duyệt'
                                          : user.kycStatus == KycStatus.rejected
                                              ? 'Bị từ chối'
                                              : 'Chưa xác thực',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const KycUploadScreen(),
                                    ),
                                  ),
                                ),
                                _QuickTile(
                                  icon: Icons.chat_bubble_outline_rounded,
                                  iconColor: AppColors.primary,
                                  iconBg: AppColors.primaryLight,
                                  title: 'Chat hỗ trợ',
                                  subtitle: 'Nhắn với Admin',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          SupportChatScreen(roomId: user.uid),
                                    ),
                                  ),
                                ),
                                _QuickTile(
                                  icon: Icons.gpp_maybe_outlined,
                                  iconColor: AppColors.warning,
                                  iconBg: AppColors.warningBg,
                                  title: 'Báo sự cố',
                                  subtitle: 'Cứu hộ 24/7',
                                  onTap: () =>
                                      _openEmergencyFlow(context, bookings),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Xe nổi bật dành cho bạn',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                TextButton(
                                  onPressed: widget.onOpenExplore,
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('Xem thêm'),
                                      SizedBox(width: 2),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _quickFilters.map((label) {
                                  final selected = _quickFilter == label;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(label),
                                      selected: selected,
                                      showCheckmark: false,
                                      selectedColor: AppColors.primary,
                                      backgroundColor: AppColors.surface,
                                      side: BorderSide(
                                        color: selected
                                            ? AppColors.primary
                                            : AppColors.border,
                                      ),
                                      labelStyle: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                      ),
                                      onSelected: (_) => setState(
                                        () => _quickFilter = label,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (!vehicleSnap.hasData)
                              const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (featuredVehicles.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const Text(
                                  'Chưa có xe phù hợp với bộ lọc nhanh này.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              )
                            else
                              ...featuredVehicles.take(6).map(
                                    (v) => _FeaturedVehicleCard(
                                      vehicle: v,
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              VehicleDetailScreen(vehicle: v),
                                        ),
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _HomeBannerCarousel extends StatefulWidget {
  const _HomeBannerCarousel();

  @override
  State<_HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<_HomeBannerCarousel> {
  final PageController _pageCtrl = PageController();
  int _currentIndex = 0;
  int _bannerCount = 3;
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    _autoTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_pageCtrl.hasClients || _bannerCount <= 1) return;
      final next = (_currentIndex + 1) % _bannerCount;
      _pageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(AppConstants.colHomeBanners)
          .snapshots(),
      builder: (context, snap) {
        final List<HomeBannerModel> items;
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          items = HomeBannerModel.defaultBanners;
        } else {
          items = snap.data!.docs
              .map((d) => HomeBannerModel.fromMap(d.data(), d.id))
              .where((b) => b.isActive)
              .toList()
            ..sort((a, b) => a.order.compareTo(b.order));
        }

        if (items.isEmpty) return const SizedBox.shrink();

        _bannerCount = items.length;
        final safeIndex = _currentIndex >= items.length ? 0 : _currentIndex;

        return Column(
          children: [
            SizedBox(
              height: 148,
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: items.length,
                onPageChanged: (i) => setState(() => _currentIndex = i),
                itemBuilder: (_, i) {
                  final b = items[i];
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFF0F9FF),
                          Color(0xFFE0F2FE),
                          Color(0xFFBAE6FD),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.heroBorder),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                b.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  height: 1.2,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              if (b.badge.isNotEmpty) ...[
                                const SizedBox(height: 7),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.heroBorder,
                                    ),
                                  ),
                                  child: Text(
                                    b.badge,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 7),
                              Text(
                                b.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: b.imageUrl.isNotEmpty
                                ? Image.network(
                                    b.imageUrl,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: Colors.white70,
                                      child: const Icon(
                                        Icons.directions_car_rounded,
                                        color: AppColors.primary,
                                        size: 36,
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: Colors.white70,
                                    child: const Icon(
                                      Icons.directions_car_rounded,
                                      color: AppColors.primary,
                                      size: 36,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (items.length > 1) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(items.length, (i) {
                  final active = i == safeIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.borderStrong,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  );
                }),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  final String fullName;
  final String avatarUrl;
  final String kycStatus;
  final String uid;

  const _HomeTopBar({
    required this.fullName,
    required this.avatarUrl,
    required this.kycStatus,
    required this.uid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: AppColors.primaryLight,
            backgroundImage:
                avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
            child: avatarUrl.isEmpty
                ? const Icon(
                    Icons.person_rounded,
                    color: AppColors.primary,
                    size: 22,
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin chào, $fullName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13.5,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        'TP. Vĩnh Long · ${AppUtils.kycLabel(kycStatus)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Material(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VehicleMapScreen()),
              ),
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.map_outlined,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Bản đồ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          NotificationBellButton(uid: uid),
        ],
      ),
    );
  }
}

class _AttentionBookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTapBookings;

  const _AttentionBookingCard({
    required this.booking,
    required this.onTapBookings,
  });

  @override
  Widget build(BuildContext context) {
    String buttonLabel = 'Xem đơn';
    VoidCallback onAction = onTapBookings;

    if (booking.status == BookingStatus.approved && !booking.contractSigned) {
      buttonLabel = 'Ký hợp đồng';
      onAction = () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ContractScreen(booking: booking)),
          );
    } else if (booking.status == BookingStatus.approved &&
        booking.contractSigned &&
        booking.depositSubmitted) {
      buttonLabel = 'Chờ xác nhận';
      onAction = () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PaymentScreen(booking: booking)),
          );
    } else if (booking.status == BookingStatus.approved &&
        booking.contractSigned) {
      buttonLabel = 'Thanh toán cọc';
      onAction = () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PaymentScreen(booking: booking)),
          );
    } else if (booking.status == BookingStatus.paid) {
      buttonLabel = 'Nhận xe';
      onAction = () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HandoverScreen(booking: booking, type: 'pickup'),
            ),
          );
    } else if (booking.status == BookingStatus.active) {
      buttonLabel = 'Trả xe';
      onAction = () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HandoverScreen(booking: booking, type: 'return'),
            ),
          );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.reminderBorder, width: 1.2),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: AppColors.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cần chú ý · ${AppUtils.bookingCode(booking.id)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  booking.vehicleName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${AppUtils.formatDate(booking.startDate)} → ${AppUtils.formatDate(booking.endDate)} · ${AppUtils.bookingStatusLabel(booking.status, contractSigned: booking.contractSigned, depositSubmitted: booking.depositSubmitted)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.tabularNumber.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onAction,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            ),
            child: Text(buttonLabel, style: const TextStyle(fontSize: 12.5)),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedVehicleCard extends StatelessWidget {
  final VehicleModel vehicle;
  final VoidCallback onTap;

  const _FeaturedVehicleCard({required this.vehicle, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: vehicle.imageUrls.isNotEmpty
                      ? Image.network(
                          vehicle.imageUrls.first,
                          width: 108,
                          height: 78,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 108,
                            height: 78,
                            color: AppColors.surfaceSoft,
                            child: const Icon(
                              Icons.directions_car,
                              color: AppColors.textMuted,
                            ),
                          ),
                        )
                      : Container(
                          width: 108,
                          height: 78,
                          color: AppColors.surfaceSoft,
                          child: const Icon(
                            Icons.directions_car,
                            color: AppColors.textMuted,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              vehicle.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: AppColors.starAmber,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${vehicle.ratingAvg.toStringAsFixed(1)} (${vehicle.tripCount})',
                            style: AppTheme.tabularNumber.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${vehicle.transmission} · ${vehicle.fuelType} · ${vehicle.seats} chỗ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: AppUtils.formatVnd(
                                      vehicle.pricePerDay,
                                    ),
                                    style: AppTheme.tabularNumber.copyWith(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: ' / ngày',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.skyButtonGradient,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Đặt xe',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
