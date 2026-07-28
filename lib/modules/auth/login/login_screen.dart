import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/extensions.dart';
import '../../../core/utils/spacing.dart';
import '../../../core/widgets/rounded_button.dart';
import '../../../core/widgets/text_field_with_label.dart';
import '../../../route/app_routes.dart';
import 'login_controller.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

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
                        Image.asset("assets/images/water_kart_logo.png"),
                        Spacing.h8,

          
                        /// Subtitle
                        Text(
                          'Safe Drinking Water, Delivered Instantly',
                          textAlign: TextAlign.center,
                            style: context.textStyle.bodyMedium?.copyWith(
                              color: context.colorScheme.onSurface.withAlpha(220),
                            )
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          
             Spacing.h32,
          
              /// ========== LOGIN FORM SECTION ==========
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Welcome Back Text
                    Text(
                      'Welcome Back 👋',
                        style: context.textStyle.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colorScheme.onSurface,
                        )
                    ),
                   Spacing.h8,
          
                    /// Description
                    Text(
                      'Sign in to manage orders, track deliveries, and reorder from your favorite plans',
                        style: context.textStyle.bodyMedium?.copyWith(
                          color: context.colorScheme.outline,
                        )
                    ),
                    SizedBox(height: 32),
          
                    /// ===== MOBILE NUMBER FIELD =====
                    Text(
                      'Email Address',
                        style: context.textStyle.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colorScheme.onSurface,
                        )
                    ),
                   Spacing.h8,

                    TextFieldWithLabel(
                      controller: controller.emailController,
                      label: "Email Address",
                      hint: "Enter your email",
                      textInputType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textCapitalization: TextCapitalization.none,
                      prefix: const Icon(Icons.email_outlined,color: Colors.blueAccent,),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Enter email address";
                        }

                        final emailRegex = RegExp(
                          r'^[\w\.-]+@([\w-]+\.)+[a-zA-Z]{2,}$',
                        );

                        if (!emailRegex.hasMatch(value.trim())) {
                          return "Enter valid email address";
                        }

                        return null;
                      },
                    ),
                    Spacing.h24,
          
          
                        Text(
                          'Password',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
          
          
                   Spacing.h8,
          
                    PasswordTextField(
                      controller: controller.passwordController,
                      label: "Password",
                      hint: "Enter Password",
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return "Enter Password";
                        }
                        return null;
                      },
                    ),
                    Spacing.h4,
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Forgot Password?',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0066CC),
                        ),
                      ),
                    ),
                    Spacing.h32,
          
                    /// ===== SIGN IN BUTTON =====
                    Obx(
                          () => RoundedButton(
                        width: double.infinity,
                        backgroundColor: context.colorScheme.primary,
                        foregroundColor: Colors.white,
                        text: "Sign In",
                        isLoading: controller.isLoading.value,
                        onPressed: controller.login,
                        radius: 16,
                      ),
                    ),
          
                    Spacing.h24,
          
                    /// ===== DIVIDER WITH TEXT =====
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: Colors.black12,
                            thickness: 1,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'OR CONTINUE WITH',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.black38,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: Colors.black12,
                            thickness: 1,
                          ),
                        ),
                      ],
                    ),
          
                    Spacing.h16,
          
                    Center(
                      child: RichText(
                        text: TextSpan(
                          text: "Don't have an account? ",
                          style: context.textStyle.bodyMedium,
                          children: [
                            TextSpan(
                              text: "Sign Up",
                              style: context.textStyle.bodyMedium?.copyWith(
                                color: context.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Get.toNamed(AppRoutes.signup);
                                },
                            ),
                          ],
                        ),
                      )
                    ),
          
                   Spacing.h32,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}