class AppConstants {
  // Cloudinary
  static const String cloudinaryCloudName = 'p75jxdum';
  static const String cloudinaryUploadPreset = 'dacn_thuexe';

  // Thông tin liên hệ hỗ trợ (Dùng cho nút Gọi & Zalo)
  static const String supportPhone = '0334695903';
  static const String supportZaloUrl = 'https://zalo.me/0334695903';
  static const String companyName = 'CÔNG TY DỊCH VỤ CHO THUÊ XE TỰ LÁI DRIVEVN';
  static const String companyAddress = 'Số 73 Nguyễn Huệ, Phường 2, TP. Vĩnh Long, Tỉnh Vĩnh Long';

  // Thông tin VietQR MBBank (Mục 3.7 UI_SPEC)
  static const String vietQrBankId = 'MB';
  static const String vietQrBankName = 'MBBank';
  static const String vietQrAccountNumber = '037299889999';
  static const String vietQrAccountName = 'PHAM PHUC KHANG';

  // Tọa độ mặc định TP. Vĩnh Long
  static const double defaultLat = 10.2537;
  static const double defaultLng = 105.9722;

  // Tên 9 collections Firestore
  static const String colUsers = 'users';
  static const String colVehicles = 'vehicles';
  static const String colBookings = 'bookings';
  static const String colHandovers = 'handover_records';
  static const String colEmergencies = 'emergency_reports';
  static const String colFavorites = 'favorites';
  static const String colReviews = 'reviews';
  static const String colMessages = 'messages';
  static const String colNotifications = 'notifications';
  static const String colHomeBanners = 'home_banners';

  // Danh sách gợi ý GPLX, nhiên liệu, hộp số, sự cố, nhiên liệu bàn giao
  static const List<String> gplxClasses = ['B1', 'B2', 'C', 'D', 'E', 'FB2', 'FC'];
  static const List<String> fuelTypes = ['Xăng', 'Dầu', 'Điện', 'Hybrid'];
  static const List<String> transmissionTypes = ['Số tự động', 'Số sàn'];
  static const List<int> seatOptions = [4, 5, 7];
  static const List<String> quickFuelPresets = [
    '100% (Đầy)',
    '75% (3/4)',
    '50% (1/2)',
    '25% (1/4)',
  ];
  static const List<String> handoverPhotoLabels = [
    '1. Góc trước xe',
    '2. Góc sau xe',
    '3. Thân bên trái',
    '4. Thân bên phải',
    '5. Đồng hồ ODO & Đăng kiểm',
  ];
  static const List<String> emergencyIssueTypes = [
    'Thủng lốp',
    'Hết bình / Ắc quy',
    'Va quẹt giao thông',
    'Lỗi động cơ',
    'Khác',
  ];
  static const List<String> pickupMethods = [
    'Tại bãi xe TP. Vĩnh Long',
    'Giao xe tận nơi',
  ];
  static const List<String> paymentMethods = [
    'VietQR MBBank',
  ];
  static const List<String> vehicleAmenityPresets = [
    'Bản đồ GPS',
    'Camera 360',
    'Thu phí tự động ETC',
    'Kết nối Bluetooth',
    'Sạc nhanh',
    'Camera hành trình',
    'Cảm biến lùi',
    'Apple CarPlay / Android Auto',
    'Cửa sổ trời',
    'Lốp dự phòng',
  ];
  static const List<String> vehicleRulePresets = [
    'Không hút thuốc',
    'Không thú cưng',
    'Không ăn uống trên xe',
    'Giữ vệ sinh xe',
    'Không chở hàng quá tải',
    'Không tự ý sửa chữa',
  ];
}

class UserRole {
  static const String customer = 'customer';
  static const String admin = 'admin';
}

class KycStatus {
  static const String unverified = 'unverified';
  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
}

class VehicleStatus {
  static const String available = 'available';
  static const String rented = 'rented';
  static const String maintenance = 'maintenance';
}

class BookingStatus {
  static const String pending = 'pending';     // Chờ admin duyệt
  static const String approved = 'approved';   // Đã duyệt, chờ ký HĐ & cọc
  static const String rejected = 'rejected';   // Bị từ chối
  static const String paid = 'paid';           // Đã thanh toán/cọc, chờ nhận xe
  static const String active = 'active';       // Đã nhận xe, đang thuê
  static const String completed = 'completed'; // Đã trả xe, hoàn thành
  static const String cancelled = 'cancelled'; // Khách hủy
}
