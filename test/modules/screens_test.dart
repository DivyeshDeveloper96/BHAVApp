import 'package:bhavapp/core/di/auth_module.dart';
import 'package:bhavapp/core/di/home_module.dart';
import 'package:bhavapp/core/navigation/page_factory.dart';
import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/core/theme/app_theme.dart';
import 'package:bhavapp/modules/auth/controller/login_controller.dart';
import 'package:bhavapp/modules/auth/controller/otp_controller.dart';
import 'package:bhavapp/modules/auth/controller/registration_controller.dart';
import 'package:bhavapp/modules/auth/view/login_screen.dart';
import 'package:bhavapp/modules/auth/view/otp_screen.dart';
import 'package:bhavapp/modules/auth/view/registration_step3_screen.dart';
import 'package:bhavapp/modules/home/view/home_screen.dart';
import 'package:bhavapp/modules/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_fonts.dart';

/// Pumps [home] inside a GetMaterialApp on a small phone with large text.
Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Bindings? binding,
  Object? args,
  Size size = const Size(360, 640),
  double textScale = 1.35,
}) async {
  tester.view.physicalSize = size * 3;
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
        GetPage(name: '/test', page: () => home, binding: binding),
        ...PageFactory.getPages,
      ],
    ),
  );
  Get.toNamed('/test', arguments: args);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // No network in tests. Use bundled stand-in fonts for realistic widths.
    GoogleFonts.config.allowRuntimeFetching = false;
    await loadTestFonts();
  });

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    Get.reset();
  });

  // google_fonts logs a missing-font error asynchronously. It is irrelevant to
  // layout, so those errors are ignored in these tests.
  void ignoreFontErrors() {
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception.toString().contains('google_fonts')) return;
      original?.call(details);
    };
    addTearDown(() => FlutterError.onError = original);
  }

  group('Login', () {
    testWidgets(
      'renders without overflow and enables the button for a valid number',
      (tester) async {
        ignoreFontErrors();
        await _pump(tester, const LoginScreen(), binding: LoginBinding());

        expect(find.text('Welcome to BHAVApp'), findsOneWidget);
        final button = find.widgetWithText(
          ElevatedButton,
          'Get Verification OTP',
        );
        expect(tester.widget<ElevatedButton>(button).onPressed, isNull);

        final c = Get.find<LoginController>();
        await tester.enterText(find.byType(TextField), '12345');
        await tester.pump();
        expect(c.isValid.value, isFalse, reason: 'too short');

        await tester.enterText(find.byType(TextField), '5876543210');
        await tester.pump();
        expect(c.isValid.value, isFalse, reason: 'must start with 6-9');

        await tester.enterText(find.byType(TextField), '9876543210');
        await tester.pump();
        expect(c.isValid.value, isTrue);
        expect(c.fullPhone, '+919876543210');
        expect(tester.widget<ElevatedButton>(button).onPressed, isNotNull);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('only accepts digits, max 10', (tester) async {
      ignoreFontErrors();
      await _pump(tester, const LoginScreen(), binding: LoginBinding());
      await tester.enterText(find.byType(TextField), '98ab76-54321099');
      await tester.pump();
      expect(Get.find<LoginController>().phoneController.text, '9876543210');
    });
  });

  group('OTP', () {
    testWidgets('masks the phone, fills boxes and enables verify at 6 digits', (
      tester,
    ) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const OtpScreen(),
        binding: OtpBinding(),
        args: '+919876543210',
      );

      final c = Get.find<OtpController>();
      expect(c.maskedPhone, '+91 98••••210');
      expect(find.text('Verify OTP Code'), findsOneWidget);
      expect(find.textContaining('Resend code in'), findsOneWidget);

      final verify = find.widgetWithText(ElevatedButton, 'Verify & Continue');
      expect(tester.widget<ElevatedButton>(verify).onPressed, isNull);

      await tester.enterText(find.byType(TextField), '58291');
      await tester.pump();
      expect(find.text('5'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(verify).onPressed, isNull);

      await tester.enterText(find.byType(TextField), '582910');
      await tester.pump();
      expect(tester.widget<ElevatedButton>(verify).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('resend is locked until the countdown ends', (tester) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const OtpScreen(),
        binding: OtpBinding(),
        args: '+919876543210',
      );
      final c = Get.find<OtpController>();
      expect(c.canResend, isFalse);
      expect(c.secondsLeft.value, inInclusiveRange(30, 40));
      await tester.pump(const Duration(seconds: 41));
      expect(c.canResend, isTrue);
    });
  });

  group('Registration step 3', () {
    testWidgets('validates required fields and the email format', (
      tester,
    ) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const RegistrationStep3Screen(),
        binding: RegistrationBinding(),
      );

      expect(find.text('Complete Devotee Profile'), findsOneWidget);
      expect(find.text('STEP 3 OF 3'), findsOneWidget);

      final c = Get.find<RegistrationController>();
      expect(c.validateEmail(''), isNotNull);
      expect(c.validateEmail('not-an-email'), isNotNull);
      expect(c.validateEmail('devotee@example.com'), isNull);
      expect(c.requiredText('  ', 'x'), isNotNull);

      // Submit empty: form must show errors and not proceed.
      await tester.scrollUntilVisible(
        find.text('Complete Registration'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Complete Registration'));
      await tester.pump();
      expect(find.text('Please enter your email address'), findsOneWidget);
      // Every field is validated, including the ones scrolled out of view.
      expect(find.text('Please enter your full legal name'), findsOneWidget);
      expect(find.text('Please select your temple or center'), findsOneWidget);
      expect(find.text('Please enter your city'), findsOneWidget);
      expect(c.formKey.currentState!.validate(), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('payload carries the form values', (tester) async {
      ignoreFontErrors();
      await _pump(
        tester,
        const RegistrationStep3Screen(),
        binding: RegistrationBinding(),
      );
      final c = Get.find<RegistrationController>();
      c.legalName.text = ' Rahul Sharma ';
      c.email.text = 'rahul@example.com';
      c.city.text = 'Pune';
      c.state.text = 'Maharashtra';
      c.temple.value = 'pune';
      c.gender.value = Gender.female;
      c.initiation.value = InitiationStatus.harinama;
      c.japa.value = JapaCommitment.rounds4to8;
      final p = c.toPayload();
      expect(p['full_name'], 'Rahul Sharma');
      expect(p['gender'], 'female');
      expect(p['initiation_status'], 'harinama');
      expect(p['japa_commitment'], 'rounds4to8');
      expect(
        p.containsKey('spiritual_name'),
        isFalse,
        reason: 'optional and empty',
      );
    });
  });

  group('Home', () {
    testWidgets('renders all sections on a small phone', (tester) async {
      ignoreFontErrors();
      await _pump(tester, const HomeScreen(), binding: HomeBinding());

      expect(find.text('Live Katha & Darshan'), findsOneWidget);
      expect(find.text('Guru Maharaj Channel'), findsOneWidget);
      expect(find.text('Recent Classes'), findsOneWidget);
      expect(find.text('Sadhana'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      // Only three tabs.
      expect(find.text('Channel'), findsNothing);
      expect(find.text('Media'), findsNothing);
      expect(find.text('Yatra'), findsNothing);

      await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
      await tester.pump();
      expect(find.text('Upcoming Yatra'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('opens the side drawer', (tester) async {
      ignoreFontErrors();
      await _pump(tester, const HomeScreen(), binding: HomeBinding());
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      expect(find.text('Govinda Dasa'), findsOneWidget);
      expect(find.text('Home Sangha'), findsOneWidget);
    });
  });

  testWidgets('Splash shows the brand and routes after the delay', (
    tester,
  ) async {
    ignoreFontErrors();
    await _pump(tester, const SplashScreen());
    expect(find.text('BHAVApp'), findsOneWidget);
    expect(find.text('ENTERING DEVOTIONAL SANCTUARY...'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 500));
    expect(Get.currentRoute, PageIdentifier.login.path);
    await tester.pump(const Duration(seconds: 1));
  });
}
