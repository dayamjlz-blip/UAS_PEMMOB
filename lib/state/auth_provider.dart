import 'package:flutter/foundation.dart';

/// Kerangka state autentikasi untuk DapurKos.
/// Minggu 1: memakai mode simulasi lokal agar alur Login/Register/Logout bisa diuji
/// tanpa menghambat demo API & SQLite offline.
/// Minggu 2: sambungkan penuh ke Firebase Authentication & Firestore users/{uid}.
class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _userId;
  String? _userName;
  String? _userEmail;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get userId => _userId;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 450));

    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      _errorMessage = 'Format email tidak valid.';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    if (password.length < 6) {
      _errorMessage = 'Kata sandi minimal 6 karakter.';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    // TODO(Minggu 2): Ganti simulasi ini dengan AuthService.signIn().
    _isLoggedIn = true;
    _userId = 'demo_local_uid';
    _userEmail = cleanEmail;
    _userName = cleanEmail.split('@').first;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 450));

    final cleanName = name.trim();
    final cleanEmail = email.trim();

    if (cleanName.isEmpty) {
      _errorMessage = 'Nama lengkap wajib diisi.';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      _errorMessage = 'Format email tidak valid.';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    if (password.length < 6) {
      _errorMessage = 'Kata sandi minimal 6 karakter.';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    // TODO(Minggu 2): Ganti simulasi ini dengan AuthService.register()
    // dan simpan dokumen profil awal ke Firestore users/{uid}.
    _isLoggedIn = true;
    _userId = 'demo_local_uid';
    _userName = cleanName;
    _userEmail = cleanEmail;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    // TODO(Minggu 2): Panggil AuthService.signOut().
    _isLoggedIn = false;
    _userId = null;
    _userName = null;
    _userEmail = null;
    _errorMessage = null;
    notifyListeners();
  }
}