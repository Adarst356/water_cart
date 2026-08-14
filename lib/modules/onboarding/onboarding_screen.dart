import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/extensions.dart';
import '../../core/utils/spacing.dart';
import '../../route/app_routes.dart';

/// @Created for Water Kart App
/// Beautiful Onboarding Screen with water theme - Responsive & Adaptive

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _waveController;
  late AnimationController _floatController;
  late AnimationController _fadeController;

  late Animation<double> _waveAnimation;
  late Animation<double> _floatAnimation;
  late Animation<double> _fadeAnimation;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: "Pure Water,\nDelivered Fresh",
      subtitle: "Premium quality water sourced from the finest springs, delivered right to your doorstep.",
      accentColor: const Color(0xFF1565C0),
      lightColor: const Color(0xFFE3F2FD),
      icon: Icons.water_drop_rounded,
      tagline: "100% Pure",
    ),
    OnboardingData(
      title: "Order in\nSeconds",
      subtitle: "Choose your quantity, pick a time slot, and we'll handle the rest. It's that simple.",
      accentColor: const Color(0xFF0277BD),
      lightColor: const Color(0xFFE1F5FE),
      icon: Icons.delivery_dining_rounded,
      tagline: "Fast Delivery",
    ),
    OnboardingData(
      title: "Track Every\nDrop",
      subtitle: "Real-time tracking from our facility to your home. Know exactly when your water arrives.",
      accentColor: const Color(0xFF275DAE),
      lightColor: const Color(0xFFEDE7F6),
      icon: Icons.location_on_rounded,
      tagline: "Live Tracking",
    ),
  ];

  @override
  void initState() {
    super.initState();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();

    _waveAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
    );

    _floatAnimation = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _waveController.dispose();
    _floatController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
    _fadeController.reset();
    _fadeController.forward();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: Stack(
        children: [
          // Animated wave background
          AnimatedBuilder(
            animation: _waveAnimation,
            builder: (context, child) {
              return CustomPaint(
                painter: _WavePainter(
                  progress: _waveAnimation.value,
                  color: _pages[_currentPage].accentColor,
                  onSurfaceColor: context.colorScheme.onPrimary,
                ),
                size: Size(
                  context.screenWidth,
                  context.screenHeight,
                ),
              );
            },
          ),

          // Main content
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  children: [
                    // Top bar: logo + skip
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Logo
                          Expanded(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.water_drop,
                                  color: context.colorScheme.onPrimary,
                                  size: 28,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    "WaterKart",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textStyle.titleMedium?.copyWith(
                                      color: context.colorScheme.onPrimary,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Skip button
                          if (_currentPage < _pages.length - 1)
                            GestureDetector(
                              onTap: () => Get.offAllNamed(AppRoutes.login),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: context.colorScheme.onPrimary.withOpacityX(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: context.colorScheme.onPrimary.withOpacityX(0.4),
                                  ),
                                ),
                                child: Text(
                                  "Skip",
                                  style: context.textStyle.labelLarge?.copyWith(
                                    color: context.colorScheme.onPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Page view
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        onPageChanged: _onPageChanged,
                        itemCount: _pages.length,
                        itemBuilder: (context, index) {
                          return SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: _OnboardingPage(
                                data: _pages[index],
                                floatAnimation: _floatAnimation,
                                fadeAnimation: _fadeAnimation,
                                isActive: index == _currentPage,
                                isTabletDevice: context.isTabletDevice,
                                isLandscapeMode: context.isLandscapeMode,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Bottom section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Dot indicators
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              _pages.length,
                                  (i) => AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: i == _currentPage ? 28 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i == _currentPage
                                      ? context.colorScheme.onPrimary
                                      : context.colorScheme.onPrimary.withOpacityX(0.4),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Next / Get Started button
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 400),
                            child: GestureDetector(
                              onTap: _nextPage,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: double.infinity,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: context.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                      _pages[_currentPage].accentColor.withOpacityX(0.3),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            _currentPage == _pages.length - 1
                                                ? "Get Started"
                                                : "Continue",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: context.textStyle.titleMedium?.copyWith(
                                              color: _pages[_currentPage].accentColor,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          _currentPage == _pages.length - 1
                                              ? Icons.rocket_launch_rounded
                                              : Icons.arrow_forward_rounded,
                                          color: _pages[_currentPage].accentColor,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final OnboardingData data;
  final Animation<double> floatAnimation;
  final Animation<double> fadeAnimation;
  final bool isActive;
  final bool isTabletDevice;
  final bool isLandscapeMode;

  const _OnboardingPage({
    required this.data,
    required this.floatAnimation,
    required this.fadeAnimation,
    required this.isActive,
    required this.isTabletDevice,
    required this.isLandscapeMode,
  });

  @override
  Widget build(BuildContext context) {
    final double iconSize = (isTabletDevice || isLandscapeMode) ? 140 : 180;
    
    return FadeTransition(
      opacity: fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Floating icon card
            AnimatedBuilder(
              animation: floatAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, floatAnimation.value),
                  child: child,
                );
              },
              child: Container(
                width: iconSize,
                height: iconSize,
                decoration: BoxDecoration(
                  color: context.colorScheme.onPrimary.withOpacityX(0.25),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.colorScheme.onPrimary.withOpacityX(0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: context.colorScheme.shadow.withOpacityX(0.1),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      data.icon,
                      size: iconSize * 0.4,
                      color: context.colorScheme.onPrimary,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: context.colorScheme.onPrimary.withOpacityX(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        data.tagline,
                        style: TextStyle(
                          color: context.colorScheme.onPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 48),

            // Title
            Text(
              data.title,
              textAlign: TextAlign.center,
              style: context.textStyle.headlineMedium?.copyWith(
                color: context.colorScheme.onPrimary,
                fontWeight: FontWeight.w800,
                height: 1.15,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 16),

            // Subtitle
            Text(
              data.subtitle,
              textAlign: TextAlign.center,
              style: context.textStyle.bodyLarge?.copyWith(
                color: context.colorScheme.onPrimary.withOpacityX(0.85),
                height: 1.6,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Wave painter for animated background
class _WavePainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color onSurfaceColor;

  _WavePainter({
    required this.progress,
    required this.color,
    required this.onSurfaceColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background gradient
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color,
          color.withBlue((color.blue + 40).clamp(0, 255)),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      bgPaint,
    );

    // Wave 1 - large, subtle
    final wave1Paint = Paint()
      ..color = onSurfaceColor.withOpacityX(0.08)
      ..style = PaintingStyle.fill;

    final wave1Path = Path();
    wave1Path.moveTo(0, size.height * 0.6);
    for (double x = 0; x <= size.width; x++) {
      final y = size.height * 0.6 +
          30 * (0.5 + 0.5 * progress) *
              _sin((x / size.width * 2 * 3.14159) + progress * 3.14159);
      wave1Path.lineTo(x, y);
    }
    wave1Path.lineTo(size.width, size.height);
    wave1Path.lineTo(0, size.height);
    wave1Path.close();
    canvas.drawPath(wave1Path, wave1Paint);

    // Wave 2 - smaller, offset
    final wave2Paint = Paint()
      ..color = onSurfaceColor.withOpacityX(0.06)
      ..style = PaintingStyle.fill;

    final wave2Path = Path();
    wave2Path.moveTo(0, size.height * 0.72);
    for (double x = 0; x <= size.width; x++) {
      final y = size.height * 0.72 +
          20 * (0.5 + 0.5 * (1 - progress)) *
              _sin((x / size.width * 2 * 3.14159) + (1 - progress) * 3.14159 * 1.5);
      wave2Path.lineTo(x, y);
    }
    wave2Path.lineTo(size.width, size.height);
    wave2Path.lineTo(0, size.height);
    wave2Path.close();
    canvas.drawPath(wave2Path, wave2Paint);

    // Bubble accents
    final bubblePaint = Paint()
      ..color = onSurfaceColor.withOpacityX(0.07)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
        Offset(size.width * 0.85, size.height * 0.12 + progress * 10), 60, bubblePaint);
    canvas.drawCircle(
        Offset(size.width * 0.1, size.height * 0.08 + (1 - progress) * 8), 35, bubblePaint);
  }

  double _sin(double x) => (x - x * x * x / 6 + x * x * x * x * x / 120) % 2 - 1;

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.progress != progress || old.color != color;
}

// Data model
class OnboardingData {
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color lightColor;
  final IconData icon;
  final String tagline;

  const OnboardingData({
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.lightColor,
    required this.icon,
    required this.tagline,
  });
}
