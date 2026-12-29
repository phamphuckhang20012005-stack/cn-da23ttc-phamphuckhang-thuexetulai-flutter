class HangSoUngDung {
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
  static const String bangNguoiDung = 'nguoi_dung';
  static const String bangPhuongTien = 'phuong_tien';
  static const String bangDonDatXe = 'don_dat_xe';
  static const String bangBienBanBanGiao = 'bien_ban_ban_giao';
  static const String bangBaoCaoSuCo = 'bao_cao_su_co';
  static const String bangXeYeuThich = 'xe_yeu_thich';
  static const String bangDanhGia = 'danh_gia';
  static const String bangTinNhan = 'tin_nhan';
  static const String bangThongBao = 'thong_bao';
  static const String bangBannerTrangChu = 'banner_trang_chu';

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

class VaiTroNguoiDung {
  static const String khachHang = 'khach_hang';
  static const String quanTri = 'quan_tri';
}

class TrangThaiKyc {
  static const String chuaXacThuc = 'chua_xac_thuc';
  static const String choDuyet = 'cho_duyet';
  static const String daDuyet = 'da_duyet';
  static const String tuChoi = 'tu_choi';
}

class TrangThaiXe {
  static const String sanSang = 'san_sang';
  static const String dangChoThue = 'dang_cho_thue';
  static const String tamNgung = 'tam_ngung';
}

class TrangThaiDon {
  static const String choDuyet = 'cho_duyet';     // Chờ admin duyệt
  static const String daDuyet = 'da_duyet';   // Đã duyệt, chờ ký HĐ & cọc
  static const String tuChoi = 'tu_choi';   // Bị từ chối
  static const String daCoc = 'da_coc';           // Đã thanh toán/cọc, chờ nhận xe
  static const String dangThue = 'dang_thue';       // Đã nhận xe, đang thuê
  static const String hoanThanh = 'hoan_thanh'; // Đã trả xe, hoàn thành
  static const String daHuy = 'da_huy'; // Khách hủy
}

class LoaiBienBan {
  static const String nhanXe = 'nhan_xe';
  static const String traXe = 'tra_xe';
}

class TrangThaiSuCo {
  static const String choXuLy = 'cho_xu_ly';
  static const String daXuLy = 'da_xu_ly';
}

class LoaiThongBao {
  static const String heThong = 'he_thong';
  static const String donThue = 'don_thue';
  static const String thanhToan = 'thanh_toan';
  static const String xacThucKyc = 'xac_thuc_kyc';
  static const String banGiao = 'ban_giao';
  static const String suCo = 'su_co';
  static const String tinNhan = 'tin_nhan';
}
