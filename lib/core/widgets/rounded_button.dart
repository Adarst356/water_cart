import 'package:flutter/material.dart';

import '../utils/extensions.dart';

/// @Created by akash on 24-12-2025.
/// Know more about author at https://akash.cloudemy.in

class RoundedButton extends StatelessWidget {
  const RoundedButton({
    super.key,
    this.onPressed,
    required this.text,
    this.width,
    this.isLoading = false,
    this.enabled = true,
    this.backgroundColor,
    this.foregroundColor,
    this.radius,
  });

  final VoidCallback? onPressed;
  final String text;
  final double? width;
  final double? radius;
  final bool isLoading;
  final bool enabled;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? context.colorScheme.primary,
          foregroundColor: foregroundColor ?? context.colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius ?? 12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          elevation: 0,
        ),
        child: isLoading
            ? CircularProgressIndicator(
                color:
                    foregroundColor ?? context.colorScheme.onPrimaryContainer,
                constraints: BoxConstraints(minHeight: 22, minWidth: 22),
              )
            : Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
      ),
    );
  }
}
