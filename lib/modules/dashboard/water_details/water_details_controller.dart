import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:water_kart/core/common_controller.dart';

import '../../../core/network/ui_state.dart';
import '../dashboard_controller.dart';
import '../data/model/add_cart_model.dart';
import '../data/model/product_list_model.dart';
import '../data/repo/dashboard_repo.dart';

/// @Created by Adarsh Tiwari on 6/18/2026


class WaterDetailsController extends GetxController {
  final DashboardRepo repo;

  WaterDetailsController({
    required this.repo,
  });

  final supplierState = UiState<SupplierModel>.none().obs;
  final cartState = UiState<List<CartModel>>.none().obs;

  late final int supplierId;

  @override
  void onInit() {
    super.onInit();

    supplierId = Get.arguments as int;

    getSupplierDetails();
  }
  int calculateDiscount(
      double price,
      double oldPrice,
      ) {
    if (oldPrice <= 0) return 0;

    return (((oldPrice - price) / oldPrice) * 100).round();
  }
  final quantity = 1.obs;

  void incrementQty() {
    quantity.value++;
  }

  void decrementQty() {
    if (quantity.value > 1) {
      quantity.value--;
    }
  }
  Future<void> getSupplierDetails() async {
    supplierState.value = UiState.loading();

    try {
      final result = await repo.getSupplierDetails(
        supplierId,
      );

      supplierState.value = UiState.success(result);
    } catch (e) {
      supplierState.value = UiState.error(e.toString());
    }
  }

  final cartItems = <CartModel>[].obs;
  final addedProductIds = <String>{}.obs;

  Future<void> addToCart(CartModel item) async {
    try {
      await repo.addToCart(item);
      cartItems.add(item);
      addedProductIds.add(item.productId.toString());
      final dashboard = Get.find<DashboardController>();
      await dashboard.loadCart();
      Get.snackbar(
        "Success",
        "Added to Cart",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Colors.red,
      );
    }
  }
}