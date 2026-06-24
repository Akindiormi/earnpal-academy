import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/user_service.dart';
import '../../widgets/buttons/app_buttons.dart';

const List<Map<String, dynamic>> kAvatars = [
  {'color': Color(0xFF7C3AED), 'icon': Icons.person_rounded},
  {'color': Color(0xFF0891B2), 'icon': Icons.face_rounded},
  {'color': Color(0xFF059669), 'icon': Icons.face_2_rounded},
  {'color': Color(0xFFD97706), 'icon': Icons.face_3_rounded},
  {'color': Color(0xFFE11D48), 'icon': Icons.face_4_rounded},
  {'color': Color(0xFF4338CA), 'icon': Icons.face_5_rounded},
  {'color': Color(0xFF0D9488), 'icon': Icons.face_6_rounded},
  {'color': Color(0xFFDB2777), 'icon': Icons.emoji_people_rounded},
];

const List<String> kGoals = [
  '🚀 Entrepreneurship', '📱 Social Media', '💎 Personal Brand',
  '💼 Freelancing', '🌐 Online Business', '🎥 Content Creation',
  '📣 Marketing', '⚡ Productivity',
];

// ═══════════════════════════
//  WELCOME SCREEN
// ═══════════════════════════
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              // Logo
              Container(
                width: 88, height: 88,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.glow(AppColors.purple600),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Image.asset('assets/logo.png',
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.local_fire_department_rounded,
                        color: Colors.white, size: 44)),
                ),
              ),
              const SizedBox(height: 24),
              Text('EarnPal',
                  style: AppTypography.display()
                      .copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('Your free digital skills academy',
                  style: AppTypography.body(),
                  textAlign: TextAlign.center),

              const Spacer(flex: 2),

              // Stats row
              Row(
                children: [
                  _WelcomeStat('55+', 'Free Lessons'),
                  const SizedBox(width: 12),
                  _WelcomeStat('8', 'Skill Areas'),
                  const SizedBox(width: 12),
                  _WelcomeStat('0₦', 'Forever Free'),
                ],
              ),

              const SizedBox(height: 32),

              PrimaryBtn(
                label: 'Create Free Account',
                icon: Icons.person_add_rounded,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SignUpScreen())),
              ),
              const SizedBox(height: 12),
              GhostBtn(
                label: 'Already have an account? Log in',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen())),
              ),
              const SizedBox(height: 24),
              Text(
                'By continuing, you agree that EarnPal is a free\n'
                'educational platform. No fees, no payments.',
                textAlign: TextAlign.center,
                style: AppTypography.micro(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeStat extends StatelessWidget {
  final String value, label;
  const _WelcomeStat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(value, style: AppTypography.h2(color: AppColors.purple400)
                .copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: AppTypography.micro(),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════
//  SIGN UP SCREEN
// ═══════════════════════════
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _pageCtrl = PageController();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  int _step = 0, _avatar = 0;
  bool _obscure = true, _loading = false;
  final List<String> _goals = [];

  @override
  void dispose() {
    _pageCtrl.dispose(); _nameCtrl.dispose();
    _emailCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_step == 0) {
      if (_nameCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty) {
        _snack('Please fill in all fields'); return;
      }
      setState(() => _step = 1);
      _pageCtrl.nextPage(duration: AppMotion.page, curve: AppMotion.easeOut);
    } else if (_step == 1) {
      setState(() => _step = 2);
      _pageCtrl.nextPage(duration: AppMotion.page, curve: AppMotion.easeOut);
    } else {
      _finish();
    }
  }

  void _prev() {
    if (_step > 0) {
      setState(() => _step--);
      _pageCtrl.previousPage(
          duration: AppMotion.page, curve: AppMotion.easeOut);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _finish() async {
    setState(() => _loading = true);
    await UserService.saveUser(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      avatarIndex: _avatar,
      goals: _goals,
    );
    await UserService.completeOnboarding();
    await UserService.updateStreak();
    if (mounted) Navigator.of(context).pushReplacementNamed('/main');
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: AppTypography.body(color: Colors.white)),
      backgroundColor: AppColors.purple700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: AppColors.textPrimary),
                    onPressed: _prev,
                    tooltip: 'Back',
                  ),
                  const Spacer(),
                  // Step indicator
                  Row(children: List.generate(3, (i) => AnimatedContainer(
                    duration: AppMotion.normal,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _step == i ? 20 : 6, height: 6,
                    decoration: BoxDecoration(
                      color: _step >= i
                          ? AppColors.purple500 : AppColors.border,
                      borderRadius: BorderRadius.circular(
                          AppSpacing.radiusFull),
                    ),
                  ))),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _StepCredentials(
                    nameCtrl: _nameCtrl, emailCtrl: _emailCtrl,
                    passCtrl: _passCtrl, obscure: _obscure,
                    onToggle: () => setState(() => _obscure = !_obscure),
                    onNext: _next,
                    onLogin: () => Navigator.pushReplacement(context,
                        MaterialPageRoute(builder: (_) => const LoginScreen())),
                  ),
                  _StepAvatar(
                    selected: _avatar,
                    onSelect: (i) => setState(() => _avatar = i),
                    onNext: _next,
                    name: _nameCtrl.text,
                  ),
                  _StepGoals(
                    selected: _goals,
                    onToggle: (g) => setState(() =>
                        _goals.contains(g) ? _goals.remove(g) : _goals.add(g)),
                    onFinish: _finish,
                    loading: _loading,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCredentials extends StatelessWidget {
  final TextEditingController nameCtrl, emailCtrl, passCtrl;
  final bool obscure;
  final VoidCallback onToggle, onNext, onLogin;

  const _StepCredentials({
    required this.nameCtrl, required this.emailCtrl, required this.passCtrl,
    required this.obscure, required this.onToggle,
    required this.onNext, required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text('Create Account', style: AppTypography.display()),
          const SizedBox(height: 4),
          Text('Join thousands of digital learners',
              style: AppTypography.body()),
          const SizedBox(height: 32),

          _Field(ctrl: nameCtrl, hint: 'Full name',
              icon: Icons.person_rounded),
          const SizedBox(height: 12),
          _Field(ctrl: emailCtrl, hint: 'Email address',
              icon: Icons.email_rounded,
              type: TextInputType.emailAddress),
          const SizedBox(height: 12),
          _Field(ctrl: passCtrl, hint: 'Password',
              icon: Icons.lock_rounded, obscure: obscure,
              suffix: IconButton(
                icon: Icon(obscure ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded,
                    color: AppColors.textMuted, size: 20),
                onPressed: onToggle,
              )),
          const SizedBox(height: 24),

          PrimaryBtn(label: 'Continue',
              icon: Icons.arrow_forward_rounded, onTap: onNext),
          const SizedBox(height: 16),
          Center(child: GestureDetector(
            onTap: onLogin,
            child: RichText(
              text: TextSpan(
                text: 'Already have an account? ',
                style: AppTypography.body(),
                children: [
                  TextSpan(text: 'Log in',
                      style: AppTypography.body(color: AppColors.purple400)
                          .copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }
}

class _StepAvatar extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onNext;
  final String name;

  const _StepAvatar({required this.selected, required this.onSelect,
      required this.onNext, required this.name});

  @override
  Widget build(BuildContext context) {
    final first = name.trim().split(' ').first;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pick your avatar', style: AppTypography.display()),
          const SizedBox(height: 4),
          Text('Hey $first! How will you appear to others?',
              style: AppTypography.body()),
          const SizedBox(height: 24),

          // Selected preview
          Center(
            child: AnimatedContainer(
              duration: AppMotion.normal,
              width: 88, height: 88,
              decoration: BoxDecoration(
                color: kAvatars[selected]['color'] as Color,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.purple400, width: 3),
                boxShadow: AppShadows.glow(
                    kAvatars[selected]['color'] as Color),
              ),
              child: Icon(kAvatars[selected]['icon'] as IconData,
                  color: Colors.white, size: 44),
            ),
          ),
          const SizedBox(height: 24),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, crossAxisSpacing: 10, mainAxisSpacing: 10,
            ),
            itemCount: kAvatars.length,
            itemBuilder: (_, i) {
              final isSelected = selected == i;
              return GestureDetector(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: AppMotion.normal,
                  decoration: BoxDecoration(
                    color: kAvatars[i]['color'] as Color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? AppColors.purple300 : Colors.transparent,
                      width: 3,
                    ),
                  ),
                  child: Icon(kAvatars[i]['icon'] as IconData,
                      color: Colors.white, size: 28),
                ),
              );
            },
          ),
          const Spacer(),
          PrimaryBtn(label: 'Looks great!',
              icon: Icons.check_rounded, onTap: onNext),
        ],
      ),
    );
  }
}

class _StepGoals extends StatelessWidget {
  final List<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onFinish;
  final bool loading;

  const _StepGoals({required this.selected, required this.onToggle,
      required this.onFinish, required this.loading});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What do you want\nto learn?',
              style: AppTypography.display()),
          const SizedBox(height: 4),
          Text('Select all that interest you',
              style: AppTypography.body()),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, childAspectRatio: 2.4,
                crossAxisSpacing: 10, mainAxisSpacing: 10,
              ),
              itemCount: kGoals.length,
              itemBuilder: (_, i) {
                final isSelected = selected.contains(kGoals[i]);
                return GestureDetector(
                  onTap: () => onToggle(kGoals[i]),
                  child: AnimatedContainer(
                    duration: AppMotion.normal,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.purple700.withOpacity(0.3)
                          : AppColors.bgCard,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.purple500 : AppColors.border,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Center(
                      child: Text(kGoals[i],
                          textAlign: TextAlign.center,
                          style: AppTypography.label(
                            color: isSelected
                                ? AppColors.purple300
                                : AppColors.textSecondary,
                          ).copyWith(fontSize: 12)),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          loading
              ? const Center(child: CircularProgressIndicator(
                  color: AppColors.purple500))
              : PrimaryBtn(
                  label: selected.isEmpty ? 'Skip' : "Let's Learn!",
                  icon: Icons.rocket_launch_rounded,
                  onTap: onFinish,
                ),
        ],
      ),
    );
  }
}

// ═══════════════════════════
//  LOGIN SCREEN
// ═══════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true, _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose();
  }

  Future<void> _login() async {
    if (_emailCtrl.text.trim().isEmpty) {
      _snack('Please enter your email'); return;
    }
    setState(() => _loading = true);
    final user = await UserService.getUser();
    final saved = (user['email'] as String? ?? '').toLowerCase();
    if (saved.isEmpty) {
      setState(() => _loading = false);
      _snack('No account found. Please sign up.');
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const SignUpScreen()));
      return;
    }
    if (saved == _emailCtrl.text.trim().toLowerCase()) {
      await UserService.updateStreak();
      if (mounted) Navigator.of(context).pushReplacementNamed('/main');
    } else {
      setState(() => _loading = false);
      _snack('Email not recognised. Try signing up.');
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: AppTypography.body(color: Colors.white)),
      backgroundColor: AppColors.purple700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded,
                    color: AppColors.textPrimary),
                onPressed: () => Navigator.pop(context),
                tooltip: 'Back',
              ),
              const SizedBox(height: 24),

              Text('Welcome back 👋', style: AppTypography.display()),
              const SizedBox(height: 4),
              Text('Log in to continue your learning journey',
                  style: AppTypography.body()),
              const SizedBox(height: 32),

              _Field(ctrl: _emailCtrl, hint: 'Email address',
                  icon: Icons.email_rounded,
                  type: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _Field(ctrl: _passCtrl, hint: 'Password',
                  icon: Icons.lock_rounded, obscure: _obscure,
                  suffix: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                        color: AppColors.textMuted, size: 20),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  )),
              const SizedBox(height: 24),

              PrimaryBtn(label: 'Log In',
                  icon: Icons.arrow_forward_rounded,
                  onTap: _login, isLoading: _loading),
              const SizedBox(height: 16),

              Center(child: GestureDetector(
                onTap: () => Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const SignUpScreen())),
                child: RichText(
                  text: TextSpan(
                    text: "Don't have an account? ",
                    style: AppTypography.body(),
                    children: [
                      TextSpan(text: 'Sign up free',
                          style: AppTypography.body(color: AppColors.purple400)
                              .copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shared field ───
class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType type;
  final Widget? suffix;

  const _Field({
    required this.ctrl, required this.hint, required this.icon,
    this.obscure = false, this.type = TextInputType.text, this.suffix,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: ctrl,
    obscureText: obscure,
    keyboardType: type,
    style: AppTypography.body(color: AppColors.textPrimary),
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
      suffixIcon: suffix,
    ),
  );
}
