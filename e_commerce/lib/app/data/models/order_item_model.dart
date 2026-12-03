import 'package:hive_ce/hive.dart';

import 'product_model.dart';

part 'order_item_model.g.dart';

@HiveType(typeId: 2)
class OrderItemModel {
  @HiveField(0)
  final ProductModel product;

  @HiveField(1)
  final int selectedSize;

  @HiveField(2)
  final int quantity;

  OrderItemModel({
    required ProductModel product,
    required this.selectedSize,
    required this.quantity,
  }) : product = product.copyWith();

  int get subtotal => product.price * quantity;
}
