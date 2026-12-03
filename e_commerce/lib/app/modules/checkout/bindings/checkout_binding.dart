import 'package:get/get.dart';

import '../../../data/local/order_local_datasource.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/checkout_controller.dart';

class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CheckoutController>(
      () => CheckoutController(
        cartController: Get.find<CartController>(),
        orderLocalDataSource: Get.find<OrderLocalDataSource>(),
      ),
    );
  }
}
