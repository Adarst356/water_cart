
import 'package:flutter/foundation.dart';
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

@override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    loadProfile();

}
  void clearData({required bool showLogin}) {
    userData.value = null;
  }

  Future<void> setUserData(UserData data) async {
    print("SET USER DATA => ${data.toJson()}");

    userData.value = data;

    await StorageManager.saveUserData(data);
  }
  /// Returns true if User is already logged in
  bool loadLoginUserData() {
    userData.value = StorageManager.loadLoginUserData();

    print("LOADED USER => ${userData.value?.toJson()}");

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
}
