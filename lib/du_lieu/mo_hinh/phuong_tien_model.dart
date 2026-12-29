import '../../loi/hang_so/hang_so_ung_dung.dart';
class PhuongTienModel {
  static const List<String> tienNghiMacDinh = [
    'Bản đồ GPS',
    'Camera 360',
    'Thu phí tự động ETC',
    'Kết nối Bluetooth',
    'Sạc nhanh',
  ];
  static const List<String> quyDinhMacDinh = [
    'Không hút thuốc',
    'Không thú cưng',
  ];

  final String id;
  final String name;
  final String brand;
  final int seats;
  final String hopSo; // 'Số tự động' | 'Số sàn'
  final String loaiNhienLieu; // 'Xăng' | 'Dầu' | 'Điện' | 'Hybrid'
  final String mucTieuThu; // VD: '5.8L/100km'
  final String bienSo; // VD: '64A-128.45'
  final int giaThueNgay;
  final String address;
  final double lat;
  final double lng;
  final List<String> imageUrls;
  final String status; // 'available' | 'rented' | 'maintenance'
  final bool hienThiChoThue;
  final String description;
  final List<String> amenities;
  final List<String> rules;
  final String anhCaVet;
  final String anhDangKiem;
  final String anhBaoHiem;
  final double diemDanhGia;
  final int soDanhGia;
  final int soChuyen;

  int get soGiayToPhapLy => [
        anhCaVet,
        anhDangKiem,
        anhBaoHiem,
      ].where((u) => u.trim().isNotEmpty).length;

  PhuongTienModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.seats,
    required this.hopSo,
    required this.loaiNhienLieu,
    this.mucTieuThu = '6.0L/100km',
    this.bienSo = '64A-000.00',
    required this.giaThueNgay,
    required this.address,
    required this.lat,
    required this.lng,
    required this.imageUrls,
    this.status = TrangThaiXe.sanSang,
    this.hienThiChoThue = true,
    this.description = '',
    this.amenities = tienNghiMacDinh,
    this.rules = quyDinhMacDinh,
    this.anhCaVet = '',
    this.anhDangKiem = '',
    this.anhBaoHiem = '',
    this.diemDanhGia = 5.0,
    this.soDanhGia = 0,
    this.soChuyen = 0,
  });

  factory PhuongTienModel.tuMap(Map<String, dynamic> map, String id) {
    final reviews = (map['so_danh_gia'] ?? 0) as int;
    return PhuongTienModel(
      id: id,
      name: map['ten_xe'] ?? '',
      brand: map['hang_xe'] ?? '',
      seats: (map['so_cho'] ?? 4) as int,
      hopSo: map['hop_so'] ?? 'Số tự động',
      loaiNhienLieu: map['loai_nhien_lieu'] ?? 'Xăng',
      mucTieuThu: map['muc_tieu_thu'] ?? '6.0L/100km',
      bienSo: map['bien_so'] ?? '64A-128.45',
      giaThueNgay: (map['gia_thue_ngay'] ?? 0) as int,
      address: map['dia_chi'] ?? 'Phường 1, TP. Vĩnh Long',
      lat: (map['vi_do'] ?? 10.2537) * 1.0,
      lng: (map['kinh_do'] ?? 105.9722) * 1.0,
      imageUrls: List<String>.from(map['danh_sach_anh'] ?? []),
      status: map['trang_thai'] ?? TrangThaiXe.sanSang,
      hienThiChoThue: map['hien_thi_cho_thue'] ?? true,
      description: map['mo_ta'] ?? '',
      amenities: map.containsKey('tien_nghi')
          ? List<String>.from(map['tien_nghi'] ?? [])
          : List<String>.from(tienNghiMacDinh),
      rules: map.containsKey('quy_dinh')
          ? List<String>.from(map['quy_dinh'] ?? [])
          : List<String>.from(quyDinhMacDinh),
      anhCaVet: map['anh_ca_vet'] ?? '',
      anhDangKiem: map['anh_dang_kiem'] ?? '',
      anhBaoHiem: map['anh_bao_hiem'] ?? '',
      diemDanhGia: (map['diem_danh_gia'] ?? 5.0) * 1.0,
      soDanhGia: reviews,
      soChuyen: (map['so_chuyen'] ?? reviews) as int,
    );
  }

  Map<String, dynamic> sangMap() {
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
      'trang_thai': status,
      'hien_thi_cho_thue': hienThiChoThue,
      'mo_ta': description,
      'tien_nghi': amenities,
      'quy_dinh': rules,
      'anh_ca_vet': anhCaVet,
      'anh_dang_kiem': anhDangKiem,
      'anh_bao_hiem': anhBaoHiem,
      'diem_danh_gia': diemDanhGia,
      'so_danh_gia': soDanhGia,
      'so_chuyen': soChuyen,
    };
  }
}
