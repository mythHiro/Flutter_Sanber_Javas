
import 'package:hive_ce/hive.dart';

import 'product_model.dart';

part 'cart_item_model.g.dart';

@HiveType(typeId: 1)
class CartItemModel {
  @HiveField(0)
  final ProductModel product;

  @HiveField(1)
  final int selectedSize;

  @HiveField(2)
  int quantity;

  CartItemModel({
    required this.product,
    required this.selectedSize,
    this.quantity = 1,
  });

  String get id => '${product.id}_$selectedSize';

  int get subtotal => product.price * quantity;

  String get formattedSubtotal {
    final formatted = subtotal.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      product: ProductModel.fromMap(
        Map<String, dynamic>.from(map['product']),
      ),
      selectedSize: (map['selectedSize'] as num).toInt(),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'product': product.toMap(),
      'selectedSize': selectedSize,
      'quantity': quantity,
    };
  }
}
