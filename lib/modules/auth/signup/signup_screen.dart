import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/extensions.dart';
import '../../../core/utils/spacing.dart';
import '../../../core/widgets/rounded_button.dart';
import '../../../core/widgets/text_field_with_label.dart';
import '../../../route/app_routes.dart';
import 'signup_controller.dart';

class SignUpScreen extends GetView<SignUpController> {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              /// ========== HEADER SECTION ==========
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      context.colorScheme.primary,
                      context.colorScheme.primaryContainer,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                    child: Column(
                      children: [
                        Image.asset(
                          "assets/images/water_kart_logo.png",
                          height: 60,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.water_drop,
                            size: 60,
                            color: context.colorScheme.onPrimary,
                          ),
                        ),
                        Spacing.h16,
                        Text(
                          'Create Your Account',
                          textAlign: TextAlign.center,
                          style: context.textStyle.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.colorScheme.onPrimary,
                          ),
                        ),
                        Spacing.h8,
                        Text(
                          'Start ordering purified drinking water from trusted suppliers near you.',
                          textAlign: TextAlign.center,
                          style: context.textStyle.bodySmall?.copyWith(
                            color: context.colorScheme.onPrimary.withOpacityX(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Spacing.h32,

              /// ========== SIGNUP FORM SECTION ==========
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Form(
                      key: controller.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel(context, 'Full Name'),
                          TextFieldWithLabel(
                            controller: controller.fullNameController,
                            label: "Full Name",
                            hint: "Enter Full Name",
                            prefix: Icon(
                              Icons.person_outline,
                              color: context.colorScheme.primary,
                            ),
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return "Enter full name";
                              }
                              if (value!.length < 3) {
                                return "Name must be at least 3 characters";
                              }
                              return null;
                            },
                          ),
                          Spacing.h20,

                          _buildLabel(context, 'Mobile Number'),
                          MobileTextFieldWithLabel(
                            controller: controller.mobileNumberController,
                            label: "Mobile Number",
                            hint: "Enter Mobile Number",
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return "Enter mobile number";
                              }
                              if (value!.length != 10) {
                                return "Enter valid 10-digit mobile number";
                              }
                              return null;
                            },
                          ),
                          Spacing.h20,

                          _buildLabel(context, 'Email Address'),
                          TextFieldWithLabel(
                            controller: controller.emailController,
                            label: "Email Address",
                            hint: "Enter Email Address",
                            textInputType: TextInputType.emailAddress,
                            prefix: Icon(
                              Icons.email_outlined,
                              color: context.colorScheme.primary,
                            ),
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return "Enter email address";
                              }
                              if (!RegExp(
                                      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
                                  .hasMatch(value!)) {
                                return "Enter valid email address";
                              }
                              return null;
                            },
                          ),
                          Spacing.h20,

                          _buildLabel(context, 'Password'),
                          PasswordTextField(
                            controller: controller.passwordController,
                            label: "Password",
                            hint: "Enter Password",
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return "Enter password";
                              }
                              if (value!.length < 6) {
                                return "Password must be at least 6 characters";
                              }
                              return null;
                            },
                          ),
                          Spacing.h20,

                          _buildLabel(context, 'Confirm Password'),
                          PasswordTextField(
                            controller: controller.confirmPasswordController,
                            label: "Confirm Password",
                            hint: "Re-enter Password",
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return "Confirm your password";
                              }
                              if (value != controller.passwordController.text) {
                                return "Passwords do not match";
                              }
                              return null;
                            },
                          ),
                          Spacing.h32,

                          /// ===== SIGN UP BUTTON =====
                          Obx(
                            () => RoundedButton(
                              foregroundColor: context.colorScheme.onPrimary,
                              width: double.infinity,
                              text: "Create Account",
                              isLoading: controller.isLoading.value,
                              onPressed: controller.signUp,
                              radius: 16,
                            ),
                          ),
                          Spacing.h24,

                          /// ===== LOGIN LINK =====
                          Center(
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                text: "Already have an account? ",
                                style: context.textStyle.bodyMedium?.copyWith(
                                  color: context.colorScheme.outline,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Sign In',
                                    style: context.textStyle.bodyMedium?.copyWith(
                                      color: context.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        Get.offAllNamed(AppRoutes.login);
                                      },
                                  )
                                ],
                              ),
                            ),
                          ),

                          Spacing.h24,

                          /// ===== TERMS & CONDITIONS =====
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'By creating an account, you agree to our Terms & Conditions and Privacy Policy',
                                textAlign: TextAlign.center,
                                style: context.textStyle.bodySmall?.copyWith(
                                  color: context.colorScheme.outline,
                                ),
                              ),
                            ),
                          ),

                          Spacing.h32,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: context.textStyle.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: context.colorScheme.onSurface,
        ),
      ),
    );
  }
}
