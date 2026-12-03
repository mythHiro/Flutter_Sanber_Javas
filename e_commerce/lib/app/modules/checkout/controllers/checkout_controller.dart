import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../cart/controllers/cart_controller.dart';
import '../../../routes/app_pages.dart';

class CheckoutController extends GetxController {
  final CartController cartController;

  CheckoutController({required this.cartController});

  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController addressController;
  late final TextEditingController couponController;

  final selectedCourier = 'jne'.obs;
  final selectedPaymentMethod = 0.obs;

  final appliedCoupon = ''.obs;
  final discount = 0.obs;
  final isProcessing = false.obs;

  static const int taxRate = 11;
  static const int couponDiscount = 25000;

  int get subtotal => cartController.subtotal;

  int get totalItems => cartController.totalItems;

  int get tax => (subtotal * taxRate / 100).round();

  int get shippingCost {
    if (cartController.items.isEmpty) return 0;

    switch (selectedCourier.value) {
      case 'sicepat':
        return 22000;
      case 'gosend':
        return 35000;
      case 'jne':
      default:
        return 25000;
    }
  }

  String get courierName {
    switch (selectedCourier.value) {
      case 'sicepat':
        return 'SiCepat';
      case 'gosend':
        return 'GoSend';
      case 'jne':
      default:
        return 'JNE';
    }
  }

  int get totalAmount {
    final result = subtotal + tax + shippingCost - discount.value;
    return result < 0 ? 0 : result;
  }

  @override
  void onInit() {
    super.onInit();

    nameController = TextEditingController();
    phoneController = TextEditingController();
    addressController = TextEditingController();
    couponController = TextEditingController();
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama penerima wajib diisi';
    }

    if (value.trim().length < 3) {
      return 'Nama minimal 3 karakter';
    }

    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor WhatsApp wajib diisi';
    }

    final phone = value.trim().replaceAll(RegExp(r'[\s-]'), '');

    final phoneRegex = RegExp(r'^(?:\+62|62|0)8[0-9]{8,11}$');

    if (!phoneRegex.hasMatch(phone)) {
      return 'Masukkan nomor WhatsApp yang valid';
    }

    return null;
  }

  String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Alamat pengiriman wajib diisi';
    }

    if (value.trim().length < 10) {
      return 'Alamat terlalu singkat';
    }

    return null;
  }

  void selectCourier(String courier) {
    selectedCourier.value = courier;
  }

  void selectPaymentMethod(int index) {
    selectedPaymentMethod.value = index;
  }

  void applyCoupon() {
    final code = couponController.text.trim().toUpperCase();

    if (code.isEmpty) {
      Get.snackbar(
        'Kupon Kosong',
        'Masukkan kode kupon terlebih dahulu.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (code == 'SMKBISA' || code == 'KICKS10') {
      appliedCoupon.value = code;
      discount.value = couponDiscount;

      Get.snackbar(
        'Kupon Berhasil!',
        'Diskon Rp 25.000 berhasil diterapkan.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'Kupon Tidak Valid',
        'Kode kupon yang kamu masukkan tidak ditemukan.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void removeCoupon() {
    appliedCoupon.value = '';
    discount.value = 0;
    couponController.clear();
  }

  String formatRupiah(int amount) {
    final formatted = amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  Future<void> placeOrder() async {
    if (isProcessing.value) return;

    if (formKey.currentState?.validate() != true) {
      return;
    }

    if (cartController.items.isEmpty) {
      Get.snackbar(
        'Keranjang Kosong',
        'Tambahkan produk sebelum melakukan checkout.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isProcessing.value = true;

    try {
      // Simulasi pemrosesan pesanan.
      await Future.delayed(const Duration(milliseconds: 700));

      // Kosongkan keranjang setelah pesanan diproses.
      await cartController.clearCart();

      Get.offAllNamed(Routes.ORDERS);

      Get.snackbar(
        'Pesanan Berhasil!',
        'Pesananmu berhasil dibuat. Terima kasih sudah berbelanja!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Checkout Gagal',
        'Terjadi kesalahan saat memproses pesanan.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isProcessing.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    couponController.dispose();

    super.onClose();
  }
}
