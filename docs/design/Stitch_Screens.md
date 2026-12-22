# Stitch screens: BHAVApp

Stitch project: **BAVS APP**
Project ID: `6396100755044634195`
Project link: https://stitch.withgoogle.com/projects/6396100755044634195
## Palette conflict (needs your decision)

The project contains two different looks, and the screens do not agree with the written style guide.

| Look | Design system | Used by |
|---|---|---|
| **Blue** (primary `#0D4081`, bg `#FAFAFA`, Plus Jakarta Sans only) | Calm Institutional (`assets/68196917a6ff405c894178402bebe635`) | The later set of screens (the `Use` column below): Splash, Login, OTP, Registration Step 3, Home, and the Sadhana screens |
| **Saffron** (primary `#B45309`, parchment `#FFF8F5`, Noto Serif headings) | Devotional Serenity (`assets/9d1a082220e24bdabc0f95a96bad9a22`) and `BHAVApp-UI-Style-Guide.md` (screen ID `6264321091045550207`) | The older set (the `Older` column), the style guide, and the 3 screens generated on 2026-12-22 (Edit Profile, Registration Steps 1 and 2) |

**What the Flutter app uses today:** the blue look, because the five screens built so far (Splash, Login, OTP, Registration Step 3, Home) are blue. Colours live only in `lib/core/theme/app_colors.dart`, so switching to saffron is a one-file change.

**Inconsistency to resolve:** Edit Profile and Registration Steps 1 and 2 were generated in saffron. They should be regenerated in Calm Institutional (or the five built screens moved to saffron) before those screens are built.

Open any screen by its ID in Stitch, or fetch HTML/screenshot through the MCP tools (`get_screen`, `download_file`).
Screen name format: `projects/6396100755044634195/screens/<ID>`.

Many screens exist twice in the project. The **Use** column is the later version (the one whose files are stored as `fileEntries`). The **Older** column is kept for reference.

## Built in Flutter

| Screen | Flutter file | State |
|---|---|---|
| Splash | `lib/modules/splash/splash_screen.dart` | Built |
| Login | `lib/modules/auth/view/login_screen.dart` | Built (validation, loading, error toast) |
| OTP | `lib/modules/auth/view/otp_screen.dart` | Built (6 boxes, 40 s resend timer, error banner) |
| Registration Step 3 | `lib/modules/auth/view/registration_step3_screen.dart` | Built (validation, date picker) |
| Home | `lib/modules/home/view/home_screen.dart` | Built with sample content; drawer and floating 3-tab bar (Home, Sadhana, Profile) work |
| Sadhana Report: Devotee Journal Home | `lib/modules/sadhana/view/sadhana_home_screen.dart` | Built (current week, draft banner, this-week action, previous reports, loading, error and empty states, pull to refresh). "New Weekly Report", "Resume" and "Complete" open the Add Report wizard. Tapping a previous report shows "Coming soon" until View Submitted Report is built |
| Add Report Step 1: Weekly Sadhana Summary | `lib/modules/sadhana/view/sadhana_entry_step1_screen.dart` | Built (japa rounds, early rounds stepper, sleep times, Mangala Arati days and place, book study, lecture hearing, Save Draft, Next, unsaved-changes prompt). Next saves the draft at step 2 and shows a message until Step 2 is built |

The bottom bar (`lib/widgets/app_bottom_nav.dart`) and the side drawer (`lib/widgets/app_drawer.dart`) are shared by all tab screens. The Stitch Sadhana screen shows a 5-tab bar; the app uses the 3 tabs you asked for.

API calls on these screens go through `ApiService`. Until the endpoints are configured, a **debug build** continues to the next screen as if the call succeeded (`lib/utils/design_preview.dart`). A **release build** never does, so a missing configuration cannot skip login.

## 1. Login and Registration

| Screen | Use (ID) | Older (ID) | Status |
|---|---|---|---|
| Splash (Gradient) | `ed00c04fa1a641d98f2740ab7c93b824` | `30bfc8d309cb41efbe8e446495736b8c` | Designed |
| Login: Mobile No. | `cf6a8dd0d08b4c259abcc8ed68300691` | `498ff50485ae47048c0188911fb19ff9` | Designed |
| OTP Verification | `adbdf3d7853444148954c6334e7657c3` | `68218eb83c41464ab0243c837587a06e` | Designed |
| Registration Step 1 of 3: Basic details | `d547544bac8b403a9f828a3d2c415383` | none | **New (generated 2026-12-22)** |
| Registration Step 2 of 3: Spiritual details | `637985fd8c674c8ca8c2e8666d486b60` | none | **New (generated 2026-12-22)** |
| Registration Step 3 of 3 | `177ae6bced2f470592d76d83477dca1e` | `c5a42d94279746a68a4ad3f305c1ee00` | Designed |

## 2. Home

| Screen | Use (ID) | Older (ID) | Status |
|---|---|---|---|
| BHAVApp: Devotee Companion Home | `e47f2da2053b4ddf9bc2bfd48544f551` | `fd73616ad8454919a08572732e71fef6` | Designed |
| Side Navigation Drawer (open) | `27587ec64dea49538cc73fb8ce9ea985` | `8951911000933853302` | Designed at desktop size (2560 px). Needs a mobile redo before build. |

## 3. Profile

| Screen | ID | Status |
|---|---|---|
| Profile & Notification Settings | `93d6fd8c211d4cb9b844036926ded695` | Designed earlier. Hidden on the Stitch canvas (unhide it to see it). |
| Edit Profile | `254a943598394cb3b64e87591d6ad555` | **New (generated 2026-12-22)** |

## 4. Sadhana Report

| Screen | Use (ID) | Older (ID) | Status |
|---|---|---|---|
| Sadhana Report: Devotee Journal Home | `c7683b65d59641d89cf540a53e4ca8dc` | `039dbd13a2684210a06214aa6bc3bbc8` | Designed |
| Add Report Step 1: Weekly Sadhana Summary | `d402a96039a248f79918b5fedb372cbc` | `2c9fc7ee439b489592a915a3c338cb97` | Designed |
| Add Report Step 2: Vows & Prasadam | `26c07360f69b4b85905030672a87ddb9` | `ad995f6b81a34077b774db1669173674` | Designed |
| Add Report Step 3: Seva & Preaching | `addac259c1eb4927a4ee630a9466aeea` | `2bae6554d1034d3a800559f385a4202c` | Designed |
| Add Report Step 4: Reflections & Prayer | `c475c057bcba4e3abeeac15a6ab5f386` | `7a7ffabc14cd4e329b6dbe1835ba3876` | Designed |
| Review Sadhana Report | `d7dd40d654f84f56ae65b81f1116dfd9` | `9ee0d82e516c477986300dda60e0fd27` | Designed |
| Submission Success | `cc77762b5a3644e29858dbb036fe0be5` | `baa073837ca340e78ec14de32f6b7697` | Designed |
| View Submitted Report | `23b34d6506314433965bd8b0214953bb` | `bb62579bb0b043efb079d4e33b92b951`, `4d08790bdfa64d14b9fefa2307fb7811` | Designed |
| Resume Draft Report | `94750eb2441f46aabcc2e51b67c0f4b5` | `ed47105a638d4edfbd9e753c80325340`, `c3e1e5b618334d58bc08d42539f5fc43` | Designed |

## Out of scope for now (exist in Stitch)

Guru Maharaj Channel feed, Channel Post & Comments, Lecture Reflection screens, Reflection Detail, Realization Reply Thread, Admin / Maharaj Reply Composer, Visual User Flow Diagram, Devotee Portal Flow prototype.

## Still to design

- Registration is now 3 of 3 steps. Step 3 should be checked against Steps 1 and 2 for field overlap.
- Mobile version of the side navigation drawer.
