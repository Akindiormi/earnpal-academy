import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';

// ─── Primary gradient button ───
class PrimaryBtn extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool isFullWidth;
  final double height;
  final bool isLoading;

  const PrimaryBtn({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.isFullWidth = true,
    this.height = 52,
    this.isLoading = false,
  });

  @override
  State<PrimaryBtn> createState() => _PrimaryBtnState();
}

class _PrimaryBtnState extends State<PrimaryBtn>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppMotion.fast,
        reverseDuration: AppMotion.normal);
    _scale = Tween<double>(begin: 1.0, end: 0.97)
        .animate(CurvedAnimation(parent: _ctrl, curve: AppMotion.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true, label: widget.label,
      child: GestureDetector(
        onTapDown: widget.onTap != null ? (_) {
          _ctrl.forward();
          HapticFeedback.lightImpact();
        } : null,
        onTapUp: widget.onTap != null ? (_) {
          _ctrl.reverse();
          widget.onTap!();
        } : null,
        onTapCancel: () => _ctrl.reverse(),
        child: ScaleTransition(
          scale: _scale,
          child: Container(
            height: widget.height,
            width: widget.isFullWidth ? double.infinity : null,
            padding: widget.isFullWidth ? null
                : const EdgeInsets.symmetric(horizontal: 28),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              boxShadow: AppShadows.button,
            ),
            child: Center(
              child: widget.isLoading
                  ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : Row(
                      mainAxisSize: widget.isFullWidth
                          ? MainAxisSize.max : MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                        ],
                        Text(widget.label,
                            style: AppTypography.button(color: Colors.white)),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Ghost / outline button ───
class GhostBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isFullWidth;

  const GhostBtn({
    super.key, required this.label, this.onTap, this.isFullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true, label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 52,
          width: isFullWidth ? double.infinity : null,
          padding: isFullWidth ? null : const EdgeInsets.symmetric(horizontal: 28),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: Center(
            child: Text(label,
                style: AppTypography.button(color: AppColors.textSecondary)),
          ),
        ),
      ),
    );
  }
}

// ─── Icon text button (tap scale) ───
class TapScaleWidget extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleEnd;

  const TapScaleWidget({
    super.key, required this.child, this.onTap, this.scaleEnd = 0.96,
  });

  @override
  State<TapScaleWidget> createState() => _TapScaleWidgetState();
}

class _TapScaleWidgetState extends State<TapScaleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppMotion.fast,
        reverseDuration: AppMotion.normal);
    _scale = Tween<double>(begin: 1.0, end: widget.scaleEnd)
        .animate(CurvedAnimation(parent: _ctrl, curve: AppMotion.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: widget.onTap != null ? (_) => _ctrl.forward() : null,
    onTapUp: widget.onTap != null ? (_) { _ctrl.reverse(); widget.onTap!(); } : null,
    onTapCancel: () => _ctrl.reverse(),
    child: ScaleTransition(scale: _scale, child: widget.child),
  );
}
