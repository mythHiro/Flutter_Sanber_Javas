
import '../../core/network/dio_exception.dart';
import '../../core/network/result.dart';
import '../local/product_local_datasource.dart';
import '../models/product_model.dart';
import '../remote/product_remote_datasource.dart';

class ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;

  ProductRepository({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  // Penanda apakah hasil fetch terakhir berasal dari cache lokal.
  bool lastFetchUsedCache = false;

  // Remote First: ambil katalog dari API.
  // Local Fallback: gunakan cache ketika terjadi NetworkFailure.
  Future<Result<List<ProductModel>, String>> fetchProducts() async {
    lastFetchUsedCache = false;

    try {
      final remoteProducts = await remoteDataSource.getProducts();

      // Jangan menimpa cache dengan respons kosong.
      if (remoteProducts.isEmpty) {
        final cachedProducts = localDataSource.getCachedProducts();

        if (cachedProducts.isNotEmpty) {
          lastFetchUsedCache = true;
          return Success<List<ProductModel>, String>(cachedProducts);
        }

        return const Success<List<ProductModel>, String>([]);
      }

      // Simpan katalog terbaru ke Hive.
      await localDataSource.cacheProducts(remoteProducts);

      // Selaraskan status favorit dari Wishlist lokal.
      final products = remoteProducts.map((product) {
        return product.copyWith(
          isFavorite: localDataSource.isFavorite(product.id),
        );
      }).toList();

      return Success<List<ProductModel>, String>(products);
    } on NetworkFailure catch (e) {
      final cachedProducts = localDataSource.getCachedProducts();

      if (cachedProducts.isNotEmpty) {
        lastFetchUsedCache = true;
        return Success<List<ProductModel>, String>(cachedProducts);
      }

      return Failure<List<ProductModel>, String>(e.message);
    } catch (e) {
      return Failure<List<ProductModel>, String>(
        'Gagal mengambil data produk: $e',
      );
    }
  }

  // Mengambil seluruh produk Wishlist.
  List<ProductModel> getWishlist() {
    return localDataSource.getWishlist();
  }

  // Memeriksa status favorit produk.
  bool isFavorite(String productId) {
    return localDataSource.isFavorite(productId);
  }

  // Menambahkan atau menghapus produk dari Wishlist.
  Future<bool> toggleWishlist(ProductModel product) async {
    if (localDataSource.isFavorite(product.id)) {
      await localDataSource.removeFromWishlist(product.id);
      return false;
    }

    await localDataSource.saveToWishlist(product);
    return true;
  }

  // Menghapus satu produk dari Wishlist.
  Future<void> removeFromWishlist(String productId) {
    return localDataSource.removeFromWishlist(productId);
  }

  // Menghapus seluruh produk Wishlist.
  Future<void> clearWishlist() {
    return localDataSource.clearWishlist();
  }
}
