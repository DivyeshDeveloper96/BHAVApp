import 'package:bhavapp/core/di/sadhana_module.dart';
import 'package:bhavapp/core/navigation/page_factory.dart';
import 'package:bhavapp/core/security/secure_storage.dart';
import 'package:bhavapp/core/theme/app_theme.dart';
import 'package:bhavapp/modules/sadhana/controller/sadhana_controller.dart';
import 'package:bhavapp/modules/sadhana/controller/sadhana_entry_controller.dart';
import 'package:bhavapp/modules/sadhana/data/sadhana_draft_store.dart';
import 'package:bhavapp/modules/sadhana/model/sadhana_entry.dart';
import 'package:bhavapp/modules/sadhana/model/sadhana_models.dart';
import 'package:bhavapp/modules/sadhana/view/sadhana_entry_step1_screen.dart';
import 'package:bhavapp/modules/sadhana/view/sadhana_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_fonts.dart';
import 'package:bhavapp/widgets/app_toast.dart';

final _week = SadhanaWeek(DateTime(2026, 11, 23), DateTime(2026, 11, 29));

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  Bindings binding, {
  Object? args,
  double textScale = 1.35,
}) async {
  tester.view.physicalSize = const Size(360, 640) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    GetMaterialApp(
      theme: AppTheme.light,
      builder:
          (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
      initialRoute: '/boot',
      getPages: [
        GetPage(name: '/boot', page: () => const SizedBox.shrink()),
        GetPage(name: '/under-test', page: () => screen, binding: binding),
        ...PageFactory.getPages,
      ],
    ),
  );
  Get.toNamed('/under-test', arguments: args);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await loadTestFonts();
  });

  setUp(() {
    AppToast.suppress = true;
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    Get.reset();
  });

  void ignoreFontErrors() {
    final original = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d.exception.toString().contains('google_fonts')) return;
      original?.call(d);
    };
    addTearDown(() => FlutterError.onError = original);
  }

  group('SadhanaEntry rules', () {
    test('a new entry needs the completed rounds', () {
      final e = SadhanaEntry();
      expect(e.step1Errors().keys, ['japaCompleted']);
    });

    test('valid entry has no errors', () {
      final e = SadhanaEntry(japaCompleted: 112, earlyRounds: 10);
      expect(e.step1Errors(), isEmpty);
    });

    test('early rounds cannot exceed rounds completed', () {
      final e = SadhanaEntry(japaCompleted: 8, earlyRounds: 10);
      expect(e.step1Errors()['earlyRounds'], isNotNull);
    });

    test('minutes must be 0 to 59 and hours 0 to 168', () {
      final e =
          SadhanaEntry(japaCompleted: 1)
            ..bookMinutes = 75
            ..lectureHours = 200;
      final errors = e.step1Errors();
      expect(errors['bookMinutes'], isNotNull);
      expect(errors['lectureHours'], isNotNull);
      expect(errors.containsKey('bookHours'), isFalse);
    });

    test('target achieved needs a target and enough rounds', () {
      expect(SadhanaEntry(japaCompleted: 112).targetAchieved, isTrue);
      expect(SadhanaEntry(japaCompleted: 111).targetAchieved, isFalse);
      expect(
        SadhanaEntry(japaCompleted: 5, japaTarget: 0).targetAchieved,
        isFalse,
        reason: 'a zero target is not an achievement',
      );
    });

    test('counts attended days', () {
      final e = SadhanaEntry(
        mangalaDays: [true, true, true, true, true, true, false],
      );
      expect(e.daysAttended, 6);
    });

    test('12-hour time labels', () {
      expect(SadhanaFormat.time12(4 * 60 + 30), ('04:30', 'AM'));
      expect(SadhanaFormat.time12(21 * 60 + 30), ('09:30', 'PM'));
      expect(SadhanaFormat.time12(0), ('12:00', 'AM'));
      expect(SadhanaFormat.time12(12 * 60), ('12:00', 'PM'));
    });

    test('JSON round trip keeps every field', () {
      final e = SadhanaEntry(
        japaCompleted: 100,
        japaTarget: 112,
        earlyRounds: 9,
        wakeMinutes: 5 * 60,
        sleepMinutes: 22 * 60,
        mangalaDays: [true, false, true, false, true, false, true],
        location: AttendanceLocation.temple,
        bookHours: 2,
        bookMinutes: 15,
        bookName: 'Śrīmad-Bhāgavatam',
        lectureHours: 3,
        lectureMinutes: 5,
      );
      final back = SadhanaEntry.fromJson(e.toJson());
      expect(back.toJson(), e.toJson());
    });

    test('an old or partial draft still opens with defaults', () {
      final e = SadhanaEntry.fromJson({
        'japaCompleted': 50,
        'location': 'bogus',
      });
      expect(e.japaCompleted, 50);
      expect(e.location, AttendanceLocation.both);
      expect(e.mangalaDays, hasLength(7));
      expect(e.japaTarget, SadhanaEntry.defaultTarget);
    });
  });

  group('Draft store', () {
    test('saves, loads and clears', () async {
      expect(await SadhanaDraftStore.load(), isNull);
      await SadhanaDraftStore.save(
        StoredDraft(
          weekStart: _week.start,
          step: 2,
          entry: SadhanaEntry(japaCompleted: 90),
        ),
      );
      final d = await SadhanaDraftStore.load();
      expect(d!.weekStart, _week.start);
      expect(d.step, 2);
      expect(d.entry.japaCompleted, 90);
      await SadhanaDraftStore.clear();
      expect(await SadhanaDraftStore.load(), isNull);
    });

    test('an unreadable draft is discarded, not a crash', () async {
      await SecureStorage.instance.write(
        SecureStorage.kSadhanaDraft,
        '{not json',
      );
      expect(await SadhanaDraftStore.load(), isNull);
      expect(
        await SecureStorage.instance.read(SecureStorage.kSadhanaDraft),
        isNull,
      );
    });
  });

  group('Step 1 screen', () {
    testWidgets('renders every card on a small phone with large text', (
      tester,
    ) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const SadhanaEntryStep1Screen(),
        SadhanaEntryBinding(),
        args: _week,
      );

      expect(find.text('Sadhana Entry Wizard'), findsOneWidget);
      expect(find.text('STEP 1 OF 4'), findsOneWidget);
      expect(find.text('Week: 23 Nov – 29 Nov 2026'), findsOneWidget);
      expect(find.text('Weekly Sadhana Summary'), findsOneWidget);
      expect(find.text('Total Japa Rounds'), findsOneWidget);
      expect(find.text('Rounds Before 8:00 AM'), findsOneWidget);
      expect(find.text('Sleep Routine'), findsOneWidget);
      expect(find.text('04:30'), findsOneWidget);
      expect(find.text('09:30'), findsOneWidget);
      expect(find.text('Mangala Arati Attendance'), findsOneWidget);
      expect(find.text('0 / 7 days'), findsOneWidget);
      expect(find.text('Book Study'), findsOneWidget);
      expect(find.text('Lecture Hearing'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Save Draft'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows Target Achieved when completed reaches the target', (
      tester,
    ) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const SadhanaEntryStep1Screen(),
        SadhanaEntryBinding(),
        args: _week,
      );
      expect(find.text('Target Achieved'), findsNothing);
      await tester.enterText(
        find.bySemanticsLabel('Japa rounds completed'),
        '112',
      );
      await tester.pump();
      expect(find.text('Target Achieved'), findsOneWidget);
      await tester.enterText(
        find.bySemanticsLabel('Japa rounds completed'),
        '100',
      );
      await tester.pump();
      expect(find.text('Target Achieved'), findsNothing);
    });

    testWidgets('early rounds stepper stays between 0 and 16', (tester) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const SadhanaEntryStep1Screen(),
        SadhanaEntryBinding(),
        args: _week,
      );
      final c = Get.find<SadhanaEntryController>();
      for (var i = 0; i < 30; i++) {
        c.stepEarlyRounds(1);
      }
      expect(c.entry.value.earlyRounds, 16);
      for (var i = 0; i < 30; i++) {
        c.stepEarlyRounds(-1);
      }
      expect(c.entry.value.earlyRounds, 0);
    });

    testWidgets('tapping days and a place updates the entry', (tester) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const SadhanaEntryStep1Screen(),
        SadhanaEntryBinding(),
        args: _week,
      );
      await tester.scrollUntilVisible(
        find.text('Mangala Arati Attendance'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.bySemanticsLabel('Monday, not attended'));
      await tester.tap(find.bySemanticsLabel('Tuesday, not attended'));
      await tester.pump();
      expect(find.text('2 / 7 days'), findsOneWidget);
      await tester.tap(find.text('Temple'));
      await tester.pump();
      expect(
        Get.find<SadhanaEntryController>().entry.value.location,
        AttendanceLocation.temple,
      );
    });

    testWidgets('Next with missing answers shows errors and saves nothing', (
      tester,
    ) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const SadhanaEntryStep1Screen(),
        SadhanaEntryBinding(),
        args: _week,
      );
      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(find.text('Enter the rounds completed'), findsOneWidget);
      expect(await SadhanaDraftStore.load(), isNull);
    });

    testWidgets('Next with valid answers saves the draft at step 2', (
      tester,
    ) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const SadhanaEntryStep1Screen(),
        SadhanaEntryBinding(),
        args: _week,
      );
      await tester.enterText(
        find.bySemanticsLabel('Japa rounds completed'),
        '112',
      );
      await tester.pump();
      await tester.tap(find.text('Next'));
      await tester.pump(const Duration(milliseconds: 300));
      final saved = await SadhanaDraftStore.load();
      expect(saved, isNotNull);
      expect(saved!.step, 2);
      expect(saved.weekStart, _week.start);
      expect(saved.entry.japaCompleted, 112);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('early rounds above completed rounds blocks Next', (
      tester,
    ) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const SadhanaEntryStep1Screen(),
        SadhanaEntryBinding(),
        args: _week,
      );
      await tester.enterText(
        find.bySemanticsLabel('Japa rounds completed'),
        '5',
      );
      Get.find<SadhanaEntryController>().stepEarlyRounds(8);
      await tester.pump();
      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(find.text("Can't be more than rounds completed"), findsOneWidget);
      expect(await SadhanaDraftStore.load(), isNull);
    });

    testWidgets('a saved draft for the same week is restored', (tester) async {
      ignoreFontErrors();
      await SadhanaDraftStore.save(
        StoredDraft(
          weekStart: _week.start,
          step: 2,
          entry: SadhanaEntry(
            japaCompleted: 77,
            earlyRounds: 4,
            bookName: 'Gita',
          ),
        ),
      );
      await _pump(
        tester,
        const SadhanaEntryStep1Screen(),
        SadhanaEntryBinding(),
        args: _week,
      );
      final c = Get.find<SadhanaEntryController>();
      expect(c.japaCompleted.text, '77');
      expect(c.entry.value.earlyRounds, 4);
      expect(c.bookName.text, 'Gita');
    });

    testWidgets('a draft for another week is ignored', (tester) async {
      ignoreFontErrors();
      await SadhanaDraftStore.save(
        StoredDraft(
          weekStart: DateTime(2026, 11, 16),
          step: 3,
          entry: SadhanaEntry(japaCompleted: 99),
        ),
      );
      await _pump(
        tester,
        const SadhanaEntryStep1Screen(),
        SadhanaEntryBinding(),
        args: _week,
      );
      expect(Get.find<SadhanaEntryController>().japaCompleted.text, '');
    });

    testWidgets('leaving with unsaved changes asks first', (tester) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const SadhanaEntryStep1Screen(),
        SadhanaEntryBinding(),
        args: _week,
      );
      await tester.enterText(
        find.bySemanticsLabel('Japa rounds completed'),
        '40',
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Go back'));
      await tester.pumpAndSettle();
      expect(find.text('Leave this report?'), findsOneWidget);

      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('Leave this report?'), findsNothing);
      expect(find.text('Sadhana Entry Wizard'), findsOneWidget);

      await tester.tap(find.byTooltip('Go back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect((await SadhanaDraftStore.load())!.entry.japaCompleted, 40);
    });

    testWidgets('leaving with no changes does not ask', (tester) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const SadhanaEntryStep1Screen(),
        SadhanaEntryBinding(),
        args: _week,
      );
      await tester.tap(find.byTooltip('Go back'));
      await tester.pumpAndSettle();
      expect(find.text('Leave this report?'), findsNothing);
    });
  });

  group('Sadhana home shows the saved draft', () {
    testWidgets('banner reflects the saved step', (tester) async {
      ignoreFontErrors();
      final week = SadhanaWeek.containing(DateTime.now());
      await SadhanaDraftStore.save(
        StoredDraft(
          weekStart: week.start,
          step: 3,
          entry: SadhanaEntry(japaCompleted: 10),
        ),
      );
      await _pump(tester, const SadhanaHomeScreen(), SadhanaBinding());
      expect(find.textContaining('(Step 3 of 4)'), findsOneWidget);
    });

    testWidgets('New Weekly Report opens the wizard for the current week', (
      tester,
    ) async {
      ignoreFontErrors();
      await _pump(tester, const SadhanaHomeScreen(), SadhanaBinding());
      final week = SadhanaWeek.containing(DateTime.now());
      await tester.tap(find.text('New Weekly Report'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(Get.currentRoute, '/sadhanaEntry');
      expect(
        find.text('Week: ${SadhanaFormat.range(week.start, week.end)}'),
        findsOneWidget,
      );
      // Back to the list.
      Get.find<SadhanaController>();
    });
  });
}
