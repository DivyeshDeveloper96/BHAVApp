import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/core/theme/app_colors.dart';
import 'package:bhavapp/core/theme/app_dimensions.dart';
import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The three top-level destinations of the app.
enum AppTab {
  home(PageIdentifier.home, 'Home', Icons.home_outlined, Icons.home),
  sadhana(
    PageIdentifier.sadhanaReport,
    'Sadhana',
    Icons.self_improvement,
    Icons.self_improvement,
  ),
  profile(
    PageIdentifier.profile,
    'Profile',
    Icons.person_outline,
    Icons.person,
  );

  final PageIdentifier page;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  const AppTab(this.page, this.label, this.icon, this.selectedIcon);

  String get route => page.path;

  static AppTab? fromRoute(String route) {
    for (final t in AppTab.values) {
      if (t.route == route) return t;
    }
    return null;
  }
}

/// Floating pill navigation bar: Home, Sadhana, Profile.
/// Switching tabs replaces the current screen, so tabs do not stack up.
class AppBottomNav extends StatelessWidget {
  final AppTab current;
  const AppBottomNav({super.key, required this.current});

  void _select(AppTab tab) {
    if (tab == current) return;
    Get.offAllNamed(tab.route);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: AppColors.border, width: 0.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  for (final tab in AppTab.values)
                    Expanded(
                      child: _NavItem(
                        tab: tab,
                        selected: tab == current,
                        onTap: () => _select(tab),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final AppTab tab;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? AppColors.primaryWash : Colors.transparent,
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              ),
              child: Icon(
                selected ? tab.selectedIcon : tab.icon,
                size: 20,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              tab.label,
              style: AppTextStyles.labelSm.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
