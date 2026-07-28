/// @Created by Adarsh Tiwari on 6/17/2026
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
    return SafeArea(
      child: Container(
        height: 75,
        decoration: BoxDecoration(
          color: context.colorScheme.onPrimary,
          boxShadow: [
            BoxShadow(
              color: context.colorScheme.primary.withAlpha(20),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(
            items.length,
            (index) => AnimatedNavItem(
              icon: items[index].icon,
              label: items[index].label,
              isActive: currentIndex == index,
              onTap: () => onChanged(index),   activeIcon: items[index].activeIcon,


            ),
          ),
        ),
      ),
    );
  }
}

class AnimatedNavItem extends StatefulWidget {
  final IconData icon;

  final String label;

  final bool isActive;
  final IconData activeIcon;

  final VoidCallback onTap;

  const AnimatedNavItem({
    super.key,

    required this.icon,

    required this.label,
    required this.activeIcon,

    required this.isActive,

    required this.onTap,
  });

  @override
  State<AnimatedNavItem> createState() => _AnimatedNavItemState();
}

class _AnimatedNavItemState extends State<AnimatedNavItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();

    _waveController = AnimationController(
      vsync: this,

      duration: const Duration(milliseconds: 600),
    );

    if (widget.isActive) _waveController.value = 1;
  }

  @override
  void didUpdateWidget(covariant AnimatedNavItem oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !oldWidget.isActive) {
      _waveController.forward(from: 0);
    } else if (!widget.isActive && oldWidget.isActive) {
      _waveController.reverse();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),

      onTap: widget.onTap,

      child: AnimatedContainer(

        duration: const Duration(milliseconds: 250),

        padding: EdgeInsets.symmetric(
          horizontal: widget.isActive ? 16 : 12,

          vertical: 8,
        ),


        child:Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [

            if (widget.isActive)
              Positioned(
                top: -40,
                child: SizedBox(
                  height: 110,
                  width: 70,
                  child: Lottie.asset(
                    "assets/json/circle_wave.json",
                    repeat: true,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                widget.isActive
                    ? widget.activeIcon
                    : widget.icon,
                size: 24,
                color: widget.isActive
                    ? context.colorScheme.primary
                    : context.colorScheme.outline,
              ),
                const SizedBox(height: 2),
                Text(widget.label,style: TextStyle(fontWeight: FontWeight.w600,color: widget.isActive?context.colorScheme.surface:context.colorScheme.outline),),
              ],
            ),
          ],
        )
      ),
    );
  }
}

class WaterWavePainter extends CustomPainter {
  final double progress; // 0 to 1

  final Color color;

  WaterWavePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withAlpha(60);

    final path = Path();

    final waveHeight = 4.0;

    final baseY = size.height * (1 - progress);

    path.moveTo(0, baseY);

    for (double x = 0; x <= size.width; x++) {
      final y =
          baseY +
          waveHeight *
              (1 - progress) *
              (0.5 - (0.5 - (x / size.width)).abs()) *
              2;

      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);

    path.lineTo(0, size.height);

    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant WaterWavePainter oldDelegate) =>
      oldDelegate.progress != progress;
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
