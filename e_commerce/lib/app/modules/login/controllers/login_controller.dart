import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/data/local/auth_service.dart';
import 'package:e_commerce/app/routes/app_pages.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final isPasswordHidden = true.obs;
  final isLoading = false.obs;
  final rememberMe = true.obs;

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

  Future<void> login({required String email, required String password}) async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      final authService = Get.find<AuthService>();

      await authService.login(email: email.trim(), password: password);

      final targetRoute = authService.redirectRoute;
      await authService.clearRedirectRoute();

      Get.snackbar(
        'Berhasil Masuk',
        'Selamat datang kembali di KicksStore!',
        snackPosition: SnackPosition.BOTTOM,
      );

      if (targetRoute != null && targetRoute.isNotEmpty) {
        Get.offAllNamed(targetRoute);
      } else {
        Get.offAllNamed(Routes.HOME);
      }
    } on FirebaseAuthException catch (error) {
      Get.snackbar(
        'Login Gagal',
        AuthService.getAuthErrorMessage(error),
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Login Gagal',
        'Terjadi kesalahan. Silakan coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
