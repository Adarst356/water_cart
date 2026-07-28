import '../../../../../core/managers/network_manager.dart';
import '../../../../../core/network/api_client.dart';
import '../../../data/model/add_cart_model.dart';

/// @Created by Adarsh Tiwari on 6/19/2026
class WaterDetailsRepo {

  Future<void> _checkInternet() async {
    final hasInternet = await isNetworkAvailable();

    if (!hasInternet) {
      throw Exception("No Internet Connection");
    }
  }

  Future<void> addToCart(CartModel item) async {
    await _checkInternet();

    await ApiClient.to.supabase
        .from('carts')
        .insert(item.toJson());
  }
}