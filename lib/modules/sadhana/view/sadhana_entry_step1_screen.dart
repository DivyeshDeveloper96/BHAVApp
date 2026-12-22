import 'package:bhavapp/core/theme/app_colors.dart';
import 'package:bhavapp/core/theme/app_dimensions.dart';
import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:bhavapp/modules/sadhana/controller/sadhana_entry_controller.dart';
import 'package:bhavapp/modules/sadhana/model/sadhana_entry.dart';
import 'package:bhavapp/modules/sadhana/model/sadhana_models.dart';
import 'package:bhavapp/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Stitch: "Add Report - Step 1: Weekly Sadhana Summary".
class SadhanaEntryStep1Screen extends GetView<SadhanaEntryController> {
  const SadhanaEntryStep1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Ask before leaving with unsaved changes.
      final dirty = controller.dirty.value;
      return PopScope(
        canPop: !dirty,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          if (await controller.confirmLeave(context)) Get.back();
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: _StepAppBar(controller: controller),
          bottomNavigationBar: _ActionBar(controller: controller),
          body: SafeArea(
            child: Obx(
              () =>
                  controller.ready.value
                      ? _Form(controller: controller)
                      : const Center(child: CircularProgressIndicator()),
            ),
          ),
        ),
      );
    });
  }
}

class _StepAppBar extends StatelessWidget implements PreferredSizeWidget {
  final SadhanaEntryController controller;
  const _StepAppBar({required this.controller});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 64,
      shape: const Border(bottom: BorderSide(color: AppColors.border)),
      leading: IconButton(
        tooltip: 'Go back',
        icon: const Icon(Icons.arrow_back),
        onPressed: () async {
          if (await controller.confirmLeave(context)) Get.back();
        },
      ),
      titleSpacing: 0,
      title: Text(
        'Sadhana Entry Wizard',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.headlineSm,
      ),
      actions: [
        TextButton(
          onPressed: controller.saveDraft,
          child: const Text('Save Draft'),
        ),
        Container(
          width: 32,
          height: 32,
          margin: const EdgeInsets.only(left: 4, right: 12),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.person, size: 18, color: Colors.white),
        ),
      ],
    );
  }
}

class _Form extends StatelessWidget {
  final SadhanaEntryController controller;
  const _Form({required this.controller});

  @override
  Widget build(BuildContext context) {
    // A SingleChildScrollView builds every field, so Form.validate() checks
    // them all, including the ones scrolled out of view.
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(week: controller.week),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _JapaCard(c: controller),
                  const SizedBox(height: 14),
                  _EarlyRoundsCard(c: controller),
                  const SizedBox(height: 14),
                  _SleepCard(c: controller),
                  const SizedBox(height: 14),
                  _MangalaCard(c: controller),
                  const SizedBox(height: 14),
                  _BookCard(c: controller),
                  const SizedBox(height: 14),
                  _LectureCard(c: controller),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final SadhanaWeek week;
  const _Header({required this.week});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'STEP 1 OF ${SadhanaEntryController.totalSteps}',
                style: AppTextStyles.eyebrow.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Week: ${SadhanaFormat.range(week.start, week.end)}',
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < SadhanaEntryController.totalSteps; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == 0 ? AppColors.primary : AppColors.border,
                      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text('Weekly Sadhana Summary', style: AppTextStyles.headlineMd),
          const SizedBox(height: 4),
          Text(
            'Share your devotional practices and daily routine for this week.',
            style: AppTextStyles.bodyMd,
          ),
        ],
      ),
    );
  }
}

/// White rounded card holding one question.
class _Card extends StatelessWidget {
  final String title;
  final String? trailing;
  final Color? trailingColor;
  final List<Widget> children;
  const _Card({
    required this.title,
    required this.children,
    this.trailing,
    this.trailingColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(title, style: AppTextStyles.labelLg)),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    trailing!,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.labelSm.copyWith(
                      color: trailingColor ?? AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

/// Grey tile with a small caption, used for numbers and times.
class _Tile extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  const _Tile({required this.child, this.onTap, this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusCardSm),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusCardSm),
        onTap: onTap,
        child: box,
      ),
    );
  }
}

/// A tile with a caption, an editable number and a unit label.
class _NumberTile extends StatelessWidget {
  final String caption;
  final String unit;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? Function(String?) validator;
  final String semanticLabel;

  const _NumberTile({
    required this.caption,
    required this.unit,
    required this.controller,
    required this.onChanged,
    required this.validator,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return _Tile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            caption,
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Semantics(
                  label: semanticLabel,
                  child: TextFormField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    onChanged: onChanged,
                    validator: validator,
                    style: AppTextStyles.headlineSm,
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      errorMaxLines: 3,
                      errorStyle: AppTextStyles.labelSm.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.textHint,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Two number tiles side by side (hours and minutes, or completed and target).
class _TilePair extends StatelessWidget {
  final Widget left;
  final Widget right;
  const _TilePair({required this.left, required this.right});

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: left),
      const SizedBox(width: 8),
      Expanded(child: right),
    ],
  );
}

class _JapaCard extends StatelessWidget {
  final SadhanaEntryController c;
  const _JapaCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final achieved = c.entry.value.targetAchieved;
      return _Card(
        title: 'Total Japa Rounds',
        trailing: achieved ? 'Target Achieved' : null,
        trailingColor: AppColors.success,
        children: [
          _TilePair(
            left: _NumberTile(
              caption: 'Completed',
              unit: 'rounds',
              controller: c.japaCompleted,
              onChanged: c.setJapaCompleted,
              validator: (_) => c.errorFor('japaCompleted'),
              semanticLabel: 'Japa rounds completed',
            ),
            right: _NumberTile(
              caption: 'Target',
              unit: 'rounds',
              controller: c.japaTarget,
              onChanged: c.setJapaTarget,
              validator: (_) => c.errorFor('japaTarget'),
              semanticLabel: 'Japa rounds target',
            ),
          ),
        ],
      );
    });
  }
}

class _EarlyRoundsCard extends StatelessWidget {
  final SadhanaEntryController c;
  const _EarlyRoundsCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final value = c.entry.value.earlyRounds;
      final error = c.errorFor('earlyRounds');
      return _Card(
        title: 'Rounds Before 8:00 AM',
        trailing: 'Target: ${SadhanaEntry.maxEarlyRounds}',
        children: [
          _Tile(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _RoundButton(
                  icon: Icons.remove,
                  tooltip: 'Fewer rounds before 8 AM',
                  onTap: value > 0 ? () => c.stepEarlyRounds(-1) : null,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('$value', style: AppTextStyles.headlineMd),
                    const SizedBox(width: 6),
                    Text('rounds', style: AppTextStyles.bodyMd),
                  ],
                ),
                _RoundButton(
                  icon: Icons.add,
                  tooltip: 'More rounds before 8 AM',
                  onTap:
                      value < SadhanaEntry.maxEarlyRounds
                          ? () => c.stepEarlyRounds(1)
                          : null,
                ),
              ],
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 14,
                  color: AppColors.error,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    error,
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      );
    });
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: onTap == null ? AppColors.sunken : AppColors.primaryWash,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 20,
              color: onTap == null ? AppColors.textHint : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SleepCard extends StatelessWidget {
  final SadhanaEntryController c;
  const _SleepCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final e = c.entry.value;
      return _Card(
        title: 'Sleep Routine',
        children: [
          _TilePair(
            left: _TimeTile(
              caption: 'Wake-up Time',
              minutes: e.wakeMinutes,
              highlight: true,
              onTap: () => c.pickWake(context),
            ),
            right: _TimeTile(
              caption: 'Sleep Time',
              minutes: e.sleepMinutes,
              highlight: false,
              onTap: () => c.pickSleep(context),
            ),
          ),
        ],
      );
    });
  }
}

class _TimeTile extends StatelessWidget {
  final String caption;
  final int minutes;
  final bool highlight;
  final VoidCallback onTap;
  const _TimeTile({
    required this.caption,
    required this.minutes,
    required this.highlight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (time, period) = SadhanaFormat.time12(minutes);
    return _Tile(
      onTap: onTap,
      semanticLabel: '$caption, $time $period. Tap to change',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            caption,
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(time, style: AppTextStyles.headlineSm)),
              const SizedBox(width: 4),
              Text(
                period,
                style: AppTextStyles.labelSm.copyWith(
                  color:
                      highlight ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MangalaCard extends StatelessWidget {
  final SadhanaEntryController c;
  const _MangalaCard({required this.c});

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _names = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final e = c.entry.value;
      return _Card(
        title: 'Mangala Arati Attendance',
        trailing: '${e.daysAttended} / 7 days',
        trailingColor: AppColors.primary,
        children: [
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                _DayToggle(
                  letter: _letters[i],
                  name: _names[i],
                  on: e.mangalaDays[i],
                  onTap: () => c.toggleDay(i),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final (loc, label) in const [
                (AttendanceLocation.home, 'Home'),
                (AttendanceLocation.temple, 'Temple'),
                (AttendanceLocation.both, 'Both'),
              ]) ...[
                if (loc != AttendanceLocation.home) const SizedBox(width: 8),
                Expanded(
                  child: _ChoiceButton(
                    label: label,
                    selected: e.location == loc,
                    onTap: () => c.setLocation(loc),
                  ),
                ),
              ],
            ],
          ),
        ],
      );
    });
  }
}

class _DayToggle extends StatelessWidget {
  final String letter;
  final String name;
  final bool on;
  final VoidCallback onTap;
  const _DayToggle({
    required this.letter,
    required this.name,
    required this.on,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: on,
      label: '$name, ${on ? 'attended' : 'not attended'}',
      child: ExcludeSemantics(
        child: Column(
          children: [
            Text(
              letter,
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Material(
              color: on ? AppColors.primary : AppColors.border,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(
                    on ? Icons.check : Icons.close,
                    size: 16,
                    color: on ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColors.primary : AppColors.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusCardSm),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimens.radiusCardSm),
          onTap: onTap,
          child: Container(
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusCardSm),
              border: selected ? null : Border.all(color: AppColors.border),
            ),
            child: Text(
              label,
              style: AppTextStyles.labelMd.copyWith(
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  final SadhanaEntryController c;
  const _BookCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Book Study',
      children: [
        _TilePair(
          left: _NumberTile(
            caption: 'Hours',
            unit: 'hrs',
            controller: c.bookHours,
            onChanged: c.setBookHours,
            validator: (_) => c.errorFor('bookHours'),
            semanticLabel: 'Book study hours',
          ),
          right: _NumberTile(
            caption: 'Minutes',
            unit: 'mins',
            controller: c.bookMinutes,
            onChanged: c.setBookMinutes,
            validator: (_) => c.errorFor('bookMinutes'),
            semanticLabel: 'Book study minutes',
          ),
        ),
        const SizedBox(height: 8),
        _Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current Book',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextFormField(
                controller: c.bookName,
                onChanged: c.setBookName,
                textInputAction: TextInputAction.next,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: 'e.g. Śrīmad-Bhāgavatam Canto 1',
                  hintStyle: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.textHint,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LectureCard extends StatelessWidget {
  final SadhanaEntryController c;
  const _LectureCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Lecture Hearing',
      trailing: 'Guru Maharaj Katha & Others',
      children: [
        _TilePair(
          left: _NumberTile(
            caption: 'Hours',
            unit: 'hrs',
            controller: c.lectureHours,
            onChanged: c.setLectureHours,
            validator: (_) => c.errorFor('lectureHours'),
            semanticLabel: 'Lecture hearing hours',
          ),
          right: _NumberTile(
            caption: 'Minutes',
            unit: 'mins',
            controller: c.lectureMinutes,
            onChanged: c.setLectureMinutes,
            validator: (_) => c.errorFor('lectureMinutes'),
            semanticLabel: 'Lecture hearing minutes',
          ),
        ),
      ],
    );
  }
}

class _ActionBar extends StatelessWidget {
  final SadhanaEntryController controller;
  const _ActionBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.95),
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              SizedBox(
                height: AppDimens.buttonHeight,
                child: ElevatedButton(
                  onPressed: controller.saveDraft,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, AppDimens.buttonHeight),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    backgroundColor: AppColors.primaryWash,
                    foregroundColor: AppColors.primary,
                  ),
                  child: const Text('Save Draft'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  label: 'Next',
                  trailingIcon: Icons.arrow_forward,
                  onPressed: controller.next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
