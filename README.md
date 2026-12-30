# Xây dựng ứng dụng cho thuê xe tự lái (DriveVN)

Đồ án chuyên ngành Công nghệ Thông tin — **Trường Kỹ thuật và Công nghệ, Đại học Trà Vinh (2026)**.

## Thông tin đồ án

| Hạng mục | Nội dung |
| --- | --- |
| **Tên đề tài** | Xây dựng ứng dụng cho thuê xe tự lái (**DriveVN**) |
| **Sinh viên thực hiện** | **Phạm Phúc Khang** |
| **MSSV** | `110123253` |
| **Lớp** | `DA23TTC` |
| **Giảng viên hướng dẫn** | **ThS. Trịnh Quốc Việt** |
| **Khoa / Trường** | Khoa Công nghệ Thông tin – Trường Kỹ thuật và Công nghệ – Đại học Trà Vinh |

## Thông tin liên hệ

- **Email:** phamphuckhang20012005@gmail.com
- **GitHub:** [https://github.com/phamphuckhang20012005-stack](https://github.com/phamphuckhang20012005-stack)
- **Số điện thoại:** *(Ẩn trên kho lưu trữ công khai để bảo mật thông tin cá nhân — vui lòng liên hệ qua Email hoặc thông qua Giảng viên hướng dẫn.)*

---

## Tổng quan hệ thống

**DriveVN** là ứng dụng di động đa nền tảng hỗ trợ trọn vẹn quy trình cho thuê xe tự lái tại TP. Vĩnh Long, đồng bộ thời gian thực giữa phân hệ **Khách hàng** và **Quản trị viên (Admin)**:

- **26 màn hình chức năng hoàn chỉnh:**
  - **Khối xác thực (2 màn hình):** Đăng nhập (có 3 tài khoản Demo chọn nhanh), Đăng ký tài khoản.
  - **Phân hệ Khách hàng (13 màn hình):** Trang chủ (banner động từ Admin), Tìm kiếm & lọc nâng cao, Bản đồ xe OpenStreetMap, Chi tiết xe (xem giấy tờ pháp lý sau khi đã cọc/đang thuê), Yêu thích, Xác thực eKYC (tách số GPLX/hạng bằng + ô tích cam kết giấy tờ chính chủ), Đặt xe (chặn trùng lịch theo khoảng nửa mở), Hợp đồng điện tử, Thanh toán cọc VietQR MBBank (có bước Admin đối soát xác nhận), Quản lý chuyến thuê, Biên bản bàn giao 5 ảnh 2 chiều, Báo cáo sự cố khẩn cấp kèm GPS, Chat hỗ trợ & Thông báo.
  - **Phân hệ Quản trị viên (11 màn hình):** Trang chủ vận hành, Quản lý đội xe (biểu mẫu 3 bước, khóa sửa/tạm ngưng/xóa khi xe đang cho thuê), Quản lý banner trang chủ (3 banner), Duyệt hồ sơ eKYC, Duyệt đơn & đối soát cọc VietQR, Đối chiếu biên bản 5 ảnh, Theo dõi GPS trực tiếp (chỉ bật khi xe đang được thuê), Xử lý sự cố, Chat 2 chiều & gửi thông báo tự động, Thống kê doanh thu đa kỳ (Hôm nay, 7 ngày, 1 tháng, 3 tháng, 6 tháng, 1 năm).
- **Dữ liệu thời gian thực trên Cloud Firestore:** `nguoi_dung`, `phuong_tien`, `don_dat_xe`, `bien_ban_ban_giao`, `bao_cao_su_co`, `xe_yeu_thich`, `danh_gia`, `tin_nhan`, `thong_bao`, `banner_trang_chu`.
- **Dữ liệu mẫu đội xe:** 30 mẫu xe đời mới phổ biến tại Việt Nam với hình ảnh thực tế đã kiểm chứng.

---

## Công nghệ sử dụng

- **Frontend / Mobile:** Flutter & Dart (`provider`, `intl`, `cached_network_image`)
- **Backend as a Service (BaaS):** Firebase Authentication, Cloud Firestore (`dacn-appthuexe`)
- **Lưu trữ hình ảnh:** Cloudinary Unsigned Upload (`p75jxdum` / `dacn_thuexe`)
- **Bản đồ & Định vị GPS:** OpenStreetMap (`flutter_map`, `latlong2`, `geolocator`)
- **Thanh toán đặt cọc:** VietQR MBBank (`MB`, mô phỏng có đối soát xác nhận bởi Admin)
- **Liên lạc & Tiện ích:** `image_picker`, `url_launcher` (Gọi điện / Zalo), `flutter_local_notifications`

---

## Cấu trúc thư mục kho lưu trữ

```text
cn-da23ttc-phamphuckhang-thuexetulai-flutter/
├── README.md                  # Thông tin đồ án, liên hệ, hướng dẫn tổng quan
├── src/                       # Mã nguồn ứng dụng Flutter (lib/, android/, web/, pubspec.yaml, ...)
├── setup/                     # Tệp cài đặt APK và hướng dẫn triển khai
│   ├── app-release.apk        # Bản cài đặt Android Release (57.36 MB)
│   └── HUONG_DAN_CAI_DAT.md   # Hướng dẫn cài đặt, Firebase Rules, tài khoản test
├── progress-report/           # Báo cáo tiến độ hàng tuần
└── thesis/                    # Hồ sơ văn bản đồ án
    ├── doc/                   # Báo cáo Word (.docx)
    ├── pdf/                   # Báo cáo PDF bản cuối 93 trang (.pdf)
    ├── abs/                   # Slide thuyết trình (.pptx) và video demo
    └── refs/                  # Đề cương chi tiết và tài liệu tham khảo
```

---

## Hướng dẫn cài đặt & chạy ứng dụng

### Cách 1: Cài đặt trực tiếp trên Android
Tải tệp [`setup/app-release.apk`](./setup/app-release.apk) (57.36 MB) về thiết bị Android và cài đặt. Xem thêm chi tiết tại [`setup/HUONG_DAN_CAI_DAT.md`](./setup/HUONG_DAN_CAI_DAT.md).

### Cách 2: Chạy từ mã nguồn Flutter
```bash
cd src
flutter pub get
flutter run
```

---

## Tài khoản kiểm thử (Demo)

| Vai trò | Email | Mật khẩu |
| --- | --- | --- |
| **Quản trị viên (Admin)** | `admin@drivevn.vn` | `Password123!` |
| **Khách hàng đã duyệt eKYC** | `khach.kyc@drivevn.vn` | `Password123!` |
| **Khách hàng chưa eKYC** | `khach.moi@drivevn.vn` | `Password123!` |
