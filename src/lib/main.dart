import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'loi/giao_dien/giao_dien_ung_dung.dart';
import 'firebase_options.dart';
import 'giao_dien/quan_ly_trang_thai/bo_quan_ly_xac_thuc.dart';
import 'giao_dien/man_hinh/quan_tri/man_hinh_don_thue_thong_ke_quan_tri.dart';
import 'giao_dien/man_hinh/quan_tri/man_hinh_trang_chu_quan_tri.dart';
import 'giao_dien/man_hinh/quan_tri/man_hinh_theo_doi_gps_quan_tri.dart';
import 'giao_dien/man_hinh/quan_tri/man_hinh_doi_xe_quan_tri.dart';
import 'giao_dien/man_hinh/xac_thuc/man_hinh_dang_nhap.dart';
import 'giao_dien/man_hinh/khach_hang/man_hinh_chuyen_thue_khach.dart';
import 'giao_dien/man_hinh/khach_hang/man_hinh_trang_chu_khach.dart';
import 'giao_dien/man_hinh/khach_hang/man_hinh_ho_so_khach.dart';
import 'giao_dien/man_hinh/khach_hang/man_hinh_tim_xe.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BoQuanLyXacThuc()),
      ],
      child: const UngDungDriveVN(),
    ),
  );
}

class UngDungDriveVN extends StatelessWidget {
  const UngDungDriveVN({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DriveVN · Thuê Xe Tự Lái',
      theme: GiaoDienUngDung.lightTheme,
      home: const CongXacThuc(),
    );
  }
}

class CongXacThuc extends StatelessWidget {
  const CongXacThuc({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<BoQuanLyXacThuc>();

    if (auth.dangTai) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (auth.nguoiDungHienTai == null) {
      return const ManHinhDangNhap();
    }
    if (auth.nguoiDungHienTai!.laQuanTri) {
      return const KhungQuanTri();
    }
    return const KhungKhachHang();
  }
}

class KhungKhachHang extends StatefulWidget {
  const KhungKhachHang({super.key});

  @override
  State<KhungKhachHang> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<KhungKhachHang> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      ManHinhTrangChuKhach(
        onOpenExplore: () => setState(() => _tab = 1),
        onOpenBookings: () => setState(() => _tab = 2),
      ),
      ManHinhTimXe(
        onBack: () => setState(() => _tab = 0),
      ),
      const ManHinhChuyenThueKhach(),
      const ManHinhHoSoKhach(),
    ];

    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: MauSacUngDung.border)),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Trang chủ',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: 'Tìm xe',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Chuyến',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Hồ sơ',
            ),
          ],
        ),
      ),
    );
  }
}

class KhungQuanTri extends StatefulWidget {
  const KhungQuanTri({super.key});

  @override
  State<KhungQuanTri> createState() => _AdminShellState();
}

class _AdminShellState extends State<KhungQuanTri> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      ManHinhTrangChuQuanTri(onSwitchTab: (i) => setState(() => _tab = i)),
      const ManHinhDoiXeQuanTri(),
      const ManHinhTheoDoiGpsQuanTri(),
      const ManHinhDonThueQuanTri(),
      const ManHinhThongKeQuanTri(),
    ];

    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: MauSacUngDung.border)),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Trang chủ',
            ),
            NavigationDestination(
              icon: Icon(Icons.directions_car_outlined),
              selectedIcon: Icon(Icons.directions_car_rounded),
              label: 'Đội xe',
            ),
            NavigationDestination(
              icon: Icon(Icons.near_me_outlined),
              selectedIcon: Icon(Icons.near_me_rounded),
              label: 'Theo dõi',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded),
              label: 'Đơn thuê',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: 'Thống kê',
            ),
          ],
        ),
      ),
    );
  }
}
