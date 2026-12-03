import 'package:hive_ce/hive.dart';

import 'order_item_model.dart';

part 'order_model.g.dart';

@HiveType(typeId: 3)
class OrderModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime createdAt;

  @HiveField(2)
  final List<OrderItemModel> items;

  @HiveField(3)
  final String recipientName;

  @HiveField(4)
  final String phone;

  @HiveField(5)
  final String address;

  @HiveField(6)
  final String courier;

  @HiveField(7)
  final int shippingCost;

  @HiveField(8)
  final String paymentMethod;

  @HiveField(9)
  final int subtotal;

  @HiveField(10)
  final int tax;

  @HiveField(11)
  final int discount;

  @HiveField(12)
  final String couponCode;

  @HiveField(13)
  final int totalAmount;

  @HiveField(14)
  final String status;

  OrderModel({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.recipientName,
    required this.phone,
    required this.address,
    required this.courier,
    required this.shippingCost,
    required this.paymentMethod,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.couponCode,
    required this.totalAmount,
    this.status = 'Diproses',
  });

  int get totalItems => items.fold(0, (total, item) => total + item.quantity);
}
