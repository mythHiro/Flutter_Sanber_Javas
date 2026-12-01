
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:e_commerce/app/data/models/product_model.dart';

void main() {
  late Box<ProductModel> productsBox;
  late Box<ProductModel> wishlistBox;

  setUpAll(() async {
    Hive.init('./test_hive');

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ProductModelAdapter());
    }

    productsBox = await Hive.openBox<ProductModel>('products_test');
    wishlistBox = await Hive.openBox<ProductModel>('wishlist_test');
  });

  tearDownAll(() async {
    await productsBox.close();
    await wishlistBox.close();
    await Hive.deleteFromDisk();
  });

  final product = ProductModel(
    id: '1',
    name: 'Nike Air Max',
    category: 'Sneakers',
    price: 1500000,
    rating: 4.8,
    reviewCount: 120,
    imageUrl: 'https://example.com/shoe.jpg',
    description: 'Sepatu olahraga',
  );

  test('ProductModel dapat disimpan dan dibaca dari Hive', () async {
    await productsBox.put(product.id, product);

    final result = productsBox.get(product.id);

    expect(result, isNotNull);
    expect(result!.name, 'Nike Air Max');
    expect(result.price, 1500000);
    expect(result.rating, 4.8);
  });

  test('Wishlist dapat menyimpan produk favorit', () async {
    await wishlistBox.put(product.id, product.copyWith(isFavorite: true));

    final result = wishlistBox.get(product.id);

    expect(result, isNotNull);
    expect(result!.isFavorite, true);
  });

  test('ProductModel dapat diperbarui menggunakan copyWith', () {
    final updatedProduct = product.copyWith(isFavorite: true);

    expect(updatedProduct.id, product.id);
    expect(updatedProduct.name, product.name);
    expect(updatedProduct.isFavorite, true);
  });

  test('ProductModel dapat dikonversi ke Map dan kembali', () {
    final map = product.toMap();
    final restored = ProductModel.fromMap(map);

    expect(restored.id, product.id);
    expect(restored.name, product.name);
    expect(restored.price, product.price);
  });
}
