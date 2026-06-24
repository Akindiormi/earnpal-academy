import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../buttons/app_buttons.dart';

// ─── Standard dark card ───
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final double? borderRadius;
  final bool hasBorder;
  final Gradient? gradient;

  const AppCard({
    super.key, required this.child, this.padding, this.onTap,
    this.color, this.borderRadius, this.hasBorder = true, this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      padding: padding ?? AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? AppColors.bgCard) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(
            borderRadius ?? AppSpacing.radiusMd),
        border: hasBorder
            ? Border.all(color: AppColors.border, width: 1)
            : null,
        boxShadow: AppShadows.card,
      ),
      child: child,
    );

    if (onTap != null) {
      return TapScaleWidget(onTap: onTap, child: card);
    }
    return card;
  }
}

// ─── Stat chip (streak, XP, etc) ───
class StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Gradient gradient;

  const StatChip({
    super.key, required this.icon, required this.value,
    required this.label, required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 12, offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 8),
            Text(value,
                style: AppTypography.h2(color: Colors.white)
                    .copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: AppTypography.micro(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

// ─── Section header with optional "View all" ───
class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry? padding;

  const SectionHeader({
    super.key, required this.title, this.action, this.onAction, this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(
          horizontal: 20, vertical: 4),
      child: Row(
        children: [
          Text(title, style: AppTypography.h3()),
          const Spacer(),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(action!,
                  style: AppTypography.label(color: AppColors.purple400)),
            ),
        ],
      ),
    );
  }
}

// ─── XP Progress bar ───
class XPProgressBar extends StatelessWidget {
  final int xp;
  final bool compact;

  const XPProgressBar({super.key, required this.xp, this.compact = false});

  int get _level => (xp / 100).floor() + 1;
  int get _xpInLevel => xp % 100;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
            child: Text('Lv $_level',
                style: AppTypography.micro(color: Colors.white)
                    .copyWith(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              child: LinearProgressIndicator(
                value: _xpInLevel / 100.0,
                backgroundColor: AppColors.border,
                valueColor: const AlwaysStoppedAnimation(AppColors.purple500),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('$_xpInLevel/100 XP',
              style: AppTypography.micro()),
        ],
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: Text('Level $_level',
                    style: AppTypography.caption(color: Colors.white)
                        .copyWith(fontWeight: FontWeight.w700)),
              ),
              const Spacer(),
              Text('$xp XP total',
                  style: AppTypography.caption()),
            ],
          ),
          const SizedBox(height: 10),
          Text('$_xpInLevel / 100 XP to Level ${_level + 1}',
              style: AppTypography.caption()),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: _xpInLevel / 100.0),
              duration: AppMotion.slow,
              curve: AppMotion.easeOut,
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                backgroundColor: AppColors.border,
                valueColor: const AlwaysStoppedAnimation(AppColors.purple500),
                minHeight: 8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty state ───
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key, required this.icon, required this.title,
    required this.subtitle, this.actionLabel, this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(icon, color: AppColors.textMuted, size: 36),
            ),
            const SizedBox(height: 20),
            Text(title, style: AppTypography.h3(),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle, style: AppTypography.body(),
                textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 24),
              PrimaryBtn(label: actionLabel!, onTap: onAction,
                  isFullWidth: false),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Loading skeleton ───
class SkeletonBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonBox({
    super.key, this.width = double.infinity,
    required this.height, this.borderRadius = 8,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 0.7)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _anim,
    builder: (_, __) => Container(
      width: widget.width, height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.bgCard.withOpacity(_anim.value + 0.3),
        borderRadius: BorderRadius.circular(widget.borderRadius),
      ),
    ),
  );
}
