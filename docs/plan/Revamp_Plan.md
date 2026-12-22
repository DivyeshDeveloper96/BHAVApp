# BHAVApp Revamp Plan

Date: 2026-12-22
Status: PLAN ONLY. No code has been changed.

## Overview

| # | Task | Status |
|---|------|--------|
| 1 | Back up current code, then bring in core foundation from Diksha repo | Planned, awaiting approval |
| 2 | Connect Stitch via MCP | Done (already connected, verified) |
| 3 | Design first, then API integration (Login/Registration, Profile, Sadhana Report, Home) | Planned |

---

## Execution status (2026-12-22)

All three tasks were executed after approval. Defaults used for the open questions are listed at the end of this section.

| Task | Result | Evidence |
|------|--------|----------|
| 1. Commit current code and push to `main` | Done | Commits `efffa1d` (snapshot) and `0e9a062` (merge), pushed to `dev_divyaShyamDas` and `main` |
| 1. Backup of old code in one folder | Done | `legacy/lib_old/` (current code) and `legacy/lib_main_old/` (previous `main`). Tags `pre-revamp-backup` and `main-before-revamp` |
| 1. Core foundation ported from Diksha | Done on branch `revamp/core-foundation` | `flutter analyze`: no issues. `flutter test`: 12 tests pass. `flutter build apk --debug`: succeeds |
| 2. Stitch via MCP | Done | Project `6396100755044634195` read and written through MCP |
| 3. Design screens for Login/Registration, Profile, Sadhana Report, Home | Index written, 3 missing screens generated | `docs/design/Stitch_Screens.md` |
| 3. API integration | Not started (waiting on API details) | Q6 to Q10 below |

### Screens built (2026-12-22, branch `feature/screens-auth-home`)

Splash, Login, OTP, Registration Step 3 and Home are built from the Stitch designs. Details and file paths: `docs/design/Stitch_Screens.md`.

- The five screens use the blue Calm Institutional look, so `app_colors.dart`, `app_text_styles.dart` and `light_theme.dart` were rewritten (Plus Jakarta Sans only, no dark theme). This conflicts with the saffron style guide. See "Palette conflict" in `docs/design/Stitch_Screens.md`.
- Shared widgets: `lib/widgets/app_widgets.dart` (button, card, fields, segmented control), `app_toast.dart`.
- Controllers: `lib/modules/auth/controller/`, `lib/modules/home/controller/` (GetX, bindings in `lib/core/di/`).
- 21 tests pass, including renders on a 360 x 640 phone at 1.35x text size. Two real bugs found and fixed by those tests: an `Obx` that read its state outside its builder, and a lazy list that would have skipped validating off-screen fields.
- Not verified: how the screens look on a device or emulator (none was reachable), iOS build.
- Home content and images are sample data. Home images are placeholders because the Stitch image URLs could not be copied reliably.

### Sadhana Report home (2026-12-22, branch `feature/sadhana-home`)

Built from Stitch screen `c7683b65d59641d89cf540a53e4ca8dc`. Weeks run Monday to Sunday and follow today's date. Until the Sadhana API is configured, a debug build shows sample content (from the design); a release build calls `ApiService.getSadhanaReports`. The response field names (`period_start`, `period_end`, `status`, `japa_rounds`, `seva_hours`) are assumptions marked `TODO(api)` in `sadhana_models.dart`. Next screens: Add Report Steps 1 to 4, Review, Success, View Submitted, Resume Draft.

### Add Report Step 1 (2026-12-22, branch `feature/sadhana-entry-step1`)

Built from Stitch screen `d402a96039a248f79918b5fedb372cbc`. One wizard controller (`SadhanaEntryController`) is shared by all steps, so Steps 2 to 4 only add fields to `SadhanaEntry` and a screen each.

- **Drafts** are saved on the device in encrypted storage (`SadhanaDraftStore`), one draft at a time. They are not sent to the server yet. The Sadhana home shows the saved step in the draft banner.
- **Assumptions to confirm:** default weekly target 112 rounds; default wake 04:30 and sleep 21:30 (from the design); at most 16 early rounds; hours 0 to 168 and minutes 0 to 59 per field.
- Bugs found by tests and fixed: the early-rounds rule was skipped by form validation, and a failing toast could break a flow.

### What changed in the repo (branch `revamp/core-foundation`)

- `lib/` rebuilt from the Diksha core. Old code is under `legacy/`, excluded from the analyzer.
- Ported: network layer (secure client, token refresh, certificate pinning, cache, ETag, offline queue, logger with masking), secure storage, theme, navigation (`PageIdentifier`/`PageFactory`), DI binding, session service, connectivity service.
- Theme is built from the Stitch style guide (saffron, Noto Serif, Plus Jakarta Sans, light only) instead of Diksha's blue/Poppins.
- Endpoints, request fields and the response envelope are placeholders (`lib/core/network/api_paths.dart`, `ApiEnvelope` in `base_response.dart`). The parser accepts both `success/message/data` and `ResponseStatus/ResponseMessage/Data` until the real API is confirmed. An unconfigured endpoint returns a clear "not available yet" failure and makes no network call.
- Base URLs come from `--dart-define=AUTH_BASE_URL=... --dart-define=API_BASE_URL=...`. Nothing is hard-coded.
- Screens are placeholders (`PlaceholderScreen`) except a splash that routes to Login or Home.
- Two intentional differences from Diksha: concurrent 401s share one token refresh (Diksha's queued requests could hang if the refresh failed), and OTP/login calls are never queued for offline replay.

### Notes

- The previous `main` had one extra commit (Firebase/Google login, signup, profile). It was kept in history and in `legacy/lib_main_old/`, not merged into the tree. Restore it from tag `main-before-revamp` if needed.
- Firebase is still initialised from `lib/flutter_options.dart` (Android only). iOS is not configured, as before.
- Not verified: iOS build, real devices, and any live API call.

### Defaults I applied for the open questions

| Q | Default used |
|---|---|
| Q1 | Committed the work and merged `origin/main` into it with the "ours" strategy, then pushed to `main` (not a PR) |
| Q2 | Backup inside the repo at `legacy/` |
| Q3 | Later Stitch version of each duplicate screen is final (see `docs/design/Stitch_Screens.md`) |
| Q4 | Diksha code reuse treated as allowed |
| Q5 | Profile: an existing hidden screen was found; an Edit Profile screen was added |
| Q6 to Q10 | Still open. API details are needed to finish the integration |

---

## Task 1: Backup and core foundation migration

### 1.1 Current state of this repo (verified)

- Remote: `https://github.com/DivyeshDeveloper96/BHAVApp.git`
- Current branch: `dev_divyaShyamDas`. Branches: `main`, `dev_divyaShyamDas`, `dev_pranay`.
- There are uncommitted changes (about 25 modified files, 2 deleted, new `docs/`, `ios/Podfile`, `lib/shared/env_config.dart`).
- Current code is GetX based: `lib/core/network`, `lib/core/themes`, `lib/routes`, `lib/shared`, `lib/modules/{login,home,splash,dashboard,settings,yatras,more,youtubeSample}`.

### 1.2 Source repo

- Repo: `dikshatrigyn/diksha_revamp_mobile_app`, branch `development`.
- Access: read works with the current GitHub token. If cloning is needed, use the same credentials.
- Stack: GetX, Dio, shared_preferences, flutter_secure_storage, Firebase. Same state-management family as BHAVApp, so the port is direct.

### 1.3 What to bring over

Source path is under `lib/` in the Diksha repo.

| Area | Source path | Notes |
|------|-------------|-------|
| API layer | `core/network/` | `api_manager`, `api_request`, `api_input`, `api_service`, `api_manage_extension`, `base_response`, `response_parser`, `network_client_manager`, `network_logger`, `network_metrics`, `token_manager`, `session_expired_notifier`, `pagination`, `response_cache`, `etag_cache`, `offline_mutation_queue`, `download_client`, `certificate_pinning` |
| Theme | `core/theme/` | `app_colors`, `app_dimensions`, `app_text_styles`, `app_theme`, `light_theme`, `dark_theme`, `theme_controller` |
| Navigation / router | `core/navigation/` | `page_factory`, `page_identifier` |
| Dependency injection | `core/di/` | `app_binding`, `di`, `auth_module`, `profile_module` |
| Local storage | `core/sharedPreference/`, `core/security/` | `shared_pref_manager`, `shared_pref_key`, `secure_storage` |
| App config | `core/app_flavor.dart`, `core/configs/` | Flavors, request model, remote config |
| Responsive | `core/responsive/device_type.dart` | |
| Services | `services/` | `app_init_service`, `session_service`. `offline_replay_service` and `in_app_messaging_service` optional |
| Helpers / utils | `helper/`, `utils/` | `base_controller`, `network_utilis`, `state_extensions`, `utils_common`, `logs`, `json_parse_helpers`, `app_constants`. `database_helper` only if offline storage is needed |
| Entry point | `main.dart` | Use as a reference for bootstrap order only |

### 1.4 What NOT to bring over

- `lib/bhashini/` (excluded by you).
- Diksha/LMS specific code: `core/network/moodle_*`, `core/di/course_module.dart`, `core/di/textbook_module.dart`, `core/services/bmcs/`, `core/services/tv_platform_guard.dart`, `core/theme/subject_card_colors.dart`, `core/theme/demo_screen/`, `utils/bookmark_colors.dart`, `utils/dob_validator.dart` (review).
- `lib/modules/` (all feature screens), `lib/components/`, `lib/widgets/` (rebuild from the new design).
- `firebase_options.dart`, `.gitlab-ci.yml`, `.fvm`, `coverage/`, `android/`, `ios/`, `macos/`, `assets/` and `fonts/` (Diksha branding). BHAVApp needs its own Firebase project and assets.

### 1.5 Steps (to run after approval)

1. **Commit current work.** Commit all current changes on `dev_divyaShyamDas` (a clear message such as "WIP: pre-revamp snapshot"). Nothing is lost.
2. **Push to `main`.** See open question Q1 for how.
3. **Tag the snapshot.** Create tag `pre-revamp-backup` on that commit so the old state is always recoverable from git.
4. **Save a copy of the old code in one folder.**
   - Copy the old `lib/` to `legacy/lib_old/` at the repo root (outside `lib/`, so it never compiles into the app).
   - Add `legacy/**` to `analyzer: exclude` in `analysis_options.yaml` so it doesn't produce lint noise.
   - Add a `legacy/README.md` stating: "Delete this folder once the revamp is complete."
   - Deleting later is a single `git rm -r legacy/`.
5. **Create a working branch** `revamp/core-foundation` from `main`.
6. **Clear `lib/`** except what the revamp reuses (assets, platform folders).
7. **Port core files** from section 1.3 into `lib/core/`, keeping the Diksha folder structure.
8. **Adapt:**
   - Package name in imports (`app` becomes `bhavapp`).
   - Base URL and endpoints via `env_config` (current `lib/shared/env_config.dart` can be kept).
   - Remove Moodle token logic from the token manager.
   - Change request and response structures to the BHAVApp API while keeping the Diksha call flow. Full detail in Task 1A.
   - Swap the Diksha palette and Poppins font for the Stitch design tokens (Task 3).
9. **Update `pubspec.yaml`** with only the dependencies the core needs: `get`, `dio`, `shared_preferences`, `flutter_secure_storage`, `connectivity_plus`, `package_info_plus`, `cached_network_image`, `firebase_core` and `firebase_messaging` (existing). Check SDK compatibility first (Diksha uses Dart `^3.10.4`).
10. **Verify:** `flutter pub get`, `flutter analyze`, and run on one device. App must boot to a placeholder splash.
11. Open a PR into `main`.

### 1.6 Risks

- Some core files import `modules/` or Moodle classes. Expect a cleanup pass to remove those references.
- Dependency version conflicts between Diksha pubspec and the current one (Firebase 3.x vs 4.x lines).
- Diksha repo is private. Core code is internal to that team, so confirm you are allowed to reuse it.

---

## Task 1A: API integration alignment

Goal: keep the Diksha API calling flow and its security features, but change the request and response structures to match the BHAVApp backend. Only the plan is written here. No code has been changed.

The API calls in the old BHAVApp code are **out of scope**. They are not ported and not documented here. The old networking and model files (`ApiUrls`, `ApiGenerator`, `ApiManager`, `CommonController`, `VerifyOtpModel`, `YatraListModel`, `YatraDetailsModel`) go into the legacy backup with the rest of the old code.

### A.1 Target API (to be confirmed)

The real base URL(s), endpoints, request bodies and response envelope are not known yet. They are needed from you (Q6, Q7, Q9, Q10) before the request and response structures can be written. Until then, the port is built so these are the only things that change:

| Item | Where it lives after the port | Status |
|------|------------------------------|--------|
| Base URL per server (login, registration, profile, Sadhana) | `ServerType` enum, values from build-time config (`--dart-define`), separate dev and prod | Waiting on Q10 |
| Endpoint paths and methods | `ApiInput` enum | Waiting on API docs (Q6) |
| Request bodies | One `BaseRequestModel` class per call | Waiting on API docs |
| Response envelope (status, message, data keys) | `BaseResponse.fromJson` and `_handleResponse` | Waiting on sample responses (Q9) |
| Token fields and refresh call | `TokenManager` | Waiting on Q7 |
| Response models | One per call, registered in `TaskParserRegistry` | Waiting on sample responses |

### A.2 Diksha flow that stays unchanged (the secure calling flow)

Call chain: `Controller -> ApiService (typed method) -> NetworkClientManager -> Dio -> TaskParserRegistry -> BaseResponse<T>`

| Feature | Where | Keep as is |
|---------|-------|------------|
| Typed service layer | `api_service.dart` | One method per endpoint, returns `BaseResponse<T>?`. Easy to mock. |
| Endpoint registry | `api_input.dart` | One enum value per endpoint: path, method, query/body mapping, timeout, cache group. |
| Typed request models | `api_request.dart` (`BaseRequestModel`) | Each request is a class with `toMap()`. |
| Token handling | `token_manager.dart` | Cached token, single refresh at a time, queue of waiting requests, retry after refresh, force logout, 5-second guard after login. |
| Secure storage | `security/secure_storage.dart` | Android EncryptedSharedPreferences, iOS Keychain. Tokens and PII live here. |
| Certificate pinning | `certificate_pinning.dart` | Active in release builds when pins are configured. |
| Resilience | `network_client_manager.dart` | GET dedup, one retry on timeout/5xx, per-endpoint timeout, cancel token, offline queue for mutations, safe handling of non-JSON bodies. |
| Caching | `response_cache.dart`, `etag_cache.dart` | TTL cache per group, ETag, cache invalidation after mutations, cleared on logout. |
| Logging | `network_logger.dart` | Keep, but mask tokens and OTPs (see A.4). |
| Session expiry | `session_expired_notifier.dart` | Routes to login on forced logout. |

### A.3 What changes (request and response shape only)

| Item | Diksha | BHAVApp change |
|------|--------|----------------|
| Response envelope | `success`, `data`/`Data`, `error`, `errorDescription` | Adapt `BaseResponse.fromJson` and `_handleResponse` to the BHAVApp envelope once known (Q9). Keep `fromParsedData` and the non-JSON body guard. |
| Parsed payload | `body['Data'] ?? body['data'] ?? body` | Use the BHAVApp data key. Keep a fallback so a differently shaped endpoint does not crash. |
| Error body handling | `error` / `errorDescription` | Map the BHAVApp message field to `errorDescription`. Keep the friendly status-code messages. |
| Server types | `general`, `strapi`, `ai`, `aiIngest`, `tv`, `bmcs` | Keep the `ServerType` mechanism. Replace the values with BHAVApp servers (Q10). Remove the Diksha-specific ones and the `_isAiEndpoint`/`_isTvEndpoint`/Moodle URL branches. |
| Base URL | `AppConstants.current.baseUrl` | Same idea: from build-time config, separate dev and prod values. |
| Endpoint paths | `/iam/auth/...`, `/iam/user/profile` | BHAVApp paths from the API docs. |
| Auth endpoint skip-refresh rule | path contains `/iam/auth/` | The BHAVApp login/OTP path prefix. A 401 there means wrong credentials, not an expired token. |
| Request bodies | many Keycloak/Moodle models | BHAVApp request models per call. |
| Token fields | `accessToken`, `refreshToken` | BHAVApp field names (Q7). |
| Refresh call | `POST /iam/auth/refresh {refreshToken, clientId}` | BHAVApp refresh endpoint and body (Q7). The refresh logic stays. |
| Extra headers | `Cookie: session_id=...`, `clientId` | Removed unless the BHAVApp API needs them. |
| Moodle token branches | in `network_client_manager` and `token_manager` | Removed. |
| Models | Diksha models | New BHAVApp models per feature (Login/Registration, Profile, Home, Sadhana Report). |

### A.4 Security gaps in the old BHAVApp flow that the port avoids

| Gap in the old code | Behaviour after port |
|---------------------|----------------------|
| Access token stored in plain `SharedPreferences` | Stored in `SecureStorage` (Keychain / EncryptedSharedPreferences). |
| Full user object saved as JSON in `SharedPreferences` | Store only what the UI needs. Sensitive fields go to `SecureStorage`. |
| Refresh token received but never stored or used | Stored securely and used by `TokenManager`. |
| 401 handling was a `TODO` | Refresh once, retry the request, force logout if refresh fails. |
| Token read from `SharedPreferences` on every request | In-memory cached token. |
| No certificate pinning | Pins for the API hosts in release builds (Q8). |
| GET cache not cleared on logout | Response cache cleared on logout, invalidated after mutations. |
| Logs could print bodies and tokens | `NetworkLogger` masks `Authorization`, tokens, OTP and phone. |
| Dev and prod base URLs identical and hard-coded | Separate values via `--dart-define`. |
| Errors thrown as generic `Exception` | Return a failed `BaseResponse` with a readable message. |

### A.5 Migration steps for the API layer (after approval)

1. Port `network/` files from section 1.3, then delete Moodle and multi-server code paths.
2. Get the API docs, base URLs and sample responses (Q6, Q7, Q9, Q10).
3. Update `BaseResponse` and `_handleResponse` for the BHAVApp envelope.
4. Write `ApiInput` with the BHAVApp endpoints, including path, method, query/body, timeout and cache group.
5. Add request and response models and register parsers.
6. Write `ApiService` methods per feature (login, registration, profile, home, Sadhana Report).
7. Use `SecureStorage` for tokens from the start. No migration is needed because the old code is not carried over.
8. Set the `TokenManager` refresh URL, body and field names.
9. Controllers call `ApiService` only.
10. Add unit tests using the Diksha test seams (`testAdapter`, `refreshDioFactory`): envelope parsing, 401 refresh then retry, refresh failure then logout, no refresh on login endpoints.
11. Manual check: log in, call a protected endpoint, expire the token and confirm refresh or logout.

Result: the same call flow and protections as Diksha, sending and receiving the BHAVApp request and response shapes.

---

## Task 2: Stitch via MCP

**Status: connected.** `list_projects` and `list_screens` both returned data in this session.

- Project: **BAVS APP**
- Project ID: `6396100755044634195`
- Link: https://stitch.withgoogle.com/projects/6396100755044634195
- Type: mobile, light mode, Plus Jakarta Sans, 8px roundness, seed colour `#7f0df2`
- Design guide inside the project: `BHAVApp-UI-Style-Guide.md` (screen ID `6264321091045550207`). Read this before building the theme.

Other Stitch projects in the account (not used here): Diksha 2.0 Mobile, Pehel App, BAVS Website (Yatra), Contact Us, 2. Upload Offering.

---

## Task 3: Design first, then API integration

Order: Design (Stitch) -> Flutter UI with mock data -> API integration per feature.

### 3.1 Screens found in Stitch, by feature

Screen IDs are within project `6396100755044634195`. The project contains older and newer copies of several screens. The newer copy is listed second where two exist. Confirm which is final (Q3).

**Splash**
- BHAVApp - Gradient Splash Screen: `30bfc8d309cb41efbe8e446495736b8c`, `ed00c04fa1a641d98f2740ab7c93b824`

**Login / Registration**
- Login - Mobile No.: `498ff50485ae47048c0188911fb19ff9`, `cf6a8dd0d08b4c259abcc8ed68300691`
- OTP Verification: `68218eb83c41464ab0243c837587a06e`, `adbdf3d7853444148954c6334e7657c3`
- Devotee Account Registration (Step 3 of 3): `c5a42d94279746a68a4ad3f305c1ee00`, `177ae6bced2f470592d76d83477dca1e`
- Steps 1 and 2 of registration are not in Stitch.

**Home**
- BHAVApp - Devotee Companion Home: `fd73616ad8454919a08572732e71fef6`, `e47f2da2053b4ddf9bc2bfd48544f551`
- Side Navigation Drawer (Open State): `8951911000933853302`, `27587ec64dea49538cc73fb8ce9ea985` (generated as desktop size, needs a mobile redo)

**Sadhana Report**
- Sadhana Report - Devotee Journal Home: `039dbd13a2684210a06214aa6bc3bbc8`, `c7683b65d59641d89cf540a53e4ca8dc`
- Add Report Step 1 (Weekly Summary): `2c9fc7ee439b489592a915a3c338cb97`, `d402a96039a248f79918b5fedb372cbc`
- Add Report Step 2 (Vows & Prasadam): `ad995f6b81a34077b774db1669173674`, `26c07360f69b4b85905030672a87ddb9`
- Add Report Step 3 (Seva & Preaching): `2bae6554d1034d3a800559f385a4202c`, `addac259c1eb4927a4ee630a9466aeea`
- Add Report Step 4 (Reflections & Prayer): `7a7ffabc14cd4e329b6dbe1835ba3876`, `c475c057bcba4e3abeeac15a6ab5f386`
- Review Sadhana Report: `9ee0d82e516c477986300dda60e0fd27`, `d7dd40d654f84f56ae65b81f1116dfd9`
- Submission Success: `baa073837ca340e78ec14de32f6b7697`, `cc77762b5a3644e29858dbb036fe0be5`
- View Submitted Report: `4d08790bdfa64d14b9fefa2307fb7811`, `bb62579bb0b043efb079d4e33b92b951`, `23b34d6506314433965bd8b0214953bb`
- Resume Draft Report: `c3e1e5b618334d58bc08d42539f5fc43`, `ed47105a638d4edfbd9e753c80325340`, `94750eb2441f46aabcc2e51b67c0f4b5`

**Profile**
- **No Profile screen exists in Stitch yet.** It must be designed (see 3.2).

**Out of current scope (exists in Stitch, for later)**
- Guru Maharaj Channel feed, Channel Post & Comments, Lecture Reflection screens, Reflection Detail, Realization Reply Thread, Admin / Maharaj Reply Composer, Visual User Flow Diagram, Devotee Portal Flow prototype.

### 3.2 Design work still needed in Stitch

1. ~~Profile screens~~ Done: view/settings screen already existed (hidden), Edit Profile generated.
2. ~~Registration Steps 1 and 2~~ Done: generated.
3. Mobile version of the navigation drawer (still open).
4. ~~Pick the final version of each duplicated screen~~ Done by default rule, see `docs/design/Stitch_Screens.md`.

### 3.3 Build order (per feature)

For each of the four features, in this order:

1. Finalise design in Stitch and export HTML/screenshot via MCP.
2. Build theme tokens from `BHAVApp-UI-Style-Guide.md` into `core/theme/` (once, at the start).
3. Build UI with static data and GetX controllers.
4. Wire routes in `core/navigation/`.
5. Integrate API: models, request classes, repository/service, controller, error and loading states.
6. Test on device.

Recommended feature order: Login + Registration, Home, Profile, Sadhana Report. Login comes first because the API token layer is needed by everything else. Sadhana Report is last because it is the largest (about 9 screens).

### 3.4 API integration prerequisites

- Backend base URLs for dev and prod, and the auth flow (mobile OTP: send OTP, verify OTP, token refresh).
- API documentation or Postman collection for: auth, registration, profile, sadhana report (create, list, draft, view).
- The existing requirements in `docs/requirements/` (FRS and audit) should be cross-checked against these APIs.

---

## Open questions (need your answer before execution)

- **Q1. Push to main.** `main` is currently behind `dev_divyaShyamDas`. Do you want (a) a PR merge of `dev_divyaShyamDas` into `main`, or (b) a direct push of the current branch's commit to `main`? Option (a) is safer. Do you also want `dev_pranay` considered?
- **Q2. Backup location.** Is `legacy/lib_old/` in the repo OK, or do you want the copy outside the repo (for example `~/Desktop/BHAVApp_backup`)?
- **Q3. Which Stitch screens are final?** The project has duplicate versions of most screens.
- **Q4. Reuse permission.** Confirm you are allowed to reuse the Diksha core code in BHAVApp.
- **Q5. Profile design.** Should I generate Profile screens in Stitch using the existing style guide?
- **Q6. API docs.** Where are the BHAVApp backend docs (or Postman collection)? Needed for registration, profile and Sadhana Report endpoints.
- **Q7. Token refresh.** What is the refresh endpoint and body, the token field names, and the access-token lifetime?
- **Q8. Certificate pinning.** Do you want pinning on for the API hosts? A host certificate rotation can lock users out, so I would keep a backup pin.
- **Q9. Sample responses.** Can you share one real success response and one failure response (for example a wrong OTP) from the new API, so the envelope parsing in A.3 is checked against real data?
- **Q10. Base URLs.** What are the real base URLs for login, registration, profile and Sadhana Report (one host or several)? Is auth handled by a separate service?
