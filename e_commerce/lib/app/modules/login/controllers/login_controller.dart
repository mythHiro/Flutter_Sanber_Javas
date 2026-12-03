import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/data/local/auth_service.dart';
import 'package:e_commerce/app/routes/app_pages.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  final isPasswordHidden = true.obs;
  final isLoading = false.obs;
  final rememberMe = true.obs;

  @override
  void onInit() {
    super.onInit();

    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Alamat email wajib diisi';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }

    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi';
    }

    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }

    if (!RegExp(r'\d').hasMatch(value)) {
      return 'Kata sandi harus mengandung minimal 1 angka (0-9)';
    }

    return null;
  }

  void togglePasswordVisibility() {
    isPasswordHidden.toggle();
  }

  Future<void> login() async {
    if (isLoading.value) return;

    if (formKey.currentState?.validate() != true) {
      return;
    }

    isLoading.value = true;

    try {
      // Simulasi proses login.
      await Future.delayed(const Duration(seconds: 1));

      // Simpan status autentikasi.
      final authService = Get.find<AuthService>();
      await authService.login();

      // Ambil halaman tujuan sebelum menghapus redirect route.
      final String? targetRoute = authService.redirectRoute;

      // Bersihkan redirect route setelah berhasil diambil.
      await authService.clearRedirectRoute();

      Get.snackbar(
        'Berhasil Masuk',
        'Selamat datang kembali di KicksStore!',
        snackPosition: SnackPosition.BOTTOM,
      );

      // Kembali ke halaman yang sebelumnya ingin dibuka.
      if (targetRoute != null && targetRoute.isNotEmpty) {
        Get.offAllNamed(targetRoute);
      } else {
        Get.offAllNamed(Routes.HOME);
      }
    } catch (error) {
      Get.snackbar(
        'Login Gagal',
        'Terjadi kesalahan saat memproses login.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();

    super.onClose();
  }
}
