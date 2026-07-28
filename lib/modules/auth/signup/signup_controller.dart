/// @Created by Adarsh Tiwari on 6/17/2026
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/common_controller.dart';
import '../../../core/network/ui_state.dart';
import '../../../data/models/user_model.dart';
import '../../../route/app_routes.dart';
import '../data/auth_repo.dart';

class SignUpController extends GetxController {
  final AuthRepo repo;
  SignUpController({required this.repo});

  final formKey = GlobalKey<FormState>();

  /// Text Controllers
  late TextEditingController fullNameController;
  late TextEditingController mobileNumberController;
  late TextEditingController emailController;
  late TextEditingController deliveryAddressController;
  late TextEditingController passwordController;
  late TextEditingController confirmPasswordController;

  /// Observable variables
  final isLoading = false.obs;
  final isPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;

  @override
  void onInit() {
    super.onInit();

    fullNameController = TextEditingController();
    mobileNumberController = TextEditingController();
    emailController = TextEditingController();
    deliveryAddressController = TextEditingController();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();
  }
  Future<void> signUp() async {

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    isLoading.value = true;

    final state = await repo.signUp(
      name: fullNameController.text.trim(),
      mobile: mobileNumberController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );

    isLoading.value = false;

    state.handleWithErrorBox(
      showLoader: false,
          (UserData user) async {
        await CommonController.to.setUserData(user);
        Get.offAllNamed(AppRoutes.login);
      },
    );
  }
  @override
  void onClose() {
    fullNameController.dispose();
    mobileNumberController.dispose();
    emailController.dispose();
    deliveryAddressController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

}