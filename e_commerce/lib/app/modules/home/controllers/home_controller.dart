
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/result.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repository/product_repository.dart';

class HomeController extends GetxController {
  final ProductRepository repository;

  HomeController({required this.repository});

  // Katalog fallback ketika API dan cache belum tersedia.
  final RxList<ProductModel> products = <ProductModel>[
    const ProductModel(
      id: 'nike-air-jordan-1-retro-high',
      name: 'Nike Air Jordan 1 Retro High',
      category: 'Basketball',
      price: 2499000,
      rating: 4.9,
      imageUrl:
          'https://images.unsplash.com/photo-1552346154-21d32810aba3?w=500&q=80',
    ),
    const ProductModel(
      id: 'nike-air-force-1-07-triple-white',
      name: 'Nike Air Force 1 07 Triple White',
      category: 'Lifestyle',
      price: 1549000,
      rating: 4.8,
      imageUrl:
          'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=500&q=80',
    ),
    const ProductModel(
      id: 'adidas-ultraboost-light-running',
      name: 'Adidas Ultraboost Light Running',
      category: 'Running',
      price: 2899000,
      rating: 4.7,
      imageUrl:
          'https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?w=500&q=80',
    ),
    const ProductModel(
      id: 'puma-suede-classic-xxi-black',
      name: 'Puma Suede Classic XXI Black',
      category: 'Casual',
      price: 1099000,
      rating: 4.6,
      imageUrl:
          'https://images.unsplash.com/photo-1608231387042-66d1773070a5?w=500&q=80',
    ),
    const ProductModel(
      id: 'new-balance-574-core-grey',
      name: 'New Balance 574 Core Grey',
      category: 'Lifestyle',
      price: 1499000,
      rating: 4.8,
      imageUrl:
          'https://images.unsplash.com/photo-1539185441755-769473a23570?w=500&q=80',
    ),
    const ProductModel(
      id: 'vans-old-skool-classic-skate',
      name: 'Vans Old Skool Classic Skate',
      category: 'Skate',
      price: 999000,
      rating: 4.7,
      imageUrl:
          'https://images.unsplash.com/photo-1525966222134-fcfa99b8ae77?w=500&q=80',
    ),
  ].obs;

  final List<String> categories = [
    'Semua',
    'Lifestyle',
    'Running',
    'Basketball',
    'Skate',
    'Casual',
  ];

  final selectedCategory = 'Semua'.obs;
  final favoriteIds = <String>{}.obs;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  // Muat Wishlist terlebih dahulu sebelum mengambil katalog.
  Future<void> _initialize() async {
    await loadWishlist();
    await fetchProducts();
  }

  // Sinkronkan status favorit dari penyimpanan lokal.
  Future<void> loadWishlist() async {
    try {
      final wishlist = repository.getWishlist();

      favoriteIds.assignAll(
        wishlist.map((product) => product.id),
      );

      _syncProductFavoriteStates();
    } catch (e) {
      debugPrint('Gagal memuat Wishlist: $e');
    }
  }

  Future<void> fetchProducts() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await repository.fetchProducts();

      if (result is Success<List<ProductModel>, String>) {
        final fetchedProducts = result.data;

        if (fetchedProducts.isNotEmpty) {
          products.assignAll(
            fetchedProducts.map(
              (product) => product.copyWith(
                isFavorite: favoriteIds.contains(product.id),
              ),
            ),
          );
        }

        if (repository.lastFetchUsedCache) {
          Get.snackbar(
            'Mode Offline',
            'Koneksi server tidak tersedia. Katalog dari penyimpanan lokal ditampilkan.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
            icon: const Icon(Icons.cloud_off, color: Colors.white),
          );
        } else if (fetchedProducts.isNotEmpty) {
          Get.snackbar(
            'Katalog Berhasil Diperbarui',
            'Berhasil mengambil ${fetchedProducts.length} produk dari server!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
            icon: const Icon(Icons.cloud_done, color: Colors.white),
          );
        }
      } else if (result is Failure<List<ProductModel>, String>) {
        errorMessage.value = result.error;

        if (products.isNotEmpty) {
          Get.snackbar(
            'Mode Offline',
            'Koneksi server terputus. Katalog fallback ditampilkan.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
            icon: const Icon(Icons.cloud_off, color: Colors.white),
          );
        }
      }
    } catch (e) {
      errorMessage.value = 'Gagal memuat katalog: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // Filter kategori.
  List<ProductModel> get filteredProducts {
    if (selectedCategory.value == 'Semua') {
      return products;
    }

    return products
        .where((product) => product.category == selectedCategory.value)
        .toList();
  }

  int get productCount => filteredProducts.length;

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  // Memeriksa status favorit.
  bool isFavorite(String productId) {
    return favoriteIds.contains(productId);
  }

  // Mengubah status favorit sekaligus menyimpannya ke Hive.
  Future<void> toggleFavorite(String productId) async {
    final index = products.indexWhere(
      (product) => product.id == productId,
    );

    if (index == -1) return;

    final product = products[index];

    try {
      final isNowFavorite = await repository.toggleWishlist(product);

      if (isNowFavorite) {
        favoriteIds.add(productId);
      } else {
        favoriteIds.remove(productId);
      }

      products[index] = product.copyWith(
        isFavorite: isNowFavorite,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Memperbarui Wishlist',
        'Perubahan favorit tidak berhasil disimpan.',
        snackPosition: SnackPosition.BOTTOM,
      );

      debugPrint('Gagal toggle Wishlist: $e');
    }
  }

  // Memperbarui status favorit produk pada katalog.
  void setFavoriteState(String productId, bool isFavorite) {
    if (isFavorite) {
      favoriteIds.add(productId);
    } else {
      favoriteIds.remove(productId);
    }

    final index = products.indexWhere(
      (product) => product.id == productId,
    );

    if (index != -1) {
      products[index] = products[index].copyWith(
        isFavorite: isFavorite,
      );
    }
  }

  void _syncProductFavoriteStates() {
    for (var i = 0; i < products.length; i++) {
      final product = products[i];

      products[i] = product.copyWith(
        isFavorite: favoriteIds.contains(product.id),
      );
    }
  }
}
