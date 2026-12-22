import 'dart:math' as math;

import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_key.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_manager.dart';
import 'package:bhavapp/core/theme/app_colors.dart';
import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Stitch: "BHAVApp - Gradient Splash Screen".
/// Routes to Home when a session exists, otherwise to Login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 50),
  )..repeat();
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat(reverse: true);
  late final AnimationController _dots = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  )..forward();

  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    final loggedIn = await SharedPrefManager.instance.isLoggedIn();
    Get.offAllNamed(
      loggedIn ? PageIdentifier.home.path : PageIdentifier.login.path,
    );
  }

  @override
  void dispose() {
    _spin.dispose();
    _glow.dispose();
    _dots.dispose();
    _enter.dispose();
    super.dispose();
  }

  Animation<double> _fadeIn(double begin) => CurvedAnimation(
    parent: _enter,
    curve: Interval(begin, 1, curve: Curves.easeOut),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryDeep, AppColors.primary],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _PatternPainter())),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Portrait(spin: _spin, glow: _glow, fade: _fadeIn(0)),
                  const SizedBox(height: 16),
                  Text(
                    'BHAVApp',
                    style: AppTextStyles.largeTitle.copyWith(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Devotee Companion & Spiritual Sanctuary',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelMd.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeTransition(
                    opacity: _fadeIn(0.25),
                    child: Opacity(
                      opacity: 0.85,
                      child: Image.asset(
                        'assets/images/signature.png',
                        height: 36,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _LoadingDots(controller: _dots),
                      const SizedBox(height: 10),
                      Text(
                        'ENTERING DEVOTIONAL SANCTUARY...',
                        style: AppTextStyles.labelSm.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                          letterSpacing: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Portrait extends StatelessWidget {
  final Animation<double> spin;
  final Animation<double> glow;
  final Animation<double> fade;
  const _Portrait({required this.spin, required this.glow, required this.fade});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: glow,
            builder:
                (_, __) => Opacity(
                  opacity: 0.35 + 0.3 * glow.value,
                  child: Transform.scale(
                    scale: 1 + 0.05 * glow.value,
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.onPrimaryMuted.withValues(alpha: 0.35),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ),
          RotationTransition(
            turns: spin,
            child: CustomPaint(
              size: const Size(224, 224),
              painter: _DashedCirclePainter(
                Colors.white.withValues(alpha: 0.18),
              ),
            ),
          ),
          FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.05),
                end: Offset.zero,
              ).animate(fade),
              child: SizedBox(
                width: 192,
                height: 192,
                child: Image.asset(
                  'assets/images/gm_logo.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                  semanticLabel: 'HH Bhakti Ashraya Vaishnava Swami',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingDots extends StatelessWidget {
  final Animation<double> controller;
  const _LoadingDots({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder:
          (_, __) => Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final phase = (controller.value - i * 0.14) % 1.0;
              final t = (math.sin(phase * 2 * math.pi) + 1) / 2;
              return Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.35 + 0.55 * t),
                ),
              );
            }),
          ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  _DashedCirclePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
    final r = size.width / 2;
    const dashes = 72;
    for (var i = 0; i < dashes; i++) {
      final a = i * 2 * math.pi / dashes;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(r, r), radius: r),
        a,
        math.pi / dashes,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}

/// Faint repeating diamond lattice behind the splash.
class _PatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.05)
          ..strokeWidth = 1;
    const step = 48.0;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) => false;
}
