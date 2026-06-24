import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/courses_data.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../../widgets/common/app_cards.dart';
import '../courses/course_detail_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});
  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final _search = TextEditingController();
  String _query = '';
  String _filter = 'All';

  static const _filters = ['All', 'Popular', 'Beginner', 'Business', 'Creative'];

  List<dynamic> get _filtered {
    var list = allCourses.toList();
    if (_query.isNotEmpty) {
      list = list.where((c) =>
          c.title.toLowerCase().contains(_query.toLowerCase()) ||
          c.description.toLowerCase().contains(_query.toLowerCase()))
          .toList();
    }
    if (_filter != 'All') {
      list = list.where((c) =>
          c.category.toLowerCase().contains(_filter.toLowerCase()) ||
          c.level.toLowerCase().contains(_filter.toLowerCase()))
          .toList();
    }
    return list;
  }

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final courses = _filtered;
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Courses', style: AppTypography.h1()
                        .copyWith(fontWeight: FontWeight.w800)),
                    Text('Learn. Practice. Grow.',
                        style: AppTypography.body()),
                    const SizedBox(height: 16),

                    // Search bar
                    Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        controller: _search,
                        onChanged: (v) => setState(() => _query = v),
                        style: AppTypography.body(
                            color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Search courses...',
                          hintStyle: AppTypography.body(
                              color: AppColors.textMuted),
                          prefixIcon: const Icon(Icons.search_rounded,
                              color: AppColors.textMuted, size: 20),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded,
                                      color: AppColors.textMuted, size: 18),
                                  onPressed: () {
                                    _search.clear();
                                    setState(() => _query = '');
                                  },
                                )
                              : const Icon(Icons.tune_rounded,
                                  color: AppColors.textMuted, size: 20),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Filter chips
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filters.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final f = _filters[i];
                          final isActive = _filter == f;
                          return GestureDetector(
                            onTap: () => setState(() => _filter = f),
                            child: AnimatedContainer(
                              duration: AppMotion.normal,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.purple600
                                    : AppColors.bgCard,
                                borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusFull),
                                border: Border.all(
                                  color: isActive
                                      ? AppColors.purple600
                                      : AppColors.border,
                                ),
                              ),
                              child: Text(f,
                                  style: AppTypography.caption(
                                    color: isActive
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                  ).copyWith(fontWeight: FontWeight.w600)),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),

          // Continue Learning section
          if (_query.isEmpty && _filter == 'All') ...[
            SliverToBoxAdapter(
              child: SectionHeader(
                  title: 'Continue Learning', action: 'View all'),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            SliverToBoxAdapter(
              child: _ContinueLearningList(context: context),
            ),
            SliverToBoxAdapter(
              child: SectionHeader(title: 'All Courses'),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
          ],

          // Course list
          courses.isEmpty
              ? SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No courses found',
                    subtitle: 'Try a different search term or filter',
                    actionLabel: 'Clear search',
                    onAction: () {
                      _search.clear();
                      setState(() { _query = ''; _filter = 'All'; });
                    },
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _CourseListCard(
                          course: courses[i],
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) =>
                                  CourseDetailScreen(
                                      course: courses[i]))),
                        ),
                      ),
                      childCount: courses.length,
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _ContinueLearningList extends StatelessWidget {
  final BuildContext context;
  const _ContinueLearningList({required this.context});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: allCourses.take(3).length,
        itemBuilder: (_, i) {
          final c = allCourses[i];
          return Padding(
            padding: const EdgeInsets.only(right: 12, bottom: 12),
            child: TapScaleWidget(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) =>
                      CourseDetailScreen(course: c))),
              child: Container(
                width: 280,
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: c.accentColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm),
                      ),
                      child: Icon(c.icon, color: c.accentColor, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(c.title,
                              style: AppTypography.label(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Row(children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusFull),
                                child: LinearProgressIndicator(
                                  value: 0.0,
                                  backgroundColor: AppColors.border,
                                  valueColor:
                                      AlwaysStoppedAnimation(c.accentColor),
                                  minHeight: 4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('0%', style: AppTypography.micro()),
                          ]),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: c.accentColor.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.play_arrow_rounded,
                          color: c.accentColor, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CourseListCard extends StatelessWidget {
  final dynamic course;
  final VoidCallback onTap;
  const _CourseListCard({required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TapScaleWidget(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: course.accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(course.icon, color: course.accentColor, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(course.title, style: AppTypography.h4()),
                  const SizedBox(height: 2),
                  Text(course.description,
                      style: AppTypography.bodyMd(),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.menu_book_outlined,
                          size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text('${course.lessonCount} lessons',
                          style: AppTypography.micro()),
                      const SizedBox(width: 10),
                      Icon(Icons.timer_outlined,
                          size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text('~${course.estimatedMinutes} min',
                          style: AppTypography.micro()),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: course.accentColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(
                              AppSpacing.radiusFull),
                        ),
                        child: Text(course.level,
                            style: AppTypography.micro(
                                color: course.accentColor)
                                .copyWith(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
