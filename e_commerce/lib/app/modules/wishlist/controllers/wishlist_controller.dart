
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/product_model.dart';
import '../../../data/repository/product_repository.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../home/controllers/home_controller.dart';

class WishlistController extends GetxController {
  final ProductRepository repository;
  final CartController cartController;

  WishlistController({
    required this.repository,
    required this.cartController,
  });

  final RxList<ProductModel> wishlistProducts = <ProductModel>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
  }

  void loadWishlist() {
    isLoading.value = true;

    try {
      wishlistProducts.assignAll(repository.getWishlist());
    } catch (e) {
      Get.snackbar(
        'Gagal Memuat Wishlist',
        'Data Wishlist tidak dapat dibaca.',
        snackPosition: SnackPosition.BOTTOM,
      );
      debugPrint('Gagal memuat Wishlist: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeFromWishlist(ProductModel product) async {
    try {
      await repository.removeFromWishlist(product.id);

      wishlistProducts.removeWhere(
        (item) => item.id == product.id,
      );

      _syncHomeFavorite(product.id, false);

      Get.snackbar(
        'Dihapus',
        '${product.name} dihapus dari Wishlist.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Menghapus',
        'Produk tidak berhasil dihapus dari Wishlist.',
        snackPosition: SnackPosition.BOTTOM,
      );
      debugPrint('Gagal menghapus Wishlist: $e');
    }
  }

  Future<void> clearWishlist() async {
    try {
      await repository.clearWishlist();

      wishlistProducts.clear();

      if (Get.isRegistered<HomeController>()) {
        final homeController = Get.find<HomeController>();
        final favoriteIds = homeController.favoriteIds.toList();

        for (final productId in favoriteIds) {
          homeController.setFavoriteState(productId, false);
        }
      }

      Get.snackbar(
        'Wishlist Dibersihkan',
        'Semua produk berhasil dihapus dari Wishlist.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Membersihkan',
        'Wishlist tidak berhasil dibersihkan.',
        snackPosition: SnackPosition.BOTTOM,
      );
      debugPrint('Gagal membersihkan Wishlist: $e');
    }
  }

  void _syncHomeFavorite(String productId, bool isFavorite) {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().setFavoriteState(
        productId,
        isFavorite,
      );
    }
  }

  void addToCart(ProductModel product) {
    cartController.addItem(product);
  }
}
