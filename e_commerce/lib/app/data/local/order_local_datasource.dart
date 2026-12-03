import 'package:hive_ce/hive.dart';

import '../models/order_model.dart';

abstract class OrderLocalDataSource {
  Future<void> saveOrder(OrderModel order);
  List<OrderModel> getOrders();
  OrderModel? getOrderById(String id);
}

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  final Box<OrderModel> ordersBox;

  OrderLocalDataSourceImpl({required this.ordersBox});

  @override
  Future<void> saveOrder(OrderModel order) async {
    await ordersBox.put(order.id, order);
  }

  @override
  List<OrderModel> getOrders() {
    final orders = ordersBox.values.toList();

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return orders;
  }

  @override
  OrderModel? getOrderById(String id) {
    return ordersBox.get(id);
  }
}
