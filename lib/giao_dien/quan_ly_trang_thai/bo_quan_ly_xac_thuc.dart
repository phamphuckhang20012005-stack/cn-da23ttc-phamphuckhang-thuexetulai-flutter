import 'dart:async';
import 'package:flutter/material.dart';
import '../../du_lieu/mo_hinh/nguoi_dung_model.dart';
import '../../du_lieu/kho_du_lieu/kho_xac_thuc.dart';

class BoQuanLyXacThuc extends ChangeNotifier {
  final KhoXacThuc _repo = KhoXacThuc();

  NguoiDungModel? _currentUser;
  bool _isLoading = true;
  String? _errorMessage;
  StreamSubscription? _profileSub;

  NguoiDungModel? get nguoiDungHienTai => _currentUser;
  bool get dangTai => _isLoading;
  String? get thongBaoLoi => _errorMessage;

  BoQuanLyXacThuc() {
    _init();
  }

  void _init() {
    _repo.authStateChanges.listen((firebaseUser) {
      _profileSub?.cancel();
      if (firebaseUser == null) {
        _currentUser = null;
        _isLoading = false;
        notifyListeners();
      } else {
        _isLoading = true;
        notifyListeners();
        _profileSub = _repo.theoDoiHoSoNguoiDung(firebaseUser.uid).listen((user) {
          _currentUser = user;
          _isLoading = false;
          notifyListeners();
        });
      }
    });
  }

  Future<bool> login(String email, String password) async {
    try {
      _errorMessage = null;
      await _repo.login(email, password);
      return true;
    } catch (e) {
      _errorMessage = 'Sai email hoặc mật khẩu.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> dangNhapMau(TaiKhoanMau preset) async {
    try {
      _errorMessage = null;
      await _repo.dangNhapMau(preset);
      return true;
    } catch (e) {
      _errorMessage = 'Không thể đăng nhập tài khoản demo: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String hoTen,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      _errorMessage = null;
      await _repo.register(
        hoTen: hoTen,
        email: email,
        phone: phone,
        password: password,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Đăng ký thất bại: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> capNhatHoSo({
    required String hoTen,
    required String phone,
    String? anhDaiDien,
  }) async {
    if (_currentUser == null) return false;
    try {
      _errorMessage = null;
      await _repo.capNhatHoSo(
        uid: _currentUser!.uid,
        hoTen: hoTen,
        phone: phone,
        anhDaiDien: anhDaiDien,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Không thể cập nhật hồ sơ: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> datLaiMatKhau(String email) async {
    try {
      _errorMessage = null;
      await _repo.datLaiMatKhau(email);
      return true;
    } catch (e) {
      _errorMessage = 'Không thể gửi email đặt lại mật khẩu.';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() => _repo.logout();

  @override
  void dispose() {
    _profileSub?.cancel();
    super.dispose();
  }
}
