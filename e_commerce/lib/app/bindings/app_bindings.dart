import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';

import '../core/network/dio_client.dart';
import '../data/local/cart_local_datasource.dart';
import '../data/local/hive_boxes.dart';
import '../data/local/product_local_datasource.dart';
import '../data/models/cart_item_model.dart';
import '../data/models/product_model.dart';
import '../data/remote/product_remote_datasource.dart';
import '../data/repository/product_repository.dart';
import '../modules/cart/controllers/cart_controller.dart';
import '../data/local/order_local_datasource.dart';
import '../data/models/order_model.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    // 1. HTTP Client
    Get.put<DioClient>(DioClient(), permanent: true);

    // 2. Remote Data Source
    Get.put<ProductRemoteDataSource>(
      ProductRemoteDataSourceImpl(dioClient: Get.find<DioClient>()),
      permanent: true,
    );

    // 3. Product Local Data Source
    Get.put<ProductLocalDataSource>(
      ProductLocalDataSourceImpl(
        productsBox: Hive.box<ProductModel>(HiveBoxes.products),
        wishlistBox: Hive.box<ProductModel>(HiveBoxes.wishlist),
      ),
      permanent: true,
    );

    // 4. Product Repository
    Get.put<ProductRepository>(
      ProductRepository(
        remoteDataSource: Get.find<ProductRemoteDataSource>(),
        localDataSource: Get.find<ProductLocalDataSource>(),
      ),
      permanent: true,
    );

    // 5. Cart Local Data Source
    Get.put<CartLocalDataSource>(
      CartLocalDataSourceImpl(cartBox: Hive.box<CartItemModel>(HiveBoxes.cart)),
      permanent: true,
    );

    // 6. Order Local Data Source
    Get.put<OrderLocalDataSource>(
      OrderLocalDataSourceImpl(
        ordersBox: Hive.box<OrderModel>(HiveBoxes.orders),
      ),
      permanent: true,
    );

    // 7. Cart Controller
    Get.put<CartController>(
      CartController(localDataSource: Get.find<CartLocalDataSource>()),
      permanent: true,
    );
  }
}
