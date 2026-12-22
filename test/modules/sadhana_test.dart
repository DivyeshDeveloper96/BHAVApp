import 'package:bhavapp/core/di/sadhana_module.dart';
import 'package:bhavapp/core/navigation/page_factory.dart';
import 'package:bhavapp/core/network/api_input.dart';
import 'package:bhavapp/core/network/api_request.dart';
import 'package:bhavapp/core/network/api_service.dart';
import 'package:bhavapp/core/network/base_response.dart';
import 'package:bhavapp/core/theme/app_theme.dart';
import 'package:bhavapp/modules/sadhana/controller/sadhana_controller.dart';
import 'package:bhavapp/modules/sadhana/model/sadhana_models.dart';
import 'package:bhavapp/modules/sadhana/view/sadhana_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_fonts.dart';

/// Returns a canned response for the Sadhana list call.
class _FakeApi extends ApiService {
  final BaseResponse<dynamic> response;
  _FakeApi(this.response) : super.forTesting();

  @override
  Future<BaseResponse<dynamic>?> getSadhanaReports({
    BaseRequestModel? query,
  }) async => response;
}

Future<void> _pump(WidgetTester tester, {double textScale = 1.35}) async {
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
        GetPage(
          name: '/sadhana-test',
          page: () => const SadhanaHomeScreen(),
          binding: SadhanaBinding(),
        ),
        ...PageFactory.getPages,
      ],
    ),
  );
  Get.toNamed('/sadhana-test');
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
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    Get.reset();
  });

  tearDown(() {
    testApiPaths.clear();
    ServerType.testBaseUrls.clear();
    ApiService.instance = ApiService.forTesting();
  });

  void ignoreFontErrors() {
    final original = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d.exception.toString().contains('google_fonts')) return;
      original?.call(d);
    };
    addTearDown(() => FlutterError.onError = original);
  }

  group('Week and formats', () {
    test('week runs Monday to Sunday', () {
      // 25 Nov 2026 is a Wednesday.
      final w = SadhanaWeek.containing(DateTime(2026, 11, 25, 15, 30));
      expect(w.start, DateTime(2026, 11, 23));
      expect(w.end, DateTime(2026, 11, 29));
    });

    test('Sunday belongs to the week that started the Monday before', () {
      final w = SadhanaWeek.containing(DateTime(2026, 11, 29));
      expect(w.start, DateTime(2026, 11, 23));
    });

    test('week can span a year change', () {
      final w = SadhanaWeek.containing(DateTime(2027, 1, 1)); // Friday
      expect(w.start, DateTime(2026, 12, 28));
      expect(w.end, DateTime(2027, 1, 3));
    });

    test('labels match the design', () {
      final start = DateTime(2026, 11, 23);
      final end = DateTime(2026, 11, 29);
      expect(SadhanaFormat.range(start, end), '23 Nov – 29 Nov 2026');
      expect(SadhanaFormat.shortRange(start, end), '23–29 Nov');
      expect(
        SadhanaFormat.shortRange(DateTime(2026, 12, 28), DateTime(2027, 1, 3)),
        '28 Dec–3 Jan',
      );
      final o = SadhanaOverview(
        periodStart: start,
        periodEnd: end,
        currentStatus: ReportStatus.pending,
        draft: SadhanaDraft(start: start, end: end, step: 2),
      );
      expect(o.dueLabel, 'Due Sunday, 29 Nov');
      expect(o.draft!.label, 'Draft saved for 23–29 Nov (Step 2 of 4)');
      final r = SadhanaReport(
        id: '1',
        start: start,
        end: end,
        status: ReportStatus.submitted,
        japaRounds: 112,
        sevaHours: 3.5,
      );
      expect(r.summaryLabel, '112 Japa · 3.5h Seva');
    });

    test(
      'overview built from reports: current week and previous, newest first',
      () {
        final now = DateTime(2026, 11, 25);
        SadhanaReport rep(String start, ReportStatus s) =>
            SadhanaReport.fromJson({
              'id': start,
              'period_start': start,
              'period_end':
                  DateTime.parse(
                    start,
                  ).add(const Duration(days: 6)).toIso8601String(),
              'status': s == ReportStatus.submitted ? 'submitted' : 'pending',
              'japa_rounds': 100,
              'seva_hours': 2,
            });
        final o = SadhanaOverview.fromReports([
          rep('2026-11-09', ReportStatus.submitted),
          rep('2026-11-16', ReportStatus.submitted),
          rep('2026-11-23', ReportStatus.submitted),
        ], now);
        expect(o.currentStatus, ReportStatus.submitted);
        expect(o.actionNeeded, isFalse);
        expect(o.previous.map((r) => r.id), ['2026-11-16', '2026-11-09']);
      },
    );
  });

  group('Screen', () {
    testWidgets('renders the design on a small phone with large text', (
      tester,
    ) async {
      ignoreFontErrors();
      await _pump(tester);

      expect(find.text('Sadhana Report'), findsOneWidget);
      expect(find.text('SADHANA REPORT HISTORY'), findsOneWidget);
      expect(find.text('New Weekly Report'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.textContaining('Draft saved for'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);
      expect(find.text('Weekly Sadhana Submission'), findsOneWidget);
      expect(find.text('Complete'), findsOneWidget);
      expect(find.text('1 Action Needed'), findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, -800));
      await tester.pump();
      expect(find.text('PREVIOUS REPORTS'), findsOneWidget);
      expect(find.text('Submitted'), findsWidgets);
      expect(find.textContaining('112 Japa'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('has exactly three bottom tabs, Sadhana selected', (
      tester,
    ) async {
      ignoreFontErrors();
      await _pump(tester);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Sadhana'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Media'), findsNothing);
      expect(find.text('Reflect'), findsNothing);
    });

    testWidgets('Profile tab replaces the screen and keeps the nav', (
      tester,
    ) async {
      ignoreFontErrors();
      await _pump(tester);
      await tester.tap(find.text('Profile'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(Get.currentRoute, '/profile');
      expect(find.text('Sadhana'), findsOneWidget, reason: 'nav still shown');
    });

    testWidgets('opens the drawer from the menu button', (tester) async {
      ignoreFontErrors();
      await _pump(tester);
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      expect(find.text('Govinda Dasa'), findsOneWidget);
    });

    testWidgets('shows an error with retry when the API fails', (tester) async {
      ignoreFontErrors();
      // Configure the endpoint so the preview bypass is off.
      ServerType.testBaseUrls[ServerType.general] = 'https://api.test';
      testApiPaths[ApiInput.getSadhanaReports] = '/reports';
      ApiService.instance = _FakeApi(
        BaseResponse<dynamic>(
          success: false,
          errorDescription: 'Server is busy',
        ),
      );
      await _pump(tester);

      expect(find.text('Could not load reports'), findsOneWidget);
      expect(find.text('Server is busy'), findsOneWidget);

      // Retry succeeds with an empty history.
      ApiService.instance = _FakeApi(
        BaseResponse<dynamic>(success: true, data: <dynamic>[]),
      );
      await tester.tap(find.text('Try again'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('New Weekly Report'), findsOneWidget);
      expect(find.text('Could not load reports'), findsNothing);
      await tester.drag(find.byType(ListView).first, const Offset(0, -800));
      await tester.pump();
      expect(find.textContaining('No previous reports yet'), findsOneWidget);
    });

    testWidgets('a submitted current week hides the pending prompts', (
      tester,
    ) async {
      ignoreFontErrors();
      ServerType.testBaseUrls[ServerType.general] = 'https://api.test';
      testApiPaths[ApiInput.getSadhanaReports] = '/reports';
      final week = SadhanaWeek.containing(DateTime.now());
      ApiService.instance = _FakeApi(
        BaseResponse<dynamic>(
          success: true,
          data: [
            {
              'id': 'now',
              'period_start': week.start.toIso8601String(),
              'period_end': week.end.toIso8601String(),
              'status': 'submitted',
              'japa_rounds': 112,
              'seva_hours': 3,
            },
          ],
        ),
      );
      await _pump(tester);
      expect(find.text('Submitted'), findsOneWidget);
      expect(find.text('Weekly Sadhana Submission'), findsNothing);
      expect(find.text('1 Action Needed'), findsNothing);
      expect(
        Get.find<SadhanaController>().overview.value!.actionNeeded,
        isFalse,
      );
    });
  });
}
