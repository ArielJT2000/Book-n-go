import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:book_n_go/core/router/app_router.dart';
import 'package:book_n_go/core/session/app_session.dart';
import 'package:book_n_go/features/documents/data/itinerary_folder.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/animated_brand_logo.dart';
import 'package:book_n_go/core/widgets/liquid_logo_animation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _wobbleController;
  late final Animation<double> _textFade;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _wobbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();

    _textFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.68, 1, curve: Curves.easeIn),
    );

    _entranceController.forward();
    _openNext();
  }

  Future<void> _openNext() async {
    final wait = Future<void>.delayed(const Duration(milliseconds: 3600));
    User? user;
    try {
      user = await FirebaseAuth.instance.authStateChanges().first;
    } catch (_) {
      user = null;
    }
    await wait;
    if (!mounted) return;
    if (user != null) {
      AppSession.enterAccount();
      ItineraryFolder.ensureInBackground();
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _wobbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final logoWidth = (screenW * 0.78).clamp(260.0, 340.0);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _wobbleController,
            builder: (context, child) {
              return AmbientLiquidBackground(phase: _wobbleController.value);
            },
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: Listenable.merge([
                      _entranceController,
                      _wobbleController,
                    ]),
                    builder: (context, child) {
                      return AnimatedBrandLogo(
                        progress: _entranceController.value,
                        wobblePhase: _wobbleController.value,
                        width: logoWidth,
                        color: AppColors.lavender,
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  FadeTransition(
                    opacity: _textFade,
                    child: Text(
                      'Tu viaje, tu ritmo',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.signature.copyWith(
                        fontSize: 28,
                        color: AppColors.lavender.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
