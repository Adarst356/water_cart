
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/user_model.dart';
import '../data/repositories/common_repo.dart';
import '../modules/dashboard/data/model/add_cart_model.dart';
import '../modules/dashboard/data/model/user_profile.dart';
import 'managers/storage_manager.dart';
import 'network/ui_state.dart';

class CommonController extends GetxController {
  static CommonController get to => Get.find();
  final repo = CommonRepo();
  final userData = Rx<UserData?>(null);
  final userProfile = Rxn<UserProfile>();
  final cartState = UiState<List<CartModel>>.none().obs;

  final activeSubscription = Rxn<Map<String, dynamic>>();
  final isLoadingSubscription = false.obs;
  final themeMode = ThemeMode.system.obs;

  @override
  void onInit() {
    super.onInit();
    loadThemeMode();
    loadProfile();
    fetchActiveSubscription();
  }

  void loadThemeMode() {
    final modeStr = StorageManager.getThemeMode();
    if (modeStr == 'light') {
      themeMode.value = ThemeMode.light;
    } else if (modeStr == 'dark') {
      themeMode.value = ThemeMode.dark;
    } else {
      themeMode.value = ThemeMode.system;
    }
    Get.changeThemeMode(themeMode.value);
  }

  void changeThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    String modeStr = 'system';
    if (mode == ThemeMode.light) modeStr = 'light';
    if (mode == ThemeMode.dark) modeStr = 'dark';
    StorageManager.setThemeMode(modeStr);
    Get.changeThemeMode(mode);
  }

  void clearData({required bool showLogin}) {
    userData.value = null;
    activeSubscription.value = null;
  }

  Future<void> setUserData(UserData data) async {
    print("SET USER DATA => ${data.toJson()}");

    userData.value = data;

    await StorageManager.saveUserData(data);
    fetchActiveSubscription();
  }

  /// Returns true if User is already logged in
  bool loadLoginUserData() {
    userData.value = StorageManager.loadLoginUserData();

    print("LOADED USER => ${userData.value?.toJson()}");
    if (userData.value != null) {
      fetchActiveSubscription();
    }

    return userData.value != null;
  }

  Future<void> loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    final data = await Supabase.instance.client
        .from('users')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    if (kDebugMode) {
      print(data);
    }
  }

  Future<void> fetchActiveSubscription() async {
    isLoadingSubscription.value = true;
    try {
      final user = Supabase.instance.client.auth.currentUser;
      final userId = user?.id ?? userData.value?.id;

      // 1. Try fetching latest subscription order from `orders` table
      var query = Supabase.instance.client
          .from('orders')
          .select()
          .eq('is_subscription', true);

      if (userId != null) {
        query = query.eq('user_id', userId);
      }

      final res = await query.order('created_at', ascending: false).limit(1);

      if ((res as List).isNotEmpty) {
        activeSubscription.value = res.first as Map<String, dynamic>;
        return;
      }

      // 2. Try fetching from `subscriptions` table
      var subQuery = Supabase.instance.client
          .from('subscriptions')
          .select();
      if (userId != null) {
        subQuery = subQuery.eq('user_id', userId);
      }
      final subRes = await subQuery.order('start_date', ascending: false).limit(1);
      if ((subRes as List).isNotEmpty) {
        activeSubscription.value = subRes.first as Map<String, dynamic>;
      } else {
        activeSubscription.value = null;
      }
    } catch (e) {
      if (kDebugMode) print("Error fetching subscription: $e");
    } finally {
      isLoadingSubscription.value = false;
    }
  }
}
