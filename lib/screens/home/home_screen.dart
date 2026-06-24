import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../services/user_service.dart';
import '../../widgets/common/app_cards.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../../data/courses_data.dart';
import '../courses/course_detail_screen.dart';

const _kTelegram = 'https://t.me/earnpalnet';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic> _user = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await UserService.getUser();
    setState(() { _user = user; _loading = false; });
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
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

    final name     = (_user['name'] as String? ?? 'Learner')
        .split(' ').first;
    final xp       = _user['xp'] as int? ?? 0;
    final streak   = _user['streak'] as int? ?? 0;
    final lessons  = (_user['lessonsRead'] as List?)?.length ?? 0;
    final avatar   = _user['avatarIndex'] as int? ?? 0;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── Top bar ───
          SliverToBoxAdapter(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_greeting,
                            style: AppTypography.body()),
                        Text(name,
                            style: AppTypography.h1()
                                .copyWith(fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const Spacer(),
                    // Notification bell
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(Icons.notifications_outlined,
                          color: AppColors.textSecondary, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ─── Continue Learning card ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _ContinueLearningCard(lessons: lessons),
            ),
          ),

          // ─── Progress stats ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Progress',
                      style: AppTypography.h3()),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      StatChip(
                        icon: Icons.local_fire_department_rounded,
                        value: '$streak',
                        label: 'Day Streak\nKeep it up!',
                        gradient: AppColors.streakGradient,
                      ),
                      const SizedBox(width: 10),
                      StatChip(
                        icon: Icons.bolt_rounded,
                        value: '$xp',
                        label: 'XP\nTotal Points',
                        gradient: AppColors.xpGradient,
                      ),
                      const SizedBox(width: 10),
                      StatChip(
                        icon: Icons.menu_book_rounded,
                        value: '$lessons',
                        label: 'Lessons\nCompleted',
                        gradient: AppColors.primaryGradient,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ─── Community card ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _CommunityCard(),
            ),
          ),

          // ─── Recommended courses ───
          const SliverToBoxAdapter(
            child: SizedBox(height: 20),
          ),
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Recommended for you',
              action: 'View all',
              onAction: () {},
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          SliverToBoxAdapter(
            child: SizedBox(
              height: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: allCourses.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _HomeCourseCard(
                    course: allCourses[i],
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) =>
                            CourseDetailScreen(course: allCourses[i]))),
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _ContinueLearningCard extends StatelessWidget {
  final int lessons;
  const _ContinueLearningCard({required this.lessons});

  @override
  Widget build(BuildContext context) {
    final progress = lessons > 0 ? (lessons / 55).clamp(0.0, 1.0) : 0.0;
    final pct = (progress * 100).toInt();

    return AppCard(
      gradient: AppColors.cardGradient,
      hasBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Continue Learning',
              style: AppTypography.label(color: AppColors.purple300)),
          const SizedBox(height: 4),
          Text(
            lessons == 0
                ? 'Start your first lesson today!'
                : 'You\'ve completed $lessons lessons',
            style: AppTypography.h3(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.radiusFull),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppColors.border,
                    valueColor: const AlwaysStoppedAnimation(
                        AppColors.purple500),
                    minHeight: 6,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('$pct%', style: AppTypography.label(
                  color: AppColors.purple400)),
              const SizedBox(width: 12),
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow_rounded,
                    color: Colors.white, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CommunityCard extends StatelessWidget {
  Future<void> _openTelegram() async {
    final uri = Uri.parse(_kTelegram);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Join our Community',
                    style: AppTypography.h4()),
                const SizedBox(height: 4),
                Text('Connect with 500+ learners\non Telegram',
                    style: AppTypography.bodyMd()),
              ],
            ),
          ),
          const SizedBox(width: 12),
          TapScaleWidget(
            onTap: _openTelegram,
            child: Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: AppColors.telegramBlue.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppColors.telegramBlue.withOpacity(0.4)),
              ),
              child: const Icon(Icons.send_rounded,
                  color: AppColors.telegramBlue, size: 24),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeCourseCard extends StatelessWidget {
  final dynamic course;
  final VoidCallback onTap;
  const _HomeCourseCard({required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TapScaleWidget(
      onTap: onTap,
      child: Container(
        width: 200,
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: course.accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(course.icon, color: course.accentColor, size: 22),
            ),
            const Spacer(),
            Text(course.title,
                style: AppTypography.h4(),
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.menu_book_outlined,
                    size: 12, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text('${course.lessonCount} lessons',
                    style: AppTypography.micro()),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: course.accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(
                        AppSpacing.radiusFull),
                  ),
                  child: Text(course.level,
                      style: AppTypography.micro(color: course.accentColor)
                          .copyWith(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
