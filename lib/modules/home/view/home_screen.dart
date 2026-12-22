import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/core/theme/app_colors.dart';
import 'package:bhavapp/core/theme/app_dimensions.dart';
import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:bhavapp/modules/home/controller/home_controller.dart';
import 'package:bhavapp/modules/home/model/home_sample_data.dart';
import 'package:bhavapp/widgets/app_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Stitch: "BHAVApp - Devotee Companion Home".
class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: controller.scaffoldKey,
      backgroundColor: AppColors.background,
      extendBody: true,
      appBar: _HomeAppBar(controller: controller),
      drawer: _HomeDrawer(controller: controller),
      bottomNavigationBar: _FloatingNav(controller: controller),
      body: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 120),
        children: [
          _LiveSection(controller: controller),
          const SizedBox(height: 20),
          _ChannelCard(onTap: controller.comingSoon),
          const SizedBox(height: 20),
          _RecentClasses(onTap: controller.comingSoon),
          const SizedBox(height: 20),
          _DevotionalCare(controller: controller),
          const SizedBox(height: 20),
          _UpcomingYatra(onTap: controller.comingSoon),
          const SizedBox(height: 8),
          const _BlessingFooter(),
        ],
      ),
    );
  }
}

class _HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final HomeController controller;
  const _HomeAppBar({required this.controller});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 64,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leadingWidth: 64,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: _GlassButton(
          icon: Icons.menu,
          tooltip: 'Open navigation menu',
          onTap: controller.openDrawer,
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.spa, size: 20, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            'BHAVApp',
            style: AppTextStyles.headlineSm.copyWith(
              color: Colors.white,
              fontSize: 19,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
      actions: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            _GlassButton(
              icon: Icons.notifications_none,
              tooltip: 'Notifications',
              onTap: controller.comingSoon,
            ),
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: 16,
                height: 16,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
                child: Text(
                  '2',
                  style: AppTextStyles.labelSm.copyWith(
                    color: Colors.white,
                    fontSize: 9,
                    height: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: 'Devotee profile',
          child: InkResponse(
            onTap: controller.openProfile,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      'GD',
                      style: AppTextStyles.labelLg.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}

class _GlassButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _GlassButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.10),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 22, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onViewAll;
  const _SectionHeader({
    required this.icon,
    required this.title,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(title, style: AppTextStyles.subtitle.copyWith(fontSize: 17)),
            ],
          ),
          if (onViewAll != null)
            TextButton(
              onPressed: onViewAll,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: Row(
                children: [
                  Text(
                    'View All',
                    style: AppTextStyles.labelSm.copyWith(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 15),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LiveSection extends StatelessWidget {
  final HomeController controller;
  const _LiveSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Live Katha & Darshan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.headlineSm,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                text: 'LIVE NOW',
                background: AppColors.error.withValues(alpha: 0.10),
                foreground: AppColors.error,
                borderColor: AppColors.error.withValues(alpha: 0.20),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.temple_hindu,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Vrindavan Dham • Morning Katha',
                      style: AppTextStyles.bodySm,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Śrīmad-Bhāgavatam Daily Discourse',
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 17,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'HH Bhakti Ashraya Vaishnava Swami',
                  style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 8,
                  spacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.group_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '520 devotees listening',
                          style: AppTextStyles.bodySm,
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: controller.comingSoon,
                      icon: const Icon(Icons.play_arrow, size: 17),
                      label: const Text('Join YouTube Darshan Stream'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        textStyle: AppTextStyles.labelMd.copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChannelCard extends StatelessWidget {
  final VoidCallback onTap;
  const _ChannelCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                const IconBadge(icon: Icons.campaign, size: 40),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 8,
                      color: Colors.white,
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
                    'Guru Maharaj Channel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.subtitle.copyWith(fontSize: 15),
                  ),
                  Text(
                    'Latest updates, daily quotes & travel itinerary',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySm,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryWash,
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              ),
              child: Row(
                children: [
                  Text(
                    'Open Feed',
                    style: AppTextStyles.labelSm.copyWith(
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward,
                    size: 14,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NetImage extends StatelessWidget {
  final String url;
  final double height;
  const _NetImage({required this.url, required this.height});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return Container(
        height: height,
        width: double.infinity,
        color: AppColors.primaryWash,
        child: const Icon(
          Icons.image_outlined,
          size: 32,
          color: AppColors.primary,
        ),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder:
          (_, __) =>
              Container(height: height, color: AppColors.imagePlaceholder),
      errorWidget:
          (_, __, ___) => Container(
            height: height,
            color: AppColors.imagePlaceholder,
            child: const Icon(
              Icons.image_not_supported_outlined,
              color: AppColors.textHint,
            ),
          ),
    );
  }
}

class _RecentClasses extends StatelessWidget {
  final VoidCallback onTap;
  const _RecentClasses({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SectionHeader(
          icon: Icons.video_library_outlined,
          title: 'Recent Classes',
          onViewAll: onTap,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 128 + 96 * MediaQuery.textScalerOf(context).scale(14) / 14,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: HomeSampleData.classes.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final item = HomeSampleData.classes[i];
              return SizedBox(
                width: 250,
                child: AppCard(
                  padding: EdgeInsets.zero,
                  onTap: onTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppDimens.radiusCard - 1),
                        ),
                        child: Stack(
                          children: [
                            _NetImage(url: item.imageUrl, height: 128),
                            const Positioned(
                              top: 8,
                              left: 8,
                              child: _Chip(
                                icon: Icons.smart_display,
                                text: 'YouTube',
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.textPrimary.withValues(
                                    alpha: 0.75,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppDimens.radiusPill,
                                  ),
                                ),
                                child: Text(
                                  item.duration,
                                  style: AppTextStyles.labelSm.copyWith(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.meta,
                              style: AppTextStyles.bodySm.copyWith(
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelLg.copyWith(
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Divider(),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Watch Class',
                                  style: AppTextStyles.labelMd.copyWith(
                                    fontSize: 12,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const Icon(
                                  Icons.play_circle_outline,
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Chip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.error),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTextStyles.labelSm.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

class _DevotionalCare extends StatelessWidget {
  final HomeController controller;
  const _DevotionalCare({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _SectionHeader(icon: Icons.spa, title: 'Devotional Care'),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _CareCard(
                    icon: Icons.local_florist,
                    title: 'Lecture Reflections',
                    text: 'Submit reflections & receive personal guidance',
                    onTap: controller.comingSoon,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CareCard(
                    icon: Icons.self_improvement,
                    title: 'Sadhana Mentorship',
                    text: 'Spiritual practices, japa & reading tracker',
                    onTap: () => Get.toNamed(PageIdentifier.sadhanaReport.path),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CareCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final VoidCallback onTap;
  const _CareCard({
    required this.icon,
    required this.title,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(icon: icon, size: 36, iconSize: 19),
              const SizedBox(height: 10),
              Text(title, style: AppTextStyles.labelLg),
              const SizedBox(height: 4),
              Text(text, style: AppTextStyles.bodySm.copyWith(height: 1.35)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'OPEN',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.primary,
                  letterSpacing: 0.8,
                ),
              ),
              const Icon(
                Icons.arrow_forward,
                size: 14,
                color: AppColors.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UpcomingYatra extends StatelessWidget {
  final VoidCallback onTap;
  const _UpcomingYatra({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SectionHeader(
          icon: Icons.explore_outlined,
          title: 'Upcoming Yatra',
          onViewAll: onTap,
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (final y in HomeSampleData.yatras) ...[
                AppCard(
                  padding: EdgeInsets.zero,
                  onTap: onTap,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppDimens.radiusCard - 1),
                        ),
                        child: Stack(
                          children: [
                            _NetImage(url: y.imageUrl, height: 128),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: StatusPill(
                                text:
                                    y.tag == YatraTag.openForSeva
                                        ? 'Open for Seva'
                                        : 'Limited Seats',
                                background:
                                    y.tag == YatraTag.openForSeva
                                        ? AppColors.success
                                        : AppColors.warning,
                                foreground: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(y.title, style: AppTextStyles.labelLg),
                                  const SizedBox(height: 2),
                                  Text(y.dates, style: AppTextStyles.bodySm),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryWash,
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusPill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'View Details &\nRegister',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.labelSm.copyWith(
                                      fontSize: 12,
                                      height: 1.2,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.arrow_forward,
                                    size: 15,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BlessingFooter extends StatelessWidget {
  const _BlessingFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.favorite_border,
                size: 15,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'DEVOTEE SANGHA',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '“Chant Hare Krishna and be happy”',
            textAlign: TextAlign.center,
            style: AppTextStyles.quote,
          ),
          const SizedBox(height: 4),
          Text(
            'BHAVApp Devotee Sangha • Made with devotion',
            style: AppTextStyles.bodySm.copyWith(
              fontSize: 11,
              color: AppColors.textSecondary.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingNav extends StatelessWidget {
  final HomeController controller;
  const _FloatingNav({required this.controller});

  static const _items = <(HomeTab, IconData, IconData, String)>[
    (HomeTab.home, Icons.home_outlined, Icons.home, 'Home'),
    (HomeTab.channel, Icons.campaign_outlined, Icons.campaign, 'Channel'),
    (HomeTab.media, Icons.video_library_outlined, Icons.video_library, 'Media'),
    (HomeTab.yatra, Icons.explore_outlined, Icons.explore, 'Yatra'),
    (HomeTab.care, Icons.self_improvement, Icons.self_improvement, 'Care'),
  ];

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
              child: Obx(
                () => Row(
                  children: [
                    for (final (tab, outlined, filled, label) in _items)
                      Expanded(
                        child: _NavItem(
                          icon: controller.tab.value == tab ? filled : outlined,
                          label: label,
                          selected: controller.tab.value == tab,
                          showDot: tab == HomeTab.channel,
                          onTap: () => controller.selectTab(tab),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool showDot;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.showDot,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color:
                        selected ? AppColors.primaryWash : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                  ),
                  child: Icon(icon, size: 20, color: color),
                ),
                if (showDot)
                  Positioned(
                    top: 0,
                    right: 6,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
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

class _HomeDrawer extends StatelessWidget {
  final HomeController controller;
  const _HomeDrawer({required this.controller});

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
                      onPressed: controller.closeDrawer,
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
                  selected: true,
                  onTap: controller.closeDrawer,
                ),
                _DrawerItem(
                  icon: Icons.campaign_outlined,
                  label: 'Guru Maharaj Feed',
                  dot: true,
                  onTap: () => controller.openFromDrawer('feed'),
                ),
                _DrawerItem(
                  icon: Icons.video_library_outlined,
                  label: 'Media & Lectures',
                  onTap: () => controller.openFromDrawer('media'),
                ),
                _DrawerItem(
                  icon: Icons.self_improvement,
                  label: 'Sadhana & Mentorship',
                  onTap:
                      () => controller.openFromDrawer(
                        PageIdentifier.sadhanaReport.path,
                      ),
                ),
                _DrawerItem(
                  icon: Icons.explore_outlined,
                  label: 'Holy Dham Yatras',
                  onTap: () => controller.openFromDrawer('yatra'),
                ),
                _DrawerItem(
                  icon: Icons.calendar_month_outlined,
                  label: 'Vaishnava Calendar',
                  badge: 'Ekadashi',
                  onTap: () => controller.openFromDrawer('calendar'),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(),
                ),
                _DrawerItem(
                  icon: Icons.person_outline,
                  label: 'My Profile',
                  small: true,
                  onTap:
                      () => controller.openFromDrawer(
                        PageIdentifier.profile.path,
                      ),
                ),
                _DrawerItem(
                  icon: Icons.volunteer_activism_outlined,
                  label: 'Seva & Contributions',
                  small: true,
                  onTap: () => controller.openFromDrawer('seva'),
                ),
                _DrawerItem(
                  icon: Icons.settings_outlined,
                  label: 'Settings & Audio Player',
                  small: true,
                  onTap: () => controller.openFromDrawer('settings'),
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
