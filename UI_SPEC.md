Hãy xây dựng và hoàn thiện toàn bộ ứng dụng Flutter (Material 3, Provider, Firebase Auth & Cloud Firestore) cho đồ án "Ứng dụng Cho thuê xe tự lái - DriveVN" tại TP. Vĩnh Long dựa trên `lib/main.dart` hiện có (`AuthGate` phân quyền `Customer` và `Admin`).

====================================================================
1. QUY CHUẨN GIAO DIỆN & BẢNG MÀU SÁNG NGOÀI TRỜI (DAYLIGHT UI)
====================================================================
- Ngôn ngữ: 100% tiếng Việt, định dạng ngày chuẩn `DD/MM/YYYY` (ví dụ: `02/12/2026`), tiền tệ `VNĐ` (`750.000 ₫`), chữ số dùng `tabularFigures` để căn thẳng hàng.
- Áp dụng hệ màu sáng độ tương phản cao, dễ nhìn dưới ánh nắng ngoài trời (TUYỆT ĐỐI KHÔNG dùng khối hero nền tối đen/slate-900):
  + Canvas nền ứng dụng (60%): `#F1F5F9` (tách biệt rõ các thẻ trắng ngoài trời)
  + Bề mặt thẻ / Card / Bottom Sheet (30%): `#FFFFFF`, viền mảnh `1px` `#CBD5E1` / `#E2E8F0`
  + Nền nhấn dịu mắt (Hero Card / Banner cảnh báo nhẹ): `#EFF6FF` (gradient nhẹ `#EFF6FF` -> `#FFFFFF`)
  + Chữ chính tương phản cao: `#0F172A`
  + Chữ phụ dễ đọc ngoài trời: `#475569`
  + Màu nhấn chính (10% - nút CTA, tab đang chọn, bong bóng chat gửi đi): `#1D4ED8` (Cobalt Blue)
  + Trạng thái hợp lệ / Đã duyệt / Đang chạy: `#047857` (nền `#ECFDF5`)
  + Cảnh báo chờ duyệt: `#B45309` (nền `#FFFBEB`)
  + Lỗi / Trùng lịch / Sự cố khẩn cấp: `#BE123C` (nền `#FFF1F2`)
- Vùng chạm các nút tối thiểu `44px–48px` (`minHeight: 44`), tránh nhồi nhét nhiều nút badge chồng lên thanh AppBar trên cùng.

====================================================================
2. PHÂN HỆ XÁC THỰC & TÀI KHOẢN (`AuthGate`)
====================================================================
- Màn hình Đăng nhập / Đăng ký / Quên mật khẩu kết nối Firebase Auth + Firestore (`users` collection).
- Nút chọn nhanh tài khoản demo (nếu bật chế độ demo): Khách đã KYC, Khách chưa KYC, Quản trị viên (Admin).
- Dữ liệu người dùng gồm: `uid`, `fullName`, `email`, `phone`, `avatarUrl`, `role` (`customer` | `admin`), `kycStatus` (`unverified` | `pending` | `approved` | `rejected`), `kycNote`, `cccdNumber`, `gplxNumber` (Số GPLX tách riêng), `gplxClass` (Hạng bằng tách riêng: B1, B2, C, D...), `cccdUploaded`, `gplxUploaded`.

====================================================================
3. PHÂN HỆ KHÁCH HÀNG (4 TAB CHÍNH + CÁC MÀN HÌNH CHI TIẾT)
====================================================================
BottomNavigationBar (4 tab): `Trang chủ`, `Tìm xe`, `Chuyến`, `Hồ sơ`.

3.1. Trang chủ Khách hàng (`CustomerHomeScreen`):
- AppBar: lời chào `Xin chào, {fullName}` + nút Chuông thông báo có badge số chưa đọc.
- Hero Card nền sáng (`#EFF6FF` -> `#FFFFFF`, viền `#BFDBFE`): hiển thị trạng thái KYC, nút chính `"Tìm xe ngay"` (`#1D4ED8`) và nút phụ `"Chuyến thuê"`.
- Thẻ nhắc việc nổi bật cho đơn gần nhất (nếu đơn đang `approved` -> nút `"Ký hợp đồng"` hoặc `"Thanh toán cọc"`).
- Lưới chuyển nhanh 6 chức năng: `Tìm xe tự lái`, `Chuyến thuê`, `Xe yêu thích`, `Xác thực KYC`, `Chat hỗ trợ`, `Báo sự cố`.
- Danh sách `"Xe đề xuất cho bạn"` (bấm vào mở Chi tiết xe).

3.2. Tìm xe & Bộ lọc nâng cao (`ExploreVehiclesScreen`):
- KHÔNG hiển thị mục chọn "Khu vực nhận xe".
- Đầu trang có khu vực nhập/chọn trực tiếp **Ngày nhận xe & Giờ nhận xe** và **Ngày trả xe & Giờ trả xe** (hỗ trợ nhập tay `DD/MM/YYYY` hoặc chọn DatePicker) để lọc xe trống theo lịch thực tế.
- Nút `"Bộ lọc nâng cao"` mở ModalBottomSheet (luôn neo cố định trên màn hình, không phải cuộn xuống mới thấy) gồm: Khoảng giá thuê mong muốn (Giá tối thiểu - Giá tối đa/ngày), Hãng xe, Số chỗ (4/5/7), Loại nhiên liệu (Xăng/Dầu/Điện/Hybrid), Hộp số (Số tự động/Số sàn), Sắp xếp giá (tăng/giảm dần).
- Chỉ hiển thị xe có `visibleForRent == true` và không ở trạng thái `maintenance`.
- Mỗi thẻ xe hiển thị: Ảnh, Tên xe, Số sao & Số chuyến (`⭐ 4.9 • 24 chuyến`), Nút trái tim Thêm/Bỏ yêu thích trực tiếp, Giá/ngày, Trạng thái trùng lịch theo ngày đang chọn. Bấm vào thẻ mở Chi tiết xe.

3.3. Chi tiết xe & Kiểm tra trùng lịch (`VehicleDetailScreen`):
- Thông số kỹ thuật (số chỗ, hộp số, nhiên liệu, mức tiêu thụ, biển số), mô tả, đánh giá khách thuê.
- Mục `"Lịch xe đã được đặt"`: hiển thị các khoảng ngày `DD/MM/YYYY` đang bị khóa bởi đơn `approved`/`paid`/`active`.
- Kiểm tra trùng lịch tự động theo công thức giao khoảng thời gian: `startA < endB && endA > startB`.
- Bảng tính tiền chi tiết: `Đơn giá x Số ngày = Tổng tiền thuê` -> `Tiền đặt cọc 30%` -> `Thanh toán khi nhận xe (70%)`.
- Nút `"Đặt xe ngay"` chuyển sang trang Đặt xe.

3.4. Trang Đặt xe & Kiểm tra KYC (`BookingCheckoutScreen`):
- Nếu `kycStatus != 'approved'`: hiển thị hộp cảnh báo yêu cầu xác thực CCCD/GPLX trước, kèm nút `"Xác thực ngay"`. Sau khi khách nộp KYC từ luồng này, hiển thị nút `"Tiếp tục đặt xe"` quay thẳng lại màn hình Đặt xe.
- Cho phép chỉnh lại ngày/giờ nhận trả, chọn hình thức nhận xe (Tại bãi xe TP. Vĩnh Long hoặc Giao xe tận nơi), chọn phương thức thanh toán cọc (`VietQR MBBank`, `MoMo`, `Chuyển khoản ngân hàng`), ghi chú và nút `"Xác nhận đặt xe"`. Tạo đơn ở trạng thái `pending`.

3.5. Quản lý chuyến thuê (`CustomerBookingsScreen`):
- Chia tab lọc trạng thái rõ ràng: `Tất cả`, `Chờ duyệt`, `Đã duyệt`, `Đang thuê`, `Hoàn thành`, `Đã hủy`.
- Bộ sắp xếp: Mới nhất / Cũ nhất / Giá trị đơn.
- Thao tác theo trạng thái:
  + `pending`: nút `"Hủy yêu cầu"`.
  + `approved` & chưa ký HĐ: nút `"Xem & Ký hợp đồng"`.
  + `approved` & đã ký HĐ: nút `"Thanh toán cọc 30%"` (khóa thanh toán nếu chưa ký hợp đồng).
  + `paid`: nút `"Lập biên bản nhận xe"`.
  + `active`: nút `"Trả xe"` và `"Báo sự cố"`.
  + `completed`: nút `"Đánh giá xe"`, nút `"Xóa đơn"` và nút `"Xóa lịch sử"` (cho các đơn đã hoàn thành/hủy/từ chối).

3.6. Hợp đồng điện tử (`ContractScreen`) - Bắt buộc sau khi Admin duyệt:
- Phía trên cùng có Quốc hiệu & Tiêu ngữ chuẩn hành chính Việt Nam:
  `CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM` / `Độc lập - Tự do - Hạnh phúc`.
- Hiển thị mã hợp đồng, thông tin Bên A (DriveVN), Bên B (họ tên, SĐT, CCCD, Số GPLX & Hạng bằng tách riêng), thông tin xe & biển số, thời gian thuê, giá trị hợp đồng, điều khoản quyền & nghĩa vụ.
- Ô nhập chữ ký điện tử xác nhận đồng ý điều khoản -> Lưu `contractSigned = true` -> Chuyển tiếp sang Thanh toán đặt cọc.

3.7. Thanh toán đặt cọc VietQR (`PaymentScreen`):
- Chỉ mở được khi đơn đã `approved` và `contractSigned == true`.
- Hiển thị mã QR VietQR ngân hàng `MBBank`, Chủ tài khoản `PHAM PHUC KHANG`, STK `037299889999`, Số tiền cọc 30%, Nội dung chuyển khoản `COC #{bookingId}`, nút sao chép nhanh STK & nội dung, và nút `"Tôi đã chuyển khoản"` (cập nhật trạng thái `paid` và gửi thông báo cho Admin).

3.8. Biên bản nhận & trả xe điện tử (`HandoverScreen`):
- Phân biệt rõ 2 loại: `Nhận xe (pickup)` và `Trả xe (return)` (tính quãng đường đã đi = ODO trả - ODO nhận).
- Nhập số ODO (km).
- Mức nhiên liệu / Pin: cho phép chọn nhanh (`100% (Đầy)`, `75% (3/4)`, `50% (1/2)`, `25% (1/4)`) HOẶC tự nhập chính xác giá trị tùy chỉnh (ví dụ `68%`, `Pin 82%`).
- Đính kèm đủ 5 ảnh kiểm tra bắt buộc (Trước, Sau, Trái, Phải, Đồng hồ ODO & Đăng kiểm).
- Ghi chú tình trạng xe và xác nhận lưu biên bản.

3.9. Báo cáo sự cố khẩn cấp (`EmergencyReportScreen`):
- Loại sự cố: hỗ trợ chọn nhanh (`Thủng lốp`, `Hết bình / Ắc quy`, `Va quẹt giao thông`, `Lỗi động cơ`, `Khác`) HOẶC tự nhập loại sự cố cụ thể.
- Ghi nhận tọa độ GPS hiện tại (mặc định khu vực TP. Vĩnh Long / Cầu Mỹ Thuận), đính kèm ảnh hiện trường, nút `"Gọi cứu hộ / Hotline"`, nút `"Gửi báo cáo sự cố"` và cho phép xóa các báo cáo sự cố cũ đã xử lý.

3.10. Xe yêu thích, KYC, Chat hỗ trợ, Thông báo & Hồ sơ:
- **Xe yêu thích**: hiển thị trạng thái hiện tại (`Sẵn sàng` / `Đang bận`), nút xóa có hộp thoại xác nhận.
- **Xác thực KYC**: tách riêng trường nhập `Số CCCD`, `Số GPLX` và `Hạng bằng` (dropdown/chip B1, B2, C, D...), tải ảnh 2 mặt giấy tờ kèm xem trước ảnh phóng to.
- **Chat hỗ trợ**: đồng bộ 2 chiều theo thời gian thực với Admin, đính kèm ngữ cảnh đơn hàng đang mở, nút gọi Hotline & mở Zalo. Khi Admin nhắn tin, hệ thống tự động tạo thông báo mới sang ứng dụng Khách.
- **Thông báo**: đánh dấu đã đọc từng mục / đọc tất cả, nút xóa từng thông báo và nút `"Xóa thông báo cũ"` (đã đọc).

====================================================================
4. PHÂN HỆ QUẢN TRỊ VIÊN - ADMIN (5 TAB CHÍNH + ĐIỀU PHỐI)
====================================================================
BottomNavigationBar (5 tab): `Trang chủ`, `Đội xe`, `Theo dõi`, `Đơn thuê`, `Thống kê`.

4.1. Thanh AppBar gọn gàng & Trang chủ Quản trị (`AdminHomeScreen`):
- Thanh AppBar trên cùng CHỈ giữ tiêu đề + phụ đề bên trái và 1 nút `"Thoát"` gọn bên phải (tuyệt đối KHÔNG gắn 3 nút chuông/chat/sự cố có badge chồng chéo lên thanh tiêu đề).
- Ngay đầu Trang chủ Admin gồm:
  1. Thẻ tổng quan điều hành nền sáng (`#EFF6FF` -> `#FFFFFF`): hiển thị số xe đang chạy và 3 ô số liệu bấm được (`Đơn chờ duyệt`, `Sự cố mới`, `KYC chờ duyệt`).
  2. Khối **"Thông báo & Kênh hỗ trợ"** gồm 3 thẻ xếp thành 1 hàng 3 cột gọn gàng: `Sự cố`, `Chat khách`, `Thông báo` (bấm vào mở màn hình tương ứng, có nút Quay lại / Về Trang chủ trên AppBar).
  3. Danh sách `"Đơn thuê mới cần duyệt"` (nút `Từ chối` / `Xác nhận đơn` trực tiếp).
  4. Khối `"Việc cần xử lý ngay"` (sự cố mới, KYC chờ duyệt, tin nhắn mới nhất của khách).
  5. Lưới `"Chức năng vận hành"` dẫn nhanh tới `Đơn thuê`, `Đội xe`, `Theo dõi GPS`, `Thống kê`, `Duyệt hồ sơ KYC`.

4.2. Quản lý Đơn thuê, Hợp đồng & Biên bản 2 chiều (`AdminBookingsScreen`):
- Tab lọc trạng thái đơn, duyệt hoặc từ chối đơn `pending`.
- Xem chi tiết hợp đồng điện tử đã ký của khách và mở Modal đối chiếu **đầy đủ Biên bản giao xe & Biên bản trả xe** (hiển thị ODO nhận/trả, mức nhiên liệu/pin, ghi chú, thời gian và đủ 5 khung ảnh của từng lượt).

4.3. Quản lý Đội xe (`AdminVehiclesScreen`):
- Thêm xe mới, Sửa thông tin xe, Xóa xe.
- Nút/Switch bật tắt `"Hiển thị cho thuê"` (`visibleForRent`) và chuyển trạng thái (`Sẵn sàng`, `Đang cho thuê`, `Đang bảo trì`).
- Các trường như Hãng xe, Nhiên liệu, Số chỗ, Hộp số hỗ trợ chọn danh sách gợi ý hoặc tùy chỉnh nhập tay.
- **QUY TẮC KHÓA BẮT BUỘC**: Nếu xe đang có đơn thuê hoạt động (`status == 'rented'` hoặc tồn tại booking `active`), KHÓA không cho sửa thông tin, không cho xóa xe và không cho tắt hiển thị bên khách (hiển thị thông báo khóa rõ ràng).

4.4. Theo dõi xe GPS trực tiếp của Quản trị viên (`AdminTrackingScreen`):
- Danh sách chọn xe trong đội xe.
- Nếu xe được chọn **chưa được thuê** (đang `available` hoặc `maintenance`): KHÔNG bật luồng bản đồ GPS trực tiếp, hiển thị thẻ thông báo `"Xe chưa được thuê · Tạm tắt GPS"` (nêu rõ tiết kiệm pin, băng thông và tài nguyên hệ thống, kèm vị trí bãi đỗ gần nhất).
- Nếu xe **đang trong chuyến thuê**: hiển thị bản đồ khu vực TP. Vĩnh Long, marker xe kèm biển số, tốc độ thực tế (`km/h`), tọa độ GPS, đường phố hiện tại, thông tin đơn thuê & khách hàng đang lái.

4.5. Thống kê kinh doanh (`AdminDashboardScreen`):
- CHỈ tập trung vào số liệu thống kê (tách riêng màn hình Sự cố ra khỏi Thống kê).
- Bộ chọn đa kỳ: `Hôm nay`, `7 ngày`, `1 tháng`, `3 tháng`, `6 tháng`, `1 năm`.
- Hiển thị tổng doanh thu VNĐ, % tăng trưởng, tổng lượt thuê, tỉ lệ hoàn thành, trung bình/chuyến, biểu đồ cột động theo từng kỳ và cơ cấu trạng thái đội xe (`Sẵn sàng` / `Đang thuê` / `Bảo trì`).

4.6. Duyệt KYC, Quản lý Sự cố, Chat 2 chiều & Thông báo Admin:
- **Duyệt KYC**: xem riêng `Số CCCD`, `Số GPLX` và `Hạng bằng`, phóng to ảnh giấy tờ để Duyệt hoặc Từ chối (nhập lý do).
- **Quản lý Sự cố**: lọc `Tất cả / Chờ hỗ trợ / Đã xử lý`, nút `"Đánh dấu đã hỗ trợ xong"` và nút xóa báo cáo sự cố cũ.
- **Chat với khách hàng**: chọn hội thoại theo từng khách hàng, xem ngữ cảnh đơn hàng ghim phía trên, chip trả lời nhanh, gửi tin nhắn đồng bộ sang màn hình Khách và đẩy thông báo mới cho Khách.
- **Thông báo Quản trị**: lọc/đọc tất cả, xóa từng thông báo và nút `"Xóa thông báo cũ"`.

====================================================================
5. YÊU CẦU ĐỒNG BỘ DỮ LIỆU FIRESTORE
====================================================================
- Các thao tác Admin duyệt đơn, duyệt KYC, xử lý sự cố, nhắn tin chat hoặc bật/tắt xe phải đồng bộ trực tiếp lên Firestore (`vehicles`, `bookings`, `users`, `emergencies`, `messages`, `notifications`) để màn hình Khách hàng cập nhật tức thì qua `StreamBuilder` / `Provider`.
- Hãy kiểm tra kỹ cấu trúc file trong `lib/`, tạo đầy đủ các model, service Firestore, provider và màn hình Flutter sạch đẹp, không lỗi compile/lint và chạy mượt trên cả Android/Web.