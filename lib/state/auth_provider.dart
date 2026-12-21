import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService? _authService;
  final FirestoreService? _firestoreService;
  final bool firebaseEnabled;

  StreamSubscription<User?>? _authSub;
  User? _user;
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  AuthProvider({
    AuthService? authService,
    FirestoreService? firestoreService,
    this.firebaseEnabled = true,
  })  : _authService = firebaseEnabled ? (authService ?? AuthService()) : null,
        _firestoreService =
            firebaseEnabled ? (firestoreService ?? FirestoreService()) : null {
    if (firebaseEnabled && _authService != null) {
      _listenAuthState();
    } else {
      _isInitialized = true;
    }
  }

  void _listenAuthState() {
    try {
      _user = _authService!.currentUser;
      _authSub = _authService.authStateChanges.listen(
        (user) {
          _user = user;
          _isInitialized = true;
          _safeNotify();
        },
        onError: (Object error) {
          _isInitialized = true;
          _errorMessage = error.toString();
          _safeNotify();
        },
      );
    } catch (e) {
      _isInitialized = true;
      _errorMessage = 'Gagal terhubung ke Firebase Auth: $e';
    }
  }

  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  String? get userId => _user?.uid;
  String? get userEmail => _user?.email;
  String? get userName {
    final display = _user?.displayName?.trim();
    if (display != null && display.isNotEmpty) return display;
    final email = _user?.email;
    if (email != null && email.contains('@')) return email.split('@').first;
    return null;
  }

  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      _safeNotify();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    if (!firebaseEnabled || _authService == null) {
      _errorMessage = 'Firebase Auth belum aktif pada mode pratinjau ini.';
      _safeNotify();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final user = await _authService.signIn(email: email, password: password);
      _user = user;
      _isLoading = false;
      _safeNotify();
      return user != null;
    } on FirebaseAuthException catch (e) {
      _errorMessage = AuthService.mapAuthError(e);
      _isLoading = false;
      _safeNotify();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal masuk: $e';
      _isLoading = false;
      _safeNotify();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!firebaseEnabled || _authService == null) {
      _errorMessage = 'Firebase Auth belum aktif pada mode pratinjau ini.';
      _safeNotify();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final user = await _authService.register(
        name: name,
        email: email,
        password: password,
      );
      _user = user;

      if (user != null && _firestoreService != null) {
        try {
          await _firestoreService.saveUserProfile(
            uid: user.uid,
            name: name,
            email: email,
          );
        } catch (e) {
          debugPrint('Profil Firestore akan disinkronkan ulang nanti: $e');
        }
      }

      _isLoading = false;
      _safeNotify();
      return user != null;
    } on FirebaseAuthException catch (e) {
      _errorMessage = AuthService.mapAuthError(e);
      _isLoading = false;
      _safeNotify();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal mendaftar: $e';
      _isLoading = false;
      _safeNotify();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      await _authService?.signOut();
      _user = null;
    } catch (e) {
      _errorMessage = 'Gagal keluar: $e';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _authSub?.cancel();
    super.dispose();
  }
}