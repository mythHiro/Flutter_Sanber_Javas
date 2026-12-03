import 'package:get/get.dart';

import '../../../data/local/order_local_datasource.dart';
import '../../../data/models/order_model.dart';

class OrdersController extends GetxController {
  final OrderLocalDataSource localDataSource;

  OrdersController({required this.localDataSource});

  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxInt selectedTab = 0.obs;

  final List<String> filterTabs = const [
    'Semua',
    'Diproses',
    'Dikirim',
    'Selesai',
  ];

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  // Mengambil semua pesanan dari Hive.
  void loadOrders() {
    orders.assignAll(localDataSource.getOrders());
  }

  // Mengambil pesanan berdasarkan filter yang dipilih.
  List<OrderModel> get filteredOrders {
    if (selectedTab.value == 0) {
      return orders.toList();
    }

    final selectedStatus = filterTabs[selectedTab.value];

    return orders.where((order) => order.status == selectedStatus).toList();
  }

  // Format tanggal pesanan.
  String formatOrderDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];
    final year = date.year;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day $month $year, $hour:$minute';
  }

  // Format nominal Rupiah.
  String formatCurrency(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);

      final remaining = digits.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp $buffer';
  }
}
