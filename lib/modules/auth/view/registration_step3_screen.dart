import 'package:bhavapp/core/theme/app_colors.dart';
import 'package:bhavapp/core/theme/app_dimensions.dart';
import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:bhavapp/modules/auth/controller/registration_controller.dart';
import 'package:bhavapp/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Stitch: "Devotee Account Registration (Step 3 of 3)".
class RegistrationStep3Screen extends GetView<RegistrationController> {
  const RegistrationStep3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: 64,
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
        leading: IconButton(
          tooltip: 'Go back',
          icon: const Icon(Icons.arrow_back),
          onPressed: Get.back,
        ),
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.spa, size: 22, color: AppColors.primary),
            const SizedBox(width: 6),
            Text('BHAVApp', style: AppTextStyles.headlineSm),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppDimens.radiusPill),
            ),
            child: Text(
              'STEP 3 OF 3',
              style: AppTextStyles.labelSm.copyWith(
                color: Colors.white,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: controller.formKey,
          // Eager (not lazy) so Form.validate() sees every field, even those
          // scrolled out of view.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _WelcomeCard(),
                const SizedBox(height: 24),
                _PersonalDetails(c: controller),
                const SizedBox(height: 24),
                _SpiritualDetails(c: controller),
                const SizedBox(height: 24),
                const _PrivacyNote(),
                const SizedBox(height: 20),
                Obx(
                  () => PrimaryButton(
                    label: 'Complete Registration',
                    trailingIcon: Icons.arrow_forward,
                    loading: controller.isLoading.value,
                    onPressed: controller.submit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.radiusCardSm),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            bottom: -24,
            child: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                color: AppColors.primaryTint.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusCardSm),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBadge(
                  icon: Icons.spa,
                  size: 48,
                  iconSize: 28,
                  background: AppColors.primary.withValues(alpha: 0.10),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StatusPill(
                        text: 'Final Step • Profile Seva',
                        background: AppColors.primaryTint,
                        foreground: Color(0xFF001B3F),
                        icon: Icons.circle,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Complete Devotee Profile',
                        style: AppTextStyles.headline,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Welcome to BHAVApp! Please share your details to personalize your spiritual companion, join sangha updates, and connect with Maharaj's vaani.",
                        style: AppTextStyles.bodyMd,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final List<Widget> children;
  const _FormCard({required this.children});

  @override
  Widget build(BuildContext context) => AppCard(
    radius: AppDimens.radiusCardSm,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          children[i],
        ],
      ],
    ),
  );
}

class _PersonalDetails extends StatelessWidget {
  final RegistrationController c;
  const _PersonalDetails({required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Personal Details'),
        const SizedBox(height: 16),
        _FormCard(
          children: [
            LabeledField(
              label: 'Full Legal Name',
              required: true,
              icon: Icons.badge_outlined,
              hint: 'e.g. Rahul Sharma',
              helper: 'As per official identification for yatra bookings',
              controller: c.legalName,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              validator: (v) => c.requiredText(v, 'your full legal name'),
            ),
            LabeledField(
              label: 'Spiritual / Initiated Name',
              trailingHint: 'Optional',
              icon: Icons.auto_awesome,
              hint: 'e.g. Radheshyam Dasa (if initiated)',
              controller: c.spiritualName,
              textInputAction: TextInputAction.next,
            ),
            LabeledField(
              label: 'Email Address',
              required: true,
              icon: Icons.mail_outline,
              hint: 'devotee@example.com',
              helper:
                  'For satsang invites, e-receipts, and monthly periodicals',
              controller: c.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: c.validateEmail,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'Gender', style: AppTextStyles.labelLg),
                      TextSpan(
                        text: ' *',
                        style: AppTextStyles.labelLg.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => SegmentedChoice<Gender>(
                    value: c.gender.value,
                    onChanged: (v) => c.gender.value = v,
                    options: const [
                      (Gender.male, 'Male'),
                      (Gender.female, 'Female'),
                      (Gender.unspecified, 'Rather not say'),
                    ],
                  ),
                ),
              ],
            ),
            LabeledField(
              label: 'Date of Birth',
              icon: Icons.calendar_month_outlined,
              hint: 'Select date',
              helper: 'Helps us curate youth or senior devotee satsanga groups',
              controller: c.dobText,
              readOnly: true,
              onTap: () => c.pickDob(context),
            ),
          ],
        ),
      ],
    );
  }
}

class _SpiritualDetails extends StatelessWidget {
  final RegistrationController c;
  const _SpiritualDetails({required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Spiritual & Sangha Connection'),
        const SizedBox(height: 16),
        _FormCard(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Spiritual Initiation Status',
                  style: AppTextStyles.labelLg,
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final current = c.initiation.value;
                  return Column(
                    children: [
                      _InitiationTile(
                        c: c,
                        value: InitiationStatus.aspiring,
                        selected: current == InitiationStatus.aspiring,
                        title: 'Aspiring / In Training',
                        subtitle: 'Regular attendee of kirtans & sabhas',
                        icon: Icons.psychology_outlined,
                      ),
                      const SizedBox(height: 8),
                      _InitiationTile(
                        c: c,
                        value: InitiationStatus.harinama,
                        selected: current == InitiationStatus.harinama,
                        title: 'Harinama Diksha',
                        subtitle: 'First formal Vaishnava initiation',
                        icon: Icons.workspace_premium_outlined,
                      ),
                      const SizedBox(height: 8),
                      _InitiationTile(
                        c: c,
                        value: InitiationStatus.brahmana,
                        selected: current == InitiationStatus.brahmana,
                        title: 'Brahmana Diksha',
                        subtitle: 'Second initiation (Gayatri & Deity Seva)',
                        icon: Icons.temple_buddhist_outlined,
                      ),
                    ],
                  );
                }),
              ],
            ),
            _TempleField(c: c),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'City',
                    required: true,
                    icon: Icons.location_city,
                    hint: 'e.g. Pune',
                    controller: c.city,
                    textInputAction: TextInputAction.next,
                    validator: (v) => c.requiredText(v, 'your city'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LabeledField(
                    label: 'State',
                    required: true,
                    icon: Icons.map_outlined,
                    hint: 'e.g. Maharashtra',
                    controller: c.state,
                    textInputAction: TextInputAction.done,
                    validator: (v) => c.requiredText(v, 'your state'),
                  ),
                ),
              ],
            ),
            _JapaCommitment(c: c),
          ],
        ),
      ],
    );
  }
}

class _InitiationTile extends StatelessWidget {
  final RegistrationController c;
  final InitiationStatus value;
  final bool selected;
  final String title;
  final String subtitle;
  final IconData icon;

  const _InitiationTile({
    required this.c,
    required this.value,
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      label: '$title. $subtitle',
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusInput),
        onTap: () => c.initiation.value = value,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color:
                selected
                    ? AppColors.primaryTint.withValues(alpha: 0.4)
                    : AppColors.background,
            borderRadius: BorderRadius.circular(AppDimens.radiusInput),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 20,
                color: selected ? AppColors.primary : AppColors.textHint,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.labelLg),
                    Text(subtitle, style: AppTextStyles.bodySm),
                  ],
                ),
              ),
              Icon(icon, size: 20, color: AppColors.textHint),
            ],
          ),
        ),
      ),
    );
  }
}

class _TempleField extends StatelessWidget {
  final RegistrationController c;
  const _TempleField({required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Connected Temple or Center',
                style: AppTextStyles.labelLg,
              ),
              TextSpan(
                text: ' *',
                style: AppTextStyles.labelLg.copyWith(color: AppColors.error),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Obx(
          () => DropdownButtonFormField<String>(
            initialValue: c.temple.value,
            isExpanded: true,
            icon: const Icon(Icons.expand_more, color: AppColors.textHint),
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.textPrimary),
            hint: Text(
              'Select your local temple community',
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.textHint),
            ),
            decoration: const InputDecoration(
              prefixIcon: Icon(
                Icons.temple_hindu_outlined,
                size: 20,
                color: AppColors.textHint,
              ),
            ),
            items: [
              for (final (id, name) in RegistrationController.temples)
                DropdownMenuItem(
                  value: id,
                  child: Text(name, overflow: TextOverflow.ellipsis),
                ),
            ],
            validator:
                (v) => v == null ? 'Please select your temple or center' : null,
            onChanged: (v) => c.temple.value = v,
          ),
        ),
      ],
    );
  }
}

class _JapaCommitment extends StatelessWidget {
  final RegistrationController c;
  const _JapaCommitment({required this.c});

  static const _options = <(JapaCommitment, String, String)>[
    (JapaCommitment.rounds16, '16 Rounds', 'Daily Regulated Vow'),
    (JapaCommitment.rounds4to8, '4 – 8 Rounds', 'Steadily Growing'),
    (JapaCommitment.rounds1to3, '1 – 3 Rounds', 'Daily Habit Building'),
    (JapaCommitment.aspiring, 'Aspiring', 'Learning Chanting'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Daily Japa Mala Commitment',
                style: AppTextStyles.labelLg,
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.radio_button_checked,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  'Hare Krishna Mahamantra',
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Obx(
          () => GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              // Tile height follows the text size so large text never overflows.
              mainAxisExtent:
                  72 * MediaQuery.textScalerOf(context).scale(14) / 14,
            ),
            children: [
              for (final (v, title, sub) in _options)
                _JapaTile(
                  title: title,
                  subtitle: sub,
                  selected: c.japa.value == v,
                  onTap: () => c.japa.value = v,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _JapaTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _JapaTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.textPrimary;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      label: '$title. $subtitle',
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusInput),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.background,
            borderRadius: BorderRadius.circular(AppDimens.radiusInput),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelLg.copyWith(color: fg),
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    size: 16,
                    color: selected ? Colors.white : AppColors.textHint,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySm.copyWith(
                  color: fg.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppDimens.radiusCardSm,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(
            icon: Icons.verified_user_outlined,
            size: 40,
            iconSize: 24,
            background: AppColors.success.withValues(alpha: 0.10),
            foreground: AppColors.success,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Vaishnava Privacy & Trust', style: AppTextStyles.labelLg),
                const SizedBox(height: 4),
                Text(
                  'Your sacred details are encrypted and kept strictly within the devotee family. We honor your bhakti journey with zero commercial sharing, zero unsolicited ads, and complete confidentiality.',
                  style: AppTextStyles.bodySm.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
