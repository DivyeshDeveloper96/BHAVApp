import 'package:bhavapp/helper/base_controller.dart';
import 'package:bhavapp/modules/sadhana/data/sadhana_draft_store.dart';
import 'package:bhavapp/modules/sadhana/model/sadhana_entry.dart';
import 'package:bhavapp/modules/sadhana/model/sadhana_models.dart';
import 'package:bhavapp/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// State for the weekly report wizard. Shared by all steps, so later steps
/// read the same [entry] with `Get.find<SadhanaEntryController>()`.
class SadhanaEntryController extends BaseController {
  static const totalSteps = SadhanaDraft.totalSteps;

  final formKey = GlobalKey<FormState>();

  /// The week being reported.
  late final SadhanaWeek week;

  final Rx<SadhanaEntry> entry = SadhanaEntry().obs;

  /// True once the user changed something that is not saved yet.
  final RxBool dirty = false.obs;
  final RxBool ready = false.obs;

  // Text controllers for the number and text fields.
  final japaCompleted = TextEditingController();
  final japaTarget = TextEditingController();
  final bookHours = TextEditingController();
  final bookMinutes = TextEditingController();
  final bookName = TextEditingController();
  final lectureHours = TextEditingController();
  final lectureMinutes = TextEditingController();

  List<TextEditingController> get _all => [
    japaCompleted,
    japaTarget,
    bookHours,
    bookMinutes,
    bookName,
    lectureHours,
    lectureMinutes,
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    week = args is SadhanaWeek ? args : SadhanaWeek.containing(DateTime.now());
  }

  @override
  void onReady() {
    super.onReady();
    _restore();
  }

  /// Loads a saved draft for this week, if one exists.
  Future<void> _restore() async {
    final saved = await SadhanaDraftStore.load();
    if (saved != null && saved.weekStart == week.start) {
      entry.value = saved.entry;
    }
    _fillFields();
    ready.value = true;
  }

  void _fillFields() {
    final e = entry.value;
    japaCompleted.text = e.japaCompleted?.toString() ?? '';
    japaTarget.text = e.japaTarget?.toString() ?? '';
    bookHours.text = e.bookHours.toString();
    bookMinutes.text = e.bookMinutes.toString();
    bookName.text = e.bookName;
    lectureHours.text = e.lectureHours.toString();
    lectureMinutes.text = e.lectureMinutes.toString();
  }

  void _edit(void Function(SadhanaEntry e) change) {
    entry.update((e) => change(e!));
    dirty.value = true;
  }

  static int? _int(String s) => int.tryParse(s.trim());

  // Field setters used by the screen.
  void setJapaCompleted(String v) => _edit((e) => e.japaCompleted = _int(v));
  void setJapaTarget(String v) => _edit((e) => e.japaTarget = _int(v));
  void setBookHours(String v) => _edit((e) => e.bookHours = _int(v) ?? 0);
  void setBookMinutes(String v) => _edit((e) => e.bookMinutes = _int(v) ?? 0);
  void setBookName(String v) => _edit((e) => e.bookName = v);
  void setLectureHours(String v) => _edit((e) => e.lectureHours = _int(v) ?? 0);
  void setLectureMinutes(String v) =>
      _edit((e) => e.lectureMinutes = _int(v) ?? 0);

  void stepEarlyRounds(int delta) => _edit((e) {
    e.earlyRounds = (e.earlyRounds + delta).clamp(
      0,
      SadhanaEntry.maxEarlyRounds,
    );
  });

  void toggleDay(int index) =>
      _edit((e) => e.mangalaDays[index] = !e.mangalaDays[index]);

  void setLocation(AttendanceLocation l) => _edit((e) => e.location = l);

  Future<void> pickWake(BuildContext context) async {
    final t = await _pickTime(context, entry.value.wakeMinutes);
    if (t != null) _edit((e) => e.wakeMinutes = t);
  }

  Future<void> pickSleep(BuildContext context) async {
    final t = await _pickTime(context, entry.value.sleepMinutes);
    if (t != null) _edit((e) => e.sleepMinutes = t);
  }

  Future<int?> _pickTime(BuildContext context, int minutes) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  /// Error text for [field], or null. Used by the form validators.
  String? errorFor(String field) => entry.value.step1Errors()[field];

  Future<void> saveDraft({int step = 1, bool quiet = false}) async {
    await SadhanaDraftStore.save(
      StoredDraft(weekStart: week.start, step: step, entry: entry.value),
    );
    dirty.value = false;
    if (!quiet) {
      AppToast.show(
        'Draft saved',
        message: 'You can continue this report later.',
      );
    }
  }

  /// Validates step 1, saves the draft and moves on.
  Future<void> next() async {
    FocusManager.instance.primaryFocus?.unfocus();
    // The early-rounds stepper is not a form field, so check the entry too.
    final formOk = formKey.currentState?.validate() ?? false;
    final entryOk = entry.value.step1Errors().isEmpty;
    if (!formOk || !entryOk) {
      AppToast.show(
        'Please check the highlighted fields',
        message: 'Some answers need a change before you continue.',
        isError: true,
      );
      return;
    }
    await saveDraft(step: 2, quiet: true);
    // Steps 2 to 4 are built next.
    AppToast.show(
      'Step 1 saved',
      message: 'Step 2 (Vows & Prasadam) is the next screen.',
    );
  }

  /// Asks what to do with unsaved changes. Returns true when it is fine to leave.
  Future<bool> confirmLeave(BuildContext context) async {
    if (!dirty.value) return true;
    final choice = await showDialog<_LeaveChoice>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Leave this report?'),
            content: const Text('You have changes that are not saved yet.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, _LeaveChoice.stay),
                child: const Text('Keep editing'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, _LeaveChoice.discard),
                child: const Text('Discard'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, _LeaveChoice.save),
                child: const Text('Save draft'),
              ),
            ],
          ),
    );
    switch (choice) {
      case _LeaveChoice.save:
        await saveDraft(quiet: true);
        return true;
      case _LeaveChoice.discard:
        return true;
      case _LeaveChoice.stay:
      case null:
        return false;
    }
  }

  @override
  void onClose() {
    for (final c in _all) {
      c.dispose();
    }
    super.onClose();
  }
}

enum _LeaveChoice { stay, discard, save }
