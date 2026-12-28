import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../providers/auth_provider.dart';
import '../shared/support_notifications.dart';
import 'booking_checkout_screen.dart';
import 'favorites_screen.dart';
import 'vehicle_detail_screen.dart';
import 'vehicle_map_screen.dart';

enum VehicleSortOption { priceAsc, priceDesc, ratingDesc }

class ExploreVehiclesScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ExploreVehiclesScreen({super.key, this.onBack});

  @override
  State<ExploreVehiclesScreen> createState() => _ExploreVehiclesScreenState();
}

class _ExploreVehiclesScreenState extends State<ExploreVehiclesScreen> {
  final _searchCtrl = TextEditingController();
  late final TextEditingController _startDateCtrl;
  late final TextEditingController _endDateCtrl;

  late DateTime _startDate;
  late DateTime _endDate;
  String _startHour = '08:00';
  String _endHour = '08:00';
  String? _dateError;

  // Bộ lọc nâng cao
  String _brandFilter = 'Tất cả';
  int? _seatsFilter;
  String _fuelFilter = 'Tất cả';
  String _transmissionFilter = 'Tất cả';
  double _minPrice = 0;
  double _maxPrice = 3000000;
  VehicleSortOption _sortOption = VehicleSortOption.priceAsc;

  static const List<String> _hours = [
    '06:00',
    '07:00',
    '08:00',
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
    '19:00',
    '20:00',
    '21:00',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate =
        DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    _endDate = _startDate.add(const Duration(days: 2));
    _startDateCtrl =
        TextEditingController(text: AppUtils.formatDate(_startDate));
    _endDateCtrl = TextEditingController(text: AppUtils.formatDate(_endDate));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _startDateCtrl.dispose();
    _endDateCtrl.dispose();
    super.dispose();
  }

  DateTime _combine(DateTime date, String hourStr) {
    final parts = hourStr.split(':');
    final h = int.tryParse(parts[0]) ?? 8;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return DateTime(date.year, date.month, date.day, h, m);
  }

  DateTime get _pickupDateTime => _combine(_startDate, _startHour);
  DateTime get _returnDateTime => _combine(_endDate, _endHour);

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(today) ? today : initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 180)),
      helpText: isStart ? 'Chọn ngày nhận xe' : 'Chọn ngày trả xe',
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        _startDateCtrl.text = AppUtils.formatDate(picked);
        if (!_endDate.isAfter(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
          _endDateCtrl.text = AppUtils.formatDate(_endDate);
        }
      } else {
        _endDate = picked;
        _endDateCtrl.text = AppUtils.formatDate(picked);
      }
      _validateDateRange();
    });
  }

  void _onDateTextChanged(String val, {required bool isStart}) {
    final parsed = AppUtils.parseDateDdMmYyyy(val);
    if (parsed == null) {
      setState(() {
        _dateError = 'Nhập đúng định dạng DD/MM/YYYY (ví dụ: 02/12/2026)';
      });
      return;
    }
    setState(() {
      if (isStart) {
        _startDate = parsed;
      } else {
        _endDate = parsed;
      }
      _validateDateRange();
    });
  }

  void _validateDateRange() {
    if (!_returnDateTime.isAfter(_pickupDateTime)) {
      _dateError = 'Thời gian trả xe phải sau thời gian nhận xe.';
    } else {
      _dateError = null;
    }
  }

  bool get _hasActiveFilters =>
      _brandFilter != 'Tất cả' ||
      _seatsFilter != null ||
      _fuelFilter != 'Tất cả' ||
      _transmissionFilter != 'Tất cả' ||
      _minPrice > 0 ||
      _maxPrice < 3000000 ||
      _sortOption != VehicleSortOption.priceAsc;

  Future<void> _toggleFavorite(String uid, String vehicleId, bool isFav) async {
    final docRef = FirebaseFirestore.instance
        .collection(AppConstants.colFavorites)
        .doc('${uid}_$vehicleId');
    if (isFav) {
      await docRef.delete();
    } else {
      await docRef.set({
        'userId': uid,
        'vehicleId': vehicleId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: selected,
      checkmarkColor: AppColors.primary,
      selectedColor: AppColors.primaryLight,
      backgroundColor: AppColors.surfaceSoft,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        color: selected ? AppColors.primaryDark : AppColors.textPrimary,
      ),
      onSelected: (_) => onTap(),
    );
  }

  void _openAdvancedFilterSheet(List<String> brands) {
    String brand = _brandFilter;
    int? seats = _seatsFilter;
    String fuel = _fuelFilter;
    String transmission = _transmissionFilter;
    RangeValues priceRange = RangeValues(_minPrice, _maxPrice);
    VehicleSortOption sort = _sortOption;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                10,
                18,
                MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: AppColors.borderStrong,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    // Thanh tiêu đề: X đóng | Bộ lọc nâng cao | Đặt lại
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close_rounded),
                          tooltip: 'Đóng',
                        ),
                        const Expanded(
                          child: Text(
                            'Bộ lọc nâng cao',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              brand = 'Tất cả';
                              seats = null;
                              fuel = 'Tất cả';
                              transmission = 'Tất cả';
                              priceRange = const RangeValues(0, 3000000);
                              sort = VehicleSortOption.priceAsc;
                            });
                          },
                          child: const Text('Đặt lại'),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 14),
                    const Text(
                      'Mức giá thuê / ngày',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.heroBorder),
                        ),
                        child: Text(
                          '${AppUtils.formatVnd(priceRange.start.round())} - ${AppUtils.formatVnd(priceRange.end.round())} / ngày',
                          style: AppTheme.tabularNumber.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ),
                    SliderTheme(
                      data: SliderTheme.of(ctx).copyWith(
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor: AppColors.border,
                        thumbColor: AppColors.primary,
                        overlayColor:
                            AppColors.primaryLight.withValues(alpha: 0.5),
                      ),
                      child: RangeSlider(
                        values: priceRange,
                        min: 0,
                        max: 3000000,
                        divisions: 30,
                        onChanged: (v) => setModalState(() => priceRange = v),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Số chỗ ngồi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [null, ...AppConstants.seatOptions].map((s) {
                        return _filterChip(
                          label: s == null ? 'Tất cả' : '$s chỗ',
                          selected: seats == s,
                          onTap: () => setModalState(() => seats = s),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Truyền động & Nhiên liệu',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ...['Tất cả', ...AppConstants.transmissionTypes].map(
                          (t) => _filterChip(
                            label: t == 'Tất cả' ? 'Mọi hộp số' : t,
                            selected: transmission == t,
                            onTap: () => setModalState(() => transmission = t),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: ['Tất cả', ...AppConstants.fuelTypes].map(
                        (f) => _filterChip(
                          label: f == 'Tất cả' ? 'Mọi nhiên liệu' : f,
                          selected: fuel == f,
                          onTap: () => setModalState(() => fuel = f),
                        ),
                      ).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Hãng xe',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: brands
                          .map(
                            (b) => _filterChip(
                              label: b,
                              selected: brand == b,
                              onTap: () => setModalState(() => brand = b),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Sắp xếp',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _filterChip(
                          label: 'Giá tăng dần',
                          selected: sort == VehicleSortOption.priceAsc,
                          onTap: () => setModalState(
                            () => sort = VehicleSortOption.priceAsc,
                          ),
                        ),
                        _filterChip(
                          label: 'Giá giảm dần',
                          selected: sort == VehicleSortOption.priceDesc,
                          onTap: () => setModalState(
                            () => sort = VehicleSortOption.priceDesc,
                          ),
                        ),
                        _filterChip(
                          label: 'Đánh giá cao',
                          selected: sort == VehicleSortOption.ratingDesc,
                          onTap: () => setModalState(
                            () => sort = VehicleSortOption.ratingDesc,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _brandFilter = brand;
                          _seatsFilter = seats;
                          _fuelFilter = fuel;
                          _transmissionFilter = transmission;
                          _minPrice = priceRange.start;
                          _maxPrice = priceRange.end;
                          _sortOption = sort;
                        });
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text('Áp dụng bộ lọc'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().currentUser!.uid;
    final pickup = _pickupDateTime;
    final dropoff = _returnDateTime;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(AppConstants.colVehicles)
          .snapshots(),
      builder: (context, vehicleSnap) {
        final allVehicles = vehicleSnap.data?.docs
                .map((d) => VehicleModel.fromMap(d.data(), d.id))
                .where(
                  (v) =>
                      v.visibleForRent && v.status != VehicleStatus.maintenance,
                )
                .toList() ??
            [];

        final brands = <String>{
          'Tất cả',
          'Toyota',
          'Mitsubishi',
          'VinFast',
          'Kia',
          ...allVehicles.map((v) => v.brand).where((b) => b.isNotEmpty),
        }.toList();

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(AppConstants.colBookings)
              .where('status', whereIn: [
                BookingStatus.approved,
                BookingStatus.paid,
                BookingStatus.active,
              ])
              .snapshots(),
          builder: (context, bookingSnap) {
            final lockedBookings = bookingSnap.data?.docs
                    .map((d) => BookingModel.fromMap(d.data(), d.id))
                    .toList() ??
                [];

            final conflictedVehicleIds = <String>{};
            for (final b in lockedBookings) {
              if (AppUtils.isDateOverlap(
                pickup,
                dropoff,
                b.startDate,
                b.endDate,
              )) {
                conflictedVehicleIds.add(b.vehicleId);
              }
            }

            final query = _searchCtrl.text.trim().toLowerCase();
            var filtered = allVehicles.where((v) {
              final matchQuery = query.isEmpty ||
                  v.name.toLowerCase().contains(query) ||
                  v.brand.toLowerCase().contains(query) ||
                  v.licensePlate.toLowerCase().contains(query);
              final matchBrand =
                  _brandFilter == 'Tất cả' || v.brand == _brandFilter;
              final matchSeats = _seatsFilter == null || v.seats == _seatsFilter;
              final matchFuel =
                  _fuelFilter == 'Tất cả' || v.fuelType == _fuelFilter;
              final matchTrans = _transmissionFilter == 'Tất cả' ||
                  v.transmission == _transmissionFilter;
              final matchPrice =
                  v.pricePerDay >= _minPrice && v.pricePerDay <= _maxPrice;
              return matchQuery &&
                  matchBrand &&
                  matchSeats &&
                  matchFuel &&
                  matchTrans &&
                  matchPrice;
            }).toList();

            filtered.sort((a, b) {
              final ca = conflictedVehicleIds.contains(a.id) ? 1 : 0;
              final cb = conflictedVehicleIds.contains(b.id) ? 1 : 0;
              if (ca != cb) return ca.compareTo(cb);
              switch (_sortOption) {
                case VehicleSortOption.priceAsc:
                  return a.pricePerDay.compareTo(b.pricePerDay);
                case VehicleSortOption.priceDesc:
                  return b.pricePerDay.compareTo(a.pricePerDay);
                case VehicleSortOption.ratingDesc:
                  return b.ratingAvg.compareTo(a.ratingAvg);
              }
            });

            final availableCount = filtered
                .where((v) => !conflictedVehicleIds.contains(v.id))
                .length;

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection(AppConstants.colFavorites)
                  .where('userId', isEqualTo: uid)
                  .snapshots(),
              builder: (context, favSnap) {
                final favIds = favSnap.data?.docs
                        .map((d) => d.data()['vehicleId'] as String)
                        .toSet() ??
                    {};

                return SafeArea(
                  child: Column(
                    children: [
                      // Header + Thanh tìm kiếm + Nút pill Bộ lọc + Thẻ Nhận xe -> Trả xe
                      Container(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          border: Border(
                            bottom: BorderSide(color: AppColors.border),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (widget.onBack != null)
                                  IconButton(
                                    onPressed: widget.onBack,
                                    icon: const Icon(Icons.arrow_back_rounded),
                                    tooltip: 'Về Trang chủ',
                                  ),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Tìm xe tự lái phù hợp',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'Nhập ngày DD/MM/YYYY hoặc lọc nhanh',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                NotificationBellButton(uid: uid),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _searchCtrl,
                                    onChanged: (_) => setState(() {}),
                                    decoration: InputDecoration(
                                      hintText: 'Tìm tên xe, hãng xe...',
                                      prefixIcon: const Icon(
                                        Icons.search_rounded,
                                        size: 20,
                                        color: AppColors.primary,
                                      ),
                                      suffixIcon: _searchCtrl.text.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(
                                                Icons.clear,
                                                size: 18,
                                              ),
                                              onPressed: () {
                                                _searchCtrl.clear();
                                                setState(() {});
                                              },
                                            )
                                          : null,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 11,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Material(
                                  color: _hasActiveFilters
                                      ? AppColors.primary
                                      : AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(22),
                                  child: InkWell(
                                    onTap: () =>
                                        _openAdvancedFilterSheet(brands),
                                    borderRadius: BorderRadius.circular(22),
                                    child: Container(
                                      constraints:
                                          const BoxConstraints(minHeight: 46),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.tune_rounded,
                                            size: 18,
                                            color: _hasActiveFilters
                                                ? Colors.white
                                                : AppColors.primary,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            _hasActiveFilters
                                                ? 'Đang lọc'
                                                : 'Bộ lọc',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: _hasActiveFilters
                                                  ? Colors.white
                                                  : AppColors.primaryDark,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Thẻ trắng thống nhất cho khung giờ Nhận xe -> Trả xe
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSoft,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _DateTimeSelectorInline(
                                          label: 'Nhận xe',
                                          hour: _startHour,
                                          hours: _hours,
                                          dateCtrl: _startDateCtrl,
                                          onHourChanged: (h) {
                                            setState(() {
                                              _startHour = h;
                                              _validateDateRange();
                                            });
                                          },
                                          onDateChanged: (v) =>
                                              _onDateTextChanged(
                                            v,
                                            isStart: true,
                                          ),
                                          onPickDate: () =>
                                              _pickDate(isStart: true),
                                        ),
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        child: Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 16,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      Expanded(
                                        child: _DateTimeSelectorInline(
                                          label: 'Trả xe',
                                          hour: _endHour,
                                          hours: _hours,
                                          dateCtrl: _endDateCtrl,
                                          onHourChanged: (h) {
                                            setState(() {
                                              _endHour = h;
                                              _validateDateRange();
                                            });
                                          },
                                          onDateChanged: (v) =>
                                              _onDateTextChanged(
                                            v,
                                            isStart: false,
                                          ),
                                          onPickDate: () =>
                                              _pickDate(isStart: false),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _dateError ??
                                        'Lịch lọc: ${AppUtils.formatDateTime(pickup)} - ${AppUtils.formatDateTime(dropoff)}',
                                    style: AppTheme.tabularNumber.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: _dateError != null
                                          ? AppColors.error
                                          : AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Danh sách cuộn
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Xe trống theo lịch ($availableCount)',
                                    style: AppTheme.tabularNumber.copyWith(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const VehicleMapScreen(),
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.map_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Bản đồ'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const FavoritesScreen(),
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                  child: Text(
                                    'Yêu thích (${favIds.length})',
                                    style: AppTheme.tabularNumber.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (!vehicleSnap.hasData)
                              const Padding(
                                padding: EdgeInsets.all(32),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (filtered.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const Column(
                                  children: [
                                    Icon(
                                      Icons.directions_car_outlined,
                                      size: 42,
                                      color: AppColors.textMuted,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Không có xe phù hợp với tiêu chí lọc.',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              ...filtered.map((v) {
                                final isFav = favIds.contains(v.id);
                                final isConflict =
                                    conflictedVehicleIds.contains(v.id);
                                return _ExploreVehicleCard(
                                  vehicle: v,
                                  isFavorite: isFav,
                                  isConflicted: isConflict,
                                  onToggleFavorite: () =>
                                      _toggleFavorite(uid, v.id, isFav),
                                  onOpenDetail: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => VehicleDetailScreen(
                                        vehicle: v,
                                        initialStart: pickup,
                                        initialEnd: dropoff,
                                      ),
                                    ),
                                  ),
                                  onQuickBook: () {
                                    if (_dateError != null) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(content: Text(_dateError!)),
                                      );
                                      return;
                                    }
                                    if (isConflict) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => VehicleDetailScreen(
                                            vehicle: v,
                                            initialStart: pickup,
                                            initialEnd: dropoff,
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BookingCheckoutScreen(
                                          vehicle: v,
                                          initialStart: pickup,
                                          initialEnd: dropoff,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }),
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

class _DateTimeSelectorInline extends StatelessWidget {
  final String label;
  final String hour;
  final List<String> hours;
  final TextEditingController dateCtrl;
  final ValueChanged<String> onHourChanged;
  final ValueChanged<String> onDateChanged;
  final VoidCallback onPickDate;

  const _DateTimeSelectorInline({
    required this.label,
    required this.hour,
    required this.hours,
    required this.dateCtrl,
    required this.onHourChanged,
    required this.onDateChanged,
    required this.onPickDate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: hour,
                  isDense: true,
                  style: AppTheme.tabularNumber.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  items: hours
                      .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) onHourChanged(v);
                  },
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: TextField(
                controller: dateCtrl,
                onChanged: onDateChanged,
                keyboardType: TextInputType.datetime,
                style: AppTheme.tabularNumber.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surface,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 7,
                  ),
                  hintText: 'DD/MM/YYYY',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 26,
                    minHeight: 26,
                  ),
                  suffixIcon: InkWell(
                    onTap: onPickDate,
                    child: const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ExploreVehicleCard extends StatelessWidget {
  final VehicleModel vehicle;
  final bool isFavorite;
  final bool isConflicted;
  final VoidCallback onToggleFavorite;
  final VoidCallback onOpenDetail;
  final VoidCallback onQuickBook;

  const _ExploreVehicleCard({
    required this.vehicle,
    required this.isFavorite,
    required this.isConflicted,
    required this.onToggleFavorite,
    required this.onOpenDetail,
    required this.onQuickBook,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpenDetail,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  if (vehicle.imageUrls.isNotEmpty)
                    Image.network(
                      vehicle.imageUrls.first,
                      height: 178,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        height: 178,
                        color: AppColors.surfaceSoft,
                        child: const Center(
                          child: Icon(
                            Icons.directions_car,
                            size: 48,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 178,
                      color: AppColors.surfaceSoft,
                      child: const Center(
                        child: Icon(
                          Icons.directions_car,
                          size: 48,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isConflicted
                            ? AppColors.errorBg
                            : AppColors.successBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isConflicted
                              ? AppColors.errorBorder
                              : AppColors.successBorder,
                        ),
                      ),
                      child: Text(
                        isConflicted
                            ? 'Trùng lịch đang chọn'
                            : 'Trống theo lịch chọn',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isConflicted
                              ? AppColors.error
                              : AppColors.success,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      elevation: 2,
                      shadowColor: const Color(0x260F172A),
                      child: InkWell(
                        onTap: onToggleFavorite,
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFavorite
                                ? AppColors.error
                                : AppColors.textSecondary,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            vehicle.name,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 17,
                          color: AppColors.starAmber,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${vehicle.ratingAvg.toStringAsFixed(1)} • ${vehicle.tripCount} chuyến',
                          style: AppTheme.tabularNumber.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${vehicle.seats} chỗ · ${vehicle.transmission} · ${vehicle.fuelType}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        vehicle.licensePlate,
                        style: AppTheme.tabularNumber.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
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
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' / ngày',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: onOpenDetail,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          child: const Text('Chi tiết'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: onQuickBook,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isConflicted
                                ? AppColors.textMuted
                                : AppColors.primary,
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          child: Text(isConflicted ? 'Xem lịch' : 'Đặt xe'),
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
    );
  }
}
