import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/exceptions/exceptions.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:water_kart/core/utils/spacing.dart';
import 'package:water_kart/route/app_routes.dart';

import '../managers/storage_manager.dart';
import '../theme/theme_colors.dart';
import '../theme/theme_extensions.dart';
import '../widgets/rounded_button.dart';
import 'extensions.dart';

void showErrorDialog(
  String error, {
  String? msg,
  String positiveButtonName = 'OK',
  VoidCallback? onClose,
  VoidCallback? onAction,
}) {
  final context = Get.context;
  if (context == null) return;

  Get.defaultDialog(
    backgroundColor: context.colorScheme.surface,
    contentPadding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
    titlePadding: const EdgeInsets.only(top: 16, bottom: 8),
    title: 'Message',
    titleStyle: TextStyle(
      color: context.colorScheme.error,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
    middleText: msg != null ? '$error\n$msg' : error,
    middleTextStyle: TextStyle(color: context.colorScheme.onSurface),
    textConfirm: onAction == null ? null : positiveButtonName,
    textCancel: onAction == null ? "OK" : 'Cancel',
    confirmTextColor: context.colorScheme.onError,
    cancelTextColor: context.colorScheme.primary,
    buttonColor: context.colorScheme.error,
    onConfirm: onAction == null
        ? null
        : () {
            Get.back();
            onAction.call();
          },
    onCancel: () {
      onClose?.call();
    },
  );
}

void showSuccessDialog(
  String data, {
  String? msg,
  String? buttonName,
  VoidCallback? onClose,
}) {
  final context = Get.context;
  if (context == null) return;

  Get.defaultDialog(
    backgroundColor: context.colorScheme.surface,
    barrierDismissible: onClose != null,
    contentPadding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
    titlePadding: const EdgeInsets.only(top: 16, bottom: 8),
    title: 'Message',
    titleStyle: TextStyle(
      color: context.customColors.success,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
    middleText: msg != null ? '$data\n$msg' : data,
    middleTextStyle: TextStyle(color: context.colorScheme.onSurface),
    textConfirm: buttonName ?? '       OK       ',
    confirmTextColor: context.customColors.onSuccess,
    buttonColor: context.customColors.success,
    onConfirm: () {
      Get.back();
      onClose?.call();
    },
  );
}

String getErrorMsg(dynamic obj) {
  if (obj is GetHttpException) {
    return obj.message;
  } else if (obj is SocketException || obj is TimeoutException) {
    return "No internet connection or request timed out";
  } else if (obj is Response) {
    final status = obj.status;

    if (status.connectionError) {
      return "No internet connection";
    } else if (status.isUnauthorized) {
      return obj.statusText ?? "Unauthorized";
    } else if (status.isNotFound) {
      return "404 : Resource not found";
    } else if (status.isServerError) {
      return "${status.code} : Server error. Please try again later.";
    }
    try {
      return obj.body?["responseText"] ??
          obj.body?["message"] ??
          "${obj.statusCode ?? 'Unknown status'}\n${obj.statusText ?? ''}";
    } catch (e) {
      return "Some thing went wrong";
    }
  }

  return obj.toString() as String? ?? "Some thing went wrong";
}

void showErrorToast(String msg) {
  final context = Get.context;
  Fluttertoast.showToast(
    msg: msg,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    timeInSecForIosWeb: 1,
    backgroundColor: context?.colorScheme.error ?? const Color(0xFFBF1007),
    textColor: context?.colorScheme.onError ?? Colors.white,
    fontSize: 16.0,
  );
}

void showSuccessToast(String msg) {
  final context = Get.context;
  Fluttertoast.showToast(
    msg: msg,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    timeInSecForIosWeb: 1,
    backgroundColor: context?.customColors.success ?? const Color(0xFF42A048),
    textColor: context?.customColors.onSuccess ?? Colors.white,
    fontSize: 16.0,
  );
}

Future<T?> openBottomSheet<T>({
  required String title,
  required Widget body,
  VoidCallback? onClose,
  bool isDismissible = true,
  bool isScrollControlled = false,
  bool ignoreSafeArea = false,
}) {
  return Get.bottomSheet<T>(
    isScrollControlled: isScrollControlled,
    ignoreSafeArea: ignoreSafeArea,
    isDismissible: isDismissible,

    SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: Get.context?.colorScheme.surface ?? Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Builder(
          builder: (context) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Spacing.h8,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        title,
                        style: context.textStyle.titleMedium?.copyWith(
                          color: context.colorScheme.primary,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: InkWell(
                          onTap: () {
                            Get.back();
                            if (onClose != null) {
                              onClose.call();
                            }
                          },
                          child: Icon(
                            Icons.cancel,
                            color: context.colorScheme.onSurface,
                            size: 32,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Spacing.h8,
                Divider(
                  color: context.colorScheme.outline.withOpacityX(0.2),
                  height: 0,
                ),
                Flexible(child: body),
              ],
            );
          },
        ),
      ),
    ),
  );
}

Future<void> showConfirmationDialog({
  String title = "Confirmation",
  String? message = "Are you sure you want to continue?",
  String negativeButton = "Cancel",
  String positiveButton = "Confirm",
  IconData icon = Icons.warning_rounded,
  Widget? body,
  VoidCallback? onConfirm,
  VoidCallback? onCancel,
}) {
  return Get.dialog(
    Builder(builder: (context) {
      return Dialog(
        backgroundColor: context.colorScheme.surface,
        insetPadding: const EdgeInsets.all(24),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // Main Card
            Container(
              margin: const EdgeInsets.only(top: 40),
              padding: const EdgeInsets.fromLTRB(20, 72, 20, 24),
              decoration: BoxDecoration(
                color: context.colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: context.textStyle.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (message?.isNotEmpty == true) ...[
                    Spacing.h8,
                    Text(
                      message!,
                      textAlign: TextAlign.center,
                      style: context.textStyle.bodyMedium?.copyWith(color: context.colorScheme.outline),
                    ),
                  ],

                  if (body != null) ...[Spacing.h16, body],

                  Spacing.h16,
                  Row(
                    children: [
                      Expanded(
                        child: RoundedButton(
                          text: negativeButton,
                          backgroundColor: context.colorScheme.error,
                          foregroundColor: context.colorScheme.onError,
                          onPressed: () {
                            Get.back();
                            onCancel?.call();
                          },
                        ),
                      ),
                      Spacing.w16,
                      Expanded(
                        child: RoundedButton(
                          text: positiveButton,
                          backgroundColor: context.customColors.success,
                          foregroundColor: context.customColors.onSuccess,
                          onPressed: () {
                            Get.back();
                            onConfirm?.call();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Top Emoji + Wave Header
            Container(
              height: 88,
              width: double.infinity,
              decoration: BoxDecoration(
                color: context.customColors.warning.withOpacityX(0.8),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
            ),

            // Emoji Avatar
            Container(
              margin: const EdgeInsets.only(top: 44),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: context.colorScheme.surface,
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 28,
                backgroundColor: context.customColors.warning,
                child: Icon(icon, size: 32, color: context.customColors.onWarning),
              ),
            ),
          ],
        ),
      );
    }),
  );
}

void showComingSoonDialog() {
  final context = Get.context;
  if (context == null) return;

  Get.defaultDialog(
    backgroundColor: context.colorScheme.surface,
    title: "Coming Soon",
    titleStyle: TextStyle(color: context.colorScheme.onSurface),
    middleText: "This feature will be available soon.",
    middleTextStyle: TextStyle(color: context.colorScheme.onSurface),
    textConfirm: "OK",
    confirmTextColor: context.customColors.onSuccess,
    buttonColor: context.customColors.success,
    onConfirm: () => Get.back(),
  );
}

Future<void> showCustomDialog({
  String title = "Confirmation",
  IconData icon = Icons.warning_rounded,
  required Widget body,
  VoidCallback? onConfirm,
  required BuildContext context,
}) {
  return Get.dialog(
    Dialog(
      insetPadding: const EdgeInsets.all(24),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Main Card
          Container(
            margin: const EdgeInsets.only(top: 40),
            padding: const EdgeInsets.fromLTRB(20, 72, 20, 24),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(24)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                body,
                Spacing.h16,
                Row(
                  children: [
                    Expanded(
                      child: RoundedButton(
                        text: "Cancel",
                        backgroundColor: context.colorScheme.onErrorContainer,
                        foregroundColor: context.colorScheme.errorContainer,
                        onPressed: () => Get.back(),
                      ),
                    ),
                    Spacing.w16,
                    Expanded(
                      child: RoundedButton(
                        text: "Confirm",
                        backgroundColor: context.colorScheme.inversePrimary,
                        foregroundColor: context.colorScheme.onSurface,
                        onPressed: () {
                          onConfirm?.call();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Top Emoji + Wave Header
          Container(
            height: 88,
            width: double.infinity,
            decoration: BoxDecoration(
              color: context.colorScheme.tertiary,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Align(
              alignment: AlignmentGeometry.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Agbalumo',
                    color: context.colorScheme.onTertiary,
                  ),
                ),
              ),
            ),
          ),

          // Emoji Avatar
          Container(
            margin: const EdgeInsets.only(top: 44),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 28,
              backgroundColor: context.colorScheme.tertiaryContainer,
              child: Icon(
                icon,
                size: 32,
                color: context.colorScheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

String getTimeZoneOffset() {
  final now = DateTime.now();
  final offset = now.timeZoneOffset;

  final utc =
      'UTC${offset.isNegative ? '-' : '+'}'
      '${offset.inHours.abs().toString().padLeft(2, '0')}:'
      '${(offset.inMinutes.abs() % 60).toString().padLeft(2, '0')}';

  return utc;
}

List<List<T>> divideListIntoChunks<T>(List<T> originalList, {int count = 19}) {
  List<List<T>> result = [];
  for (int i = 0; i < originalList.length; i += count) {
    int end = (i + count < originalList.length)
        ? i + count
        : originalList.length;
    result.add(originalList.sublist(i, end));
  }
  return result;
}

void showToast(String message) {
  final context = Get.context;
  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    timeInSecForIosWeb: 1,
    backgroundColor: context?.colorScheme.onSurface ?? Colors.black,
    textColor: context?.colorScheme.surface ?? Colors.white,
    fontSize: 16.0,
  );
}
Future<void> showLogoutDialog({
  required BuildContext context,
  VoidCallback? onLogout,
  VoidCallback? onLogoutAllDevices,
}) {
  return Get.dialog(
    Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 24,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: context.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: context.colorScheme.error.withOpacityX(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.logout_rounded,
                    color: context.colorScheme.error,
                    size: 24,
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      "Confirm Logout",
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: context.textStyle.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  "Are you sure you want to log out of your account?",
                  textAlign: TextAlign.center,
                  softWrap: true,
                  style: context.textStyle.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 24),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 280;

                    if (isCompact) {
                      return Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: _logoutButton(
                              context: context,
                              text: "Cancel",
                              backgroundColor:
                              context.colorScheme.surfaceContainerHigh,
                              foregroundColor:
                              context.colorScheme.onSurface,
                              onPressed: () => Get.back(),
                            ),
                          ),

                          const SizedBox(height: 10),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: _logoutButton(
                              context: context,
                              text: "Logout",
                              backgroundColor:
                              context.colorScheme.error,
                              foregroundColor:
                              context.colorScheme.onError,
                              onPressed: () async {
                                await Supabase
                                    .instance
                                    .client
                                    .auth
                                    .signOut();

                                StorageManager.removeUserData();

                                Get.offAllNamed(AppRoutes.login);
                              },
                              isPrimary: true,
                            ),
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: _logoutButton(
                              context: context,
                              text: "Cancel",
                              backgroundColor:
                              context.colorScheme.surfaceContainerHigh,
                              foregroundColor:
                              context.colorScheme.onSurface,
                              onPressed: () => Get.back(),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: _logoutButton(
                              context: context,
                              text: "Logout",
                              backgroundColor:
                              context.colorScheme.error,
                              foregroundColor:
                              context.colorScheme.onError,
                              onPressed: () async {
                                await Supabase
                                    .instance
                                    .client
                                    .auth
                                    .signOut();

                                StorageManager.removeUserData();

                                Get.offAllNamed(AppRoutes.login);
                              },
                              isPrimary: true,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    barrierDismissible: true,
  );
}

Widget _logoutButton({
  required BuildContext context,
  required String text,
  required Color backgroundColor,
  required Color foregroundColor,
  required VoidCallback onPressed,
  bool isPrimary = false,
}) {
  return ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      elevation: 0,
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          fontWeight: isPrimary
              ? FontWeight.w600
              : FontWeight.w500,
        ),
      ),
    ),
  );
}