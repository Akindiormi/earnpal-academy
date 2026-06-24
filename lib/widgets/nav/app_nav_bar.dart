import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class AppNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppNavBar({
    super.key, required this.currentIndex, required this.onTap,
  });

  static const _items = [
    _Item(Icons.home_outlined,      Icons.home_rounded,       'Home'),
    _Item(Icons.menu_book_outlined, Icons.menu_book_rounded,  'Courses'),
    _Item(Icons.people_outline,     Icons.people_rounded,     'Community'),
    _Item(Icons.person_outline,     Icons.person_rounded,     'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 24, offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(_items.length, (i) => Expanded(
              child: _NavItem(
                item: _items[i],
                isActive: currentIndex == i,
                onTap: () => onTap(i),
              ),
            )),
          ),
        ),
      ),
    );
  }
}

class _Item {
  final IconData icon, activeIcon;
  final String label;
  const _Item(this.icon, this.activeIcon, this.label);
}

class _NavItem extends StatefulWidget {
  final _Item item;
  final bool isActive;
  final VoidCallback onTap;
  const _NavItem({required this.item, required this.isActive, required this.onTap});

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale, _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppMotion.normal);
    _scale   = Tween(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: AppMotion.easeOut));
    _opacity = Tween(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: AppMotion.easeOut));
    if (widget.isActive) _ctrl.value = 1.0;
  }

  @override
  void didUpdateWidget(_NavItem old) {
    super.didUpdateWidget(old);
    if (widget.isActive != old.isActive) {
      widget.isActive ? _ctrl.forward() : _ctrl.reverse();
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.item.label, selected: widget.isActive, button: true,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 60,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _ctrl,
                builder: (_, __) => Stack(
                  alignment: Alignment.center,
                  children: [
                    FadeTransition(
                      opacity: _opacity,
                      child: ScaleTransition(
                        scale: _scale,
                        child: Container(
                          width: 40, height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.purple600.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.radiusFull),
                          ),
                        ),
                      ),
                    ),
                    Icon(
                      widget.isActive
                          ? widget.item.activeIcon
                          : widget.item.icon,
                      size: 22,
                      color: widget.isActive
                          ? AppColors.purple400
                          : AppColors.textMuted,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: AppMotion.normal,
                style: AppTypography.micro(
                  color: widget.isActive
                      ? AppColors.purple400
                      : AppColors.textMuted,
                ).copyWith(
                  fontWeight: widget.isActive
                      ? FontWeight.w700 : FontWeight.w400,
                ),
                child: Text(widget.item.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
