import 'package:cloud_firestore/cloud_firestore.dart';
import '../../loi/hang_so/hang_so_ung_dung.dart';
import '../mo_hinh/phuong_tien_model.dart';

class DuLieuXeMau {

  static Map<String, dynamic> _vehicle({
    required String name,
    required String brand,
    required int seats,
    required String hopSo,
    required String loaiNhienLieu,
    required String mucTieuThu,
    required String bienSo,
    required int giaThueNgay,
    required String address,
    required double lat,
    required double lng,
    required List<String> imageUrls,
    required String description,
    List<String>? amenities,
    List<String>? rules,
    required double diemDanhGia,
    required int soDanhGia,
  }) {
    return {
      'ten_xe': name,
      'hang_xe': brand,
      'so_cho': seats,
      'hop_so': hopSo,
      'loai_nhien_lieu': loaiNhienLieu,
      'muc_tieu_thu': mucTieuThu,
      'bien_so': bienSo,
      'gia_thue_ngay': giaThueNgay,
      'dia_chi': address,
      'vi_do': lat,
      'kinh_do': lng,
      'danh_sach_anh': imageUrls,
      'trang_thai': TrangThaiXe.sanSang,
      'hien_thi_cho_thue': true,
      'mo_ta': description,
      'tien_nghi': amenities ?? List<String>.from(PhuongTienModel.tienNghiMacDinh),
      'quy_dinh': rules ?? List<String>.from(PhuongTienModel.quyDinhMacDinh),
      'anh_ca_vet': '',
      'anh_dang_kiem': '',
      'anh_bao_hiem': '',
      'diem_danh_gia': diemDanhGia,
      'so_danh_gia': soDanhGia,
      'so_chuyen': soDanhGia,
    };
  }

  /// Danh sách chuẩn 30 dòng xe mới phổ biến tại Việt Nam (khu vực TP. Vĩnh Long).
  static List<Map<String, dynamic>> taoDanhSach30XeChuan() {
    return [
      _vehicle(
        name: 'VinFast VF 3',
        brand: 'VinFast',
        seats: 4,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Điện',
        mucTieuThu: '210 km/lần sạc',
        bienSo: '64A-301.18',
        giaThueNgay: 500000,
        address: 'Số 12 Lê Thái Tổ, P.2, TP. Vĩnh Long',
        lat: 10.2554,
        lng: 105.9736,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/33/2025_VinFast_VF_3%2C_front_left.jpg/960px-2025_VinFast_VF_3%2C_front_left.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/2025_VinFast_VF_3%2C_rear_right.jpg/960px-2025_VinFast_VF_3%2C_rear_right.jpg',
        ],
        description:
            'Mini SUV điện nhỏ gọn, dễ xoay trở nội ô TP. Vĩnh Long, chi phí di chuyển cực thấp.',
        amenities: const [
          'Bản đồ GPS',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Cảm biến lùi',
        ],
        diemDanhGia: 4.8,
        soDanhGia: 22,
      ),
      _vehicle(
        name: 'VinFast VF 5 Plus',
        brand: 'VinFast',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Điện',
        mucTieuThu: '326 km/lần sạc',
        bienSo: '64A-335.67',
        giaThueNgay: 750000,
        address: 'Khu đô thị Hoàng Hảo, TP. Vĩnh Long',
        lat: 10.2389,
        lng: 105.9810,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/37/2024_VinFast_VF_5_%28Indonesia%29_front_view.jpg/960px-2024_VinFast_VF_5_%28Indonesia%29_front_view.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/2024_VinFast_VF5%2C_rear_left%2C_06-14-2024.jpg/960px-2024_VinFast_VF5%2C_rear_left%2C_06-14-2024.jpg',
        ],
        description:
            'Xe điện đô thị êm ái, tăng tốc mượt, phù hợp đi công tác hoặc dạo phố cuối tuần.',
        diemDanhGia: 4.9,
        soDanhGia: 34,
      ),
      _vehicle(
        name: 'VinFast VF 6 Plus',
        brand: 'VinFast',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Điện',
        mucTieuThu: '381 km/lần sạc',
        bienSo: '64A-362.45',
        giaThueNgay: 950000,
        address: 'Đường Võ Văn Kiệt, P.9, TP. Vĩnh Long',
        lat: 10.2442,
        lng: 105.9558,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f6/MIAS_2025_-_VinFast_VF_6_01.jpg/960px-MIAS_2025_-_VinFast_VF_6_01.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/MIAS_2025_-_VinFast_VF_6_02.jpg/960px-MIAS_2025_-_VinFast_VF_6_02.jpg',
        ],
        description:
            'B-SUV điện thiết kế hiện đại, nội thất rộng rãi, hỗ trợ ADAS an toàn trên cao tốc.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Apple CarPlay / Android Auto',
        ],
        diemDanhGia: 4.9,
        soDanhGia: 19,
      ),
      _vehicle(
        name: 'VinFast VF 7 Plus',
        brand: 'VinFast',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Điện',
        mucTieuThu: '431 km/lần sạc',
        bienSo: '64A-379.88',
        giaThueNgay: 1250000,
        address: 'Đường Phạm Hùng, P.9, TP. Vĩnh Long',
        lat: 10.2478,
        lng: 105.9612,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/69/2025_VinFast_VF_7_in_Vinfast_Blue%2C_front_right.jpg/960px-2025_VinFast_VF_7_in_Vinfast_Blue%2C_front_right.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4e/NewOne_-_Black_VinFast_VF_7_Plus_front.jpg/960px-NewOne_-_Black_VinFast_VF_7_Plus_front.jpg',
        ],
        description:
            'C-SUV điện thể thao mạnh mẽ, màn hình giải trí lớn, cách âm vượt trội khi đi xa.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Camera hành trình',
        ],
        diemDanhGia: 5.0,
        soDanhGia: 14,
      ),
      _vehicle(
        name: 'VinFast VF 8 Eco',
        brand: 'VinFast',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Điện',
        mucTieuThu: '471 km/lần sạc',
        bienSo: '64A-388.24',
        giaThueNgay: 1450000,
        address: 'Số 68 Nguyễn Huệ, P.2, TP. Vĩnh Long',
        lat: 10.2528,
        lng: 105.9715,
        imageUrls: const [
          'https://upload.wikimedia.org/wikipedia/commons/3/3a/2022_Vinfast_VF8_front_view.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/35/VF8_back.jpg/960px-VF8_back.jpg',
        ],
        description:
            'SUV điện hạng D sang trọng, không gian thoáng rộng, phù hợp đón tiếp đối tác và gia đình.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Cửa sổ trời',
        ],
        diemDanhGia: 4.9,
        soDanhGia: 16,
      ),
      _vehicle(
        name: 'Toyota Vios 1.5G CVT',
        brand: 'Toyota',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '5.8L/100km',
        bienSo: '64A-128.45',
        giaThueNgay: 750000,
        address: 'Số 73 Nguyễn Huệ, P.2, TP. Vĩnh Long',
        lat: 10.2537,
        lng: 105.9722,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/68/2021_Toyota_Vios_1.5J_MT_Super_White_front_view_in_Brunei.jpg/960px-2021_Toyota_Vios_1.5J_MT_Super_White_front_view_in_Brunei.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/2024_Toyota_Vios_1.3_XLE_in_Grayish_Blue_Mica_Mettalic%2C_rear_right%2C_06-22-2024.jpg/960px-2024_Toyota_Vios_1.3_XLE_in_Grayish_Blue_Mica_Mettalic%2C_rear_right%2C_06-22-2024.jpg',
        ],
        description:
            'Sedan 5 chỗ bền bỉ, tiết kiệm nhiên liệu, nội thất sạch sẽ, hỗ trợ Apple CarPlay và camera lùi.',
        diemDanhGia: 4.9,
        soDanhGia: 42,
      ),
      _vehicle(
        name: 'Toyota Vios 1.5E MT',
        brand: 'Toyota',
        seats: 5,
        hopSo: 'Số sàn',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '5.5L/100km',
        bienSo: '64A-114.20',
        giaThueNgay: 620000,
        address: 'Đường 30/4, P.1, TP. Vĩnh Long',
        lat: 10.2572,
        lng: 105.9675,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/76/2023_Toyota_Vios_1.5_G_in_Black%2C_front_left.jpg/960px-2023_Toyota_Vios_1.5_G_in_Black%2C_front_left.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8a/2024_Toyota_Vios_1.3_XLE_in_Super_Red_V%2C_rear_left%2C_06-27-2024.jpg/960px-2024_Toyota_Vios_1.3_XLE_in_Super_Red_V%2C_rear_left%2C_06-27-2024.jpg',
        ],
        description:
            'Phiên bản số sàn tiết kiệm tối đa, bảo dưỡng định kỳ chính hãng, phù hợp di chuyển dài ngày.',
        amenities: const [
          'Bản đồ GPS',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Cảm biến lùi',
        ],
        diemDanhGia: 4.7,
        soDanhGia: 28,
      ),
      _vehicle(
        name: 'Toyota Yaris Cross HEV',
        brand: 'Toyota',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Hybrid',
        mucTieuThu: '3.8L/100km',
        bienSo: '64A-219.56',
        giaThueNgay: 950000,
        address: 'Đường Trần Đại Nghĩa, P.4, TP. Vĩnh Long',
        lat: 10.2495,
        lng: 105.9825,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b4/2023_Toyota_Yaris_Cross_S_with_GR_Package_%28front%29.jpg/960px-2023_Toyota_Yaris_Cross_S_with_GR_Package_%28front%29.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b6/2023_Toyota_Yaris_Cross_S_with_GR_Package_%28rear%29.jpg/960px-2023_Toyota_Yaris_Cross_S_with_GR_Package_%28rear%29.jpg',
        ],
        description:
            'SUV đô thị Hybrid siêu tiết kiệm xăng, gầm cao linh hoạt, trang bị an toàn Toyota Safety Sense.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Apple CarPlay / Android Auto',
        ],
        diemDanhGia: 4.9,
        soDanhGia: 21,
      ),
      _vehicle(
        name: 'Toyota Corolla Cross 1.8HEV',
        brand: 'Toyota',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Hybrid',
        mucTieuThu: '4.2L/100km',
        bienSo: '64A-241.79',
        giaThueNgay: 1150000,
        address: 'Khu dân cư Minh Linh, P.5, TP. Vĩnh Long',
        lat: 10.2615,
        lng: 105.9852,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/05/2024_Toyota_Corolla_Cross_1.8_V_HEV_in_Platinum_White_Pearl%2C_front_left%2C_05-31-2024.jpg/960px-2024_Toyota_Corolla_Cross_1.8_V_HEV_in_Platinum_White_Pearl%2C_front_left%2C_05-31-2024.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0d/2024_Toyota_Corolla_Cross_1.8_G_HEV_in_Platinum_White_Pearl_Mica%2C_rear_left%2C_06-07-2024.jpg/960px-2024_Toyota_Corolla_Cross_1.8_G_HEV_in_Platinum_White_Pearl_Mica%2C_rear_left%2C_06-07-2024.jpg',
        ],
        description:
            'Crossover Hybrid bán chạy hàng đầu, vận hành êm ái, cốp rộng cho những chuyến du lịch miền Tây.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Cửa sổ trời',
          'Camera hành trình',
        ],
        diemDanhGia: 5.0,
        soDanhGia: 27,
      ),
      _vehicle(
        name: 'Toyota Veloz Cross Top',
        brand: 'Toyota',
        seats: 7,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '6.3L/100km',
        bienSo: '64A-253.11',
        giaThueNgay: 1000000,
        address: 'Đường Mậu Thân, P.3, TP. Vĩnh Long',
        lat: 10.2461,
        lng: 105.9768,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b3/2021_Toyota_Veloz_%28W100%29_1.5_%28front%29%2C_Ngawi-Kertosono_Toll_Road_Rest_Area%2C_Madiun.jpg/960px-2021_Toyota_Veloz_%28W100%29_1.5_%28front%29%2C_Ngawi-Kertosono_Toll_Road_Rest_Area%2C_Madiun.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6a/2024_Toyota_Veloz_1.5_V_in_Dark_Red_Mica_Metallic%2C_rear_left%2C_06-27-2024.jpg/960px-2024_Toyota_Veloz_1.5_V_in_Dark_Red_Mica_Metallic%2C_rear_left%2C_06-27-2024.jpg',
        ],
        description:
            'MPV 7 chỗ đa dụng với chế độ sofa thư giãn, camera 360 rõ nét, điều hòa mát sâu cho cả 3 hàng ghế.',
        diemDanhGia: 4.8,
        soDanhGia: 30,
      ),
      _vehicle(
        name: 'Toyota Innova Cross 2.0HEV',
        brand: 'Toyota',
        seats: 7,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Hybrid',
        mucTieuThu: '4.9L/100km',
        bienSo: '64A-286.68',
        giaThueNgay: 1350000,
        address: 'Đường Nguyễn Văn Thiệt, P.3, TP. Vĩnh Long',
        lat: 10.2423,
        lng: 105.9741,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fa/2023_Toyota_Kijang_Innova_Zenix_2.0_Q_Hybrid_Modellista_%28front%29%2C_West_Surabaya.jpg/960px-2023_Toyota_Kijang_Innova_Zenix_2.0_Q_Hybrid_Modellista_%28front%29%2C_West_Surabaya.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/25/2023_Toyota_Kijang_Innova_Zenix_2.0_Q_Hybrid_Modellista_%28rear%29%2C_West_Surabaya.jpg/960px-2023_Toyota_Kijang_Innova_Zenix_2.0_Q_Hybrid_Modellista_%28rear%29%2C_West_Surabaya.jpg',
        ],
        description:
            'MPV Hybrid thế hệ mới rộng rãi, hàng ghế thương gia thoải mái, cực kỳ tiết kiệm nhiên liệu.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Cửa sổ trời',
        ],
        diemDanhGia: 4.9,
        soDanhGia: 18,
      ),
      _vehicle(
        name: 'Toyota Fortuner Legender 2.4AT',
        brand: 'Toyota',
        seats: 7,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Dầu',
        mucTieuThu: '7.4L/100km',
        bienSo: '64A-299.39',
        giaThueNgay: 1550000,
        address: 'Đường Đinh Tiên Hoàng, P.8, TP. Vĩnh Long',
        lat: 10.2335,
        lng: 105.9665,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1b/2023_Toyota_Fortuner_2.8_LTD_4x2_in_Silver_Metallic%2C_front_left%2C_06-27-2024.jpg/960px-2023_Toyota_Fortuner_2.8_LTD_4x2_in_Silver_Metallic%2C_front_left%2C_06-27-2024.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/87/2023_Toyota_Fortuner_2.8_LTD_4x2_in_Silver_Metallic%2C_rear_left%2C_06-27-2024.jpg/960px-2023_Toyota_Fortuner_2.8_LTD_4x2_in_Silver_Metallic%2C_rear_left%2C_06-27-2024.jpg',
        ],
        description:
            'SUV 7 chỗ máy dầu gầm cao bề thế, chinh phục mọi cung đường dài, cốp rộng cho đoàn gia đình.',
        diemDanhGia: 4.8,
        soDanhGia: 25,
      ),
      _vehicle(
        name: 'Hyundai Grand i10 Hatchback AT',
        brand: 'Hyundai',
        seats: 4,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '5.3L/100km',
        bienSo: '64A-105.33',
        giaThueNgay: 580000,
        address: 'Đường Trưng Nữ Vương, P.1, TP. Vĩnh Long',
        lat: 10.2586,
        lng: 105.9694,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/2022_Hyundai_i10_SE_Connect_MPi_1.0_Front.jpg/960px-2022_Hyundai_i10_SE_Connect_MPi_1.0_Front.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3e/2022_Hyundai_i10_SE_Connect_MPi_1.0_Rear.jpg/960px-2022_Hyundai_i10_SE_Connect_MPi_1.0_Rear.jpg',
        ],
        description:
            'Xe đô thị nhỏ gọn, dễ đậu đỗ trong phố, điều hòa mát nhanh, rất phù hợp đi công việc cá nhân.',
        amenities: const [
          'Bản đồ GPS',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Cảm biến lùi',
        ],
        diemDanhGia: 4.7,
        soDanhGia: 36,
      ),
      _vehicle(
        name: 'Hyundai Accent 1.5 AT Đặc biệt',
        brand: 'Hyundai',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '5.7L/100km',
        bienSo: '64A-142.86',
        giaThueNgay: 720000,
        address: 'Số 102 Phạm Thái Bường, P.4, TP. Vĩnh Long',
        lat: 10.2508,
        lng: 105.9802,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Hyundai_Accent_1.5_MPI_Smart%2B_%28VI%29_%E2%80%93_f_08032025.jpg/960px-Hyundai_Accent_1.5_MPI_Smart%2B_%28VI%29_%E2%80%93_f_08032025.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c1/Hyundai_Accent_1.5_Plus_2024_%2855098438794%29.jpg/960px-Hyundai_Accent_1.5_Plus_2024_%2855098438794%29.jpg',
        ],
        description:
            'Sedan hạng B thế hệ mới trẻ trung, khoang lái thoáng, đầy đủ kết nối giải trí và cảm biến lùi.',
        diemDanhGia: 4.8,
        soDanhGia: 33,
      ),
      _vehicle(
        name: 'Hyundai Accent 1.5 MT',
        brand: 'Hyundai',
        seats: 5,
        hopSo: 'Số sàn',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '5.4L/100km',
        bienSo: '64A-137.14',
        giaThueNgay: 600000,
        address: 'Đường Phó Cơ Điều, P.3, TP. Vĩnh Long',
        lat: 10.2398,
        lng: 105.9710,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0a/2019_Hyundai_Accent_Preferred_sedan_in_Aurora_Black%2C_Front_Left%2C_10-05-2022.jpg/960px-2019_Hyundai_Accent_Preferred_sedan_in_Aurora_Black%2C_Front_Left%2C_10-05-2022.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/ce/2019_Hyundai_Accent_Preferred_sedan_in_Aurora_Black%2C_Rear_Right%2C_10-05-2022.jpg/960px-2019_Hyundai_Accent_Preferred_sedan_in_Aurora_Black%2C_Rear_Right%2C_10-05-2022.jpg',
        ],
        description:
            'Xe số sàn đời mới dễ lái, chi phí thuê hợp lý, tiết kiệm nhiên liệu cho hành trình liên tỉnh.',
        amenities: const [
          'Bản đồ GPS',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Lốp dự phòng',
        ],
        diemDanhGia: 4.7,
        soDanhGia: 20,
      ),
      _vehicle(
        name: 'Hyundai Creta Cao cấp',
        brand: 'Hyundai',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '6.2L/100km',
        bienSo: '64A-208.64',
        giaThueNgay: 920000,
        address: 'Đường Nguyễn Chí Thanh, P.5, TP. Vĩnh Long',
        lat: 10.2642,
        lng: 105.9890,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1f/2021_Hyundai_Creta_1.5_Prime_%28SU2id%2C_Indonesia%29_front_view_01.jpg/960px-2021_Hyundai_Creta_1.5_Prime_%28SU2id%2C_Indonesia%29_front_view_01.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cb/2021_Hyundai_Creta_1.5_Prime_%28SU2id%2C_Indonesia%29_rear_view_01.jpg/960px-2021_Hyundai_Creta_1.5_Prime_%28SU2id%2C_Indonesia%29_rear_view_01.jpg',
        ],
        description:
            'B-SUV thiết kế góc cạnh hiện đại, làm mát ghế trước, âm thanh Bose sống động.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Cảm biến lùi',
        ],
        diemDanhGia: 4.9,
        soDanhGia: 24,
      ),
      _vehicle(
        name: 'Hyundai Tucson 1.6 Turbo',
        brand: 'Hyundai',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '6.8L/100km',
        bienSo: '64A-274.50',
        giaThueNgay: 1200000,
        address: 'Khu hành chính tỉnh, P.9, TP. Vĩnh Long',
        lat: 10.2455,
        lng: 105.9518,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/23/Hyundai_Tucson_NX4_1.6_GLS_HEV_Pine_Green_Matte_-_front.jpg/960px-Hyundai_Tucson_NX4_1.6_GLS_HEV_Pine_Green_Matte_-_front.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/59/2022_Hyundai_Tucson_SEL%2C_front_5.2.22.jpg/960px-2022_Hyundai_Tucson_SEL%2C_front_5.2.22.jpg',
        ],
        description:
            'Crossover hạng C động cơ Turbo bốc mượt, cửa sổ trời toàn cảnh, khoang hành lý rộng rãi.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Cửa sổ trời',
        ],
        diemDanhGia: 4.9,
        soDanhGia: 17,
      ),
      _vehicle(
        name: 'Hyundai Santa Fe Calligraphy',
        brand: 'Hyundai',
        seats: 7,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '7.8L/100km',
        bienSo: '64A-312.90',
        giaThueNgay: 1650000,
        address: 'Đường Lê Lợi, P.1, TP. Vĩnh Long',
        lat: 10.2598,
        lng: 105.9642,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0d/2024_Hyundai_Santa_Fe_2.5T_Calligraphy_AWD_in_Creamy_White_Pearl%2C_front_right.jpg/960px-2024_Hyundai_Santa_Fe_2.5T_Calligraphy_AWD_in_Creamy_White_Pearl%2C_front_right.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/2024_Hyundai_Santa_Fe_2.5T_Calligraphy_AWD_in_Creamy_White_Pearl%2C_rear_right.jpg/960px-2024_Hyundai_Santa_Fe_2.5T_Calligraphy_AWD_in_Creamy_White_Pearl%2C_rear_right.jpg',
        ],
        description:
            'SUV 7 chỗ cao cấp thế hệ mới, nội thất da sang trọng, phù hợp đi gia đình và công tác VIP.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Cửa sổ trời',
          'Camera hành trình',
        ],
        diemDanhGia: 5.0,
        soDanhGia: 12,
      ),
      _vehicle(
        name: 'Mitsubishi Xpander Cross',
        brand: 'Mitsubishi',
        seats: 7,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '6.9L/100km',
        bienSo: '64A-268.19',
        giaThueNgay: 1050000,
        address: 'Đường Phạm Hùng, P.9, TP. Vĩnh Long',
        lat: 10.2465,
        lng: 105.9598,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8e/2022_Mitsubishi_Xpander_Cross_%28Indonesia%29_front_view.jpg/960px-2022_Mitsubishi_Xpander_Cross_%28Indonesia%29_front_view.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/2020_Mitsubishi_Xpander_Cross_%28Indonesia%29_rear_view.jpg/960px-2020_Mitsubishi_Xpander_Cross_%28Indonesia%29_rear_view.jpg',
        ],
        description:
            'MPV 7 chỗ gầm cao rộng rãi cho gia đình đi du lịch miền Tây, điều hòa 2 giàn mát sâu.',
        diemDanhGia: 4.8,
        soDanhGia: 38,
      ),
      _vehicle(
        name: 'Mitsubishi Xpander MT',
        brand: 'Mitsubishi',
        seats: 7,
        hopSo: 'Số sàn',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '6.5L/100km',
        bienSo: '64A-195.42',
        giaThueNgay: 850000,
        address: 'Đường Trần Phú, P.4, TP. Vĩnh Long',
        lat: 10.2484,
        lng: 105.9846,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c4/2022_Mitsubishi_Xpander_Ultimate%2C_IIMS_Hybrid%2C_Grand_City%2C_Central_Surabaya.jpg/960px-2022_Mitsubishi_Xpander_Ultimate%2C_IIMS_Hybrid%2C_Grand_City%2C_Central_Surabaya.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d1/2022_Mitsubishi_Xpander_Ultimate%2C_Pasar_Atom%2C_North_Surabaya.jpg/960px-2022_Mitsubishi_Xpander_Ultimate%2C_Pasar_Atom%2C_North_Surabaya.jpg',
        ],
        description:
            'Xe 7 chỗ số sàn giá tiết kiệm, bền bỉ, không gian thoải mái cho nhóm bạn hoặc đại gia đình.',
        amenities: const [
          'Bản đồ GPS',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Lốp dự phòng',
        ],
        diemDanhGia: 4.7,
        soDanhGia: 26,
      ),
      _vehicle(
        name: 'Mitsubishi Xforce Ultimate',
        brand: 'Mitsubishi',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '6.1L/100km',
        bienSo: '64A-226.73',
        giaThueNgay: 950000,
        address: 'Khu dân cư Phước Thọ, P.3, TP. Vĩnh Long',
        lat: 10.2368,
        lng: 105.9754,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ed/2024_Mitsubishi_Xforce_Ultimate_%28front%29%2C_Pakuwon_Mall%2C_West_Surabaya.jpg/960px-2024_Mitsubishi_Xforce_Ultimate_%28front%29%2C_Pakuwon_Mall%2C_West_Surabaya.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/ce/2025_Mitsubishi_Xforce_1.5_GLS_in_Blade_Silver_Metallic%2C_rear_right%2C_07-06-2024.jpg/960px-2025_Mitsubishi_Xforce_1.5_GLS_in_Blade_Silver_Metallic%2C_rear_right%2C_07-06-2024.jpg',
        ],
        description:
            'Mẫu SUV 5 chỗ mới nhất cực hot, 4 chế độ lái êm ái, màn hình lớn và cốp điện tiện lợi.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Apple CarPlay / Android Auto',
        ],
        diemDanhGia: 4.9,
        soDanhGia: 15,
      ),
      _vehicle(
        name: 'Kia Morning GT-Line',
        brand: 'Kia',
        seats: 4,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '5.2L/100km',
        bienSo: '64A-094.12',
        giaThueNgay: 560000,
        address: 'Phường 1, TP. Vĩnh Long',
        lat: 10.2581,
        lng: 105.9688,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/34/2021_KIA_Picanto_X-Line_S_-_998cc_1.0_%2865PS%29_Petrol_-_Lime_Light_Metallic_-_10-2024%2C_Front.jpg/960px-2021_KIA_Picanto_X-Line_S_-_998cc_1.0_%2865PS%29_Petrol_-_Lime_Light_Metallic_-_10-2024%2C_Front.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/34/2021_KIA_Picanto_X-Line_S_-_998cc_1.0_%2865PS%29_Petrol_-_Lime_Light_Metallic_-_10-2024%2C_Rear.jpg/960px-2021_KIA_Picanto_X-Line_S_-_998cc_1.0_%2865PS%29_Petrol_-_Lime_Light_Metallic_-_10-2024%2C_Rear.jpg',
        ],
        description:
            'Hatchback nhỏ gọn dễ xoay trở phố nhỏ, rất tiết kiệm xăng, phù hợp công tác ngắn ngày.',
        diemDanhGia: 4.7,
        soDanhGia: 31,
      ),
      _vehicle(
        name: 'Kia Sonet 1.5 Premium',
        brand: 'Kia',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '5.9L/100km',
        bienSo: '64A-183.55',
        giaThueNgay: 820000,
        address: 'Đường Lý Thường Kiệt, P.1, TP. Vĩnh Long',
        lat: 10.2560,
        lng: 105.9652,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8a/2022_Kia_Sonet_GL_1.5AT_gray_front_view_in_Brunei.jpg/960px-2022_Kia_Sonet_GL_1.5AT_gray_front_view_in_Brunei.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/80/2025_Kia_Sonet_1.5_EX_in_Vivid_Red%2C_rear_right%2C_07-19-2024.jpg/960px-2025_Kia_Sonet_1.5_EX_in_Vivid_Red%2C_rear_right%2C_07-19-2024.jpg',
        ],
        description:
            'Gầm cao cỡ nhỏ năng động, cửa sổ trời, sạc không dây, rất được giới trẻ ưa chuộng.',
        amenities: const [
          'Bản đồ GPS',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Cửa sổ trời',
        ],
        diemDanhGia: 4.8,
        soDanhGia: 23,
      ),
      _vehicle(
        name: 'Kia Seltos 1.5 Turbo GT-Line',
        brand: 'Kia',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '6.4L/100km',
        bienSo: '64A-234.81',
        giaThueNgay: 980000,
        address: 'Đường Hùng Vương, P.1, TP. Vĩnh Long',
        lat: 10.2545,
        lng: 105.9704,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a0/2020_KIA_SELTOS_GT-LINE_FRONT_VIEW_IN_BRUNEI.jpg/960px-2020_KIA_SELTOS_GT-LINE_FRONT_VIEW_IN_BRUNEI.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fe/2021_Kia_Seltos_EX_AWD_in_Gravity_Grey%2C_Rear_Left%2C_06-16-2022.jpg/960px-2021_Kia_Seltos_EX_AWD_in_Gravity_Grey%2C_Rear_Left%2C_06-16-2022.jpg',
        ],
        description:
            'SUV đô thị mạnh mẽ với động cơ Turbo, màn hình đôi hiện đại và đầy đủ công nghệ an toàn.',
        diemDanhGia: 4.9,
        soDanhGia: 29,
      ),
      _vehicle(
        name: 'Kia Carnival Signature 2.2D',
        brand: 'Kia',
        seats: 7,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Dầu',
        mucTieuThu: '7.2L/100km',
        bienSo: '64A-398.99',
        giaThueNgay: 2100000,
        address: 'Số 25 Hưng Đạo Vương, P.1, TP. Vĩnh Long',
        lat: 10.2575,
        lng: 105.9718,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c6/2022_Kia_Carnival_LX_in_Silky_Silver%2C_front_left.jpg/960px-2022_Kia_Carnival_LX_in_Silky_Silver%2C_front_left.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7b/2022_Kia_Carnival_LX_in_Silky_Silver%2C_rear_left.jpg/960px-2022_Kia_Carnival_LX_in_Silky_Silver%2C_rear_left.jpg',
        ],
        description:
            'MPV cỡ lớn chuẩn thương gia, cửa lùa điện thông minh, hàng ghế giữa cực kỳ êm ái cho chuyến đi xa.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Cửa sổ trời',
          'Camera hành trình',
          'Apple CarPlay / Android Auto',
        ],
        rules: const [
          'Không hút thuốc',
          'Không thú cưng',
          'Không ăn uống trên xe',
          'Giữ vệ sinh xe',
        ],
        diemDanhGia: 5.0,
        soDanhGia: 16,
      ),
      _vehicle(
        name: 'Honda City RS',
        brand: 'Honda',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '5.6L/100km',
        bienSo: '64A-167.28',
        giaThueNgay: 780000,
        address: 'Đường 2/9, P.1, TP. Vĩnh Long',
        lat: 10.2521,
        lng: 105.9635,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b9/2023_Honda_City_e-HEV_RS.jpg/960px-2023_Honda_City_e-HEV_RS.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6a/2026_Honda_City_e-HEV_RS_%281%2C_Rear%29.jpg/960px-2026_Honda_City_e-HEV_RS_%281%2C_Rear%29.jpg',
        ],
        description:
            'Sedan thể thao rộng nhất phân khúc B, có Honda Sensing, lẫy chuyển số vô lăng thú vị.',
        diemDanhGia: 4.9,
        soDanhGia: 35,
      ),
      _vehicle(
        name: 'Honda HR-V RS',
        brand: 'Honda',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '6.3L/100km',
        bienSo: '64A-248.62',
        giaThueNgay: 1050000,
        address: 'Đường Nguyễn Huệ nối dài, P.8, TP. Vĩnh Long',
        lat: 10.2312,
        lng: 105.9620,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f0/Honda_HR-V_RV4_1.5_RS_e-HEV_Sand_Khaki_Pearl_-_front.jpg/960px-Honda_HR-V_RV4_1.5_RS_e-HEV_Sand_Khaki_Pearl_-_front.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/ff/Honda_HRV_1.5_RS_HEV_Hybrid_2025_%2823%29.jpg/960px-Honda_HRV_1.5_RS_HEV_Hybrid_2025_%2823%29.jpg',
        ],
        description:
            'SUV lai coupe phong cách thể thao, ghế gập Magic Seat linh hoạt, cảm giác lái chắc chắn.',
        diemDanhGia: 4.8,
        soDanhGia: 21,
      ),
      _vehicle(
        name: 'Honda CR-V e:HEV RS',
        brand: 'Honda',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Hybrid',
        mucTieuThu: '4.6L/100km',
        bienSo: '64A-321.47',
        giaThueNgay: 1450000,
        address: 'Khu dân cư Tân Ngãi, TP. Vĩnh Long',
        lat: 10.2665,
        lng: 105.9505,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d1/2024_Honda_CR-V_2.0_RS_e-HEV_in_Meteoroid_Gray_Metallic%2C_front_right%2C_06-09-2024.jpg/960px-2024_Honda_CR-V_2.0_RS_e-HEV_in_Meteoroid_Gray_Metallic%2C_front_right%2C_06-09-2024.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7e/2024_Honda_CR-V_2.0_RS_e-HEV_in_Meteoroid_Gray_Metallic%2C_rear_right%2C_06-09-2024.jpg/960px-2024_Honda_CR-V_2.0_RS_e-HEV_in_Meteoroid_Gray_Metallic%2C_rear_right%2C_06-09-2024.jpg',
        ],
        description:
            'SUV Hybrid cao cấp đầu bảng của Honda, âm thanh Bose 12 loa, siêu tiết kiệm xăng trên đường trường.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Cửa sổ trời',
          'Camera hành trình',
        ],
        diemDanhGia: 5.0,
        soDanhGia: 13,
      ),
      _vehicle(
        name: 'Mazda CX-5 2.0 Premium',
        brand: 'Mazda',
        seats: 5,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Xăng',
        mucTieuThu: '6.9L/100km',
        bienSo: '64A-261.35',
        giaThueNgay: 1150000,
        address: 'Đường Tô Thị Huỳnh, P.1, TP. Vĩnh Long',
        lat: 10.2568,
        lng: 105.9749,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d3/2017_Mazda_CX-5_CDTi_2.2_Front.jpg/960px-2017_Mazda_CX-5_CDTi_2.2_Front.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/2017_Mazda_CX-5_CDTi_2.2_Rear.jpg/960px-2017_Mazda_CX-5_CDTi_2.2_Rear.jpg',
        ],
        description:
            'Thiết kế KODO sang trọng, HUD kính lái, nội thất da cao cấp và cách âm rất tốt.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Cửa sổ trời',
          'Apple CarPlay / Android Auto',
        ],
        diemDanhGia: 4.9,
        soDanhGia: 32,
      ),
      _vehicle(
        name: 'Ford Everest Titanium 4x2',
        brand: 'Ford',
        seats: 7,
        hopSo: 'Số tự động',
        loaiNhienLieu: 'Dầu',
        mucTieuThu: '7.6L/100km',
        bienSo: '64A-345.77',
        giaThueNgay: 1700000,
        address: 'Đường Phạm Hùng nối dài, P.9, TP. Vĩnh Long',
        lat: 10.2410,
        lng: 105.9488,
        imageUrls: const [
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/96/Ford_Everest_U704_2.0_Bi-Turbo_Titanium%2B_4x4_Absolute_Black_01.jpg/960px-Ford_Everest_U704_2.0_Bi-Turbo_Titanium%2B_4x4_Absolute_Black_01.jpg',
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fe/Ford_Everest_U704_2.0_Bi-Turbo_Titanium%2B_4x4_Absolute_Black_02.jpg/960px-Ford_Everest_U704_2.0_Bi-Turbo_Titanium%2B_4x4_Absolute_Black_02.jpg',
        ],
        description:
            'SUV 7 chỗ đậm chất cơ bắp Mỹ, đầm chắc an toàn vượt trội, nội thất màn hình dọc hiện đại.',
        amenities: const [
          'Bản đồ GPS',
          'Camera 360',
          'Thu phí tự động ETC',
          'Kết nối Bluetooth',
          'Sạc nhanh',
          'Cửa sổ trời',
          'Camera hành trình',
        ],
        diemDanhGia: 4.9,
        soDanhGia: 19,
      ),
    ];
  }

  /// Tự động cập nhật `danh_sach_anh` cho các xe mẫu hiện có trên Firestore
  /// nếu xe vẫn đang dùng ảnh placeholder `images.unsplash.com` hoặc trống.
  /// Không đụng vào xe đã được Admin tải ảnh riêng (ví dụ Cloudinary).
  static Future<int> dongBoAnhXeMauNeuCan() async {
    final db = FirebaseFirestore.instance;
    final vehiclesCol = db.collection(HangSoUngDung.bangPhuongTien);
    final existingSnap = await vehiclesCol.get();
    if (existingSnap.docs.isEmpty) return 0;

    final seedList = taoDanhSach30XeChuan();
    final byPlate = <String, List<String>>{};
    final byName = <String, List<String>>{};
    for (final v in seedList) {
      final urls = List<String>.from(v['danh_sach_anh'] as List);
      final plate = (v['bien_so'] ?? '').toString().trim().toUpperCase();
      final name = (v['ten_xe'] ?? '').toString().trim().toLowerCase();
      if (plate.isNotEmpty) byPlate[plate] = urls;
      if (name.isNotEmpty) byName[name] = urls;
    }

    WriteBatch batch = db.batch();
    int opCount = 0;
    int updated = 0;

    for (final doc in existingSnap.docs) {
      final data = doc.data();
      final rawUrls = data['danh_sach_anh'];
      final currentUrls = rawUrls is List
          ? rawUrls.map((e) => e.toString()).toList()
          : <String>[];
      final needsUpdate = currentUrls.isEmpty ||
          currentUrls.any(
            (u) => u.trim().isEmpty || u.contains('images.unsplash.com'),
          );
      if (!needsUpdate) continue;

      final plate = (data['bien_so'] ?? '').toString().trim().toUpperCase();
      final name = (data['ten_xe'] ?? '').toString().trim().toLowerCase();
      final matched = byPlate[plate] ?? byName[name];
      if (matched == null || matched.isEmpty) continue;

      batch.update(doc.reference, {'danh_sach_anh': matched});
      opCount++;
      updated++;
      if (opCount >= 400) {
        await batch.commit();
        batch = db.batch();
        opCount = 0;
      }
    }

    if (opCount > 0) {
      await batch.commit();
    }
    return updated;
  }

  /// Xóa dữ liệu xe cũ (mặc định giữ lại xe đang có chuyến thuê hoạt động trừ khi `forceDeleteAll = true`)
  /// và nạp mới bộ 30 xe chuẩn vào Firestore `vehicles`.
  static Future<({int deleted, int created, int keptRented})>
      lamMoiVaNap30XeChuan({bool forceDeleteAll = false}) async {
    final db = FirebaseFirestore.instance;
    final vehiclesCol = db.collection(HangSoUngDung.bangPhuongTien);

    final existingSnap = await vehiclesCol.get();
    final activeBookSnap = await db
        .collection(HangSoUngDung.bangDonDatXe)
        .where('trang_thai', isEqualTo: TrangThaiDon.dangThue)
        .get();

    final activeVehicleIds = activeBookSnap.docs
        .map((d) => (d.data()['ma_xe'] ?? '') as String)
        .where((id) => id.isNotEmpty)
        .toSet();

    final toDelete = <DocumentReference<Map<String, dynamic>>>[];
    int keptRented = 0;

    for (final doc in existingSnap.docs) {
      final status = doc.data()['trang_thai'] as String?;
      final isRented =
          status == TrangThaiXe.dangChoThue || activeVehicleIds.contains(doc.id);
      if (!forceDeleteAll && isRented) {
        keptRented++;
      } else {
        toDelete.add(doc.reference);
      }
    }

    final newVehicles = taoDanhSach30XeChuan();

    WriteBatch batch = db.batch();
    int opCount = 0;

    Future<void> commitIfNeeded() async {
      if (opCount >= 400) {
        await batch.commit();
        batch = db.batch();
        opCount = 0;
      }
    }

    for (final ref in toDelete) {
      batch.delete(ref);
      opCount++;
      await commitIfNeeded();
    }

    for (final v in newVehicles) {
      batch.set(vehiclesCol.doc(), v);
      opCount++;
      await commitIfNeeded();
    }

    if (opCount > 0) {
      await batch.commit();
    }

    return (
      deleted: toDelete.length,
      created: newVehicles.length,
      keptRented: keptRented,
    );
  }
}
