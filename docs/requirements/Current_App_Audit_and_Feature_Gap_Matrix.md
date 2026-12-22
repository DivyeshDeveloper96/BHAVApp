# Current App Audit and Feature Gap Matrix

| Field | Value |
|---|---|
| Document | Current App Audit and Feature Gap Matrix (BHAVApp) |
| Version | 0.1 |
| Date | 2026-11-25 (from the `date` command) |
| Status | Draft |
| Repository | `BHAVApp` (Flutter), branch `dev_divyaShyamDas`, HEAD `eeeddb6` |
| Audited state | Working tree, including uncommitted changes (see 8.1). Line numbers refer to this state. |
| Scope | Procedures A (project facts), B (screens), C (backend/integration), E (feature gap). Procedure D (Stitch/external references) is Section 6, left for the next step. |
| Method | Static reading of every file under `lib/`, `test/`, `assets/`, `pubspec.yaml`, `android/` and `ios/` configuration, plus repository-wide searches. The app was not run. No network call was made. No source file was changed. |

Conventions used in this document:

- Paths are relative to the repository root. `file:N` means line N of that file. `file:N-M` is a range.
- "Observed" means the behaviour is read directly from code at the cited line. "Inferred" means it follows from code plus package source or naming, and was not run.
- Secrets found in the repo are written as `[REDACTED]`. Personal-looking sample data found in screens is also written as `[REDACTED]`.
- "Not inspected, access required" marks anything that needs a login, a console or a source that is not in the repo.

## Table of contents

1. [Project facts](#1-project-facts)
2. [Repository map and entry points](#2-repository-map-and-entry-points)
3. [Screen and route inventory](#3-screen-and-route-inventory)
4. [Backend and integration inventory](#4-backend-and-integration-inventory)
5. [Auth, session and notification flows](#5-auth-session-and-notification-flows)
6. [Stitch and external reference audit](#6-stitch-and-external-reference-audit)
7. [Feature gap matrix](#7-feature-gap-matrix)
8. [Observations that affect the FRS](#8-observations-that-affect-the-frs)

---

## 1. Project facts

### 1.1 Identity and platforms

| Item | Value | Evidence |
|---|---|---|
| Package name (Dart) | `bhavapp` | `pubspec.yaml:1` |
| Description | "A new Flutter project." (template text) | `pubspec.yaml:2`, `README.md:3` |
| Version | `1.0.0+1` | `pubspec.yaml:5` |
| Platform folders present | `android/`, `ios/` only. No `web/`, `macos/`, `windows/`, `linux/`. | directory listing of repo root |
| Android application ID / namespace | `com.vaisnavaswami.bhavapp` | `android/app/build.gradle.kts:10`, `:26` |
| iOS bundle identifier | `com.vaisnavaswami.bhavapp` | `ios/Runner.xcodeproj/project.pbxproj:371` |
| iOS minimum deployment target | 12.0 | `ios/Runner.xcodeproj/project.pbxproj:349` |
| Android minSdk / targetSdk / versionCode / versionName | taken from the Flutter Gradle plugin (`flutter.*`) | `android/app/build.gradle.kts:29-32` |
| Android release signing | uses the debug signing config (template TODO still present) | `android/app/build.gradle.kts:37-39` |
| Display names | Four different names. MaterialApp title "Spiritual Base App"; Android label `bhavapp`; iOS display name `Bhavapp`; splash text "Official Mobile App". | `lib/main.dart:45`, `android/app/src/main/AndroidManifest.xml:5`, `ios/Runner/Info.plist:8`, `lib/modules/splash/splash_view.dart:52-53` |
| Language / framework | Dart, Flutter (Material). Kotlin for Android (`MainActivity.kt`), Swift for iOS (`AppDelegate.swift`). | `android/app/src/main/java/com/vaisnavaswami/bhavapp/MainActivity.kt`, `ios/Runner/AppDelegate.swift` |
| SDK constraints | `pubspec.yaml` says Dart `^3.7.2`. `pubspec.lock` resolves with Dart `>=3.11.0 <4.0.0` and Flutter `>=3.38.0`. The two disagree. | `pubspec.yaml:8`, last lines of `pubspec.lock` |
| Build flavours | None. No `productFlavors`, no Xcode schemes beyond `Runner`. | `android/app/build.gradle.kts` (no flavor block), `ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme` |
| Environments | `AppEnvironment { dev, prod }` exists, but both branches return the same base URL. | `lib/core/network/Base/Network Manager/ApiUrls.dart:1`, `:5`, `:8-16` |
| Build-time config | One `--dart-define`: `YOUTUBE_API_KEY`, default empty string. | `lib/shared/env_config.dart:4-7` |

### 1.2 Architecture and conventions

| Topic | Observed | Evidence |
|---|---|---|
| Pattern | Feature folders under `lib/modules/<feature>/` with `*_view.dart`, `*_controller.dart` and `*_model.dart`. A shared `core/` for network, theme and pagination. Not a strict layered or clean architecture. | `lib/modules/*`, `lib/core/*` |
| State management | GetX (`get` 4.7.2 locked). `GetxController`, `.obs`, `Obx`, `GetView`. | `pubspec.yaml:15`, `pubspec.lock` (get 4.7.2), `lib/modules/home/home_view.dart:14` |
| Dependency injection | `Get.put`, `Get.putAsync`, `Get.find` at startup and inside views. No bindings classes. | `lib/main.dart:23-30` |
| Routing | GetX named routes. Enum `PageIdentifier` holds names and a `getPage` switch. `PageFactory.getPages` builds one `GetPage` per enum value with a right-to-left transition. No route guards, no middleware. | `lib/routes/page_identifier.dart:18-67`, `lib/routes/page_factory.dart:5-10` |
| Network layer | Singleton `ApiManager` over Dio. `ApiGenerator` builds `ApiRequest`s. `ApiUrls` holds URLs. `TaskParserRegistry` maps `ApiTaskCode` to model parsers. `BaseController.makeRequest` wraps the call with a connectivity check. | `lib/core/network/Base/Network Manager/*.dart`, `lib/core/network/Base/BaseController.dart` |
| Local storage | `SharedPreferences` through the `SharedPrefManager` singleton and a key enum. No secure storage package. | `lib/shared/shared_pref_manager.dart:6-78`, `lib/shared/shared_pref_key.dart:7-57`, `pubspec.yaml` (no `flutter_secure_storage`) |
| Connectivity | `ConnectivityService` exposes `isConnected` (`connectivity_plus`). | `lib/core/network/Base/Network Manager/NetworkUtilis.dart:7-26` |
| Design system | Material 3 default `ThemeData` with a purple primary and light/dark switch. Tokens are split across files and inconsistent (see 8.9). | `lib/core/themes/app_theme.dart:5-23`, `lib/core/themes/colorConstants.dart:4-7` |
| Shared widgets | `AppScaffoldChild`, `AppBottomSheet`, `CustomImageLoader`, `CustomAlertDialog`, `CustomButton`, `PaginatedListView`. `CustomAlertDialog`, `CustomButton` and `PaginatedListView` have no live call sites. | `lib/widgets/*`, `lib/core/paginatedListview/*` |
| Localisation | None. No `intl` message catalogues or `flutter_localizations`. `intl` is used only for date formatting. | `lib/utils/utilsCommon.dart:8-150` (date helpers), `pubspec.yaml:24` |
| Lint | `flutter_lints` default set. | `analysis_options.yaml:10` |

### 1.3 Dependencies (as declared in `pubspec.yaml`, locked version from `pubspec.lock`)

| Package | Declared | Locked | Used in code |
|---|---|---|---|
| `get` | ^4.6.6 (`:15`) | 4.7.2 | Yes, everywhere |
| `dio` | ^5.8.0+1 (`:16`) | 5.8.0+1 | Yes, `ApiManager.dart`, `youtube_api_service.dart` |
| `dio_cache_interceptor` | ^3.5.0 (`:29`) | 3.5.1 | Yes, `ApiManager.dart:7`, `:25-29` |
| `dio_cache_interceptor_hive_store` | ^3.2.2 (`:30`) | 3.2.2 | No import found in `lib/` |
| `http_parser`, `mime` | `:17`, `:18` | n/a | Yes, upload helper only (`ApiManager.dart:8-9`), which has no caller |
| `shared_preferences` | ^2.5.3 (`:19`) | 2.5.3 | Yes |
| `connectivity_plus` | ^6.1.4 (`:20`) | 6.1.4 | Yes |
| `flutter_html` | ^3.0.0 (`:21`) | 3.0.0 | No import found in `lib/` |
| `firebase_core` | ^3.6.0 (`:22`) | 3.15.2 | Yes, `main.dart:20` |
| `firebase_messaging` | ^15.1.3 (`:23`) | 15.2.10 | No import and no Dart call found in `lib/` |
| `intl` | ^0.20.2 (`:24`) | 0.20.2 | Yes, date helpers |
| `flutter_inappwebview` | ^6.1.5 (`:25`) | 6.1.5 | Yes, `yatraDetails_view.dart:4`, `:37` |
| `youtube_player_flutter` | ^9.1.3 (`:26`) | 9.1.3 | Yes, `youtubeplayerpage.dart:3` |
| `url_launcher` | ^6.3.2 (`:27`) | 6.3.2 | Yes, `followUsOnSocialMedia.dart:2` |
| `cached_network_image` | ^3.4.1 (`:28`) | 3.4.1 | Yes, `customImageLoader.dart:1`, `home_view.dart:7` |
| `cupertino_icons` | ^1.0.8 (`:14`) | n/a | Template default |
| dev: `flutter_test`, `flutter_lints` | `:33`, `:36` | n/a | Test and lint |

Not present: `flutter_local_notifications`, `app_links`/`uni_links`, any SoundCloud or audio package, any secure-storage package, any state-persistence or database package.

### 1.4 Test setup

| Item | Observed | Evidence |
|---|---|---|
| Test files | One: `test/widget_test.dart` | `test/widget_test.dart` |
| Content | The default "Counter increments" template. It pumps `MyApp()` and looks for `+` icon and text `0`/`1`. The app has no counter, and `MyApp` needs services registered in `main()`. By reading, this test cannot pass. | `test/widget_test.dart:14-29`, `lib/main.dart:18-33` |
| Execution | Not run in this audit (documentation-only task). The conclusion is inferred. | n/a |
| Integration / golden / unit tests | None | no other files under `test/` |
| CI | No CI configuration file found at repo root (`.github/`, `.gitlab-ci.yml`, `codemagic.yaml`, `fastlane/`) | root listing |

---

## 2. Repository map and entry points

### 2.1 Directory map

```
BHAVApp/
├── pubspec.yaml, pubspec.lock, analysis_options.yaml, README.md (template text)
├── assets/
│   ├── tempContent.json            declared asset, no Dart reference (see 8.6)
│   └── images/                     10 files incl. social icons, logo, placeholder
├── lib/ (55 Dart files)
│   ├── main.dart                   entry point
│   ├── flutter_options.dart        Firebase options (Android only)
│   ├── core/
│   │   ├── network/Base/           BaseController, Network Manager/ (ApiManager, ApiGenerator, ApiUrls, ApiRequest, ApiTaskCode, BaseResponse, ResponseParser, NetworkUtilis)
│   │   ├── paginatedListview/      generic paginated list (used as base class by HomeController only)
│   │   └── themes/                 app_theme, colorConstants, theme_controller
│   ├── modules/
│   │   ├── splash/                 splash_view
│   │   ├── login/                  login_view/controller, verifyOtp_view/controller/model
│   │   ├── dashboard/              dashboard_view (shell with bottom navigation)
│   │   ├── home/                   home_view/controller, yatraListModel
│   │   ├── yatras/                 yatraDetails (view/controller/model), myRegistrations, registrationDetails, billpaymentHistory, contactUs
│   │   ├── more/socialmedia/       followUsOnSocialMedia (links page)
│   │   ├── settings/               settings_view (dark-mode toggle)
│   │   └── youtubeSample/          model, controller, service, list page, player page
│   ├── routes/                     page_identifier, page_factory
│   ├── shared/                     AppConstants (AuthState), common (printValue), commonControllers, env_config, shared_pref_key, shared_pref_manager
│   ├── utils/                      utilsCommon (dates, snackbars)
│   └── widgets/                    AppBottomSheet, child_scaffold, custom_alert_dialog, customButton, customImageLoader
├── test/widget_test.dart
├── android/                        Gradle Kotlin DSL, app/google-services.json (git-tracked, contents not read), manifests (main, debug, profile)
├── ios/                            Runner, Pods, Podfile (untracked), no GoogleService-Info.plist, no entitlements file
└── docs/requirements/              created by this audit (documentation only)
```

### 2.2 Real entry points

| Entry | What happens | Evidence |
|---|---|---|
| `main()` | Initialises Flutter binding, then `Firebase.initializeApp(DefaultFirebaseOptions.currentPlatform)`, then `SharedPrefManager.init()`, `ConnectivityService`, `AuthState`, and registers `ThemeController`, `HomeController` and `YouTubeController`. Then `runApp(MyApp)`. | `lib/main.dart:18-33` |
| `HomeController` is created at startup | Its `onInit` calls `loadInitial()`, so the yatra list API is called before any screen is shown. | `lib/main.dart:29`, `lib/core/paginatedListview/basePaginatedController.dart:100-108` |
| `YouTubeController` is created at startup | `onInit` fetches 3 videos using the key from `EnvConfig`. | `lib/main.dart:30`, `lib/modules/youtubeSample/controllers/youtube_controller.dart:16-20` |
| `MyApp` | `GetMaterialApp`, initial route `/`, pages from `PageFactory`, light/dark theme driven by `ThemeController`. | `lib/main.dart:35-53` |
| Initial route `/` | `SplashView`. Waits 2 seconds, then `Get.offAllNamed('/dashboard')` regardless of login state. | `lib/routes/page_identifier.dart:35`, `:53`, `lib/modules/splash/splash_view.dart:17-19` |
| Android launch | `MainActivity`, `singleTop`, only a MAIN/LAUNCHER intent filter. | `android/app/src/main/AndroidManifest.xml:8-29` |
| iOS launch | `AppDelegate` with `GeneratedPluginRegistrant` only. No push or URL handling. | `ios/Runner/AppDelegate.swift:4-12` |

---

## 3. Screen and route inventory

### 3.1 Summary counts

- Named routes in `PageIdentifier`: **13** (`lib/routes/page_identifier.dart:18-31`).
- Distinct screen widgets: **14** (13 routed, plus `YouTubePlayerPage` which is pushed without a route name).
- Reachable from the live UI: **10** screen widgets: `SplashView`, `DashboardView`, `HomeView`, `MyRegistrationsView`, `SocialMediaLinksPage` (the last three are the dashboard tabs), `LoginView` and `OtpVerificationView` (both shown as bottom sheets), `YouTubeListPage`, `YouTubePlayerPage`, `YatraDetailsView`.
- Reachable only through a call that fails at runtime: **1** (`RegistrationDetailsView`, see 3.2 row 12).
- Defined but with no navigation path: **3** (`SettingsView`, `BillPaymentPage`, `ContactView`).
- Role model in the UI: two states only, guest and logged-in (`AuthState.isLoggedIn`). No roles. `SharedPrefKey.userRole` exists but nothing reads or writes it (`lib/shared/shared_pref_key.dart:12`).

### 3.2 Screen table

Access column: "Public" means no login check. Data column: "Live" means data comes from an API call, "Static" means hard-coded in the widget.

| # | Route / identifier | Widget (file) | Purpose | Access | Fields and content | Actions | Validation | Loading / empty / error / offline | Navigation in / out | Services |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `/` `initial` | `SplashView` (`lib/modules/splash/splash_view.dart:6-66`) | Brand splash | Public | Logo and signature images, text "Official Mobile App" (`:39-60`) | None | None | None. Fixed 2 s delay, no session check (`:17-19`) | In: app start. Out: `/dashboard` via `Get.offAllNamed` (`:18`) | None |
| 2 | `/dashboard` `dashboard` | `DashboardView` (`lib/modules/dashboard/dashboard_view.dart:11-69`) | Shell with 3-tab bottom navigation | Public. Tab 2 asks for login (`:30-34`) | AppBar title follows the tab (`:26`, `:42`). Logout icon visible only when logged in (`:44-50`) | Switch tab (`:30-36`). Logout (`:48`) | Tab 2 requires `isLoggedIn` (`:31`) | None of its own | In: splash. Out: tabs, login sheet (`:66-68`) | `AuthState` (`lib/shared/AppConstants.dart:6-18`) |
| 3 | Tab 1 (inside `/dashboard`) | `HomeView` (`lib/modules/home/home_view.dart:14-159`) | Landing: latest YouTube videos and upcoming yatras | Public | Section "YouTube videos" with a "View All" link (`:26-43`), horizontal strip of up to 3 thumbnails (`:46-57`, limit at `:52`). Section "Upcoming Yatras" (`:60-66`), tiles with image, name, date range (`:69-85`) | Tap "View All" opens `/youtubepage` (`:35`). Tap thumbnail opens player (`:95`). Tap yatra tile opens `/yatraDetails` with the yatra id (`:77-80`) | None | Loading: none shown for either list. Empty: none (blank space). Error: none shown. Offline: none (see 8.7) | In: dashboard. Out: YouTube list, player, yatra details | `HomeController` (yatra list), `YouTubeController` |
| 4 | Tab 2 (inside `/dashboard`) and `/myRegistraions` | `MyRegistrationsView` (`lib/modules/yatras/myRegistrations_view.dart:3-98`) | List of the user's yatra registrations | Login required to open from the tab (`dashboard_view.dart:31`) | **Static** sample cards: registration id, primary name, member count, total, status chip (Draft, Confirmed, Cancelled) (`:12-36`). Values are hard-coded and not shown here | Cards have no tap handler | None | None. No API call | In: dashboard tab. Out: none | None |
| 5 | Tab 3 (inside `/dashboard`) and `/followsocialmedia` | `SocialMediaLinksPage` (`lib/modules/more/socialmedia/followUsOnSocialMedia.dart:4-259`) | Titled "Contact Us" in the dashboard (`dashboard_view.dart:26`). Social and support links | Public | Section "SOCIAL MEDIA": Facebook, Instagram, YouTube, Website (`:41-74`). Section "DIRECT SUPPORT": WhatsApp Channel, Email Support, Toll-Free Support (`:77-104`) | Each row opens an external app or browser through `launchUrl(..., externalApplication)` (`:140-145`) | None. If `canLaunchUrl` is false, nothing happens and no message is shown (`:142-144`) | None | In: dashboard tab 3. Out: external apps | `url_launcher` |
| 6 | `/login` `login` and Login bottom sheet | `LoginView` (`lib/modules/login/login_view.dart:10-208`) | Phone-number entry for OTP login. Text says "log in or create an account" (`:36`) | Public. Opened as a sheet titled "Login" (`dashboard_view.dart:66-68`) | Fixed "+91" prefix (`:71`). 10-digit field, digits only (`:78-83`). "Continue" button (`:134-152`). "Terms of Service" and "Privacy Policy" are styled text with no tap action (`:162-178`) | Continue calls `loginAPI("+91<number>")` (`:194`). On success closes the sheet and opens the OTP sheet (`:197-204`) | Required (`:113-115`). Exactly 10 digits (`:116-118`). No Indian-mobile pattern check | Loading: none shown. Error: snackbar with the server message (`commonControllers.dart:23-26`). Offline: the call returns null and the error toast shows "null" (`commonControllers.dart:22-26`, inferred) | In: dashboard tab 2, logout state. Out: OTP sheet | `LoginController` → `CommonController.loginSendOTP` → `POST /auth/otp` |
| 7 | `/verifyotp` `verifyotp` and "Verify Otp" bottom sheet | `OtpVerificationView` (`lib/modules/login/verifyOtp_view.dart:12-290`) | Enter 6-digit code | Public | Text "Enter the 6-digit code sent to +91 98******89" (hard-coded mask, `:97`). Six single-digit boxes (`:104-119`, `:227-289`). 60 s countdown (`:30`, `:42-56`). "Resend OTP" appears after the countdown (`:125-138`). "Verify & Proceed" (`:170-217`) | Verify calls `verifyOtpAPI(phone, otp)` (`:186`). Success: close sheet, success snackbar, `Get.to('/registraionDeatils')` (`:189-196`). Failure branch shows "Invalid OTP" (`:197-203`) | Each box must be non-empty (`:111-116`). Digits only (`:256`). Auto-advance focus (`:280-286`) | Loading: none shown. Resend: the tap restarts the timer but does not call any API; code comment says TODO (`:59-69`, TODO at `:66`). `_onVerifyPressed` is an empty method (`:83`) | In: login sheet. Also route `/verifyotp` reads `Get.arguments as String` (`page_identifier.dart:63`) but nothing navigates to that route. Out: `/registraionDeatils` (see 8.2) | `VerifyOtpController` → `POST /auth/verify` |
| 8 | `/registraionDeatils` | `RegistrationDetailsView` (`lib/modules/yatras/registrationDetails_view.dart:5-391`) | Read-only detail of one registration | Intended: logged-in | **Static**: summary card (registration number, date, "Paid" badge, total, "Coming" group) (`:41-44`, `:133-205`). "General Info" rows (`:46-59`). "Participants" with two entries incl. names and phone numbers [REDACTED] (`:64-84`, `:332-391`). "Payment Breakup" with GST 5% (`:88-110`). Own bottom navigation Home/Yatras/Profile, not connected to anything (`:116-127`) | "Back to list" button is empty (`:29-32`). Back arrow uses `Navigator.pop` (`:26`) | None | None. No API call | In: only from `verifyOtp_view.dart:196`, which throws (see 8.2). Out: back | None |
| 9 | `/billPaymentHistory` | `BillPaymentPage` (`lib/modules/yatras/billpaymentHistory_view.dart:4-163`) | Bills, payments, allocations for a registration | Intended: logged-in | **Static**: status chip "PAID", total, three tables with one hard-coded row each (`:73-74`, `:93`, `:107`, `:159`) | None | None | None | No navigation path in the app (grep for `billPaymentHistory` finds only the enum) | None |
| 10 | `/contactUs` | `ContactView` (`lib/modules/yatras/contactUs_view.dart:4-82`) | Four contact rows: General Inquiries, Technical Support, Yatra Coordinator, Emergency Contact (`:18-39`) | Public | Icons, titles, subtitles, "Call" button | "Call" buttons have empty handlers (`:76`) | None | None | No navigation path. The dashboard "Contact Us" tab shows screen 5 instead | None |
| 11 | `/settings` | `SettingsView` (`lib/modules/settings/settings_view.dart:6-27`) | Dark mode switch only | Public | One `SwitchListTile` "Dark Mode" (`:16-22`) | Toggle theme (`:20`) | None | None | No navigation path. The theme can therefore not be changed by a user | `ThemeController` (not persisted: `theme_controller.dart:6`) |
| 12 | `/yatraDetails` | `YatraDetailsView` (`lib/modules/yatras/yatraDetails_view.dart:13-46`) | Shows the yatra website inside the app | Public | `AppScaffoldChild` titled "Yatra Details" (`:32-33`). Spinner while the details API runs (`:35-36`). Then an `InAppWebView` loading `https://yatra.vaisnavaswami.com/` (`:37-41`) | In-WebView browsing | None. The URL is fixed. The yatra id from `Get.arguments` is used only to call the details API (`:26-27`) and is not used to build the URL | Loading: spinner. Error: toast with the server message, then the WebView still loads because `isLoading` is set false on failure (`yatraDeatils_controller.dart:25-38`). Offline: `BaseController` returns null, so `response?.isSuccess ?? false` is false and the failure branch runs. WebView has no error, progress or retry UI | In: Home yatra tile. Out: back | `YatraDetailsController` → `GET /admin/yatras/{id}?includeClosed=true`. Result is stored but not displayed |
| 13 | `/youtubepage` | `YouTubeListPage` (`lib/modules/youtubeSample/pages/youtube_list_page.dart:11-324`) | Infinite list of channel uploads | Public | `AppScaffoldChild` "YouTube Videos" (`:46-48`). Cards with 200 px thumbnail and title (`:72-246`). Spinner row at the end triggers `fetchMore()` (`:54-62`) | Tap card opens the player (`:74`) | None | Loading: end-of-list spinner that calls `fetchMore` each time it is built (`:54-56`). The spinner never goes away, because the list never reports an end. When the last page is reached `nextPageToken` becomes empty (`youtube_controller.dart:33`), and the next call then asks for the first page again (`:30`), so duplicates are appended (inferred). Error: swallowed silently (`youtube_controller.dart:38-39`) | In: Home "View All". Out: player | `YouTubeController`, `YouTubeApiService`. The page calls `Get.put` with its own service that holds a hard-coded key [REDACTED] (`:12-16`) |
| 14 | No route name | `YouTubePlayerPage` (`lib/modules/youtubeSample/pages/youtubeplayerpage.dart:5-20`) | Plays one video | Public | `YoutubePlayer` with autoplay and progress bar, no Scaffold or app bar (`:12-18`) | Playback controls only | None | None | In: Home thumbnail, list card via `Get.to(() => ...)` (`home_view.dart:95`, `youtube_list_page.dart:74`). Out: system back | `youtube_player_flutter` |

### 3.3 Modals, sheets and transient UI

| Element | Where | Notes |
|---|---|---|
| `AppBottomSheet` | `lib/widgets/AppBottomSheet.dart:3-77` | Modal sheet with title, close icon and content. Used for Login (`dashboard_view.dart:67`) and OTP (`login_view.dart:199-203`). |
| Success/error snackbar | `UtilsCommon.showCustomSnackBar` (`lib/utils/utilsCommon.dart:171`) | Used by OTP success, OTP failure and the yatra list failure. |
| Toast via GetX snackbar | `UtilsCommon.showSnackbarOnSuccessnFail` (`utilsCommon.dart:213`) → `showToastSnackbar` (`:224`) | Ignores empty messages and the text "Access denied." (`:215`, `:230-233`). Used by API failures. |
| `CustomAlertDialog` | `lib/widgets/custom_alert_dialog.dart:6` | No live call site. Only commented code mentions it (`child_scaffold.dart:33`). |
| Video options sheet | `youtube_list_page.dart:283-323` | Method exists. The only call (`:235`) is inside a block comment (`:197-239`). Unreachable. |
| Pull-to-refresh | `PaginatedListView._handleRefresh` (`paginatedListView.dart:34`) | The widget is not used by any screen. |

### 3.4 Navigation graph (as implemented)

```
App start → Splash (2 s) → Dashboard
Dashboard tab 1 Home ── "View All" ──► YouTube list ──► YouTube player
                    ├─ thumbnail ─────────────────────► YouTube player
                    └─ yatra tile ────► Yatra details (WebView)
Dashboard tab 2 My Registrations ── not logged in ──► Login sheet ──► OTP sheet ──► (throws, see 8.2)
Dashboard tab 3 "Contact Us" = Social/support links (external apps)
Dashboard AppBar logout icon (only when logged in) → sets isLoggedIn=false
Unreachable: Settings, Bill & Payment History, ContactView (+ RegistrationDetails except via the failing call)
```

---

## 4. Backend and integration inventory

### 4.1 Base URL and environments

| Item | Value | Evidence |
|---|---|---|
| Backend base URL (dev and prod) | `https://vaishnav-swami-yatra-api-yxnv.vercel.app` (same for both) | `lib/core/network/Base/Network Manager/ApiUrls.dart:11`, `:14` |
| Environment switch | Compile-time constant `env = AppEnvironment.dev` | `ApiUrls.dart:5` |
| Backend source code | Not in this repository. Not inspected, access required. | n/a |
| Live endpoints | Not called in this audit. Request and response shapes below come from client code only. | n/a |

### 4.2 Response envelope (client expectation)

| Aspect | Observed | Evidence |
|---|---|---|
| Success detection | HTTP 200 or 201 and (`ResponseStatus` or `Status` equals "success" case-insensitive, or a non-null `Data`) | `ApiManager.dart:171-177` |
| Model-level success | `ResponseStatus == 'Success'` (case-sensitive) | `BaseResponse.dart:18-19`, `:57` |
| Message | `ResponseMessage`, default "An unknown error occurred." | `BaseResponse.dart:20-21` |
| Payload | `Data`. Empty maps or lists are not parsed, so the result is null. | `BaseResponse.dart:26-38` |
| Error body | If an error response is a JSON map, it is converted to an `ApiResponse` with the message. Otherwise a generic exception text is thrown ("Request timed out", "Server error: N", "Network error"). | `ApiManager.dart:183-191`, `:85-101` |
| Timeouts / retry | 15 s connect and receive. Up to 2 retries with 300 ms × attempt delay on timeouts and 5xx. | `ApiManager.dart:40-41`, `:104-135` |
| Cache | In-memory store, policy `request`, `maxStale` 5 minutes, on all Dio calls from `ApiManager` | `ApiManager.dart:25-29`, `:44` |
| Auth header | `Authorization: Bearer <token>` added to every request when a token exists, including login calls. `ApiRequest.tokenRequired` exists but is never read. | `ApiManager.dart:51-53`, `ApiRequest.dart:9` |
| 401 handling | Rejects the response and later throws "Session expired. Please login again." No logout and no refresh. A TODO marks this. | `ApiManager.dart:59-69` (TODO `:60`), `:89-91` |

### 4.3 Endpoint table

| # | Method | Path | Auth | Request | Response model | Used by | Source (definition → caller) | Mark |
|---|---|---|---|---|---|---|---|---|
| 1 | POST | `/auth/otp` | Bearer header attached if a token is stored (not required by design, inferred) | JSON `{ "phone": "+91XXXXXXXXXX" }` | `Data` passed through unparsed (`ResponseParser.dart:17`). The app reads only status and message. | Login screen | `ApiUrls.dart:19`, `ApiGenerator.dart:13-19` → `login_controller.dart:13-17` → `commonControllers.dart:10-31` | **Observed** |
| 2 | POST | `/auth/verify` | As above | JSON `{ "phone": "...", "token": "<6-digit otp>" }` | `Data` → `VerifyOtpModel`: `access_token`, `token_type`, `expires_in`, `expires_at`, `refresh_token`, `user{ id, aud, role, email, phone, phone_confirmed_at, confirmation_sent_at, confirmed_at, last_sign_in_at, app_metadata, user_metadata, identities[], created_at, updated_at, is_anonymous }` | OTP screen | `ApiUrls.dart:21`, `ApiGenerator.dart:21-27` → `verifyOtp_controller.dart:14-26` → `commonControllers.dart:33-52`. Model: `verifyOtpModel.dart:1-215` | **Observed** |
| 3 | GET | `/admin/yatras?includeClosed=false` | Bearer if stored | none | `List<YatraListModel>`: `remind_code`, `name`, `reg_start_at`, `reg_end_at`, `yatra_start_at`, `yatra_end_at`, `image_url`, `youtube_url`, `status`, `created_by`, `created_at`, `updated_by`, `updated_at`, `id` | Home "Upcoming Yatras" | `ApiUrls.dart:23`, `ApiGenerator.dart:29-34` → `home_controller.dart:18-34`. Model: `yatraListModel.dart:1-69`. Parser: `ResponseParser.dart:18-20` | **Observed** |
| 4 | GET | `/admin/yatras/{yatraId}?includeClosed=true` | Bearer if stored | path id from the tapped tile | `YatraDetailsModel`: the list fields plus `yatra_content_block[]` (`id`, `yatra_id`, `title`, `content_html`, `sequence`, `is_active`, audit fields) | Yatra details screen. The response is stored in `yatraDetailsResp` but no widget reads it. | `ApiUrls.dart:27`, `ApiGenerator.dart:36-42` → `yatraDeatils_controller.dart:19-39`. Model: `yatraDetails_model.dart:1-133`. Parser: `ResponseParser.dart:21-22` | **Observed** (called; result unused) |
| 5 | GET | `/api/v2/users/profile-detail` | Bearer (expected) | none | No parser registered. `ApiTaskCode` has no profile entry (`ApiTaskCode.dart:1-6`). The commented-out parser block still references a `ProfileDetailResponseModel` (`ResponseParser.dart:9-10`). | Nothing | `ApiUrls.dart:25`, `ApiGenerator.dart:6-11`. No caller. | **Inferred or unused** |
| 6 | GET | `https://www.googleapis.com/youtube/v3/playlistItems?part=snippet&maxResults=N&playlistId=<uploads playlist>&pageToken=...&key=[REDACTED]` | API key in the query string | See path | JSON with `items[].snippet.{resourceId.videoId, title, thumbnails.medium.url}` and `nextPageToken` (`youtube_video.dart:12-18`, `youtube_controller.dart:33-36`) | Home strip and YouTube list | `youtube_api_service.dart:5`, `:17-26` → `youtube_controller.dart:22-43`. Uploads playlist id is set at `youtube_controller.dart:14`. Third-party, not the BHAV backend. | **Observed** |
| 7 | POST (multipart) | any | Bearer if stored | File upload helper | Expects `Status == 'Success'` | Nothing | `ApiManager.dart:195-241`, `BaseController.dart:48-77`. No caller. | **Inferred or unused** (generic helper) |

Counts: 7 rows in total. 5 backend endpoints defined in `ApiUrls` (4 observed, 1 unused), 1 third-party API (observed), 1 generic unused upload helper.

Notes on the table:

- Rows 3 and 4 use the `/admin/` path prefix from a mobile client that sends a normal user token. Whether the backend treats these as public, user or admin routes is unknown. Not inspected, access required.
- `ApiTaskCode` has four values (`loginSentOTP`, `verifyOTP`, `getYatraList`, `getYatraDetails`) (`ApiTaskCode.dart:1-6`).
- The response shape for `/auth/verify` resembles a Supabase-style session. This is an inference from field names only (`verifyOtpModel.dart:18-23`) and is not confirmed.

### 4.4 External URLs and deep links in code

| URL / scheme | Purpose | Opened how | Evidence |
|---|---|---|---|
| `https://yatra.vaisnavaswami.com/` | The yatra website | In-app `InAppWebView`, no settings configured | `yatraDetails_view.dart:37-41` |
| `https://hhbavsm.org/yatra` | "Click to Register" CTA in a sample content file | Not opened. The JSON is not read by any Dart code. | `assets/tempContent.json:104-108`, `pubspec.yaml:41` |
| `https://www.facebook.com/bavswami/` | Follow link | External app/browser | `followUsOnSocialMedia.dart:47` |
| `https://www.instagram.com/vaisnavaswami/?hl=en` | Follow link | External | `followUsOnSocialMedia.dart:55-57` |
| `https://www.youtube.com/@vaisnavaswami` | Channel link | External | `followUsOnSocialMedia.dart:65` |
| `https://vaisnavaswami.com/` | Main website | External | `followUsOnSocialMedia.dart:72` |
| `https://www.whatsapp.com/channel/0029VadVPUW1t90epeLC9p3C` | WhatsApp Channel (one-way broadcast) | External | `followUsOnSocialMedia.dart:84-87` |
| `mailto:` support address | Email support | External mail app. Address is an organisation mailbox. | `followUsOnSocialMedia.dart:92`, `:95` |
| `tel:` toll-free number | "24/7 Yatra Assistance" | External dialer. The number looks like a placeholder and is not verified. | `followUsOnSocialMedia.dart:100-102` |
| `https://my.vaisnavaswami.com/login` | Donation portal (requested) | Not found anywhere in the repo | repository-wide search, see 7 |
| SoundCloud URLs | Requested audio | Not found anywhere in the repo | repository-wide search, see 7 |

Deep links and app links: none. No URL intent filters in `android/app/src/main/AndroidManifest.xml:25-28`, no `CFBundleURLTypes` or associated domains in `ios/Runner/Info.plist:1-49`, no deep-link package in `pubspec.yaml`.

### 4.5 WebView configuration

| Item | Observed |
|---|---|
| Widget | `InAppWebView` with only `initialUrlRequest` (`yatraDetails_view.dart:37-41`) |
| JavaScript, DOM storage, cache mode, user agent, zoom | Not set (plugin defaults) |
| Navigation allow-list / `shouldOverrideUrlLoading` | Not set. Any link inside the site can load in the WebView. |
| Error, progress, SSL-error and back-navigation handling | Not set |
| Android cleartext policy | Not configured in manifest. HTTPS is used. |
| iOS ATS | Default (no `NSAppTransportSecurity` key in `Info.plist`) |

### 4.6 Firebase and push

| Item | Observed | Evidence |
|---|---|---|
| Firebase init | Always at startup | `main.dart:20` |
| Android options | Defined in Dart with an API key [REDACTED], app id, sender id, project id, storage bucket | `lib/flutter_options.dart:37-43` |
| iOS / web / others | `UnsupportedError` thrown | `lib/flutter_options.dart:6-10`, `:14-17`, `:18-33` |
| `google-services.json` | Present and git-tracked. Contents not read. The Gradle files do not apply the Google Services plugin, so the Dart options are what the app uses. | `git ls-files android/app/google-services.json`, `android/app/build.gradle.kts:1-7`, `android/settings.gradle.kts:19-23` |
| `GoogleService-Info.plist`, push entitlements, APNs setup | Absent in `ios/Runner/` | directory listing |
| Messaging code | None. No `FirebaseMessaging` reference, no `getToken`, no `onMessage`, no background handler, no permission request, anywhere in `lib/`. | repository-wide search (7.2) |
| Android notification permission | `POST_NOTIFICATIONS` declared in the manifest | `android/app/src/main/AndroidManifest.xml:3` |
| Local notifications | No package, no code | `pubspec.yaml` |

---

## 5. Auth, session and notification flows

### 5.1 Sign-in and registration (observed sequence)

1. Guest opens Dashboard and taps "My Registrations" (`dashboard_view.dart:30-34`). `AuthState.isLoggedIn` is false, so the Login sheet opens (`:66-68`).
2. User enters 10 digits. `+91` is prepended in code (`login_view.dart:194`). `POST /auth/otp {phone}` is sent through `CommonController.loginSendOTP` (`commonControllers.dart:10-31`). On `ResponseStatus == 'Success'` the Login sheet closes and the OTP sheet opens (`login_view.dart:197-204`). On failure the server message is shown (`commonControllers.dart:23-26`).
3. User enters 6 digits. `POST /auth/verify {phone, token}` is sent (`verifyOtp_controller.dart:14-16`).
4. On a non-null result, the controller writes three values to `SharedPreferences`: `isLoggedIn=true`, `accessToken`, and the whole `VerifyOtpModel` as JSON (`verifyOtp_controller.dart:20-22`, keys at `shared_pref_key.dart:7-14`).
5. The view closes the sheet, shows "OTP verified successfully" and calls `Get.to('/registraionDeatils')` (`verifyOtp_view.dart:189-196`).

There is no separate registration form. The login text says "or create an account" (`login_view.dart:36`), which implies the server creates the user on first OTP. That is an inference and is not confirmed by code or by backend inspection.

Defects in this flow (details in 8.2):

- `Get.to` is given a route-name `String`. GetX source rejects a `String` there and throws "Unexpected String, use toNamed() instead" (`extension_navigation.dart:546-560` in the `get` 4.7.3 package source (pub cache), inferred for the locked 4.7.2).
- A failed verification returns `false` from `CommonController.verifyOtp` (`commonControllers.dart:50`). `VerifyOtpController` checks `res != null` (`verifyOtp_controller.dart:17`), so `false` passes the check. It then calls `VerifyOtpModel.fromJson(false)` (`:18-19`), which fails with a type error. The "Invalid OTP" snackbar branch (`verifyOtp_view.dart:197-203`) is therefore not reached on a server-rejected code (inferred).
- The controller writes the login flag to preferences directly (`verifyOtp_controller.dart:20`). It does not call `AuthState.setLoggedIn(true)` (`AppConstants.dart:14-17`). The dashboard reads the reactive `AuthState` (`dashboard_view.dart:31`, `:45`), which is initialised once at startup (`AppConstants.dart:9-12`). After a successful login the dashboard still shows the guest state until the app restarts (inferred).
- "Resend OTP" restarts the timer only (`verifyOtp_view.dart:59-69`).

### 5.2 Session and token storage

| Item | Observed | Evidence |
|---|---|---|
| Storage | Plain `SharedPreferences`. Keys: `isLoggedIn`, `isRegistrationDone`, `accessToken`, `userModel`, `userRole`, `dashboarAddSchoolBtnClicked` | `shared_pref_key.dart:7-14` |
| What is stored | Access token, and the entire verify response including the refresh token and user fields (phone, id, identities) | `verifyOtp_controller.dart:21-22`, `verifyOtpModel.dart:1-37` |
| Token use | Read on every request by the Dio interceptor | `ApiManager.dart:51-53` |
| Expiry | `expires_in` and `expires_at` are parsed and stored but never compared with the clock | `verifyOtpModel.dart:20-21` |
| Refresh | `refresh_token` stored. No refresh call exists. | `verifyOtpModel.dart:22`, `ApiManager.dart:60` (TODO) |
| Session restore at launch | `AuthState.init` reads the boolean only. Splash goes to Dashboard unconditionally. | `AppConstants.dart:9-12`, `splash_view.dart:17-19` |
| Logout | Dashboard icon calls `AuthState.setLoggedIn(false)`, which saves `isLoggedIn=false` only (`dashboard_view.dart:48`, `AppConstants.dart:14-17`). The access token and user model remain in preferences and the interceptor keeps sending the token (inferred from `ApiManager.dart:51-53`). `SharedPrefManager.clearAll` exists with no caller (`shared_pref_manager.dart:75-77`). No confirmation dialog. | as cited |
| Server-side invalidation | None called | n/a |
| Roles | `User.role` is parsed from the server response (`verifyOtpModel.dart:43`, `:77`), but no UI branches on it | grep for `.role` in `lib/` |
| Guard | Only one in-UI guard: tab 2 requires login (`dashboard_view.dart:31`). Routes have no middleware. | `page_factory.dart:5-10` |

### 5.3 Push notifications (current state)

| Step | State | Evidence |
|---|---|---|
| Firebase project (Android) | Configured in Dart | `flutter_options.dart:37-43` |
| Firebase project (iOS) | Not configured. `DefaultFirebaseOptions.currentPlatform` throws, and `main()` awaits it, so an iOS build is expected to fail at startup (inferred). | `flutter_options.dart:14-17`, `main.dart:20` |
| Permission request (Android 13+, iOS) | Not requested in Dart. Android manifest only declares the permission. | `android/app/src/main/AndroidManifest.xml:3` |
| FCM token retrieval and registration with a backend | None | repository-wide search |
| Foreground, background, terminated message handlers | None | repository-wide search |
| Notification tap routing / deep link | None | `android/app/src/main/AndroidManifest.xml:25-28`, `Info.plist` |
| Local notifications, channels, topics | None | `pubspec.yaml` |
| Backend endpoint to store device tokens | None found in the client. Backend not inspected. | `ApiUrls.dart:18-27` |

### 5.4 Offline and error handling

| Item | Observed | Evidence |
|---|---|---|
| Connectivity detection | `ConnectivityService.isConnected` updated live | `NetworkUtilis.dart:12-19` |
| Offline behaviour | `BaseController.makeRequest` returns null and calls `onNoInternetConnection`, which is an empty method. No controller overrides it. | `BaseController.dart:25-29`, `:79` |
| Offline banner / screen | None | grep for `isConnected` in `lib/` finds only the service and `BaseController` |
| Yatra list failure | `HomeController.fetchPage` dereferences `response!` on the failure path, so it throws when offline. `BasePaginatedController` catches it and sets `isError`, which `HomeView` does not display. The success-flag in the failure snackbar is `true` (green) (`home_controller.dart:27-31`). | `home_controller.dart:23-33`, `basePaginatedController.dart:46-48` |
| Offline content cache | Only the 5-minute in-memory HTTP cache. Nothing persisted across launches. | `ApiManager.dart:25-29` |

---

## 6. Stitch and external reference audit

Audit date: 2026-11-25. Method: one check of the tool catalogue available to this workflow session, and one read-only HTTP fetch of each public URL supplied by the product owner. No login was attempted, no form was submitted, no Stitch tool was called, and no MCP configuration file was opened.

### 6.1 Stitch MCP availability

| Check | Result |
|---|---|
| Stitch MCP tools in this session's tool catalogue | **Not available.** The catalogue for this session contains only GitHub tools, `file_search`, `grep_search` and `remote_web_search`, plus the generic file, shell and fetch tools. No tool with a Stitch name or purpose is listed. |
| Direct attempt to load a Stitch tool | Failed. A load request for a Stitch project-listing tool was rejected because that ID is not in the catalogue. The ID was a guess, so this result only confirms the catalogue reading and is not independent evidence. |
| Public fetch of `https://stitch.google.com/projects/6396100755044634195?pli=1` | The fetch returned "Could not extract readable content from this webpage." The page needs a Google login and renders client-side. No design content was read. |
| MCP configuration | Not opened, by instruction, because it holds a key. Whether the server was added to the owner's IDE but not to this workflow session is therefore unknown. |

**Conclusion: the Stitch design audit is incomplete.** Nothing in this document describes the Stitch screens, frames, tokens, components, navigation or responsive variants. No Stitch content has been read, and none is claimed.

What is needed to complete it (any one of these):

1. The Stitch MCP server attached to the workflow session, with read-only list and get tools for projects, screens and design systems. The owner said it is connected, but the tools are not visible here (see OQ-01 in `Open_Questions_and_Assumptions.md`).
2. An export of the project, such as screenshots (PNG) of every screen at mobile and desktop sizes, plus the generated HTML/CSS or the design-system definition (colours, type scale, spacing, radii).
3. A shared, view-only link that does not require a Google login, if Stitch supports one.

Also needed from the owner: which project and screen hold the Weekly Sadhana Report reference (6.3).

### 6.2 Status of each external source

| # | Source | Status | What was done | What was read | What was not read |
|---|---|---|---|---|---|
| 1 | Stitch design project `6396100755044634195` | **Not inspected, access required** | Catalogue check and one public fetch (6.1) | Nothing | All screens, tokens, components, navigation and responsive variants |
| 2 | Weekly Sadhana Report reference ("check on Stitches.io") | **Not inspected, access required** | See 6.3 | Nothing | The exact project and screen are not specified by the owner |
| 3 | Donor portal `https://my.vaisnavaswami.com/login` | **Partially inspected** (public login page text only) | One GET of the login page | Title "Sign in · HH Bhakti Ashraya Vaishnava Swami Maharaj". Text: "Sign in with your mobile number to see your donations and monthly AutoPay with HH Bhakti Ashraya Vaishnava Swami Maharaj." A "Mobile number" field. "We'll send a 4-digit code to your mobile by SMS — or tap "WhatsApp" to receive it there instead. Only numbers that have donated to this temple can sign in." | Everything behind sign-in (donations, AutoPay). The fetch returned the page text only, so any API, SSO or token-handoff mechanism is unknown. No evidence of API or SSO exists, so it is treated as an external portal reached by link |
| 4 | Existing admin portal `https://admin.vaisnavaswami.com/Identity/Account/Login?ReturnUrl=%2F` | **Partially inspected** (public login page text only) | One GET of the login page. No login attempt. | Title "Log in - Disciple Care Portal". Text "Sign in to continue your journey". Fields: email address, password. Controls: "Remember me", "Forgot password?". Footer "© 2026 Disciple Care Portal. All rights reserved." The `/Identity/Account/Login` path is typical of ASP.NET Core Identity, which is an inference from the URL only | All features, roles, data model and APIs of the portal. Whether it overlaps with, feeds, or can be replaced by the proposed Admin CMS/CRM is unknown and is not assumed |
| 5 | WhatsApp Channel `https://whatsapp.com/channel/0029VadVPUW1t90epeLC9p3C` | **Not inspected** (the channel itself). **Partially inspected** through the owner's screenshot, which this step did not open. | Fetch of the `whatsapp.com` URL returned a redirect to `www.whatsapp.com`, which was not followed automatically. A second fetch of the `www` URL returned "Could not extract readable content". | The screenshot description supplied in the brief (6.4). That description is secondhand for this document. | The channel's posts, history, volume, cadence and followers beyond the single sample. The screenshot and the "attached prompt document" are chat attachments and are not in the repo (8.13) |
| 6 | Yatra website `https://yatra.vaisnavaswami.com/` | **Not inspected** (fetch failed) | One GET | Nothing. The request failed with `HTTP 526` (a Cloudflare error code for an invalid origin TLS certificate). The cause was not investigated. | Page content, mobile layout, whether it can be framed in a WebView, its sign-in or payment behaviour |
| 7 | Alternate yatra URL `https://hhbavsm.org/yatra` (found at `assets/tempContent.json:106`) | **Not inspected** (fetch failed) | One GET | Nothing. The request failed with a DNS lookup error (`ENOTFOUND hhbavsm.org`). The name did not resolve from the audit environment. Whether it resolves elsewhere is unknown. | Everything |

The fetch results in rows 6 and 7 came from the audit environment and may differ from what a phone sees. They are recorded as observed failures, not as proof that the sites are down.

### 6.3 Weekly Sadhana Report reference

| Question | Finding |
|---|---|
| Is a Stitch screen for the Weekly Sadhana Report available to this audit? | No. Without Stitch tools or an export, no Stitch project, including the one in the brief, could be searched. |
| Is it present in the repo? | No. The repo has no match for `sadhana` (7.2). |
| Where is it? | Unknown. The owner said "check on Stitches.io" without a project or screen name. Recorded as an open question (OQ-02). |
| Is a sadhana reference present in any other supplied source? | Not found in the sources that were readable (donor portal login page, admin portal login page). Other sources were not readable. |

Consequence: the Weekly Sadhana Report FRS cannot copy fields or layout from a design. Any field list written for it is a proposal and must be marked as unconfirmed.

### 6.4 WhatsApp Channel: content-type insight from the owner's screenshot

Source: one screenshot supplied by the owner in chat, described in the brief. This step did not open the image, and the channel was not inspected beyond that screenshot. The points below are a single sample and are not a statement about the channel's overall content.

| Observed in the screenshot | Detail |
|---|---|
| Channel name and size | "Bhakti Ashraya Vaishnava Swami", 31K followers |
| Post type 1: daily quote image | A Hindi and English pair, with the Maharaj's name as a footer |
| Post type 2: live stream link | A YouTube live URL with a title and date (example: "Shri Damodarashtakam and Gopi Geet", dated 23-11-2026) and a "Live now…" line |
| Post type 3: text daily schedule | "Schedule for 24th November": time range, session (example: Japa Session), location (example: Conference Hall, ISKCON Vrindavan) |
| Engagement | Reaction and forward counts are shown on posts |

What this suggests for the FRS, as hypotheses to confirm and not as decisions:

- A daily quote may need Hindi and English variants (OQ-04).
- A schedule is a list of time-range, session and location rows for one date.
- A live-stream notice is a link with title, date and a live flag.
- The current app already links to this channel (`lib/modules/more/socialmedia/followUsOnSocialMedia.dart:84-87`), so these items are today only reachable outside the app.
- The channel is not to be scraped or integrated. Content would be authored in the proposed CMS instead.

### 6.5 Repo design baseline (what a Stitch comparison would be made against)

This table records only what the repo contains. It is the left-hand column of the discrepancy table that Stitch data would complete.

| Item | Repo value | Evidence |
|---|---|---|
| Theme system | Material, default `ThemeData` with a few overrides | `lib/core/themes/app_theme.dart:5-23` |
| Primary (theme) | `#6B21A8` | `app_theme.dart:6`, `:10`, `:16`, `:20` |
| Primary (constants) | `#7C3AED` | `lib/core/themes/colorConstants.dart:4` |
| Secondary / tint | `#F3E8FF` | `colorConstants.dart:5` |
| Neutral greys | `#F5F5F5` (light), `#8B8B8B` (disabled) | `colorConstants.dart:6-7` |
| Other purples hard-coded in screens | `#7E22CE`, `#7C3BED` | `lib/modules/yatras/registrationDetails_view.dart:8`, `lib/modules/more/socialmedia/followUsOnSocialMedia.dart:169` |
| Dark text colour in one screen | `#131118` | `followUsOnSocialMedia.dart:26` |
| Invalid colour literal | `Color(0xFFCABFD)` has seven hex digits | `followUsOnSocialMedia.dart:170` (8.9) |
| Light / dark scaffold | White / black | `app_theme.dart:8`, `:18` |
| App bar | Primary background, white foreground | `app_theme.dart:9-12`, `:19-22` |
| Typography | No font family declared. Flutter default is used. A Poppins reference exists only in comments. | no `fonts:` block in `pubspec.yaml`, `lib/widgets/custom_alert_dialog.dart:150`, `:160` (commented) |
| Spacing, radii, elevation tokens | None defined. Values are literals in each widget. | grep result, no token class |
| Assets | `logo`, `signature`, social icons, placeholder, no-data image (10 files) | `assets/images/` (2.1) |
| Navigation pattern | Bottom navigation with 3 tabs. Modal bottom sheets for login and OTP. | `dashboard_view.dart:30-36`, `:66-68`, `lib/widgets/AppBottomSheet.dart:3-77` |
| Responsive variants | None. Phone portrait layout only. No `web/` target. | 1.1 |

### 6.6 Design-vs-repo discrepancy table

**Not produced. Stitch data was not available** (6.1). A discrepancy table built without reading the designs would be invented. When the Stitch data is supplied, the table is to cover at minimum: each Stitch screen against a repo screen (3.2) or "missing", colour tokens against 6.5, type scale, spacing and radii, component set against `lib/widgets/*`, navigation model against 3.4, and mobile versus desktop variants for the web Admin CMS/CRM.

Until then the FRS documents must follow the instruction to reuse the current app's visual language by pointing to 6.5, and must mark every screen layout in them as "not validated against Stitch".

---

## 7. Feature gap matrix

### 7.1 Classification

Status values: **Implemented** (works end to end per code), **Partial** (some code exists, or exists with defects or gaps), **Not Implemented** (no code or UI), **Unknown** (cannot be determined from the repo). "Observed" describes what the code does today. "Proposed" is left for the FRS and is not stated here.

| # | Requested feature | Status | Evidence (file:line) | Notes (observed only) |
|---|---|---|---|---|
| 1 | Login / Registration | **Partial** | Login UI `lib/modules/login/login_view.dart:10-208`. OTP UI `lib/modules/login/verifyOtp_view.dart:12-290`. API `ApiUrls.dart:19`, `:21`. Persistence `verifyOtp_controller.dart:20-22`. Logout `dashboard_view.dart:48`. | Phone-OTP login exists in code. There is no registration form or profile completion step. After OTP success, `Get.to('/registraionDeatils')` receives a `String` (`verifyOtp_view.dart:196`) and is expected to throw. A rejected OTP is expected to raise a type error before the "Invalid OTP" message (`commonControllers.dart:50`, `verifyOtp_controller.dart:17-19`). `AuthState` is not updated after login (`verifyOtp_controller.dart:20` vs `AppConstants.dart:14`). Resend is a stub (`verifyOtp_view.dart:66`). Logout keeps the token (`AppConstants.dart:14-17`). Terms and Privacy are not links (`login_view.dart:162-178`). No session expiry or refresh. |
| 2 | Profile | **Not Implemented** | Only unused plumbing: `ApiUrls.dart:25`, `ApiGenerator.dart:6-11`, `shared_pref_key.dart:41-51` (`getUserModel`, no caller). | No profile screen, route or controller. `getProfile()` has no caller and no parser (`ResponseParser.dart:9-15` commented out). A "Profile" item appears in a static bottom bar that is not wired to anything (`registrationDetails_view.dart:125`). Dark-mode `SettingsView` exists but is unreachable (`settings_view.dart:6-27`). |
| 3 | Weekly Sadhana Report | **Not Implemented** | Search for `sadhana` (case-insensitive) in `lib/`, `test/`, `assets/`, `android/`, `ios/`, `README.md`, `pubspec.yaml`: 0 matches. | No model, screen, endpoint or storage. |
| 4 | Lecture Understanding submission and reply | **Not Implemented** | Search for `lecture` and `understand`: 0 matches in `lib/` and `assets/`. A multipart helper exists with no caller: `ApiManager.dart:195-241`, `BaseController.dart:48-77`. A WhatsApp Channel link exists: `followUsOnSocialMedia.dart:84-87`. | The channel link is a one-way broadcast entry. The app has no submit form, no thread or reply model, no highlight state and no notification path (5.3). |
| 5 | Basic Media: latest YouTube class and SoundCloud audio | **Partial** | YouTube: `home_view.dart:26-57`, `youtube_list_page.dart:11-70`, `youtubeplayerpage.dart:5-20`, `youtube_controller.dart:14-43`, `youtube_api_service.dart:5-28`. SoundCloud: search for `soundcloud` finds 0 matches. | YouTube is shown as the latest 3 uploads of one hard-coded playlist (`youtube_controller.dart:14`, `:19`, `home_view.dart:52`). It is not filtered to "classes". The home key comes from `--dart-define` and defaults to empty (`env_config.dart:4-7`, `main.dart:30`), so the home strip is empty and the error is silent if the define is missing (`youtube_controller.dart:38-39`). The list page uses a different hard-coded key [REDACTED] (`youtube_list_page.dart:14`). No SoundCloud or audio code or package. |
| 6 | Daily Quotes (admin image + text on dashboard) | **Not Implemented** | Search for `quote`: 0 matches in `lib/`, `assets/`. | The dashboard has no quote area (`dashboard_view.dart:20-24`, `home_view.dart:23-88`). The reusable image widget `CustomImageLoader` exists (`customImageLoader.dart:4-50`). No admin content source. |
| 7 | Daily Activity / Announcements (travel, class updates, urgent notices) | **Not Implemented** | Search for `announce`, `notice`, `travel`, `location`: no feature code in `lib/`. `firebase_messaging` is declared (`pubspec.yaml:23`) and `POST_NOTIFICATIONS` is declared (`android/app/src/main/AndroidManifest.xml:3`), with no Dart use. | No feed, no model, no urgent-notice UI, no push handling. The only update channels are external links: WhatsApp Channel, Facebook, Instagram, YouTube (`followUsOnSocialMedia.dart:41-88`). |
| 8 | Upcoming Yatra (show existing yatra website in WebView or safe browser) | **Partial** | List: `home_view.dart:60-85`, `home_controller.dart:18-34`. WebView: `yatraDetails_view.dart:37-41`. Website URL: `yatraDetails_view.dart:39`. | Home lists yatras from the API. Tapping any tile opens the same fixed `https://yatra.vaisnavaswami.com/` in an `InAppWebView` (the tile's id does not change the URL). No WebView hardening or error UI (4.5). A second yatra URL `https://hhbavsm.org/yatra` exists only in an unused asset (`assets/tempContent.json:106`). There is no direct "open the yatra website" entry independent of the API list. Registration, bill and contact screens for yatras are static prototypes (3.2 rows 4, 8, 9, 10). |
| 9 | Donation portal entry point (`https://my.vaisnavaswami.com/login`) | **Not Implemented** | Search for `my.vaisnavaswami`, `donat`, `donation`: 0 matches in the repo. | No button or link. `url_launcher` with `LaunchMode.externalApplication` is already used for other links (`followUsOnSocialMedia.dart:140-145`). |
| 10 | Admin web panel (App CMS + limited CRM/workflow) | **Not Implemented** (in this repo). External admin tooling: **Unknown** | No `web/` folder. Firebase options reject web (`flutter_options.dart:6-10`). No admin code in `lib/`. The client calls `/admin/yatras` paths (`ApiUrls.dart:23`, `:27`). | The repo is a mobile app only. The backend (`vercel.app` host, `ApiUrls.dart:11`) has `/admin/` routes, which suggests an admin API exists for yatras. Whether an admin UI exists is not inspected, access required. |

### 7.2 Repository search log

Searches run over `lib/`, `test/`, `assets/`, `android/app/src`, `ios/Runner`, `README.md`, `pubspec.yaml`. Results as observed.

| Topic | Query (case-insensitive) | Result |
|---|---|---|
| Yatra website URL | `yatra.vaisnavaswami.com`, `hhbavsm`, `vaisnavaswami.com` | Found `https://yatra.vaisnavaswami.com/` at `lib/modules/yatras/yatraDetails_view.dart:39`. Found `https://vaisnavaswami.com/` at `followUsOnSocialMedia.dart:72`. Found `https://hhbavsm.org/yatra` at `assets/tempContent.json:106`. |
| Sadhana | `sadhana` | 0 matches |
| YouTube | `youtube` | Present: `lib/modules/youtubeSample/*`, `home_view.dart`, `main.dart:14-15`, `:30`, `followUsOnSocialMedia.dart:65`, `pubspec.yaml:26`, `assets/tempContent.json` (a sample video id) |
| SoundCloud | `soundcloud` | 0 matches |
| Notifications (FCM / local) | `FirebaseMessaging`, `firebase_messaging`, `onMessage`, `getToken`, `requestPermission`, `flutter_local_notifications`, `notification` | Only `firebase_messaging` in `pubspec.yaml:23`, generated plugin registrants, `POST_NOTIFICATIONS` at `android/app/src/main/AndroidManifest.xml:3`, and an unrelated `NotificationListener<ScrollNotification>` at `lib/core/paginatedListview/paginatedListView.dart:170-171`. No FCM or local-notification code in `lib/`. |
| Donation | `my.vaisnavaswami`, `donat` | 0 matches |
| Deep links | `uni_links`, `app_links`, `deeplink`, `intent-filter` | Only the launcher intent filter (`android/app/src/main/AndroidManifest.xml:25-28`) |
| Quotes / announcements / lecture | `quote`, `announce`, `lecture` | 0 matches |
| WebView | `webview`, `InAppWebView` | `yatraDetails_view.dart:4`, `:37` |

---

## 8. Observations that affect the FRS

### 8.1 The audited tree is not the committed code

`git status --short` at the start of the audit listed 24 entries: 20 modified files, 2 deleted files (`lib/core/controllers/base_api_controller.dart`, `lib/core/network/api_provider.dart`) and 2 untracked (`ios/Podfile`, `lib/shared/env_config.dart`). The saved copy is `/tmp/bhav-frs-git-status-before.txt`. The brief named only 3 changed files, so the working tree has moved since the brief was written. `git diff --stat HEAD` reports 22 tracked files changed (+651, −1646), including `lib/main.dart`, `home_view.dart`, `dashboard_view.dart`, `ApiManager.dart`, `page_identifier.dart` and `pubspec.yaml`. This audit describes the working tree. The FRS "current state" must be re-checked if these changes are committed, reverted or amended, because line numbers will shift.

### 8.2 Login flow defects the FRS must not assume away

The login flow in 5.1 has four independent defects: the `Get.to(String)` call, the `false` result passing a null check, no `AuthState` update, and a stub resend. The FRS should describe login as "partially implemented" and list these as known issues. The fix scope is a product decision for later steps.

### 8.3 Secrets and credentials

- A YouTube Data API key is hard-coded in `lib/modules/youtubeSample/pages/youtube_list_page.dart:14`. Value: [REDACTED]. It is committed in the working tree and appears in file history if that file was committed with the key.
- A Firebase Android API key is hard-coded in `lib/flutter_options.dart:38`. Value: [REDACTED]. Firebase client keys are normally restricted by package and SHA, but whether this one is restricted is not inspected, access required.
- `android/app/google-services.json` is tracked by git. Contents not read.
- The product owner pasted a Stitch API key into the chat that started this work. It is not written to any file. It was exposed in plain text, so rotation is advisable.
- The client must never hold the YouTube key if a backend can proxy the call. This is a candidate FRS requirement, not a current behaviour.

### 8.4 iOS push and startup

`DefaultFirebaseOptions.currentPlatform` throws for iOS (`flutter_options.dart:14-17`) and `main()` awaits it (`main.dart:20`). There is no `GoogleService-Info.plist` and no push entitlement. An iOS build is expected to fail at launch, and iOS push (a requirement for features 4 and 7) needs Firebase and APNs setup. The FRS should record iOS as "not production ready".

### 8.5 Notifications are a greenfield capability

Features 4 (reply published) and 7 (urgent notices) both need push. Nothing exists beyond the dependency and the Android permission line. The FRS needs: device-token registration endpoint, permission prompt rules, topics or per-user targeting, tap routing and a notification inbox. The backend shape is unknown.

### 8.6 Yatra website: two URLs, one used

`https://yatra.vaisnavaswami.com/` is used by the WebView. `https://hhbavsm.org/yatra` appears only in the unused `assets/tempContent.json:104-108`, whose structure (sections, alerts, `cta`, `language_supported: [en, hi]`) looks like a design for native yatra content (`assets/tempContent.json:1-117`, not read by any code). Which site is canonical is an open question.

### 8.7 Missing states

Home has no loading, empty, error or offline state (`home_view.dart:47-85`). The YouTube list shows a permanent spinner at the end (`youtube_list_page.dart:54-62`). Offline hooks are empty (`BaseController.dart:79-82`). Every new FRS screen needs explicit states, since the current code gives no pattern to copy.

### 8.8 Static prototype screens

My Registrations, Registration Details and Bill & Payment History contain hard-coded sample values, including personal-looking names and phone numbers [REDACTED] (`registrationDetails_view.dart:70-81`). They are not connected to any API. The "Yatra registration" domain (registration, billing, payments, allocations) has designed UI but no backend wiring in this client. They must not be shipped as if they were live. The FRS should treat them as design references.

### 8.9 Design tokens are inconsistent

Primary purple appears as `0xFF6B21A8` (`app_theme.dart:6`), `0xFF7C3AED` (`colorConstants.dart:4`), `0xFF7E22CE` (`registrationDetails_view.dart:8`) and `0xFF7c3bed` (`followUsOnSocialMedia.dart:169`). One colour constant has seven hex digits, `Color(0xFFCABFD)`, which resolves to alpha 0 (transparent) (`followUsOnSocialMedia.dart:170`, inferred from Dart colour parsing). Several screens hard-code `Colors.white` backgrounds (`home_view.dart:22`, `AppBottomSheet.dart:70`), so dark mode is partial, and the dark-mode switch is unreachable (3.2 row 11). The theme choice is not persisted (`theme_controller.dart:6`). New screens should follow `ColorConstant` and `AppTheme` and the FRS should list token consolidation as a separate item.

### 8.10 Naming and labels

The tab titled "Contact Us" opens the social-links page (`dashboard_view.dart:26`, `:23`). A real `ContactView` exists but is unlinked, and its "Call" buttons do nothing (`contactUs_view.dart:76`). Typos exist in route names: `myRegistraions`, `registraionDeatils` (`page_identifier.dart:24`, `:28`, `:40`, `:44`), and in `yatraDeatils_controller.dart`. The FRS should not copy those names into requirements. The official app name is unclear (see 1.1).

### 8.11 Admin API surface

The mobile client already calls `/admin/yatras` and `/admin/yatras/{id}` (`ApiUrls.dart:23`, `:27`). That suggests a yatra admin backend exists. The Admin CMS/CRM FRS should check whether it reuses or replaces that API. Backend ownership, database and auth provider are not visible from this repo.

### 8.12 Security and platform notes for the FRS non-functional section

- Tokens are in plain `SharedPreferences` (5.2).
- All requests carry the bearer token when present, including login calls (`ApiManager.dart:51-53`).
- HTTP cache keeps GET responses for 5 minutes in memory, which affects how fresh announcements and quotes appear unless cache is bypassed (`ApiManager.dart:25-29`).
- Debug logging prints request URLs and, on parse failure, raw response data (`ApiManager.dart:55`, `ResponseParser.dart:37-39`). `printValue` is gated by `kDebugMode` (`common.dart:6`), but `print(...)` calls elsewhere are not, for example the entered phone number (`login_view.dart:192`) and OTP (`verifyOtp_view.dart:185`).
- Android release builds are signed with the debug key (`android/app/build.gradle.kts:37-39`).
- The only test is a failing template (1.4).

### 8.13 Items not inspected, access required

| Item | Reason |
|---|---|
| Backend API source and database (Vercel project) | Not in repo |
| Live API responses and error shapes | No network call was made |
| Stitch designs | Section 6, next step |
| WhatsApp Channel screenshots and the attached prompt document | Attached in the chat only, not in the repo |
| `my.vaisnavaswami.com/login` (donation portal behaviour) | Needs a logged-in browser. Only the URL was supplied in the brief. |
| `yatra.vaisnavaswami.com`, `hhbavsm.org/yatra` page content | Not fetched |
| Firebase console, Play Console, App Store Connect | Access required |
| Contents of `android/app/google-services.json` | Deliberately not read, to avoid handling credentials |

### 8.14 Open uncertainties found (for the Open Questions register)

1. Which yatra website is canonical (`yatra.vaisnavaswami.com` or `hhbavsm.org/yatra`), and should the WebView be per-yatra?
2. Is the donation URL `https://my.vaisnavaswami.com/login` to be opened in an external browser or a WebView?
3. Does the backend auto-create users on first OTP, and what profile fields exist at `/api/v2/users/profile-detail`?
4. Who owns and hosts the backend, and can it host the new modules (sadhana, lecture replies, quotes, announcements, device tokens)?
5. Is the YouTube feed to be filtered to "classes", and what is the SoundCloud account or playlist?
6. Is iOS in scope for the first release, and is an Apple developer account with APNs available?
7. Is the toll-free number and email in the support section correct, and is the contact list in `ContactView` wanted?
8. What is the official app name?
9. Are the static registration, billing and payment screens in scope as live features?
10. Which Guru Maharaj-facing roles can reply to lecture submissions (authorised team), and who approves publication?
