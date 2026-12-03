
import 'package:hive_ce/hive.dart';

import '../models/cart_item_model.dart';

abstract class CartLocalDataSource {
  List<CartItemModel> getCartItems();

  Future<void> saveCartItem(CartItemModel item);

  Future<void> removeCartItem(String itemId);

  Future<void> clearCart();
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  final Box<CartItemModel> cartBox;

  CartLocalDataSourceImpl({
    required this.cartBox,
  });

  @override
  List<CartItemModel> getCartItems() {
    return cartBox.values.toList();
  }

  @override
  Future<void> saveCartItem(CartItemModel item) async {
    await cartBox.put(item.id, item);
  }

  @override
  Future<void> removeCartItem(String itemId) async {
    await cartBox.delete(itemId);
  }

  @override
  Future<void> clearCart() async {
    await cartBox.clear();
  }
}
