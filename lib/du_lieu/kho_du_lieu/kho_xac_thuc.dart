import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../loi/hang_so/hang_so_ung_dung.dart';
import '../mo_hinh/nguoi_dung_model.dart';
import '../du_lieu_mau/du_lieu_xe_mau.dart';

class TaiKhoanMau {
  final String id;
  final String label;
  final String subtitle;
  final String email;
  final String password;
  final String hoTen;
  final String phone;
  final String role;
  final String trangThaiKyc;
  final String soCccd;
  final String soGplx;
  final String hangGplx;

  const TaiKhoanMau({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.email,
    required this.password,
    required this.hoTen,
    required this.phone,
    required this.role,
    required this.trangThaiKyc,
    this.soCccd = '',
    this.soGplx = '',
    this.hangGplx = 'B2',
  });
}

class KhoXacThuc {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const List<TaiKhoanMau> demoPresets = [
    TaiKhoanMau(
      id: 'demo_customer_kyc',
      label: 'Khách đã KYC',
      subtitle: 'Phạm Phúc Khang · Đã duyệt GPLX B2',
      email: 'khach.kyc@drivevn.vn',
      password: 'Password123!',
      hoTen: 'Phạm Phúc Khang',
      phone: '0334695903',
      role: VaiTroNguoiDung.khachHang,
      trangThaiKyc: TrangThaiKyc.daDuyet,
      soCccd: '086205001234',
      soGplx: '860241009876',
      hangGplx: 'B2',
    ),
    TaiKhoanMau(
      id: 'demo_customer_new',
      label: 'Khách chưa KYC',
      subtitle: 'Nguyễn Minh Tuấn · Cần xác thực giấy tờ',
      email: 'khach.moi@drivevn.vn',
      password: 'Password123!',
      hoTen: 'Nguyễn Minh Tuấn',
      phone: '0918456789',
      role: VaiTroNguoiDung.khachHang,
      trangThaiKyc: TrangThaiKyc.chuaXacThuc,
    ),
    TaiKhoanMau(
      id: 'demo_admin',
      label: 'Quản trị viên (Admin)',
      subtitle: 'Điều hành đội xe & duyệt hồ sơ',
      email: 'admin@drivevn.vn',
      password: 'Password123!',
      hoTen: 'Quản trị viên DriveVN',
      phone: '0334695903',
      role: VaiTroNguoiDung.quanTri,
      trangThaiKyc: TrangThaiKyc.daDuyet,
    ),
  ];

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentFirebaseUser => _auth.currentUser;

  Future<NguoiDungModel?> getUserProfile(String uid) async {
    final doc = await _db.collection(HangSoUngDung.bangNguoiDung).doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return NguoiDungModel.tuMap(doc.data()!, doc.id);
  }

  Stream<NguoiDungModel?> theoDoiHoSoNguoiDung(String uid) {
    return _db
        .collection(HangSoUngDung.bangNguoiDung)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.data() != null ? NguoiDungModel.tuMap(doc.data()!, doc.id) : null);
  }

  Future<NguoiDungModel> register({
    required String hoTen,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    final user = NguoiDungModel(
      uid: cred.user!.uid,
      hoTen: hoTen.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: VaiTroNguoiDung.khachHang,
      trangThaiKyc: TrangThaiKyc.chuaXacThuc,
      createdAt: DateTime.now(),
    );
    await _db.collection(HangSoUngDung.bangNguoiDung).doc(user.uid).set(user.sangMap());
    return user;
  }

  Future<void> login(String email, String password) async {
    final cleanEmail = email.trim();
    final cleanPassword = password.trim();
    final matched = demoPresets
        .where(
          (p) =>
              p.email.toLowerCase() == cleanEmail.toLowerCase() &&
              p.password == cleanPassword,
        )
        .firstOrNull;
    if (matched != null) {
      await dangNhapMau(matched);
      return;
    }
    await _auth.signInWithEmailAndPassword(
      email: cleanEmail,
      password: cleanPassword,
    );
  }

  /// Đăng nhập nhanh tài khoản Demo (tự động khởi tạo tài khoản & dữ liệu mẫu nếu chưa có)
  Future<void> dangNhapMau(TaiKhoanMau preset) async {
    UserCredential cred;
    try {
      cred = await _auth.signInWithEmailAndPassword(
        email: preset.email,
        password: preset.password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'invalid-credential' ||
          e.code == 'INVALID_LOGIN_CREDENTIALS') {
        cred = await _auth.createUserWithEmailAndPassword(
          email: preset.email,
          password: preset.password,
        );
      } else {
        rethrow;
      }
    }

    final uid = cred.user!.uid;
    final userRef = _db.collection(HangSoUngDung.bangNguoiDung).doc(uid);
    final snap = await userRef.get();
    if (!snap.exists) {
      final hasKyc = preset.trangThaiKyc == TrangThaiKyc.daDuyet &&
          preset.role == VaiTroNguoiDung.khachHang;
      final user = NguoiDungModel(
        uid: uid,
        hoTen: preset.hoTen,
        email: preset.email,
        phone: preset.phone,
        role: preset.role,
        trangThaiKyc: preset.trangThaiKyc,
        soCccd: preset.soCccd,
        soGplx: preset.soGplx,
        hangGplx: preset.hangGplx,
        daTaiCccd: hasKyc,
        daTaiGplx: hasKyc,
        createdAt: DateTime.now(),
      );
      await userRef.set(user.sangMap());
    }

    if (preset.role == VaiTroNguoiDung.quanTri) {
      await _ensureDemoVehiclesSeeded();
    }
  }

  Future<void> _ensureDemoVehiclesSeeded() async {
    final existing = await _db.collection(HangSoUngDung.bangPhuongTien).limit(1).get();
    if (existing.docs.isNotEmpty) {
      await DuLieuXeMau.dongBoAnhXeMauNeuCan();
      return;
    }

    final demoVehicles = DuLieuXeMau.taoDanhSach30XeChuan();
    final batch = _db.batch();
    for (final v in demoVehicles) {
      final ref = _db.collection(HangSoUngDung.bangPhuongTien).doc();
      batch.set(ref, v);
    }
    await batch.commit();
  }

  Future<void> capNhatHoSo({
    required String uid,
    required String hoTen,
    required String phone,
    String? anhDaiDien,
  }) async {
    final data = <String, dynamic>{
      'ho_ten': hoTen.trim(),
      'so_dien_thoai': phone.trim(),
    };
    if (anhDaiDien != null && anhDaiDien.isNotEmpty) {
      data['anh_dai_dien'] = anhDaiDien;
    }
    await _db.collection(HangSoUngDung.bangNguoiDung).doc(uid).update(data);
  }

  Future<void> datLaiMatKhau(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
