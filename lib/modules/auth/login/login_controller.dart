import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/common_controller.dart';
import '../../../core/managers/storage_manager.dart';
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
  final emailFocusNode = FocusNode();
  final passwordFocusNode = FocusNode();
  final layerLink = LayerLink();
  
  final isLoading = false.obs;
  final formKey = GlobalKey<FormState>();

  final savedEmails = <String>[].obs;
  final filteredEmails = <String>[].obs;
  final showSuggestions = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSavedEmails();
    
    emailController.addListener(_onEmailChanged);
    
    emailFocusNode.addListener(() {
      if (emailFocusNode.hasFocus) {
        _filterEmails(emailController.text);
      } else {
        // Delay hiding slightly to allow for taps on the list
        Future.delayed(const Duration(milliseconds: 200), () {
          showSuggestions.value = false;
        });
      }
    });
  }

  void _onEmailChanged() {
    if (emailFocusNode.hasFocus) {
      _filterEmails(emailController.text);
    }
  }

  void _loadSavedEmails() {
    final emails = StorageManager.getSavedEmails();
    debugPrint("Loaded Saved Emails: $emails");
    savedEmails.assignAll(emails);
    filteredEmails.assignAll(savedEmails);
  }

  void _filterEmails(String query) {
    debugPrint("Filtering Emails for query: '$query'");
    if (savedEmails.isEmpty) {
      showSuggestions.value = false;
      return;
    }

    if (query.isEmpty) {
      filteredEmails.assignAll(savedEmails);
    } else {
      final lowercaseQuery = query.toLowerCase();
      final matches = savedEmails.where((email) {
        return email.toLowerCase().contains(lowercaseQuery);
      }).toList();

      // If an exact match exists, move it to the top
      matches.sort((a, b) {
        if (a.toLowerCase() == lowercaseQuery) return -1;
        if (b.toLowerCase() == lowercaseQuery) return 1;
        return 0;
      });

      filteredEmails.assignAll(matches);
    }

    showSuggestions.value = filteredEmails.isNotEmpty;
  }

  void selectEmail(String email) {
    emailController.text = email;
    emailController.selection = TextSelection.fromPosition(
      TextPosition(offset: emailController.text.length),
    );
    showSuggestions.value = false;
    passwordFocusNode.requestFocus();
  }

  void removeEmail(String email) async {
    await StorageManager.removeSavedEmail(email);
    savedEmails.remove(email);
    if (savedEmails.isEmpty) {
      showSuggestions.value = false;
    }
  }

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

    final email = emailController.text.trim();
    final UiState<UserData> state = await repo.login(
      email: email,
      password: passwordController.text.trim(),


    );
    debugPrint('Login State => $state');

    state.handleWithErrorBox(
      showLoader: false,
          (UserData user) async {

        print("LOGIN USER => ${user.toJson()}");

        // Save email on successful login
        debugPrint("Saving email on success: $email");
        await StorageManager.saveEmail(email);
        _loadSavedEmails(); // Refresh list

        await CommonController.to.setUserData(user);

        Get.offAllNamed(AppRoutes.dashboard);
      },
    );
    
    isLoading.value = false;
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    super.onClose();
  }
}
