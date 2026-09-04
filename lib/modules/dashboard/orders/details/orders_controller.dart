import 'package:get/get.dart';
import '../../data/repo/dashboard_repo.dart';
import '../data/models/order_model.dart';

class OrdersController extends GetxController {
  final DashboardRepo repo = DashboardRepo();
  
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    isLoading.value = true;
    try {
      final result = await repo.getMyOrders();
      orders.assignAll(result);
    } catch (e) {
      Get.snackbar("Error", "Failed to load orders: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
