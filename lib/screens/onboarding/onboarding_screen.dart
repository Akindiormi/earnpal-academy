import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../../services/user_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _page = 0;

  void _next() {
    if (_page < 4) {
      _pageCtrl.nextPage(
          duration: AppMotion.page, curve: AppMotion.easeOut);
    } else {
      _complete();
    }
  }

  Future<void> _complete() async {
    await UserService.completeOnboarding();
    if (mounted) Navigator.of(context).pushReplacementNamed('/welcome');
  }

  @override
  void dispose() { _pageCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          PageView(
            controller: _pageCtrl,
            onPageChanged: (i) => setState(() => _page = i),
            physics: const BouncingScrollPhysics(),
            children: [
              _Page1(onNext: _next),
              _Page2(onNext: _next),
              _Page3(onNext: _next),
              _Page4(onNext: _next),
              _Page5(onComplete: _complete),
            ],
          ),

          // Skip
          if (_page < 4)
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextButton(
                    onPressed: _complete,
                    child: Text('Skip',
                        style: AppTypography.label(
                            color: AppColors.textMuted)),
                  ),
                ),
              ),
            ),

          // Page dots
          Positioned(
            bottom: 32, left: 0, right: 0,
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) => AnimatedContainer(
                  duration: AppMotion.normal,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _page == i ? 22 : 6, height: 6,
                  decoration: BoxDecoration(
                    color: _page == i
                        ? AppColors.purple500
                        : AppColors.border,
                    borderRadius: BorderRadius.circular(
                        AppSpacing.radiusFull),
                  ),
                )),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Page 1: Welcome ───
class _Page1 extends StatefulWidget {
  final VoidCallback onNext;
  const _Page1({required this.onNext});
  @override
  State<_Page1> createState() => _Page1State();
}

class _Page1State extends State<_Page1> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this,
        duration: const Duration(seconds: 2))..repeat(reverse: true);
    _pulse = Tween(begin: 0.92, end: 1.08)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 100),
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Pulsing logo illustration
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, child) => Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer glow ring
                        Transform.scale(
                          scale: _pulse.value,
                          child: Container(
                            width: 180, height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.purple600.withOpacity(0.15),
                                width: 2),
                            ),
                          ),
                        ),
                        // Middle ring
                        Container(
                          width: 140, height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.purple900.withOpacity(0.3),
                            border: Border.all(
                              color: AppColors.purple700.withOpacity(0.3),
                              width: 1.5),
                          ),
                        ),
                        // Logo
                        Container(
                          width: 96, height: 96,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            shape: BoxShape.circle,
                            boxShadow: AppShadows.glow(
                                AppColors.purple600, opacity: 0.5),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Image.asset('assets/logo.png',
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.local_fire_department_rounded,
                                  color: Colors.white, size: 48)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text('Welcome to EarnPal',
                      textAlign: TextAlign.center,
                      style: AppTypography.display()),
                  const SizedBox(height: 12),
                  Text(
                    'Your free digital skills academy.\nLearn at your own pace.',
                    textAlign: TextAlign.center,
                    style: AppTypography.body(),
                  ),
                ],
              ),
            ),
            PrimaryBtn(label: 'Get Started',
                icon: Icons.arrow_forward_rounded, onTap: widget.onNext),
          ],
        ),
      ),
    );
  }
}

// ─── Page 2: Learning paths ───
class _Page2 extends StatelessWidget {
  final VoidCallback onNext;
  const _Page2({required this.onNext});

  static const _paths = [
    (Icons.rocket_launch_rounded, 'Digital Entrepreneurship', AppColors.courseViolet),
    (Icons.trending_up_rounded,   'Social Media Growth',      AppColors.courseTeal),
    (Icons.work_rounded,          'Freelancing',              AppColors.courseOrange),
    (Icons.diamond_rounded,       'Personal Branding',        AppColors.courseGreen),
    (Icons.language_rounded,      'Online Business',          AppColors.courseRose),
    (Icons.campaign_rounded,      'Digital Marketing',        AppColors.courseIndigo),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Orbit illustration
            Center(
              child: SizedBox(
                width: 260, height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background circle
                    Container(
                      width: 200, height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.bgCard,
                        border: Border.all(
                            color: AppColors.border, width: 1),
                      ),
                    ),
                    // Orbit icons
                    ..._buildOrbit(),
                    // Center
                    Container(
                      width: 60, height: 60,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                        boxShadow: AppShadows.glow(AppColors.purple600),
                      ),
                      child: const Icon(Icons.school_rounded,
                          color: Colors.white, size: 28),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text('8 In-Demand\nDigital Skills',
                style: AppTypography.display()),
            const SizedBox(height: 8),
            Text('Everything you need to build\na career in the digital economy.',
                style: AppTypography.body()),
            const SizedBox(height: 20),
            // Skill pills
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _paths.map((p) => Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: p.$3.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  border: Border.all(color: p.$3.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(p.$1, color: p.$3, size: 13),
                    const SizedBox(width: 5),
                    Text(p.$2,
                        style: AppTypography.micro(color: AppColors.textSecondary)
                            .copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              )).toList(),
            ),
            const Spacer(),
            PrimaryBtn(label: 'Next',
                icon: Icons.arrow_forward_rounded, onTap: onNext),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildOrbit() {
    const r = 90.0;
    return List.generate(_paths.length, (i) {
      final angle = (i / _paths.length) * 2 * math.pi - math.pi / 2;
      return Positioned(
        left: 130 + r * math.cos(angle) - 22,
        top:  110 + r * math.sin(angle) - 22,
        child: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: _paths[i].$3.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: _paths[i].$3.withOpacity(0.4)),
          ),
          child: Icon(_paths[i].$1, color: _paths[i].$3, size: 20),
        ),
      );
    });
  }
}

// ─── Page 3: XP & Streaks ───
class _Page3 extends StatefulWidget {
  final VoidCallback onNext;
  const _Page3({required this.onNext});
  @override
  State<_Page3> createState() => _Page3State();
}

class _Page3State extends State<_Page3> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _xp;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 1600));
    _xp = Tween(begin: 0.0, end: 0.68)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    Future.delayed(const Duration(milliseconds: 400),
        () => _ctrl.forward());
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // XP illustration
            Center(
              child: SizedBox(
                width: 280, height: 200,
                child: Stack(
                  children: [
                    // Stat cards illustration
                    Positioned(
                      left: 0, top: 20,
                      child: _MiniStatCard(
                        icon: Icons.local_fire_department_rounded,
                        value: '7', label: 'Day Streak',
                        color: AppColors.streakOrange,
                      ),
                    ),
                    Positioned(
                      right: 0, top: 0,
                      child: _MiniStatCard(
                        icon: Icons.bolt_rounded,
                        value: '1,250', label: 'Total XP',
                        color: AppColors.xpGold,
                      ),
                    ),
                    Positioned(
                      bottom: 0, left: 40, right: 40,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Level 4',
                                    style: AppTypography.label()),
                                AnimatedBuilder(
                                  animation: _xp,
                                  builder: (_, __) => Text(
                                    '${(_xp.value * 100).toInt()}%',
                                    style: AppTypography.label(
                                        color: AppColors.purple400)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            AnimatedBuilder(
                              animation: _xp,
                              builder: (_, __) => ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusFull),
                                child: LinearProgressIndicator(
                                  value: _xp.value,
                                  backgroundColor: AppColors.border,
                                  valueColor: const AlwaysStoppedAnimation(
                                      AppColors.purple500),
                                  minHeight: 8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text('Earn XP &\nBuild Streaks',
                style: AppTypography.display()),
            const SizedBox(height: 12),
            Text(
              'Complete lessons to earn XP, level up,\n'
              'and unlock achievements.',
              style: AppTypography.body(),
            ),
            const SizedBox(height: 16),
            // Feature list
            ...[
              (Icons.bolt_rounded, AppColors.xpGold,
                  'Earn 10 XP for every lesson you complete'),
              (Icons.local_fire_department_rounded, AppColors.streakOrange,
                  'Build daily streaks by learning consistently'),
              (Icons.emoji_events_rounded, AppColors.purple400,
                  'Unlock badges as you hit milestones'),
            ].map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: f.$2.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(
                          AppSpacing.radiusSm),
                    ),
                    child: Icon(f.$1, color: f.$2, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(f.$3,
                      style: AppTypography.bodyMd())),
                ],
              ),
            )),
            const Spacer(),
            PrimaryBtn(label: 'Next',
                icon: Icons.arrow_forward_rounded, onTap: widget.onNext),
          ],
        ),
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;
  const _MiniStatCard({required this.icon, required this.value,
      required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: 130,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      border: Border.all(color: AppColors.border),
      boxShadow: AppShadows.card,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 8),
        Text(value, style: AppTypography.h2()),
        Text(label, style: AppTypography.micro()),
      ],
    ),
  );
}

// ─── Page 4: Community ───
class _Page4 extends StatelessWidget {
  final VoidCallback onNext;
  const _Page4({required this.onNext});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Community illustration
            Center(
              child: SizedBox(
                width: 280, height: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Connection lines
                    CustomPaint(
                      size: const Size(280, 200),
                      painter: _ConnectionPainter(),
                    ),
                    // Avatar nodes
                    ..._buildNodes(),
                    // Center — Telegram
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.telegramBlue.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.telegramBlue, width: 2),
                        boxShadow: AppShadows.glow(
                            AppColors.telegramBlue, opacity: 0.3),
                      ),
                      child: const Icon(Icons.send_rounded,
                          color: AppColors.telegramBlue, size: 28),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text('Learn Together,\nGrow Together',
                style: AppTypography.display()),
            const SizedBox(height: 12),
            Text(
              'Join a free Telegram community of learners.\n'
              'Share, network, and stay motivated.',
              style: AppTypography.body(),
            ),
            const SizedBox(height: 16),
            ...[
              'Ask questions and get answers from peers',
              'Get notified about new lessons and updates',
              'Network with learners across Africa',
            ].map((t) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: AppColors.successGreen, size: 18),
                  const SizedBox(width: 10),
                  Text(t, style: AppTypography.bodyMd()),
                ],
              ),
            )),
            const Spacer(),
            PrimaryBtn(label: 'Next',
                icon: Icons.arrow_forward_rounded, onTap: onNext),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildNodes() {
    const positions = [
      Offset(20, 20), Offset(220, 15), Offset(10, 140),
      Offset(230, 145), Offset(100, 5), Offset(155, 180),
    ];
    const colors = [
      AppColors.courseViolet, AppColors.courseTeal,
      AppColors.courseOrange, AppColors.courseGreen,
      AppColors.courseRose, AppColors.purple500,
    ];
    const icons = [
      Icons.person_rounded, Icons.face_rounded, Icons.face_2_rounded,
      Icons.face_3_rounded, Icons.face_4_rounded, Icons.face_5_rounded,
    ];
    return List.generate(6, (i) => Positioned(
      left: positions[i].dx, top: positions[i].dy,
      child: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          color: colors[i].withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: colors[i], width: 2),
        ),
        child: Icon(icons[i], color: colors[i], size: 20),
      ),
    ));
  }
}

class _ConnectionPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final center = Offset(size.width / 2, size.height / 2);
    const offsets = [
      Offset(41, 41), Offset(241, 36), Offset(31, 161),
      Offset(251, 166), Offset(121, 26), Offset(176, 201),
    ];
    for (final o in offsets) {
      canvas.drawLine(center, o, paint);
    }
  }
  @override
  bool shouldRepaint(_) => false;
}

// ─── Page 5: Get started ───
class _Page5 extends StatefulWidget {
  final VoidCallback onComplete;
  const _Page5({required this.onComplete});
  @override
  State<_Page5> createState() => _Page5State();
}

class _Page5State extends State<_Page5>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowCtrl;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(vsync: this,
        duration: const Duration(seconds: 2))..repeat(reverse: true);
    _glow = Tween(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _glowCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 100),
        child: Column(
          children: [
            const Spacer(flex: 2),
            AnimatedBuilder(
              animation: _glow,
              builder: (_, child) => Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(
                    color: AppColors.purple600
                        .withOpacity(0.4 * _glow.value),
                    blurRadius: 60, spreadRadius: 10,
                  )],
                ),
                child: child,
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Image.asset('assets/logo.png',
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.local_fire_department_rounded,
                        color: Colors.white, size: 56)),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Text("You're Ready!", textAlign: TextAlign.center,
                style: AppTypography.display()),
            const SizedBox(height: 12),
            Text(
              'Start learning digital skills today.\n'
              'Every lesson brings you closer to your goals.',
              textAlign: TextAlign.center,
              style: AppTypography.body(),
            ),
            const Spacer(flex: 2),
            PrimaryBtn(
              label: 'Enter EarnPal',
              icon: Icons.arrow_forward_rounded,
              onTap: widget.onComplete,
            ),
          ],
        ),
      ),
    );
  }
}
