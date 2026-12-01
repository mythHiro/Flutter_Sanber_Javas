
import 'package:get/get.dart';

import '../../../data/repository/product_repository.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/wishlist_controller.dart';

class WishlistBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WishlistController>(
      () => WishlistController(
        repository: Get.find<ProductRepository>(),
        cartController: Get.find<CartController>(),
      ),
    );
  }
}
