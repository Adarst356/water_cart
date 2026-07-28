/// @Created by Adarsh Tiwari on 6/17/2026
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
      body: SingleChildScrollView(
        child: SafeArea(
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
                      Color(0xFF0066CC),
                      Color(0xFF0052A3),
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40, horizontal: 16),
                    child: Column(
                      children: [
                        /// Logo/Icon
                        Image.asset("assets/images/water_kart_logo.png"),
                        Spacing.h8,



                        /// Title
                        Text(
                          'Create Your Account',
                          textAlign: TextAlign.center,
                          style: context.textStyle.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.colorScheme.onPrimary,
                          ),
                        ),
                        Spacing.h8,

                        /// Subtitle
                        Text(
                          'Start ordering purified drinking water from trusted suppliers near you.',
                          textAlign: TextAlign.center,
                          style: context.textStyle.bodySmall?.copyWith(
                            color: context.colorScheme.onSurface.withAlpha(220),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Spacing.h32,

              /// ========== SIGNUP FORM SECTION ==========
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// ===== FULL NAME FIELD =====
                      Text(
                        'Full Name',
                        style: context.textStyle.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colorScheme.onSurface,
                        ),
                      ),


                      TextFieldWithLabel(
                        controller: controller.fullNameController,
                        label: "Full Name",
                        hint: "Enter Full Name",
                        prefix: Icon(
                          Icons.person_outline,
                          color: Color(0xFF0066CC),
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



                      /// ===== MOBILE NUMBER FIELD =====
                      Text(
                        'Mobile Number',
                        style: context.textStyle.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colorScheme.onSurface,
                        ),
                      ),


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



                      /// ===== EMAIL FIELD =====
                      Text(
                        'Email Address',
                        style: context.textStyle.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colorScheme.onSurface,
                        ),
                      ),


                      TextFieldWithLabel(
                        controller: controller.emailController,
                        label: "Email Address",
                        hint: "Enter Email Address",
                        textInputType: TextInputType.emailAddress,
                        prefix: Icon(
                          Icons.email_outlined,
                          color: Color(0xFF0066CC),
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






                      /// ===== PASSWORD FIELD =====
                      Text(
                        'Password',
                        style: context.textStyle.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colorScheme.onSurface,
                        ),
                      ),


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



                      /// ===== CONFIRM PASSWORD FIELD =====
                      Text(
                        'Confirm Password',
                        style: context.textStyle.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colorScheme.onSurface,
                        ),
                      ),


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

Spacing.h8,

                      /// ===== SIGN UP BUTTON =====
                      Obx(
                            () => RoundedButton(
                              foregroundColor: context.colorScheme.onPrimary,
                          width: double.infinity,
                          text: "Create Account",
                          isLoading: controller.isLoading.value,
                          onPressed: controller.signUp,
                        ),
                      ),
                      Spacing.h24,

                      /// ===== LOGIN LINK =====
                      Center(
                        child: RichText(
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
                                }
                                  )
                            ],
                          ),
                        ),
                      ),

                      Spacing.h24,

                      /// ===== TERMS & CONDITIONS =====
                      Center(
                        child: Text(
                          'By creating an account, you agree to our\nTerms & Conditions and Privacy Policy',
                          textAlign: TextAlign.center,
                          style: context.textStyle.bodySmall?.copyWith(
                            color: context.colorScheme.outline,
                          ),
                        ),
                      ),

                      Spacing.h24,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}