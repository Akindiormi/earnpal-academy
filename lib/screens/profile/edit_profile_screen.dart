import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/user_service.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../../widgets/common/app_cards.dart';
import '../auth/auth_screens.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _handleCtrl;
  late int _avatar;
  late List<String> _selectedGoals;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _firstNameCtrl = TextEditingController(
      text: u['firstName'] as String? ?? '');
    _lastNameCtrl  = TextEditingController(
      text: u['lastName']  as String? ?? '');
    _bioCtrl       = TextEditingController(
      text: u['bio']       as String? ?? '');
    _locationCtrl  = TextEditingController(
      text: u['location']  as String? ?? '');
    _handleCtrl    = TextEditingController(
      text: u['handle']    as String? ?? '');
    _avatar        = u['avatarIndex'] as int? ?? 0;
    _selectedGoals = List<String>.from(u['goals'] ?? []);
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _bioCtrl.dispose();
    _locationCtrl.dispose();
    _handleCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await UserService.updateProfile(
      firstName:   _firstNameCtrl.text.trim(),
      lastName:    _lastNameCtrl.text.trim(),
      bio:         _bioCtrl.text.trim(),
      location:    _locationCtrl.text.trim(),
      handle:      _handleCtrl.text.trim(),
      avatarIndex: _avatar,
      goals:       _selectedGoals,
    );
    if (mounted) Navigator.pop(context);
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
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                      color: AppColors.textPrimary),
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'Back',
                  ),
                  Expanded(
                    child: Text('Edit Profile',
                      style: AppTypography.h2()
                          .copyWith(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Avatar picker ─────────────────────────────────────
                    _SectionTitle('Avatar'),
                    const SizedBox(height: 12),
                    Center(
                      child: AnimatedContainer(
                        duration: AppMotion.normal,
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: kAvatars[_avatar]['color'] as Color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.purple400, width: 3),
                          boxShadow: AppShadows.glow(
                            kAvatars[_avatar]['color'] as Color),
                        ),
                        child: Icon(kAvatars[_avatar]['icon'] as IconData,
                          color: Colors.white, size: 40),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: kAvatars.length,
                      itemBuilder: (_, i) {
                        final isSelected = _avatar == i;
                        return GestureDetector(
                          onTap: () => setState(() => _avatar = i),
                          child: AnimatedContainer(
                            duration: AppMotion.normal,
                            decoration: BoxDecoration(
                              color: kAvatars[i]['color'] as Color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.purple300
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: Icon(
                              kAvatars[i]['icon'] as IconData,
                              color: Colors.white, size: 26),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 28),

                    // ── Name fields ───────────────────────────────────────
                    _SectionTitle('Name'),
                    const SizedBox(height: 12),
                    _EditField(
                      ctrl: _firstNameCtrl,
                      hint: 'First name',
                      icon: Icons.person_rounded,
                    ),
                    const SizedBox(height: 12),
                    _EditField(
                      ctrl: _lastNameCtrl,
                      hint: 'Last name',
                      icon: Icons.person_outline_rounded,
                    ),

                    const SizedBox(height: 24),

                    // ── Bio ───────────────────────────────────────────────
                    _SectionTitle('Bio'),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _bioCtrl,
                      maxLines: 3,
                      maxLength: 150,
                      style:
                          AppTypography.body(color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Tell others about yourself...',
                        alignLabelWithHint: true,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Location ──────────────────────────────────────────
                    _SectionTitle('Location'),
                    const SizedBox(height: 12),
                    _EditField(
                      ctrl: _locationCtrl,
                      hint: 'City, Country',
                      icon: Icons.location_on_rounded,
                    ),

                    const SizedBox(height: 24),

                    // ── Social handle ─────────────────────────────────────
                    _SectionTitle('Social Handle'),
                    const SizedBox(height: 12),
                    _EditField(
                      ctrl: _handleCtrl,
                      hint: '@yourhandle',
                      icon: Icons.alternate_email_rounded,
                    ),

                    const SizedBox(height: 28),

                    // ── Learning goals ────────────────────────────────────
                    _SectionTitle('Learning Goals'),
                    const SizedBox(height: 4),
                    Text('Select all that apply',
                      style: AppTypography.bodyMd()),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2.4,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: kGoals.length,
                      itemBuilder: (_, i) {
                        final isSelected =
                            _selectedGoals.contains(kGoals[i]);
                        return GestureDetector(
                          onTap: () => setState(() => isSelected
                              ? _selectedGoals.remove(kGoals[i])
                              : _selectedGoals.add(kGoals[i])),
                          child: AnimatedContainer(
                            duration: AppMotion.normal,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.purple700.withOpacity(0.3)
                                  : AppColors.bgCard,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.purple500
                                    : AppColors.border,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                kGoals[i],
                                textAlign: TextAlign.center,
                                style: AppTypography.label(
                                  color: isSelected
                                      ? AppColors.purple300
                                      : AppColors.textSecondary,
                                ).copyWith(fontSize: 12),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 32),

                    // ── Save button ───────────────────────────────────────
                    _saving
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.purple500))
                        : PrimaryBtn(
                            label: 'Save Changes',
                            icon: Icons.check_rounded,
                            onTap: _save,
                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: AppTypography.h4().copyWith(color: AppColors.textSecondary),
  );
}

class _EditField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final IconData icon;
  final TextInputType type;

  const _EditField({
    required this.ctrl,
    required this.hint,
    required this.icon,
    this.type = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: ctrl,
    keyboardType: type,
    style: AppTypography.body(color: AppColors.textPrimary),
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
    ),
  );
}
