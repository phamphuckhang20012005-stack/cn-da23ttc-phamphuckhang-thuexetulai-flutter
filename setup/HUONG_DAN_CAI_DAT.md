# Hướng dẫn cài đặt và triển khai — DriveVN

## 1. Cài đặt nhanh trên điện thoại Android (khuyến nghị)

1. Tải tệp [`app-release.apk`](./app-release.apk) (57.36 MB) về điện thoại Android.
2. Mở tệp `.apk`, cho phép cài đặt từ nguồn không xác định (nếu hệ thống hỏi) và nhấn **Cài đặt**.
3. Đảm bảo thiết bị có kết nối Internet để đồng bộ Cloud Firestore, tải ảnh phương tiện và hiển thị bản đồ OpenStreetMap.

---

## 2. Chạy ứng dụng từ mã nguồn (Flutter)

### Yêu cầu môi trường
- Flutter SDK (Dart SDK `^3.14.0` theo `src/pubspec.yaml`)
- Android Studio / Android SDK hoặc Chrome (nếu chạy thử Flutter Web)
- Kết nối Internet

### Các bước chạy
```bash
cd src
flutter pub get
flutter run
```

Để xuất lại tệp APK bản phát hành:
```bash
cd src
flutter build apk --release
```
Tệp APK sẽ được xuất tại `src/build/app/outputs/flutter-apk/app-release.apk`.

---

## 3. Tài khoản kiểm thử có sẵn

Ứng dụng hỗ trợ **3 nút đăng nhập nhanh** trên màn hình Đăng nhập (Chế độ tài khoản Demo) hoặc đăng nhập bằng Email/Mật khẩu:

| Vai trò | Email | Mật khẩu | Ghi chú |
| --- | --- | --- | --- |
| **Quản trị viên (Admin)** | `admin@drivevn.vn` | `Password123!` | Quản lý đội xe, duyệt eKYC/đơn, đối soát cọc, thống kê |
| **Khách đã duyệt eKYC** | `khach.kyc@drivevn.vn` | `Password123!` | Đặt xe ngay, ký hợp đồng, gửi cọc VietQR |
| **Khách chưa xác thực eKYC** | `khach.moi@drivevn.vn` | `Password123!` | Kiểm thử luồng nộp hồ sơ eKYC & cam kết chính chủ |

---

## 4. Thông tin dịch vụ tích hợp

- **Firebase Project:** `dacn-appthuexe` (Firebase Authentication + Cloud Firestore)
  - Cấu hình đã tích hợp sẵn trong `src/firebase.json`, `src/lib/firebase_options.dart` và `src/android/app/google-services.json`.
  - **Các collection Cloud Firestore (tiếng Việt không dấu):**
    `nguoi_dung`, `phuong_tien`, `don_dat_xe`, `bien_ban_ban_giao`, `bao_cao_su_co`, `xe_yeu_thich`, `danh_gia`, `tin_nhan`, `thong_bao`, `banner_trang_chu`.
- **Lưu trữ ảnh Cloudinary (Unsigned Upload):**
  - Cloud name: `p75jxdum`
  - Upload preset: `dacn_thuexe`
  - Hỗ trợ đọc ảnh dạng `Uint8List` tương thích cả Android lẫn Flutter Web.
- **Bản đồ & Định vị:** OpenStreetMap (`flutter_map`, `latlong2`, `geolocator`), tọa độ mặc định TP. Vĩnh Long (`10.2537, 105.9722`).
- **Thanh toán đặt cọc:** VietQR MBBank (mô phỏng đối soát thủ công bởi Quản trị viên).

### Gợi ý Firestore Security Rules cơ bản

Nếu triển khai lại trên một dự án Firebase mới, vào **Firestore Database → Rules** và cấu hình phân quyền dựa trên `vai_tro` (`khach_hang` / `quan_tri`) trong collection `nguoi_dung`:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function daDangNhap() {
      return request.auth != null;
    }
    function laAdmin() {
      return daDangNhap() &&
        get(/databases/$(database)/documents/nguoi_dung/$(request.auth.uid)).data.vai_tro == 'quan_tri';
    }

    match /nguoi_dung/{uid} {
      allow read: if daDangNhap() && (request.auth.uid == uid || laAdmin());
      allow write: if daDangNhap() && (request.auth.uid == uid || laAdmin());
    }
    match /phuong_tien/{docId} {
      allow read: if true;
      allow write: if laAdmin();
    }
    match /banner_trang_chu/{docId} {
      allow read: if true;
      allow write: if laAdmin();
    }
    match /{collection}/{docId} {
      allow read, write: if daDangNhap();
    }
  }
}
```

---

## 5. Lưu ý khi build từ nguồn khác

- Trên **Android**, ứng dụng đã gửi `User-Agent` trong `Image.network` khi tải ảnh xe thực tế từ Wikimedia Commons; trên **Web**, không gửi header tùy biến để tránh lỗi CORS preflight.
- Đảm bảo bật quyền **Vị trí (Location)** và **Bộ nhớ / Máy ảnh** khi kiểm thử tính năng GPS và chụp biên bản bàn giao 5 ảnh.
