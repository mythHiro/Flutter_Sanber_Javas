import 'package:get/get.dart';

import '../../../data/local/cart_local_datasource.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/cart_item_model.dart';

class CartController extends GetxController {
  final CartLocalDataSource localDataSource;

  CartController({required this.localDataSource});

  final RxList<CartItemModel> items = <CartItemModel>[].obs;
  final RxBool isLoading = true.obs;

  // Menjaga urutan operasi baca/tulis Hive.
  Future<void> _operationQueue = Future<void>.value();

  Future<void> _enqueue(Future<void> Function() operation) {
    _operationQueue = _operationQueue.then((_) => operation()).catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      Get.snackbar(
        'Keranjang gagal diperbarui',
        'Terjadi kesalahan saat menyimpan data keranjang.',
        snackPosition: SnackPosition.BOTTOM,
      );
    });

    return _operationQueue;
  }

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  // Memuat keranjang dari Hive.
  Future<void> loadCart() {
    return _enqueue(() async {
      isLoading.value = true;
      items.assignAll(localDataSource.getCartItems());
      isLoading.value = false;
    });
  }

  int get totalItems {
    return items.fold(0, (total, item) => total + item.quantity);
  }

  int get subtotal {
    return items.fold(0, (total, item) => total + item.subtotal);
  }

  int get tax => (subtotal * 0.11).round();

  static const int standardShippingFee = 20000;

  int get shippingCost {
    if (subtotal >= 2000000) return 0;
    return items.isEmpty ? 0 : standardShippingFee;
  }

  int get totalAmount => subtotal + tax + shippingCost;

  // Menambahkan produk atau menaikkan kuantitas produk yang sama.
  Future<void> addItem(
    ProductModel product, {
    int quantity = 1,
    int size = 42,
  }) {
    if (quantity <= 0) return Future<void>.value();

    return _enqueue(() async {
      final itemId = '${product.id}_$size';
      final index = items.indexWhere((item) => item.id == itemId);

      if (index != -1) {
        items[index].quantity += quantity;
        items.refresh();

        await localDataSource.saveCartItem(items[index]);
      } else {
        final newItem = CartItemModel(
          product: product,
          selectedSize: size,
          quantity: quantity,
        );

        items.add(newItem);
        await localDataSource.saveCartItem(newItem);
      }
    });
  }

  // Menambah kuantitas.
  Future<void> increaseQuantity(String id) {
    return _enqueue(() async {
      final index = items.indexWhere((item) => item.id == id);
      if (index == -1) return;

      items[index].quantity++;
      items.refresh();

      await localDataSource.saveCartItem(items[index]);
    });
  }

  // Mengurangi kuantitas.
  // Jika jumlah mencapai nol, item dihapus.
  Future<void> decreaseQuantity(String id) {
    return _enqueue(() async {
      final index = items.indexWhere((item) => item.id == id);
      if (index == -1) return;

      if (items[index].quantity > 1) {
        items[index].quantity--;
        items.refresh();

        await localDataSource.saveCartItem(items[index]);
      } else {
        items.removeAt(index);
        await localDataSource.removeCartItem(id);
      }
    });
  }

  // Menghapus satu item.
  Future<void> removeItem(String id) {
    return _enqueue(() async {
      items.removeWhere((item) => item.id == id);
      await localDataSource.removeCartItem(id);
    });
  }

  // Mengosongkan keranjang.
  Future<void> clearCart() {
    return _enqueue(() async {
      items.clear();
      await localDataSource.clearCart();
    });
  }

  String formatRupiah(int amount) {
    final formatted = amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }
}
