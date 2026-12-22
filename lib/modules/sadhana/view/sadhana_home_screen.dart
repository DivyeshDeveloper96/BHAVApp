import 'package:bhavapp/core/theme/app_colors.dart';
import 'package:bhavapp/core/theme/app_dimensions.dart';
import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:bhavapp/modules/sadhana/controller/sadhana_controller.dart';
import 'package:bhavapp/modules/sadhana/model/sadhana_models.dart';
import 'package:bhavapp/widgets/app_bottom_nav.dart';
import 'package:bhavapp/widgets/app_drawer.dart';
import 'package:bhavapp/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Stitch: "Sadhana Report - Devotee Journal Home".
class SadhanaHomeScreen extends GetView<SadhanaController> {
  const SadhanaHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: controller.scaffoldKey,
      backgroundColor: AppColors.background,
      extendBody: true,
      appBar: _SadhanaAppBar(controller: controller),
      drawer: const AppDrawer(current: AppTab.sadhana),
      bottomNavigationBar: const AppBottomNav(current: AppTab.sadhana),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: Obx(() {
          final data = controller.overview.value;
          final error = controller.errorText.value;
          final loading = controller.isLoading.value;

          if (data == null && loading) {
            return const _Scrollable(child: _Loading());
          }
          if (data == null) {
            return _Scrollable(
              child: _ErrorState(
                message: error ?? 'Nothing to show yet.',
                onRetry: controller.load,
              ),
            );
          }
          return _Content(controller: controller, data: data);
        }),
      ),
    );
  }
}

/// Keeps pull-to-refresh working when the content is short.
class _Scrollable extends StatelessWidget {
  final Widget child;
  const _Scrollable({required this.child});

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(16, 80, 16, 120),
    children: [child],
  );
}

class _SadhanaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final SadhanaController controller;
  const _SadhanaAppBar({required this.controller});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 64,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      automaticallyImplyLeading: false,
      centerTitle: true,
      leading: IconButton(
        tooltip: 'Open navigation menu',
        icon: const Icon(Icons.menu, size: 26),
        onPressed: controller.openDrawer,
      ),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.spa, size: 20, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                'BHAVApp',
                style: AppTextStyles.headlineSm.copyWith(
                  color: Colors.white,
                  fontSize: 18,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          Text(
            'SADHANA REPORT HISTORY',
            style: AppTextStyles.labelSm.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Semantics(
            button: true,
            label: 'Profile',
            child: InkResponse(
              onTap: controller.openProfile,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, size: 18, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  final SadhanaController controller;
  final SadhanaOverview data;
  const _Content({required this.controller, required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        const _Header(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CurrentPeriodCard(data: data, onNew: controller.newReport),
              const SizedBox(height: 24),
              if (data.draft != null) ...[
                _DraftBanner(draft: data.draft!, onTap: controller.resumeDraft),
                const SizedBox(height: 24),
              ],
              if (data.actionNeeded) ...[
                _ThisWeek(data: data, onComplete: controller.newReport),
                const SizedBox(height: 24),
              ],
              _PreviousReports(
                reports: data.previous,
                onOpen: controller.openReport,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.spa, size: 20, color: AppColors.primary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'WEEKLY SADHANA RECORD',
                  style: AppTextStyles.eyebrow.copyWith(letterSpacing: 1.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Sadhana Report',
            style: AppTextStyles.headline.copyWith(
              fontSize: 28,
              height: 34 / 28,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Reflect on your weekly spiritual practices and progress.',
            style: AppTextStyles.bodyMd,
          ),
        ],
      ),
    );
  }
}

class _CurrentPeriodCard extends StatelessWidget {
  final SadhanaOverview data;
  final VoidCallback onNew;
  const _CurrentPeriodCard({required this.data, required this.onNew});

  @override
  Widget build(BuildContext context) {
    final submitted = data.currentStatus == ReportStatus.submitted;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CURRENT PERIOD',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(data.periodLabel, style: AppTextStyles.headlineSm),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                text: submitted ? 'Submitted' : 'Pending',
                background:
                    submitted
                        ? AppColors.success.withValues(alpha: 0.10)
                        : AppColors.primaryWash,
                foreground: submitted ? AppColors.success : AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: onNew,
              icon: const Icon(Icons.add, size: 20),
              label: const Text('New Weekly Report'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                textStyle: AppTextStyles.labelLg.copyWith(
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DraftBanner extends StatelessWidget {
  final SadhanaDraft draft;
  final VoidCallback onTap;
  const _DraftBanner({required this.draft, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppDimens.radiusCardSm,
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              draft.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Resume',
            style: AppTextStyles.labelSm.copyWith(
              fontSize: 12,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_forward, size: 16, color: AppColors.primary),
        ],
      ),
    );
  }
}

class _ListHeader extends StatelessWidget {
  final Widget left;
  final String right;
  final Color? rightColor;
  const _ListHeader({required this.left, required this.right, this.rightColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: left),
          const SizedBox(width: 8),
          Text(
            right,
            style: AppTextStyles.labelSm.copyWith(
              color: rightColor ?? AppColors.textSecondary,
              fontWeight:
                  rightColor != null ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

TextStyle get _caps => AppTextStyles.labelSm.copyWith(
  color: AppColors.textSecondary,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.8,
);

class _ThisWeek extends StatelessWidget {
  final SadhanaOverview data;
  final VoidCallback onComplete;
  const _ThisWeek({required this.data, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ListHeader(
          left: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text('THIS WEEK', style: _caps),
            ],
          ),
          right: '1 Action Needed',
          rightColor: AppColors.primary,
        ),
        const SizedBox(height: 8),
        AppCard(
          radius: AppDimens.radiusCardSm,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Sadhana Submission',
                      style: AppTextStyles.labelLg,
                    ),
                    Text(data.dueLabel, style: AppTextStyles.bodySm),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: AppColors.primaryWash,
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: onComplete,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      height: 36,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Complete',
                            style: AppTextStyles.labelSm.copyWith(
                              fontSize: 12,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PreviousReports extends StatelessWidget {
  final List<SadhanaReport> reports;
  final ValueChanged<SadhanaReport> onOpen;
  const _PreviousReports({required this.reports, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ListHeader(
          left: Text('PREVIOUS REPORTS', style: _caps),
          right: 'Recent History',
        ),
        const SizedBox(height: 8),
        if (reports.isEmpty)
          AppCard(
            radius: AppDimens.radiusCardSm,
            child: Text(
              'No previous reports yet. Your submitted weeks will appear here.',
              style: AppTextStyles.bodyMd,
            ),
          )
        else
          for (final r in reports) ...[
            _ReportTile(report: r, onTap: () => onOpen(r)),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _ReportTile extends StatelessWidget {
  final SadhanaReport report;
  final VoidCallback onTap;
  const _ReportTile({required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final submitted = report.status == ReportStatus.submitted;
    return AppCard(
      radius: AppDimens.radiusCardSm,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(report.rangeLabel, style: AppTextStyles.labelLg),
                    StatusPill(
                      text: submitted ? 'Submitted' : 'Pending',
                      background:
                          submitted
                              ? AppColors.success.withValues(alpha: 0.10)
                              : AppColors.primaryWash,
                      foreground:
                          submitted ? AppColors.success : AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(report.summaryLabel, style: AppTextStyles.bodySm),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 20, color: AppColors.textHint),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 80),
    child: Center(child: CircularProgressIndicator()),
  );
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          const IconBadge(
            icon: Icons.cloud_off_outlined,
            size: 48,
            iconSize: 26,
          ),
          const SizedBox(height: 12),
          Text('Could not load reports', style: AppTextStyles.subtitle),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd,
          ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
