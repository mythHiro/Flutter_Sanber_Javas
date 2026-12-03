import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends GetxService {
  static const String _redirectRouteKey = 'redirect_route';

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  late SharedPreferences _prefs;
  StreamSubscription<User?>? _authSubscription;

  final Rxn<User> currentUser = Rxn<User>();
  final RxBool isLoggedIn = false.obs;

  String? _redirectRoute;

  User? get user => currentUser.value;
  String? get uid => currentUser.value?.uid;
  String? get email => currentUser.value?.email;

  String? get redirectRoute =>
      _redirectRoute ?? _prefs.getString(_redirectRouteKey);

  Future<AuthService> init() async {
    _prefs = await SharedPreferences.getInstance();

    // Ambil sesi Firebase yang masih aktif.
    currentUser.value = _firebaseAuth.currentUser;
    isLoggedIn.value = currentUser.value != null;

    // Pantau perubahan status autentikasi secara realtime.
    _authSubscription = _firebaseAuth.authStateChanges().listen((user) {
      currentUser.value = user;
      isLoggedIn.value = user != null;
    });

    _redirectRoute = _prefs.getString(_redirectRouteKey);

    return this;
  }

  Future<UserCredential> register({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    await clearRedirectRoute();
  }

  Future<void> saveRedirectRoute(String route) async {
    _redirectRoute = route;
    await _prefs.setString(_redirectRouteKey, route);
  }

  Future<void> clearRedirectRoute() async {
    _redirectRoute = null;
    await _prefs.remove(_redirectRouteKey);
  }

  static String getAuthErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan gunakan email lain.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan password yang lebih kuat.';
      case 'user-not-found':
        return 'Akun dengan email tersebut tidak ditemukan.';
      case 'wrong-password':
        return 'Password yang kamu masukkan salah.';
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Periksa jaringanmu.';
      case 'operation-not-allowed':
        return 'Metode autentikasi belum diaktifkan di Firebase.';
      default:
        return 'Terjadi kesalahan autentikasi. Silakan coba lagi.';
    }
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }
}
