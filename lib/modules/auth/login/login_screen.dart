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
                          'Safe Drinking Water, Delivered Instantly',
                          textAlign: TextAlign.center,
                          style: context.textStyle.bodyMedium?.copyWith(
                            color: context.colorScheme.onPrimary.withOpacityX(0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Spacing.h32,

              /// ========== LOGIN FORM SECTION ==========
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// Welcome Back Text
                            Text(
                              'Welcome Back 👋',
                              style: context.textStyle.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: context.colorScheme.onSurface,
                              ),
                            ),
                            Spacing.h8,

                            /// Description
                            Text(
                              'Sign in to manage orders, track deliveries, and reorder from your favorite plans',
                              style: context.textStyle.bodyMedium?.copyWith(
                                color: context.colorScheme.outline,
                              ),
                            ),
                            const SizedBox(height: 32),

                            /// ===== EMAIL FIELD =====
                            Text(
                              'Email Address',
                              style: context.textStyle.labelLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: context.colorScheme.onSurface,
                              ),
                            ),
                            Spacing.h8,
                            CompositedTransformTarget(
                              link: controller.layerLink,
                              child: TextFieldWithLabel(
                                controller: controller.emailController,
                                focusNode: controller.emailFocusNode,
                                label: "Email Address",
                                hint: "Enter your email",
                                textInputType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                textCapitalization: TextCapitalization.none,
                                prefix: Icon(
                                  Icons.email_outlined,
                                  color: context.colorScheme.primary,
                                ),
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
                            ),
                            Spacing.h24,

                            Text(
                              'Password',
                              style: context.textStyle.labelLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: context.colorScheme.onSurface,
                              ),
                            ),
                            Spacing.h8,
                            PasswordTextField(
                              controller: controller.passwordController,
                              focusNode: controller.passwordFocusNode,
                              label: "Password",
                              hint: "Enter Password",
                              validator: (value) {
                                if (value?.isEmpty ?? true) {
                                  return "Enter Password";
                                }
                                return null;
                              },
                            ),
                            Spacing.h8,
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {},
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 0),
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0066CC),
                                  ),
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
                                    color: context.colorScheme.outline.withOpacityX(0.2),
                                    thickness: 1,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    'OR CONTINUE WITH',
                                    style: context.textStyle.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: context.colorScheme.outline,
                                      letterSpacing: 0.5,
                                      fontSize: (10 * context.textScaleFactorX.clamp(0.8, 1.2)).toDouble(),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: context.colorScheme.outline.withOpacityX(0.2),
                                    thickness: 1,
                                  ),
                                ),
                              ],
                            ),

                            Spacing.h24,

                            Center(
                              child: RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  text: "Don't have an account? ",
                                  style: context.textStyle.bodyMedium?.copyWith(
                                    color: context.colorScheme.outline,
                                  ),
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
                              ),
                            ),

                            Spacing.h32,
                          ],
                        ),

                        /// Recently Used Emails Dropdown (using Follower to float above)
                        Obx(() {
                          if (controller.showSuggestions.value && 
                              controller.filteredEmails.isNotEmpty) {
                            return CompositedTransformFollower(
                              link: controller.layerLink,
                              showWhenUnlinked: false,
                              offset: const Offset(0, 60), // Position below field
                              child: Material(
                                elevation: 8,
                                color: context.colorScheme.surface,
                                borderRadius: BorderRadius.circular(12),
                                shadowColor: context.colorScheme.shadow.withOpacityX(0.1),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxHeight: 200),
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    padding: EdgeInsets.zero,
                                    itemCount: controller.filteredEmails.length,
                                    separatorBuilder: (_, __) => Divider(
                                      height: 1,
                                      color: context.colorScheme.outlineVariant.withOpacityX(0.5),
                                    ),
                                    itemBuilder: (context, index) {
                                      final email = controller.filteredEmails[index];
                                      final query = controller.emailController.text;
                                      
                                      return ListTile(
                                        dense: true,
                                        leading: Icon(
                                          Icons.history,
                                          size: 20,
                                          color: context.colorScheme.outline,
                                        ),
                                        title: _buildHighlightedText(
                                          context,
                                          email,
                                          query,
                                        ),
                                        trailing: IconButton(
                                          icon: const Icon(Icons.close, size: 18),
                                          onPressed: () => controller.removeEmail(email),
                                        ),
                                        onTap: () => controller.selectEmail(email),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        }),
                      ],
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

  Widget _buildHighlightedText(BuildContext context, String text, String query) {
    if (query.isEmpty) {
      return Text(text, style: context.textStyle.bodyMedium);
    }

    final String lowercaseText = text.toLowerCase();
    final String lowercaseQuery = query.toLowerCase();
    final int index = lowercaseText.indexOf(lowercaseQuery);

    if (index == -1) {
      return Text(text, style: context.textStyle.bodyMedium);
    }

    return RichText(
      text: TextSpan(
        style: context.textStyle.bodyMedium?.copyWith(
          color: context.colorScheme.onSurface,
        ),
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text.substring(index, index + query.length),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: context.colorScheme.primary,
            ),
          ),
          TextSpan(text: text.substring(index + query.length)),
        ],
      ),
    );
  }
}
