import '../../../core/managers/network_manager.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/ui_state.dart';
import '../../../data/models/user_model.dart';

class AuthRepo {

  Future<UiState<UserData>> login({
    required String email,
    required String password,
  }) async {

    // Check Internet
    final hasInternet = await isNetworkAvailable();

    if (!hasInternet) {
      return const UiState.error("No Internet Connection");
    }

    try {
      final user = await ApiClient.to.login(
        email: email,
        password: password,
      );

      if (user == null) {
        return const UiState.error("Invalid email or password");
      }

      return UiState.success(user);

    } catch (e) {
      return UiState.error(e.toString());
    }
  }

  Future<UiState<UserData>> signUp({
    required String name,
    required String mobile,
    required String email,
    required String password,
  }) async {

    // Check Internet
    final hasInternet = await isNetworkAvailable();

    if (!hasInternet) {
      return const UiState.error("No Internet Connection");
    }

    try {

      final user = await ApiClient.to.signUp(
        name: name,
        mobile: mobile,
        email: email,
        password: password,
      );

      return UiState.success(user);

    } catch (e) {
      return UiState.error(e.toString());
    }
  }
}