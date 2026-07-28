import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/common_controller.dart';
import '../../../core/network/ui_state.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/user_model.dart';
import '../../../route/app_routes.dart';
import '../data/auth_repo.dart';

/// @Created by akash on 02-03-2026.
/// Know more about author at https://akash.cloudemy.in

class LoginController extends GetxController {
  final AuthRepo repo;
  LoginController({required this.repo});

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final isLoading = false.obs;
  final formKey = GlobalKey<FormState>();

  Future<void> login() async {
    if (emailController.text.isEmpty) {
      Get.snackbar("Error", "Enter Email");
      return;
    }

    if (passwordController.text.isEmpty) {
      Get.snackbar("Error", "Enter Password");
      return;
    }

    isLoading.value = true;

    final UiState<UserData> state = await repo.login(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),


    );
    debugPrint('Login State => $state');

    state.handleWithErrorBox(
      showLoader: false,
          (UserData user) async {

        print("LOGIN USER => ${user.toJson()}");

        await CommonController.to.setUserData(user);

        Get.offAllNamed(AppRoutes.dashboard);
      },
    );
  }
}
