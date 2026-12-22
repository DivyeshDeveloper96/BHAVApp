import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/core/theme/app_colors.dart';
import 'package:bhavapp/core/theme/app_dimensions.dart';
import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:bhavapp/widgets/app_bottom_nav.dart';
import 'package:bhavapp/widgets/app_toast.dart';
import 'package:bhavapp/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Side navigation drawer shared by the tab screens.
class AppDrawer extends StatelessWidget {
  final AppTab current;
  const AppDrawer({super.key, required this.current});

  void _close(BuildContext context) => Navigator.of(context).pop();

  /// Closes the drawer and opens [route]. Tab destinations replace the current
  /// screen; sections that are not built yet show a message.
  void _go(BuildContext context, String route) {
    _close(context);
    final tab = AppTab.fromRoute(route);
    if (tab != null) {
      if (tab != current) Get.offAllNamed(route);
      return;
    }
    AppToast.show('Coming soon', message: 'This section is being built.');
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width:
          MediaQuery.of(context).size.width * 0.84 > 340
              ? 340
              : MediaQuery.of(context).size.width * 0.84,
      shape: const RoundedRectangleBorder(),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.of(context).padding.top + 16,
              16,
              16,
            ),
            decoration: const BoxDecoration(
              color: AppColors.primaryWash,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusPill,
                        ),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Text(
                        'ISKCON DEVOTEE CARE',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.primary,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close menu',
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => _close(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            'GD',
                            style: AppTextStyles.headlineSm.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Govinda Dasa',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.subtitle.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Diksha Disciple',
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 12,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            'Sri Radha Govinda Mandir',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _DrawerItem(
                  icon: Icons.home,
                  label: 'Home Sangha',
                  selected: current == AppTab.home,
                  onTap: () => _go(context, PageIdentifier.home.path),
                ),
                _DrawerItem(
                  icon: Icons.campaign_outlined,
                  label: 'Guru Maharaj Feed',
                  dot: true,
                  onTap: () => _go(context, 'feed'),
                ),
                _DrawerItem(
                  icon: Icons.video_library_outlined,
                  label: 'Media & Lectures',
                  onTap: () => _go(context, 'media'),
                ),
                _DrawerItem(
                  icon: Icons.self_improvement,
                  label: 'Sadhana & Mentorship',
                  onTap: () => _go(context, PageIdentifier.sadhanaReport.path),
                ),
                _DrawerItem(
                  icon: Icons.explore_outlined,
                  label: 'Holy Dham Yatras',
                  onTap: () => _go(context, 'yatra'),
                ),
                _DrawerItem(
                  icon: Icons.calendar_month_outlined,
                  label: 'Vaishnava Calendar',
                  badge: 'Ekadashi',
                  onTap: () => _go(context, 'calendar'),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(),
                ),
                _DrawerItem(
                  icon: Icons.person_outline,
                  label: 'My Profile',
                  small: true,
                  onTap: () => _go(context, PageIdentifier.profile.path),
                ),
                _DrawerItem(
                  icon: Icons.volunteer_activism_outlined,
                  label: 'Seva & Contributions',
                  small: true,
                  onTap: () => _go(context, 'seva'),
                ),
                _DrawerItem(
                  icon: Icons.settings_outlined,
                  label: 'Settings & Audio Player',
                  small: true,
                  onTap: () => _go(context, 'settings'),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              MediaQuery.of(context).padding.bottom + 16,
            ),
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.favorite_border,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Hare Krishna Hare Rama',
                      style: AppTextStyles.labelSm.copyWith(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'BHAVApp Devotee Sangha v2.4',
                  style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool small;
  final bool dot;
  final String? badge;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.small = false,
    this.dot = false,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final fg =
        selected
            ? AppColors.primary
            : (small ? AppColors.textSecondary : AppColors.textPrimary);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? AppColors.primaryWash : Colors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: small ? 10 : 12,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: small ? 20 : 22,
                  color: small ? AppColors.textSecondary : AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: (small ? AppTextStyles.bodySm : AppTextStyles.bodyMd)
                        .copyWith(
                          color: fg,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                  ),
                ),
                if (dot)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                if (badge != null)
                  StatusPill(
                    text: badge!,
                    background: AppColors.primaryWash,
                    foreground: AppColors.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
