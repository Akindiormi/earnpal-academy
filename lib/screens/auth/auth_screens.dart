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
  ' Entrepreneurship', ' Social Media', ' Personal Brand',
  ' Freelancing', ' Online Business', ' Content Creation',
  ' Marketing', '⚡ Productivity',
];

// ═══════════════════════════
// WELCOME SCREEN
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
                  padding: const EdgeInsets.all(14),
                  child: Image.asset(
                    'assets/logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.local_fire_department_rounded,
                      color: Colors.white, size: 44),
                  ),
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
// SIGN UP SCREEN
// ═══════════════════════════
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _pageCtrl    = PageController();
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  int _step = 0, _avatar = 0;
  bool _loading = false;
  final List<String> _goals = [];

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    setState(() => _step = step);
    _pageCtrl.animateToPage(step,
      duration: AppMotion.page, curve: AppMotion.easeOut);
  }

  void _prev() {
    if (_step > 0) {
      _goToStep(_step - 1);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _finish() async {
    setState(() => _loading = true);
    await UserService.saveUser(
      name:        _nameCtrl.text.trim(),
      email:       _emailCtrl.text.trim(),
      avatarIndex: _avatar,
      goals:       _goals,
    );
    await UserService.completeOnboarding();
    await UserService.updateStreak();
    if (mounted) Navigator.of(context).pushReplacementNamed('/main');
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
                      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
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
                    nameCtrl:    _nameCtrl,
                    emailCtrl:   _emailCtrl,
                    passCtrl:    _passCtrl,
                    confirmCtrl: _confirmCtrl,
                    onNext: () => _goToStep(1),
                    onLogin: () => Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const LoginScreen())),
                  ),
                  _StepAvatar(
                    selected: _avatar,
                    onSelect: (i) => setState(() => _avatar = i),
                    onNext: () => _goToStep(2),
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

// ─── Step 1: Credentials (now stateful for inline errors) ───
class _StepCredentials extends StatefulWidget {
  final TextEditingController nameCtrl, emailCtrl, passCtrl, confirmCtrl;
  final VoidCallback onNext, onLogin;

  const _StepCredentials({
    required this.nameCtrl,
    required this.emailCtrl,
    required this.passCtrl,
    required this.confirmCtrl,
    required this.onNext,
    required this.onLogin,
  });

  @override
  State<_StepCredentials> createState() => _StepCredentialsState();
}

class _StepCredentialsState extends State<_StepCredentials> {
  String? _nameError, _emailError, _passError, _confirmError;
  bool _obscurePass = true, _obscureConfirm = true;

  static final _emailRegex =
      RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

  void _validate() {
    final name    = widget.nameCtrl.text.trim();
    final email   = widget.emailCtrl.text.trim();
    final pass    = widget.passCtrl.text;
    final confirm = widget.confirmCtrl.text;

    setState(() {
      _nameError = name.isEmpty
          ? 'Name cannot be empty' : null;
      _emailError = email.isEmpty
          ? 'Email is required'
          : !_emailRegex.hasMatch(email)
              ? 'Enter a valid email address' : null;
      _passError = pass.isEmpty
          ? 'Password is required'
          : pass.length < 6
              ? 'Password must be at least 6 characters' : null;
      _confirmError = confirm != pass
          ? 'Passwords do not match' : null;
    });

    if (_nameError == null && _emailError == null &&
        _passError == null && _confirmError == null) {
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // Premium header with gradient accent
          ShaderMask(
            shaderCallback: (bounds) =>
                AppColors.primaryGradient.createShader(bounds),
            child: Text('Create Account',
              style: AppTypography.display().copyWith(color: Colors.white)),
          ),
          const SizedBox(height: 6),
          Text('Join thousands of digital learners',
            style: AppTypography.body()),
          const SizedBox(height: 32),

          _ValidatedField(
            ctrl: widget.nameCtrl,
            hint: 'Full name',
            icon: Icons.person_rounded,
            errorText: _nameError,
            onChanged: (_) => setState(() => _nameError = null),
          ),
          const SizedBox(height: 14),
          _ValidatedField(
            ctrl: widget.emailCtrl,
            hint: 'Email address',
            icon: Icons.email_rounded,
            type: TextInputType.emailAddress,
            errorText: _emailError,
            onChanged: (_) => setState(() => _emailError = null),
          ),
          const SizedBox(height: 14),
          _ValidatedField(
            ctrl: widget.passCtrl,
            hint: 'Password (min. 6 characters)',
            icon: Icons.lock_rounded,
            obscure: _obscurePass,
            errorText: _passError,
            onChanged: (_) => setState(() => _passError = null),
            suffix: IconButton(
              icon: Icon(
                _obscurePass ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded,
                color: AppColors.textMuted, size: 20),
              onPressed: () =>
                  setState(() => _obscurePass = !_obscurePass),
            ),
          ),
          const SizedBox(height: 14),
          _ValidatedField(
            ctrl: widget.confirmCtrl,
            hint: 'Confirm password',
            icon: Icons.lock_outline_rounded,
            obscure: _obscureConfirm,
            errorText: _confirmError,
            onChanged: (_) => setState(() => _confirmError = null),
            suffix: IconButton(
              icon: Icon(
                _obscureConfirm ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded,
                color: AppColors.textMuted, size: 20),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
          const SizedBox(height: 28),

          PrimaryBtn(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onTap: _validate,
          ),
          const SizedBox(height: 20),
          Center(
            child: GestureDetector(
              onTap: widget.onLogin,
              child: RichText(
                text: TextSpan(
                  text: 'Already have an account? ',
                  style: AppTypography.body(),
                  children: [
                    TextSpan(
                      text: 'Log in',
                      style: AppTypography.body(color: AppColors.purple400)
                          .copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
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

  const _StepAvatar({
    required this.selected, required this.onSelect,
    required this.onNext, required this.name,
  });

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
          PrimaryBtn(
            label: 'Looks great!',
            icon: Icons.check_rounded,
            onTap: onNext,
          ),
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

  const _StepGoals({
    required this.selected, required this.onToggle,
    required this.onFinish, required this.loading,
  });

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
// LOGIN SCREEN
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
  String? _emailError, _passError, _generalError;

  static final _emailRegex =
      RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

  @override
  void dispose() {
    _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose();
  }

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final pass  = _passCtrl.text;

    // Validate
    setState(() {
      _emailError = email.isEmpty
          ? 'Email is required'
          : !_emailRegex.hasMatch(email)
              ? 'Enter a valid email address' : null;
      _passError  = pass.isEmpty ? 'Password is required' : null;
      _generalError = null;
    });

    if (_emailError != null || _passError != null) return;

    setState(() => _loading = true);
    final user  = await UserService.getUser();
    final saved = (user['email'] as String? ?? '').toLowerCase();
    if (saved.isEmpty) {
      setState(() { _loading = false; _generalError = null; });
      _snack('No account found. Please sign up.');
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const SignUpScreen()));
      }
      return;
    }
    if (saved == email.toLowerCase()) {
      await UserService.updateStreak();
      if (mounted) Navigator.of(context).pushReplacementNamed('/main');
    } else {
      setState(() {
        _loading = false;
        _emailError = 'Email not recognised. Try signing up.';
      });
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

              ShaderMask(
                shaderCallback: (bounds) =>
                    AppColors.primaryGradient.createShader(bounds),
                child: Text('Welcome back ',
                  style: AppTypography.display().copyWith(color: Colors.white)),
              ),
              const SizedBox(height: 6),
              Text('Log in to continue your learning journey',
                style: AppTypography.body()),
              const SizedBox(height: 36),

              _ValidatedField(
                ctrl: _emailCtrl,
                hint: 'Email address',
                icon: Icons.email_rounded,
                type: TextInputType.emailAddress,
                errorText: _emailError,
                onChanged: (_) => setState(() {
                  _emailError = null; _generalError = null;
                }),
              ),
              const SizedBox(height: 14),
              _ValidatedField(
                ctrl: _passCtrl,
                hint: 'Password',
                icon: Icons.lock_rounded,
                obscure: _obscure,
                errorText: _passError,
                onChanged: (_) => setState(() {
                  _passError = null; _generalError = null;
                }),
                suffix: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    color: AppColors.textMuted, size: 20),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),

              if (_generalError != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.info_outline,
                      color: AppColors.errorRed, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(_generalError!,
                        style: AppTypography.caption(
                          color: AppColors.errorRed)),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 28),

              PrimaryBtn(
                label: 'Log In',
                icon: Icons.arrow_forward_rounded,
                onTap: _login,
                isLoading: _loading,
              ),
              const SizedBox(height: 20),

              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const SignUpScreen())),
                  child: RichText(
                    text: TextSpan(
                      text: "Don't have an account? ",
                      style: AppTypography.body(),
                      children: [
                        TextSpan(
                          text: 'Sign up free',
                          style: AppTypography.body(color: AppColors.purple400)
                              .copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shared validated field ───────────────────────────────────────────────────

class _ValidatedField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType type;
  final Widget? suffix;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const _ValidatedField({
    required this.ctrl,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.type = TextInputType.text,
    this.suffix,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: ctrl,
          obscureText: obscure,
          keyboardType: type,
          onChanged: onChanged,
          style: AppTypography.body(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon,
              color: hasError ? AppColors.errorRed : AppColors.textMuted,
              size: 20),
            suffixIcon: suffix,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: BorderSide(
                color: hasError
                    ? AppColors.errorRed.withOpacity(0.6)
                    : AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: BorderSide(
                color: hasError ? AppColors.errorRed : AppColors.purple500,
                width: 2),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded,
                  size: 13, color: AppColors.errorRed),
                const SizedBox(width: 5),
                Text(errorText!,
                  style: AppTypography.micro(color: AppColors.errorRed)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

