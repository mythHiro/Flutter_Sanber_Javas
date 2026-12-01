import 'package:hive_ce/hive.dart';

import '../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<void> cacheProducts(List<ProductModel> products);

  List<ProductModel> getCachedProducts();

  List<ProductModel> getWishlist();

  Future<void> saveToWishlist(ProductModel product);

  Future<void> removeFromWishlist(String productId);

  Future<void> clearWishlist();

  bool isFavorite(String productId);
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  final Box<ProductModel> productsBox;
  final Box<ProductModel> wishlistBox;

  ProductLocalDataSourceImpl({
    required this.productsBox,
    required this.wishlistBox,
  });

  // Menyimpan katalog produk ke Hive berdasarkan ID.
  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    if (products.isEmpty) return;

    final productMap = <String, ProductModel>{};

    for (final product in products) {
      productMap[product.id] = product.copyWith(
        isFavorite: isFavorite(product.id),
      );
    }

    await productsBox.putAll(productMap);
  }

  // Mengambil katalog lokal dan menyelaraskan status favorit.
  @override
  List<ProductModel> getCachedProducts() {
    return productsBox.values.map((product) {
      return product.copyWith(
        isFavorite: isFavorite(product.id),
      );
    }).toList();
  }

  // Mengambil seluruh produk Wishlist.
  @override
  List<ProductModel> getWishlist() {
    return wishlistBox.values.map((product) {
      return product.copyWith(isFavorite: true);
    }).toList();
  }

  // Menyimpan produk ke Wishlist.
  @override
  Future<void> saveToWishlist(ProductModel product) async {
    final favoriteProduct = product.copyWith(isFavorite: true);

    await wishlistBox.put(product.id, favoriteProduct);

    // Sinkronkan status favorit pada katalog jika produknya tersedia.
    if (productsBox.containsKey(product.id)) {
      await productsBox.put(product.id, favoriteProduct);
    }
  }

  // Menghapus satu produk dari Wishlist.
  @override
  Future<void> removeFromWishlist(String productId) async {
    await wishlistBox.delete(productId);

    final cachedProduct = productsBox.get(productId);

    if (cachedProduct != null) {
      await productsBox.put(
        productId,
        cachedProduct.copyWith(isFavorite: false),
      );
    }
  }

  // Mengosongkan seluruh Wishlist.
  @override
  Future<void> clearWishlist() async {
    await wishlistBox.clear();

    final cachedProducts = productsBox.values.toList();

    for (final product in cachedProducts) {
      if (product.isFavorite) {
        await productsBox.put(
          product.id,
          product.copyWith(isFavorite: false),
        );
      }
    }
  }

  // Memeriksa status favorit berdasarkan Wishlist sebagai sumber utama.
  @override
  bool isFavorite(String productId) {
    return wishlistBox.containsKey(productId);
  }
}
