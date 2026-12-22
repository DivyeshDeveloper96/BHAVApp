import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/core/network/api_input.dart';
import 'package:bhavapp/core/network/api_request.dart';
import 'package:bhavapp/core/network/api_service.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_key.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_manager.dart';
import 'package:bhavapp/helper/base_controller.dart';
import 'package:bhavapp/utils/design_preview.dart';
import 'package:bhavapp/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

enum Gender { male, female, unspecified }

enum InitiationStatus { aspiring, harinama, brahmana }

enum JapaCommitment { rounds16, rounds4to8, rounds1to3, aspiring }

/// Registration, step 3 of 3: complete the devotee profile.
class RegistrationController extends BaseController {
  final formKey = GlobalKey<FormState>();

  final legalName = TextEditingController();
  final spiritualName = TextEditingController();
  final email = TextEditingController();
  final dobText = TextEditingController();
  final city = TextEditingController();
  final state = TextEditingController();

  final Rx<Gender> gender = Gender.male.obs;
  final Rx<InitiationStatus> initiation = InitiationStatus.aspiring.obs;
  final Rx<JapaCommitment> japa = JapaCommitment.rounds16.obs;
  final RxnString temple = RxnString();
  DateTime? dob;

  /// Temple options shown in the design. Replace with an API list later.
  static const temples = <(String, String)>[
    ('pune', 'Sri Sri Radha Vrindavanchandra Mandir, Pune (NVCC)'),
    ('chowpatty', 'Sri Sri Radha Gopinath Mandir, Chowpatty (Mumbai)'),
    ('vrindavan', 'Krishna Balaram Mandir, Vrindavan Dham'),
    ('mayapur', 'Sri Mayapur Chandrodaya Mandir, Sridham Mayapur'),
    ('delhi', 'Sri Sri Radha Parthasarathi Mandir, New Delhi'),
    ('bangalore', 'Sri Radha Krishna Mandir, Bengaluru'),
    ('other', 'Other Vaishnava Center / Online Sangha'),
  ];

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  String? requiredText(String? v, String what) =>
      (v == null || v.trim().isEmpty) ? 'Please enter $what' : null;

  String? validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Please enter your email address';
    return _emailPattern.hasMatch(v.trim())
        ? null
        : 'Enter a valid email address';
  }

  Future<void> pickDob(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: dob ?? DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      dob = picked;
      dobText.text = DateFormat('dd MMM yyyy').format(picked);
    }
  }

  /// Values sent to the server. Field names follow the form; adjust when the
  /// API contract is known.
  Map<String, dynamic> toPayload() => {
    'full_name': legalName.text.trim(),
    if (spiritualName.text.trim().isNotEmpty)
      'spiritual_name': spiritualName.text.trim(),
    'email': email.text.trim(),
    'gender': gender.value.name,
    if (dob != null) 'date_of_birth': DateFormat('yyyy-MM-dd').format(dob!),
    'initiation_status': initiation.value.name,
    'temple': temple.value,
    'city': city.text.trim(),
    'state': state.text.trim(),
    'japa_commitment': japa.value.name,
  };

  Future<void> submit() async {
    if (isLoading.value) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(formKey.currentState?.validate() ?? false)) return;

    if (DesignPreview.canBypass(ApiInput.completeRegistration)) {
      await _done();
      return;
    }

    final res = await execute(
      ApiInput.completeRegistration,
      () => ApiService.instance.completeRegistration(
        RawBodyRequestModel(toPayload()),
      ),
    );
    if (res?.isSuccess == true) {
      await _done();
    } else {
      AppToast.show(
        "Couldn't complete registration",
        message:
            res?.message.isNotEmpty == true
                ? res!.message
                : 'Please try again.',
        isError: true,
      );
    }
  }

  Future<void> _done() async {
    await SharedPrefManager.instance.setRegistrationStatus(true);
    AppToast.show(
      'Dandavat Pranams & Welcome!',
      message: 'Devotee profile established.',
    );
    Get.offAllNamed(PageIdentifier.home.path);
  }

  @override
  void onClose() {
    for (final c in [legalName, spiritualName, email, dobText, city, state]) {
      c.dispose();
    }
    super.onClose();
  }
}
