import 'package:flutter/material.dart';

import '../../../../core/managers/network_manager.dart';
import '../../../../core/network/api_client.dart';
import '../model/add_cart_model.dart';
import '../model/add_flash_sale_model.dart';
import '../model/product_list_model.dart';
import '../../orders/data/models/order_model.dart';

class DashboardRepo {

  Future<void> _checkInternet() async {
    final hasInternet = await isNetworkAvailable();

    if (!hasInternet) {
      throw Exception("No Internet Connection");
    }
  }

  Future<List<SupplierModel>> getSuppliers() async {
    await _checkInternet();

    final response = await ApiClient.to.supabase
        .from('suppliers')
        .select();

    return (response as List)
        .map((e) => SupplierModel.fromJson(e))
        .toList();
  }

  Future<SupplierModel> getSupplierDetails(int id) async {
    await _checkInternet();

    final response = await ApiClient.to.supabase
        .from('suppliers')
        .select()
        .eq('id', id)
        .single();

    return SupplierModel.fromJson(response);
  }

  Future<List<SupplierModel>> searchSuppliers(String keyword) async {
    await _checkInternet();

    final response = await ApiClient.to.supabase
        .from('suppliers')
        .select()
        .ilike('name', '%$keyword%');

    return (response as List)
        .map((e) => SupplierModel.fromJson(e))
        .toList();
  }

  Future<List<CartModel>> getCartItems() async {
    await _checkInternet();

    final response = await ApiClient.to.supabase
        .from('carts')
        .select();

    return (response as List)
        .map((e) => CartModel.fromJson(e))
        .toList();
  }

  Future<void> addToCart(CartModel item) async {
    await _checkInternet();

    await ApiClient.to.supabase
        .from('carts')
        .insert(item.toJson());
  }

  Future<void> removeFromCart(String id) async {
    await _checkInternet();

    await ApiClient.to.supabase
        .from('carts')
        .delete()
        .eq('id', id);
  }

  Future<void> updateCartQuantity(String id, int quantity) async {
    await _checkInternet();

    await ApiClient.to.supabase
        .from('carts')
        .update({'quantity': quantity})
        .eq('id', id);
  }

  Future<Map<String, dynamic>?> getCoupon(String code) async {
    await _checkInternet();

    final response = await ApiClient.to.supabase
        .from('coupons')
        .select()
        .eq('code', code.trim().toUpperCase())
        .eq('is_active', true)
        .maybeSingle();

    return response;
  }

  Future<List<Map<String, dynamic>>> getAvailableCoupons() async {
    await _checkInternet();

    final response = await ApiClient.to.supabase
        .from('coupons')
        .select()
        .eq('is_active', true);

    return (response as List).cast<Map<String, dynamic>>();
  }

  Future<FlashSale?> getActiveFlashSale() async {
    await _checkInternet();
    // Using UTC to match Supabase storage convention
    final now = DateTime.now().toUtc().toIso8601String();
    
    try {
      final response = await ApiClient.to.supabase
          .from('flash_sales')
          .select()
          .eq('is_active', true)
          .lte('start_at', now)
          .gte('end_at', now)
          .order('end_at', ascending: true)
          .limit(1);

      if (response == null || (response as List).isEmpty) return null;
      return FlashSale.fromJson((response as List).first);
    } catch (e) {
      debugPrint("getActiveFlashSale Error: $e");
      return null;
    }
  }

  Future<List<OrderModel>> getMyOrders() async {
    await _checkInternet();
    final user = ApiClient.to.supabase.auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    final response = await ApiClient.to.supabase
        .from('orders')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return (response as List).map((e) => OrderModel.fromJson(e)).toList();
  }
}
