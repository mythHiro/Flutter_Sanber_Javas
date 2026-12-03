import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';
import '../models/cart_item_model.dart';
import 'hive_boxes.dart';

import '../models/order_item_model.dart';
import '../models/order_model.dart';

class StorageService extends GetxService {
  late SharedPreferences _prefs;

  final RxBool _isDarkMode = false.obs;

  static const String _themeKey = 'is_dark_mode';

  bool get isDarkMode => _isDarkMode.value;

  ThemeMode get themeMode =>
      _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  // Inisialisasi SharedPreferences dan Hive CE.
  Future<StorageService> init({bool initHive = true}) async {
    _prefs = await SharedPreferences.getInstance();
    _isDarkMode.value = _prefs.getBool(_themeKey) ?? false;

    if (initHive) {
      await Hive.initFlutter();
    }

    // Registrasi adapter ProductModel (typeId: 0).
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ProductModelAdapter());
    }

    // Registrasi adapter CartItemModel (typeId: 1).
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(CartItemModelAdapter());
    }

    // Registrasi adapter OrderItemModel (typeId: 2).
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(OrderItemModelAdapter());
    }

    // Registrasi adapter OrderModel (typeId: 3).
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(OrderModelAdapter());
    }

    // Membuka box katalog produk.
    if (!Hive.isBoxOpen(HiveBoxes.products)) {
      await Hive.openBox<ProductModel>(HiveBoxes.products);
    }

    // Membuka box Wishlist.
    if (!Hive.isBoxOpen(HiveBoxes.wishlist)) {
      await Hive.openBox<ProductModel>(HiveBoxes.wishlist);
    }

    // Membuka box Cart.
    if (!Hive.isBoxOpen(HiveBoxes.cart)) {
      await Hive.openBox<CartItemModel>(HiveBoxes.cart);
    }

    // Membuka box riwayat pesanan.
    if (!Hive.isBoxOpen(HiveBoxes.orders)) {
      await Hive.openBox<OrderModel>(HiveBoxes.orders);
    }

    return this;
  }

  // Mengubah tema sekaligus menyimpan preferensi pengguna.
  Future<void> toggleTheme() async {
    final newTheme = !_isDarkMode.value;

    await _prefs.setBool(_themeKey, newTheme);
    _isDarkMode.value = newTheme;
    Get.changeThemeMode(themeMode);

    Get.snackbar(
      newTheme ? 'Mode Gelap Diaktifkan' : 'Mode Terang Diaktifkan',
      newTheme
          ? 'Tampilan hemat daya dan nyaman untuk mata telah aktif.'
          : 'Tampilan cerah bersemangat telah aktif.',
      icon: Icon(
        newTheme ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
        color: newTheme ? const Color(0xFFFFC107) : Colors.white,
      ),
      backgroundColor: newTheme
          ? const Color(0xFF1E293B)
          : const Color(0xFF4F46E5),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
      borderRadius: 12,
    );
  }
}
