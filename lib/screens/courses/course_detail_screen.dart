import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/course.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../../widgets/common/app_cards.dart';
import '../../services/user_service.dart';

// ═══════════════════════════
//  COURSE DETAIL
// ═══════════════════════════
class CourseDetailScreen extends StatelessWidget {
  final Course course;
  const CourseDetailScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Hero header
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.bgCard,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black45,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 18),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: Colors.black45,
                  child: IconButton(
                    icon: const Icon(Icons.bookmark_border_rounded,
                        color: Colors.white, size: 18),
                    onPressed: () {},
                    tooltip: 'Bookmark',
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      course.accentColor.withOpacity(0.8),
                      AppColors.bgCard,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Pattern
                    Positioned.fill(
                      child: CustomPaint(painter: _HeroPatternPainter()),
                    ),
                    // Course icon
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusXl),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.3)),
                            ),
                            child: Icon(course.icon,
                                color: Colors.white, size: 40),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Course info
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category tag + level
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: course.accentColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(
                              AppSpacing.radiusFull),
                        ),
                        child: Text(course.category,
                            style: AppTypography.micro(
                                color: course.accentColor)
                                .copyWith(fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(
                              AppSpacing.radiusFull),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(course.level,
                            style: AppTypography.micro(
                                color: AppColors.successGreen)
                                .copyWith(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(course.title, style: AppTypography.h1()),
                  const SizedBox(height: 8),
                  Text(course.description, style: AppTypography.body()),
                  const SizedBox(height: 16),

                  // Stats row (matches reference image)
                  Row(
                    children: [
                      _CourseStat(
                        icon: Icons.star_rounded,
                        value: '4.8',
                        label: 'Rating',
                        color: AppColors.xpGold,
                      ),
                      _CourseStat(
                        icon: Icons.menu_book_rounded,
                        value: '${course.lessonCount}',
                        label: 'Lessons',
                        color: AppColors.purple400,
                      ),
                      _CourseStat(
                        icon: Icons.signal_cellular_alt_rounded,
                        value: course.level,
                        label: 'Level',
                        color: AppColors.successGreen,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Progress
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Course Progress',
                                style: AppTypography.h4()),
                            Text('0%',
                                style: AppTypography.label(
                                    color: AppColors.purple400)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('0 of ${course.lessonCount} lessons completed',
                            style: AppTypography.bodyMd()),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                              AppSpacing.radiusFull),
                          child: LinearProgressIndicator(
                            value: 0,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation(
                                course.accentColor),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // Lesson list header
          SliverToBoxAdapter(
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    tabs: const [
                      Tab(text: 'Lessons'),
                      Tab(text: 'About'),
                    ],
                    labelStyle: AppTypography.label(),
                    unselectedLabelStyle: AppTypography.body(),
                    labelColor: AppColors.purple400,
                    unselectedLabelColor: AppColors.textMuted,
                    indicatorColor: AppColors.purple500,
                    dividerColor: AppColors.border,
                  ),
                ],
              ),
            ),
          ),

          // Lessons
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _LessonTile(
                    index: i,
                    lesson: course.lessons[i],
                    accentColor: course.accentColor,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => LessonScreen(
                        course: course, lessonIndex: i)),
                    ),
                  ),
                ),
                childCount: course.lessons.length,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
            20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          border: const Border(top: BorderSide(color: AppColors.border)),
        ),
        child: PrimaryBtn(
          label: 'Continue Learning',
          icon: Icons.play_arrow_rounded,
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) =>
                  LessonScreen(course: course, lessonIndex: 0))),
        ),
      ),
    );
  }
}

class _CourseStat extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;
  const _CourseStat({required this.icon, required this.value,
      required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.h4()),
        Text(label, style: AppTypography.micro()),
      ],
    ),
  );
}

class _LessonTile extends StatefulWidget {
  final int index;
  final Lesson lesson;
  final Color accentColor;
  final VoidCallback onTap;
  const _LessonTile({required this.index, required this.lesson,
      required this.accentColor, required this.onTap});

  @override
  State<_LessonTile> createState() => _LessonTileState();
}

class _LessonTileState extends State<_LessonTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppMotion.fast,
        reverseDuration: AppMotion.normal);
    _scale = Tween(begin: 1.0, end: 0.97)
        .animate(CurvedAnimation(parent: _ctrl, curve: AppMotion.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) { _ctrl.reverse(); widget.onTap(); },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              // Lesson number
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: widget.accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Center(
                  child: Text('${widget.index + 1}',
                      style: AppTypography.label(color: widget.accentColor)
                          .copyWith(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.lesson.title,
                        style: AppTypography.label(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined,
                            size: 12, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(widget.lesson.duration,
                            style: AppTypography.micro()),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: widget.accentColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.play_arrow_rounded,
                    color: widget.accentColor, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (int i = 1; i <= 4; i++) {
      canvas.drawCircle(
          Offset(size.width * 0.8, size.height * 0.2),
          i * 55.0, paint);
    }
  }
  @override
  bool shouldRepaint(_) => false;
}

// ═══════════════════════════
//  LESSON SCREEN
// ═══════════════════════════
class LessonScreen extends StatefulWidget {
  final Course course;
  final int lessonIndex;
  const LessonScreen({super.key, required this.course,
      required this.lessonIndex});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late int _idx;
  final _scroll = ScrollController();
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _idx = widget.lessonIndex;
  }

  @override
  void dispose() { _scroll.dispose(); super.dispose(); }

  Lesson get lesson => widget.course.lessons[_idx];
  bool get isFirst  => _idx == 0;
  bool get isLast   => _idx == widget.course.lessons.length - 1;

  Future<void> _markDone() async {
    await UserService.markLessonRead(
        '${widget.course.id}_lesson_$_idx');
    setState(() => _completed = true);
  }

  void _goNext() {
    if (!isLast) {
      setState(() { _idx++; _completed = false; });
      _scroll.animateTo(0,
          duration: AppMotion.medium, curve: AppMotion.easeOut);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final readingMin = ((lesson.body.split(' ').length / 200).ceil())
        .clamp(1, 20);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        controller: _scroll,
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App bar with progress
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.bgCard,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded,
                  color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
              tooltip: 'Back',
            ),
            title: Text('Lesson ${_idx + 1} of '
                '${widget.course.lessons.length}',
                style: AppTypography.label()),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  icon: const Icon(Icons.bookmark_border_rounded,
                      color: AppColors.textSecondary),
                  onPressed: () {},
                  tooltip: 'Bookmark',
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(3),
              child: LinearProgressIndicator(
                value: (_idx + 1) / widget.course.lessons.length,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation(widget.course.accentColor),
                minHeight: 3,
              ),
            ),
          ),

          // Lesson content
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Meta
                  Row(
                    children: [
                      Text('$readingMin min read',
                          style: AppTypography.caption()),
                      const Spacer(),
                      Text(widget.course.title,
                          style: AppTypography.caption(
                              color: widget.course.accentColor)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Title
                  Text(lesson.title, style: AppTypography.h1()),
                  const SizedBox(height: 20),

                  // Body paragraphs (Notion-style reading)
                  ...lesson.body.split('\n\n').map((para) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(para,
                        style: AppTypography.body()
                            .copyWith(height: 1.75, fontSize: 16)),
                  )),

                  const SizedBox(height: 8),

                  // Action steps
                  _InfoBlock(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'Action Steps',
                    items: lesson.actionSteps,
                    color: widget.course.accentColor,
                    bgColor: widget.course.accentColor.withOpacity(0.08),
                  ),
                  const SizedBox(height: 16),

                  // Key takeaways
                  _InfoBlock(
                    icon: Icons.lightbulb_outline_rounded,
                    title: 'Key Takeaways',
                    items: lesson.keyTakeaways,
                    color: AppColors.xpGold,
                    bgColor: AppColors.xpGold.withOpacity(0.08),
                  ),

                  const SizedBox(height: 32),

                  // Mark complete
                  if (!_completed)
                    PrimaryBtn(
                      label: isLast ? 'Complete Course' : 'Mark Complete',
                      icon: Icons.check_rounded,
                      onTap: _markDone,
                    )
                  else
                    _XPEarnedBanner(
                      xp: 10,
                      onNext: isLast ? () => Navigator.pop(context) : _goNext,
                      isLast: isLast,
                    ),

                  const SizedBox(height: 16),

                  // Prev / Next
                  if (_completed)
                    Row(
                      children: [
                        if (!isFirst)
                          Expanded(
                            child: GhostBtn(
                              label: 'Previous',
                              onTap: () {
                                setState(() {
                                  _idx--;
                                  _completed = false;
                                });
                                _scroll.animateTo(0,
                                    duration: AppMotion.medium,
                                    curve: AppMotion.easeOut);
                              },
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> items;
  final Color color, bgColor;

  const _InfoBlock({required this.icon, required this.title,
      required this.items, required this.color, required this.bgColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(title, style: AppTypography.h4()),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6, height: 6,
                  margin: const EdgeInsets.fromLTRB(0, 7, 10, 0),
                  decoration: BoxDecoration(
                      color: color, shape: BoxShape.circle),
                ),
                Expanded(child: Text(item, style: AppTypography.bodyMd())),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class _XPEarnedBanner extends StatefulWidget {
  final int xp;
  final VoidCallback onNext;
  final bool isLast;
  const _XPEarnedBanner({required this.xp, required this.onNext,
      required this.isLast});

  @override
  State<_XPEarnedBanner> createState() => _XPEarnedBannerState();
}

class _XPEarnedBannerState extends State<_XPEarnedBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this,
        duration: AppMotion.medium);
    _scale = Tween(begin: 0.8, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl,
        curve: Curves.easeOutBack));
    _ctrl.forward();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: AppCard(
        gradient: AppColors.xpGradient,
        hasBorder: false,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.bolt_rounded, color: Colors.white, size: 28),
                const SizedBox(width: 8),
                Text('+${widget.xp} XP Earned!',
                    style: AppTypography.h2(color: Colors.white)),
              ],
            ),
            const SizedBox(height: 12),
            PrimaryBtn(
              label: widget.isLast ? 'Complete Course 🎉' : 'Next Lesson →',
              onTap: widget.onNext,
            ),
          ],
        ),
      ),
    );
  }
}
