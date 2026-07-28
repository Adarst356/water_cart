

import '../../core/network/api_client.dart';
import '../../modules/dashboard/data/model/add_cart_model.dart';

/// @Created by akash on 26-09-2025.
/// Know more about author at https://akash.cloudemy.in

class CommonRepo {

/*
  Future<void> getProfile(
      void Function(UiState<UserDetailsData> state) callback,
      ) async {
    callback.call(const UiState.loading());
    if (!await isNetworkAvailable()) {
      callback.call(const UiState.error('No internet connection'));
      return;
    }
    var res = await ApiClient.to.userProfileDetailForAndriod();
    if (res.statusCode == 1 ) {
      callback.call(UiState.success(res.data!));
    } else {
      callback.call(UiState.error(res.responseText ?? 'No data found!'));
    }

  }

*/
  Future<List<CartModel>> getCartItems() async {
    final response = await ApiClient.to.supabase
        .from('carts')
        .select();

    return (response as List)
        .map((e) => CartModel.fromJson(e))
        .toList();
  }

  Future<void> addToCart(CartModel item) async {
    await ApiClient.to.supabase
        .from('carts')
        .insert(item.toJson());
  }

  Future<void> removeFromCart(String id) async {
    await ApiClient.to.supabase
        .from('carts')
        .delete()
        .eq('id', id); // ✅ safer default (change if your column differs)
  }
}
