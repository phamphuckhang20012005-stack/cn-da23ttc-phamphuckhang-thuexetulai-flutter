import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';
import '../seeds/vehicle_seed_data.dart';

class DemoAccountPreset {
  final String id;
  final String label;
  final String subtitle;
  final String email;
  final String password;
  final String fullName;
  final String phone;
  final String role;
  final String kycStatus;
  final String cccdNumber;
  final String gplxNumber;
  final String gplxClass;

  const DemoAccountPreset({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.email,
    required this.password,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.kycStatus,
    this.cccdNumber = '',
    this.gplxNumber = '',
    this.gplxClass = 'B2',
  });
}

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const List<DemoAccountPreset> demoPresets = [
    DemoAccountPreset(
      id: 'demo_customer_kyc',
      label: 'Khách đã KYC',
      subtitle: 'Phạm Phúc Khang · Đã duyệt GPLX B2',
      email: 'khach.kyc@drivevn.vn',
      password: 'Password123!',
      fullName: 'Phạm Phúc Khang',
      phone: '0334695903',
      role: UserRole.customer,
      kycStatus: KycStatus.approved,
      cccdNumber: '086205001234',
      gplxNumber: '860241009876',
      gplxClass: 'B2',
    ),
    DemoAccountPreset(
      id: 'demo_customer_new',
      label: 'Khách chưa KYC',
      subtitle: 'Nguyễn Minh Tuấn · Cần xác thực giấy tờ',
      email: 'khach.moi@drivevn.vn',
      password: 'Password123!',
      fullName: 'Nguyễn Minh Tuấn',
      phone: '0918456789',
      role: UserRole.customer,
      kycStatus: KycStatus.unverified,
    ),
    DemoAccountPreset(
      id: 'demo_admin',
      label: 'Quản trị viên (Admin)',
      subtitle: 'Điều hành đội xe & duyệt hồ sơ',
      email: 'admin@drivevn.vn',
      password: 'Password123!',
      fullName: 'Quản trị viên DriveVN',
      phone: '0334695903',
      role: UserRole.admin,
      kycStatus: KycStatus.approved,
    ),
  ];

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentFirebaseUser => _auth.currentUser;

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _db.collection(AppConstants.colUsers).doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  Stream<UserModel?> watchUserProfile(String uid) {
    return _db
        .collection(AppConstants.colUsers)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.data() != null ? UserModel.fromMap(doc.data()!, doc.id) : null);
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    final user = UserModel(
      uid: cred.user!.uid,
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: UserRole.customer,
      kycStatus: KycStatus.unverified,
      createdAt: DateTime.now(),
    );
    await _db.collection(AppConstants.colUsers).doc(user.uid).set(user.toMap());
    return user;
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  /// Đăng nhập nhanh tài khoản Demo (tự động khởi tạo tài khoản & dữ liệu mẫu nếu chưa có)
  Future<void> loginDemo(DemoAccountPreset preset) async {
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
    final userRef = _db.collection(AppConstants.colUsers).doc(uid);
    final snap = await userRef.get();
    if (!snap.exists) {
      final hasKyc = preset.kycStatus == KycStatus.approved &&
          preset.role == UserRole.customer;
      final user = UserModel(
        uid: uid,
        fullName: preset.fullName,
        email: preset.email,
        phone: preset.phone,
        role: preset.role,
        kycStatus: preset.kycStatus,
        cccdNumber: preset.cccdNumber,
        gplxNumber: preset.gplxNumber,
        gplxClass: preset.gplxClass,
        cccdUploaded: hasKyc,
        gplxUploaded: hasKyc,
        createdAt: DateTime.now(),
      );
      await userRef.set(user.toMap());
    }

    await _ensureDemoVehiclesSeeded();
  }

  Future<void> _ensureDemoVehiclesSeeded() async {
    final existing = await _db.collection(AppConstants.colVehicles).limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final demoVehicles = VehicleSeedData.buildStandard30Vehicles();
    final batch = _db.batch();
    for (final v in demoVehicles) {
      final ref = _db.collection(AppConstants.colVehicles).doc();
      batch.set(ref, v);
    }
    await batch.commit();
  }

  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String phone,
    String? avatarUrl,
  }) async {
    final data = <String, dynamic>{
      'fullName': fullName.trim(),
      'phone': phone.trim(),
    };
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      data['avatarUrl'] = avatarUrl;
    }
    await _db.collection(AppConstants.colUsers).doc(uid).update(data);
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
