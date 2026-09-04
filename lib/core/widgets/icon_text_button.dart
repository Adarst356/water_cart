import 'package:flutter/material.dart';

import '../theme/theme_colors.dart';
import '../utils/extensions.dart';

/// @Created by akash on 06-01-2026.
/// Know more about author at https://akash.cloudemy.in

class IconTextButton extends StatelessWidget {
  const IconTextButton({
    super.key,
    this.onPressed,
    required this.label,
    required this.icon, this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      label: Text(label,overflow: TextOverflow.ellipsis,maxLines: 1,),
      icon: Icon(icon),
      style: TextButton.styleFrom(
        backgroundColor: (color ?? context.colorScheme.primary).withOpacityX(0.1),
        foregroundColor: color ?? context.colorScheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
