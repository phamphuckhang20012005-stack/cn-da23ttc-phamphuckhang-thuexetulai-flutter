import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();

  UserModel? _currentUser;
  bool _isLoading = true;
  String? _errorMessage;
  StreamSubscription? _profileSub;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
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
        _profileSub = _repo.watchUserProfile(firebaseUser.uid).listen((user) {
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

  Future<bool> loginDemo(DemoAccountPreset preset) async {
    try {
      _errorMessage = null;
      await _repo.loginDemo(preset);
      return true;
    } catch (e) {
      _errorMessage = 'Không thể đăng nhập tài khoản demo: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      _errorMessage = null;
      await _repo.register(
        fullName: fullName,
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

  Future<bool> updateProfile({
    required String fullName,
    required String phone,
    String? avatarUrl,
  }) async {
    if (_currentUser == null) return false;
    try {
      _errorMessage = null;
      await _repo.updateProfile(
        uid: _currentUser!.uid,
        fullName: fullName,
        phone: phone,
        avatarUrl: avatarUrl,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Không thể cập nhật hồ sơ: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    try {
      _errorMessage = null;
      await _repo.resetPassword(email);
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
