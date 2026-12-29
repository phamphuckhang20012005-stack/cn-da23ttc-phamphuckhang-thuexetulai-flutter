import 'package:cloud_firestore/cloud_firestore.dart';
import '../../loi/hang_so/hang_so_ung_dung.dart';

class DonDatXeModel {
  final String id;
  final String maXe;
  final String tenXe;
  final String anhXe;
  final String bienSoXe;
  final String maKhachHang;
  final String tenKhachHang;
  final String soDienThoaiKhach;
  final DateTime ngayNhanXe;
  final DateTime ngayTraXe;
  final int soNgayThue;
  final int giaThueNgay;
  final int tongTien;
  final int tienCoc;
  final String status;
  final String phuongThucThanhToan;
  final String hinhThucNhanXe;
  final String diaChiGiaoXe;
  final String notes;
  final bool daKyHopDong;
  final String tenChuKy;
  final DateTime? ngayKyHopDong;
  final String lyDoTuChoi;
  final bool daGuiCoc;
  final DateTime? ngayGuiCoc;
  final DateTime? ngayXacNhanCoc;
  final String lyDoTuChoiCoc;
  final bool daDanhGia;
  final DateTime createdAt;

  DonDatXeModel({
    required this.id,
    required this.maXe,
    required this.tenXe,
    required this.anhXe,
    this.bienSoXe = '',
    required this.maKhachHang,
    required this.tenKhachHang,
    this.soDienThoaiKhach = '',
    required this.ngayNhanXe,
    required this.ngayTraXe,
    required this.soNgayThue,
    this.giaThueNgay = 0,
    required this.tongTien,
    required this.tienCoc,
    required this.status,
    this.phuongThucThanhToan = 'VietQR MBBank',
    this.hinhThucNhanXe = 'Tại bãi xe TP. Vĩnh Long',
    this.diaChiGiaoXe = '',
    this.notes = '',
    this.daKyHopDong = false,
    this.tenChuKy = '',
    this.ngayKyHopDong,
    this.lyDoTuChoi = '',
    this.daGuiCoc = false,
    this.ngayGuiCoc,
    this.ngayXacNhanCoc,
    this.lyDoTuChoiCoc = '',
    this.daDanhGia = false,
    required this.createdAt,
  });

  int get soTienConLai => tongTien - tienCoc;

  factory DonDatXeModel.tuMap(Map<String, dynamic> map, String id) {
    final days = (map['so_ngay_thue'] ?? 1) as int;
    final total = (map['tong_tien'] ?? 0) as int;
    return DonDatXeModel(
      id: id,
      maXe: map['ma_xe'] ?? '',
      tenXe: map['ten_xe'] ?? '',
      anhXe: map['anh_xe'] ?? '',
      bienSoXe: map['bien_so_xe'] ?? '',
      maKhachHang: map['ma_khach_hang'] ?? '',
      tenKhachHang: map['ten_khach_hang'] ?? '',
      soDienThoaiKhach: map['so_dien_thoai_khach'] ?? '',
      ngayNhanXe: (map['ngay_nhan_xe'] as Timestamp?)?.toDate() ?? DateTime.now(),
      ngayTraXe: (map['ngay_tra_xe'] as Timestamp?)?.toDate() ?? DateTime.now(),
      soNgayThue: days,
      giaThueNgay: (map['gia_thue_ngay'] ?? (days > 0 ? total ~/ days : total)) as int,
      tongTien: total,
      tienCoc: (map['tien_coc'] ?? 0) as int,
      status: map['trang_thai'] ?? TrangThaiDon.choDuyet,
      phuongThucThanhToan: map['phuong_thuc_thanh_toan'] ?? 'VietQR MBBank',
      hinhThucNhanXe: map['hinh_thuc_nhan_xe'] ?? 'Tại bãi xe TP. Vĩnh Long',
      diaChiGiaoXe: map['dia_chi_giao_xe'] ?? '',
      notes: map['ghi_chu'] ?? '',
      daKyHopDong: map['da_ky_hop_dong'] ?? false,
      tenChuKy: map['ten_chu_ky'] ?? '',
      ngayKyHopDong: (map['ngay_ky_hop_dong'] as Timestamp?)?.toDate(),
      lyDoTuChoi: map['ly_do_tu_choi'] ?? '',
      daGuiCoc: map['da_gui_coc'] ?? false,
      ngayGuiCoc: (map['ngay_gui_coc'] as Timestamp?)?.toDate(),
      ngayXacNhanCoc: (map['ngay_xac_nhan_coc'] as Timestamp?)?.toDate(),
      lyDoTuChoiCoc: map['ly_do_tu_choi_coc'] ?? '',
      daDanhGia: map['da_danh_gia'] ?? false,
      createdAt: (map['ngay_tao'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> sangMap() {
    return {
      'ma_xe': maXe,
      'ten_xe': tenXe,
      'anh_xe': anhXe,
      'bien_so_xe': bienSoXe,
      'ma_khach_hang': maKhachHang,
      'ten_khach_hang': tenKhachHang,
      'so_dien_thoai_khach': soDienThoaiKhach,
      'ngay_nhan_xe': Timestamp.fromDate(ngayNhanXe),
      'ngay_tra_xe': Timestamp.fromDate(ngayTraXe),
      'so_ngay_thue': soNgayThue,
      'gia_thue_ngay': giaThueNgay,
      'tong_tien': tongTien,
      'tien_coc': tienCoc,
      'trang_thai': status,
      'phuong_thuc_thanh_toan': phuongThucThanhToan,
      'hinh_thuc_nhan_xe': hinhThucNhanXe,
      'dia_chi_giao_xe': diaChiGiaoXe,
      'ghi_chu': notes,
      'da_ky_hop_dong': daKyHopDong,
      'ten_chu_ky': tenChuKy,
      if (ngayKyHopDong != null)
        'ngay_ky_hop_dong': Timestamp.fromDate(ngayKyHopDong!),
      'ly_do_tu_choi': lyDoTuChoi,
      'da_gui_coc': daGuiCoc,
      if (ngayGuiCoc != null)
        'ngay_gui_coc': Timestamp.fromDate(ngayGuiCoc!),
      if (ngayXacNhanCoc != null)
        'ngay_xac_nhan_coc': Timestamp.fromDate(ngayXacNhanCoc!),
      'ly_do_tu_choi_coc': lyDoTuChoiCoc,
      'da_danh_gia': daDanhGia,
      'ngay_tao': Timestamp.fromDate(createdAt),
    };
  }
}
