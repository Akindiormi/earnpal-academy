import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/user_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale, _opacity, _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 1200));
    _scale   = Tween(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _opacity = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut)));
    _glow    = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOut)));

    _ctrl.forward().then((_) => _navigate());
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    final isOnboarded = await UserService.isOnboarded();
    final isLoggedIn  = await UserService.isLoggedIn();
    if (mounted) {
      if (!isOnboarded) {
        Navigator.of(context).pushReplacementNamed('/onboarding');
      } else if (!isLoggedIn) {
        Navigator.of(context).pushReplacementNamed('/welcome');
      } else {
        await UserService.updateStreak();
        Navigator.of(context).pushReplacementNamed('/main');
      }
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Center(
          child: FadeTransition(
            opacity: _opacity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo with glow
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.purple600
                            .withOpacity(0.5 * _glow.value),
                        blurRadius: 48, spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: ScaleTransition(
                    scale: _scale,
                    child: Image.asset(
                      'assets/logo.png',
                      width: 100, height: 100,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.local_fire_department_rounded,
                          color: Colors.white, size: 52),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ScaleTransition(
                  scale: _scale,
                  child: Text('EarnPal',
                      style: AppTypography.h1(color: AppColors.textPrimary)
                          .copyWith(fontWeight: FontWeight.w800,
                          letterSpacing: -0.5)),
                ),
                const SizedBox(height: 8),
                FadeTransition(
                  opacity: _glow,
                  child: Text('Learn Digital Skills',
                      style: AppTypography.caption()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
