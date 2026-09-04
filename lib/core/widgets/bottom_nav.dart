/// @Created by Adarsh Tiwari on 6/17/2026
/// Improved Bottom Nav to be resilient to extreme font scaling.

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../utils/extensions.dart';

class ReusableBottomNav extends StatelessWidget {
  final int currentIndex;
  final List<BottomNavItem> items;
  final ValueChanged<int> onChanged;

  const ReusableBottomNav({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Get the current text scale factor
    final textScale = MediaQuery.of(context).textScaler.scale(1.0);
    
    return Container(
      // Instead of fixed height, we use constraints that adapt to font size
      constraints: BoxConstraints(
        minHeight: (65 * textScale.clamp(1.0, 1.5)).toDouble(),
        maxHeight: (110 * textScale.clamp(1.0, 1.8)).toDouble(),
      ),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.shadow.withOpacityX(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(
            items.length,
            (index) => Expanded(
              child: AnimatedNavItem(
                icon: items[index].icon,
                activeIcon: items[index].activeIcon,
                label: items[index].label,
                isActive: currentIndex == index,
                onTap: () => onChanged(index),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AnimatedNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const AnimatedNavItem({
    super.key,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? context.colorScheme.primary : context.colorScheme.outline;

    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (isActive)
                  Positioned(
                    top: -12,
                    child: SizedBox(
                      height: 55,
                      width: 55,
                      child: Lottie.asset(
                        "assets/json/circle_wave.json",
                        repeat: true,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                Icon(
                  isActive ? activeIcon : icon,
                  size: 24,
                  color: color,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.textStyle.labelSmall?.copyWith(
                  fontSize: 11, // Scales with system font
                  color: color,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BottomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const BottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
