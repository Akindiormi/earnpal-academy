import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../services/user_service.dart';
import '../../widgets/common/app_cards.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../auth/auth_screens.dart';
import 'edit_profile_screen.dart';
import '../../data/courses_data.dart';
import '../courses/course_detail_screen.dart';

const _kWebsite = 'https://earnpalsolutions.com';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic> _user = {};
  int _coursesCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    UserService.refreshNotifier.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    UserService.refreshNotifier.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final user         = await UserService.getUser();
    final coursesCount = await UserService.getCoursesInProgress();
    if (mounted) setState(() {
      _user         = user;
      _coursesCount = coursesCount;
      _loading      = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: CircularProgressIndicator(
          color: AppColors.purple500)),
      );
    }

    final name       = _user['name']        as String? ?? 'Learner';
    final email      = _user['email']       as String? ?? '';
    final bio        = _user['bio']         as String? ?? '';
    final xp         = _user['xp']          as int?    ?? 0;
    final streak     = _user['streak']      as int?    ?? 0;
    final badges     = List<String>.from(_user['badges'] ?? []);
    final lessons    = (_user['lessonsRead'] as List?)?.length ?? 0;
    final avatar     = _user['avatarIndex'] as int?    ?? 0;
    final completion = UserService.getProfileCompleteness(_user);
    final pct        = (completion * 100).round();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Text('Profile',
                      style: AppTypography.h1()
                          .copyWith(fontWeight: FontWeight.w800)),
                    const Spacer(),
                    // Edit profile button
                    TapScaleWidget(
                      onTap: () async {
                        await Navigator.push(context,
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(user: _user)));
                        _load();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusFull),
                          boxShadow: AppShadows.glow(AppColors.purple600,
                            opacity: 0.2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.edit_rounded,
                              color: Colors.white, size: 14),
                            const SizedBox(width: 6),
                            Text('Edit',
                              style: AppTypography.label(color: Colors.white)
                                  .copyWith(fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined,
                        color: AppColors.textSecondary),
                      onPressed: () => _showSettings(context),
                      tooltip: 'Settings',
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Profile card
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: AppCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Avatar
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(
                            color: kAvatars[avatar]['color'] as Color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.purple400, width: 2),
                          ),
                          child: Icon(
                            kAvatars[avatar]['icon'] as IconData,
                            color: Colors.white, size: 32),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: AppTypography.h3()),
                              if (email.isNotEmpty)
                                Text(email,
                                  style: AppTypography.bodyMd()),
                              if (bio.isNotEmpty)
                                Text(bio,
                                  style: AppTypography.bodyMd(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Profile completion bar
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Profile Completion',
                                    style: AppTypography.caption()),
                                  Text('$pct%',
                                    style: AppTypography.caption(
                                      color: pct == 100
                                          ? AppColors.successGreen
                                          : AppColors.purple400)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusFull),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: completion),
                                  duration: AppMotion.slow,
                                  curve: AppMotion.easeOut,
                                  builder: (_, v, __) => LinearProgressIndicator(
                                    value: v,
                                    backgroundColor: AppColors.border,
                                    valueColor: AlwaysStoppedAnimation(
                                      pct == 100
                                          ? AppColors.successGreen
                                          : AppColors.purple500),
                                    minHeight: 5,
                                  ),
                                ),
                              ),
                              if (pct < 100) ...[
                                const SizedBox(height: 5),
                                Text(
                                  'Add bio, location or social handle to complete profile',
                                  style: AppTypography.micro(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Statistics
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Statistics', style: AppTypography.h3()),
                      const Spacer(),
                      TextButton(
                        onPressed: () => _showStatsSheet(context, xp, streak, lessons),
                        child: Text('View all',
                          style: AppTypography.label(
                            color: AppColors.purple400)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      StatChip(
                        icon: Icons.bolt_rounded,
                        value: '$xp',
                        label: 'Total XP',
                        gradient: AppColors.xpGradient,
                      ),
                      const SizedBox(width: 8),
                      StatChip(
                        icon: Icons.local_fire_department_rounded,
                        value: '$streak',
                        label: 'Day Streak',
                        gradient: AppColors.streakGradient,
                      ),
                      const SizedBox(width: 8),
                      StatChip(
                        icon: Icons.menu_book_rounded,
                        value: '$lessons',
                        label: 'Lessons\nDone',
                        gradient: AppColors.primaryGradient,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Courses in progress
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.courseViolet.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusSm),
                          ),
                          child: const Icon(Icons.school_rounded,
                            color: AppColors.courseViolet, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Text('Courses in progress',
                          style: AppTypography.label()),
                        const Spacer(),
                        Text('$_coursesCount',
                          style: AppTypography.h3(
                            color: AppColors.purple400)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // XP Progress
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: XPProgressBar(xp: xp),
            ),
          ),

          // Achievements
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Achievements', style: AppTypography.h3()),
                      const Spacer(),
                      TextButton(
                        onPressed: () => _showAchievementsSheet(context, badges),
                        child: Text('View all',
                          style: AppTypography.label(
                            color: AppColors.purple400)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  badges.isEmpty
                      ? AppCard(
                          child: EmptyState(
                            icon: Icons.emoji_events_outlined,
                            title: 'No badges yet',
                            subtitle:
                                'Complete lessons to earn your first badge!',
                          ),
                        )
                      : SizedBox(
                          height: 88,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: badges.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (_, i) =>
                                _BadgeChip(id: badges[i]),
                          ),
                        ),
                ],
              ),
            ),
          ),

          // Quick links
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  _ProfileTile(
                    icon: Icons.school_rounded,
                    color: AppColors.purple400,
                    label: 'My Certificates',
                    subtitle: 'Coming soon',
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: AppColors.bgCard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusXl)),
                        title: Text('Certificates', style: AppTypography.h3()),
                        content: Text(
                          'Certificates are coming in a future update!\n\n'
                          'Complete courses to be first in line when they launch.',
                          style: AppTypography.body()),
                        actions: [
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Got it'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ProfileTile(
                    icon: Icons.bookmark_rounded,
                    color: AppColors.xpGold,
                    label: 'Saved Courses',
                    subtitle: 'Courses you bookmarked',
                    onTap: () => _showSavedCourses(context),
                  ),
                ],
              ),
            ),
          ),

          // Logout
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            sliver: SliverToBoxAdapter(
              child: GhostBtn(
                label: 'Log Out',
                onTap: () => _confirmLogout(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showStatsSheet(BuildContext context, int xp, int streak, int lessons) {
    final level = UserService.getLevel(xp);
    final xpInLevel = UserService.getXPInLevel(xp);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.55,
        decoration: const BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppSpacing.radiusXxl),
            topRight: Radius.circular(AppSpacing.radiusXxl),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 36, height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Your Statistics', style: AppTypography.h2()),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _StatRow(icon: Icons.bolt_rounded, color: AppColors.xpGold,
                    label: 'Total XP', value: '$xp XP'),
                  _StatRow(icon: Icons.local_fire_department_rounded,
                    color: AppColors.streakOrange,
                    label: 'Current Streak', value: '$streak days'),
                  _StatRow(icon: Icons.menu_book_rounded, color: AppColors.purple400,
                    label: 'Lessons Completed', value: '$lessons'),
                  _StatRow(icon: Icons.trending_up_rounded, color: AppColors.successGreen,
                    label: 'Current Level', value: 'Level $level'),
                  _StatRow(icon: Icons.bar_chart_rounded, color: AppColors.infoBlue,
                    label: 'XP in current level', value: '$xpInLevel / 100 XP'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAchievementsSheet(BuildContext context, List<String> earned) {
    final allBadges = [
      ('first_lesson', Icons.star_rounded, AppColors.xpGold, 'First Lesson', 'Complete your first lesson'),
      ('five_lessons', Icons.auto_awesome_rounded, AppColors.purple400, 'Quick Learner', 'Complete 5 lessons'),
      ('ten_lessons', Icons.local_fire_department_rounded, AppColors.streakOrange, '10 Lessons', 'Complete 10 lessons'),
      ('xp_100', Icons.bolt_rounded, AppColors.xpGold, '100 XP', 'Earn 100 XP'),
      ('xp_500', Icons.emoji_events_rounded, AppColors.purple400, '500 XP', 'Earn 500 XP'),
      ('xp_1000', Icons.military_tech_rounded, AppColors.errorRed, '1K XP', 'Earn 1000 XP'),
      ('streak_3', Icons.local_fire_department_rounded, AppColors.streakOrange, '3-Day Streak', '3 days in a row'),
      ('streak_7', Icons.whatshot_rounded, AppColors.streakOrange, '7-Day Streak', '7 days in a row'),
      ('streak_30', Icons.whatshot_rounded, AppColors.errorRed, '30-Day Streak', '30 days in a row'),
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppSpacing.radiusXxl),
            topRight: Radius.circular(AppSpacing.radiusXxl),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 36, height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Achievements', style: AppTypography.h2()),
                  Text('${earned.length}/${allBadges.length}',
                    style: AppTypography.label(color: AppColors.purple400)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: allBadges.length,
                itemBuilder: (_, i) {
                  final b = allBadges[i];
                  final isEarned = earned.contains(b.$1);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isEarned
                          ? b.$3.withOpacity(0.08)
                          : AppColors.bgElevated,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: isEarned
                            ? b.$3.withOpacity(0.3)
                            : AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: isEarned
                                ? b.$3.withOpacity(0.15)
                                : AppColors.border.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          child: Icon(b.$2,
                            color: isEarned ? b.$3 : AppColors.textMuted,
                            size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b.$4,
                                style: AppTypography.label(
                                  color: isEarned
                                      ? AppColors.textPrimary
                                      : AppColors.textMuted)),
                              Text(b.$5,
                                style: AppTypography.bodyMd()),
                            ],
                          ),
                        ),
                        if (isEarned)
                          Icon(Icons.check_circle_rounded,
                            color: b.$3, size: 20)
                        else
                          Icon(Icons.lock_outline_rounded,
                            color: AppColors.textMuted, size: 18),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSavedCourses(BuildContext context) async {
    final screenHeight = MediaQuery.of(context).size.height;
    final bookmarkedIds = await UserService.getBookmarkedCourses();
    final saved = allCourses.where((c) => bookmarkedIds.contains(c.id)).toList();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: screenHeight * 0.7,
        decoration: const BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppSpacing.radiusXxl),
            topRight: Radius.circular(AppSpacing.radiusXxl),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 36, height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Saved Courses', style: AppTypography.h2()),
            ),
            Expanded(
              child: saved.isEmpty
                  ? Center(
                      child: EmptyState(
                        icon: Icons.bookmark_border_rounded,
                        title: 'No saved courses',
                        subtitle: 'Bookmark courses to find them here',
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                      itemCount: saved.length,
                      itemBuilder: (_, i) {
                        final c = saved[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TapScaleWidget(
                            onTap: () {
                              Navigator.pop(ctx);
                              Navigator.push(context, MaterialPageRoute(
                                builder: (_) => CourseDetailScreen(course: c)));
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.bgElevated,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMd),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48, height: 48,
                                    decoration: BoxDecoration(
                                      color: c.accentColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusMd),
                                    ),
                                    child: Icon(c.icon,
                                      color: c.accentColor, size: 24),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(c.title, style: AppTypography.h4()),
                                        const SizedBox(height: 2),
                                        Text('${c.lessonCount} lessons · ${c.level}',
                                          style: AppTypography.bodyMd()),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded,
                                    color: AppColors.textMuted, size: 20),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SettingsSheet(),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl)),
        title: Text('Log Out?', style: AppTypography.h3()),
        content: Text('You can always come back.',
          style: AppTypography.body()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
              style: AppTypography.label(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed),
            onPressed: () async {
              await UserService.logout();
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/welcome', (_) => false);
              }
            },
            child: Text('Log Out',
              style: AppTypography.label(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String id;
  const _BadgeChip({required this.id});

  static final _data = {
    'first_lesson': (Icons.star_rounded, AppColors.xpGold, 'First Lesson'),
    'five_lessons': (Icons.auto_awesome_rounded, AppColors.purple400, 'Quick Learner'),
    'ten_lessons': (Icons.local_fire_department_rounded, AppColors.streakOrange, '10 Lessons'),
    'xp_100': (Icons.bolt_rounded, AppColors.xpGold, '100 XP'),
    'xp_500': (Icons.emoji_events_rounded, AppColors.purple400, '500 XP'),
    'xp_1000': (Icons.military_tech_rounded, AppColors.errorRed, '1K XP'),
    'streak_3': (Icons.local_fire_department_rounded, AppColors.streakOrange, '3 Day'),
    'streak_7': (Icons.whatshot_rounded, AppColors.streakOrange, '7 Day'),
    'streak_30': (Icons.whatshot_rounded, AppColors.errorRed, '30 Day'),
  };

  @override
  Widget build(BuildContext context) {
    final d = _data[id];
    if (d == null) return const SizedBox.shrink();
    return Container(
      width: 80,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: d.$2.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: d.$2.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(d.$1, color: d.$2, size: 28),
          const SizedBox(height: 4),
          Text(d.$3, style: AppTypography.micro(),
            textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label, subtitle;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.icon, required this.color,
    required this.label, required this.subtitle, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TapScaleWidget(
      onTap: onTap,
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label, style: AppTypography.label()),
                  Text(subtitle, style: AppTypography.bodyMd()),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
              color: AppColors.textMuted, size: 18),
          ],
        ),
      ),
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppSpacing.radiusXxl),
          topRight: Radius.circular(AppSpacing.radiusXxl),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 36, height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text('Settings', style: AppTypography.h2()),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _SettingsTile(
                  icon: Icons.language_rounded,
                  label: 'Visit Website',
                  color: AppColors.purple400,
                  onTap: () => _launch(_kWebsite)),
                const SizedBox(height: 8),
                _SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Privacy Policy',
                  color: AppColors.successGreen,
                  onTap: () => _showPrivacy(context)),
                const SizedBox(height: 8),
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  label: 'About EarnPal',
                  color: AppColors.infoBlue,
                  onTap: () => _showAbout(context)),
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      Text('EarnPal v2.0',
                        style: AppTypography.caption()),
                      Text('Free educational app · No fees, no payments',
                        style: AppTypography.micro()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacy(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl)),
        title: Text('Privacy Policy', style: AppTypography.h3()),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('EarnPal is a free educational app.',
                style: AppTypography.body()),
              const SizedBox(height: 8),
              Text(
                '• We do not collect personal data\n'
                '• No user information is shared\n'
                '• Progress is saved locally on your device only\n'
                '• No payments, subscriptions, or fees\n'
                '• Telegram links open an external community platform',
                style: AppTypography.body()),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl)),
        title: Text('About EarnPal', style: AppTypography.h3()),
        content: Text(
          'EarnPal is a free digital skills education platform '
          'built for African learners.\n\n'
          'Our mission: provide accessible, practical digital education '
          'that equips individuals with skills to build sustainable '
          'online careers.\n\n'
          'Version 2.0 · Built with Flutter',
          style: AppTypography.body(),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon, required this.label,
    required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) => TapScaleWidget(
    onTap: onTap,
    child: Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Text(label, style: AppTypography.label()),
          const Spacer(),
          const Icon(Icons.chevron_right_rounded,
            color: AppColors.textMuted, size: 18),
        ],
      ),
    ),
  );
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label, value;

  const _StatRow({
    required this.icon, required this.color,
    required this.label, required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTypography.label())),
          Text(value,
            style: AppTypography.h4(color: AppColors.purple400)),
        ],
      ),
    );
  }
}
