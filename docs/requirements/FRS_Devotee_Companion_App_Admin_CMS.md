# Functional Requirements Specification: Devotee Companion App and Admin CMS/CRM

| Field | Value |
|---|---|
| Document | Functional Requirements Specification (FRS), BHAVApp mobile app, proposed features and web Admin CMS/CRM |
| Version | 0.1 |
| Date | 2026-11-25 (from the `date` command) |
| Status | Draft |
| Repository and branch | `BHAVApp`, branch `dev_divyaShyamDas` |
| Companion documents | `Current_App_Audit_and_Feature_Gap_Matrix.md` (cited as "Audit" plus section number) and `Open_Questions_and_Assumptions.md` (cited by `OQ-nn`, `AS-nn`, `ACT-nn`) |
| Nature of this work | Documentation only. No app source, dependency, API state or git history was changed. |

> **Draft notice.** Every requirement in this document is a draft that depends on decisions the product owner has not yet made. Requirements that depend on an open question carry the question ID in the References column and must not be built, estimated as final, or tested until the question is answered. Nothing in this document resolves an open question. Where a number, wording or default is given for drafting (for example a file size limit), it is marked "proposed" and is listed in assumption AS-20.

> **No credentials.** No API key, token or password appears in this document. Secrets found in the repository are described by location only in the Audit and are not repeated here.

## Table of contents

- [1. Purpose, scope and reading guide](#1-purpose-scope-and-reading-guide)
    - [1.1 Purpose](#11-purpose)
    - [1.2 Scope](#12-scope)
    - [1.3 Reading guide](#13-reading-guide)
    - [1.4 Evidence limits](#14-evidence-limits)
    - [1.5 Design and architecture constraints on every requirement](#15-design-and-architecture-constraints-on-every-requirement)
- [2. Current-app baseline (observed behaviour only)](#2-current-app-baseline-observed-behaviour-only)
    - [2.1 Status of the ten requested features today](#21-status-of-the-ten-requested-features-today)
    - [2.2 Platform and architecture facts that constrain the requirements](#22-platform-and-architecture-facts-that-constrain-the-requirements)
    - [2.3 Navigation as implemented](#23-navigation-as-implemented)
    - [2.4 Known defects that affect the requirements](#24-known-defects-that-affect-the-requirements)
    - [2.5 What the baseline could not establish](#25-what-the-baseline-could-not-establish)
- [3. Proposed app navigation and Home composition](#3-proposed-app-navigation-and-home-composition)
    - [3.1 Principles (proposed)](#31-principles-proposed)
    - [3.2 Diagram 1: screen map](#32-diagram-1-screen-map)
    - [3.3 Proposed Home composition](#33-proposed-home-composition)
    - [3.4 Navigation and shell requirements](#34-navigation-and-shell-requirements)
- [4. Proposed features and functional requirements](#4-proposed-features-and-functional-requirements)
    - [4.1 Feature 1: Login / Registration](#41-feature-1-login--registration)
    - [4.2 Feature 2: Profile](#42-feature-2-profile)
    - [4.3 Feature 3: Weekly Sadhana Report](#43-feature-3-weekly-sadhana-report)
      - [4.4 Feature 4: Lecture Understanding submission and reply](#44-feature-4-lecture-understanding-submission-and-reply)
    - [4.5 Feature 5: Basic Media (latest YouTube class and SoundCloud audio)](#45-feature-5-basic-media-latest-youtube-class-and-soundcloud-audio)
    - [4.6 Feature 6: Daily Quotes](#46-feature-6-daily-quotes)
    - [4.7 Feature 7: Daily Activity / Announcements](#47-feature-7-daily-activity--announcements)
    - [4.8 Feature 8: Upcoming Yatra](#48-feature-8-upcoming-yatra)
    - [4.9 Feature 9: Donation portal entry point](#49-feature-9-donation-portal-entry-point)
    - [4.10 Feature 10: Admin web panel (App CMS plus limited CRM)](#410-feature-10-admin-web-panel-app-cms-plus-limited-crm)
- [5. Non-functional requirements](#5-non-functional-requirements)
- [6. Screen states: loading, empty, error, offline](#6-screen-states-loading-empty-error-offline)
    - [6.1 Mobile app](#61-mobile-app)
    - [6.2 Admin CMS](#62-admin-cms)
- [7. Roles and permission matrix](#7-roles-and-permission-matrix)
    - [7.1 Principle](#71-principle)
    - [7.2 App roles (observed and proposed)](#72-app-roles-observed-and-proposed)
    - [7.3 Admin roles (proposed)](#73-admin-roles-proposed)
    - [7.4 Permission matrix (admin roles)](#74-permission-matrix-admin-roles)
- [8. Content types, lifecycle and workflows](#8-content-types-lifecycle-and-workflows)
    - [8.1 Content types](#81-content-types)
    - [8.2 Content lifecycle (quotes, announcements, media and link configuration)](#82-content-lifecycle-quotes-announcements-media-and-link-configuration)
    - [8.3 Lecture submission and reply lifecycle](#83-lecture-submission-and-reply-lifecycle)
    - [8.4 Diagram 2: lecture submission, moderation, reply, highlight and notification](#84-diagram-2-lecture-submission-moderation-reply-highlight-and-notification)
    - [8.5 Diagram 3: admin content publication to the app dashboard and feed](#85-diagram-3-admin-content-publication-to-the-app-dashboard-and-feed)
- [9. CMS modules](#9-cms-modules)
    - [9.1 Dashboard](#91-dashboard)
    - [9.2 Quotes](#92-quotes)
    - [9.3 Announcements and activity](#93-announcements-and-activity)
    - [9.4 Media](#94-media)
    - [9.5 Yatra links and configuration](#95-yatra-links-and-configuration)
    - [9.6 Lecture submissions, replies and moderation](#96-lecture-submissions-replies-and-moderation)
    - [9.7 Notification management](#97-notification-management)
    - [9.8 Users and roles (minimum necessary)](#98-users-and-roles-minimum-necessary)
    - [9.9 Audit logs](#99-audit-logs)
    - [9.10 Settings](#910-settings)
    - [9.11 Limited CRM (account and workflow administration)](#911-limited-crm-account-and-workflow-administration)
- [10. Notification behaviour](#10-notification-behaviour)
    - [10.1 Notification types](#101-notification-types)
    - [10.2 Requirements](#102-requirements)
- [11. Privacy and security constraints](#11-privacy-and-security-constraints)
    - [11.1 Data classification](#111-data-classification)
    - [11.2 Constraints](#112-constraints)
- [12. Integration assumptions and context diagram](#12-integration-assumptions-and-context-diagram)
    - [12.1 Systems](#121-systems)
    - [12.2 Diagram 4: context and integration](#122-diagram-4-context-and-integration)
- [13. Dependencies](#13-dependencies)
- [14. Open questions and assumptions used](#14-open-questions-and-assumptions-used)
    - [14.1 Questions and the requirements they block](#141-questions-and-the-requirements-they-block)
    - [14.2 Assumptions used](#142-assumptions-used)
- [15. Traceability](#15-traceability)

## 1. Purpose, scope and reading guide

### 1.1 Purpose

This document specifies what the BHAV devotee companion app (Flutter, Android and iOS) and a new web Admin CMS/CRM shall do. It has three jobs:

1. Record the behaviour of the current app, as observed in the code, so that nobody mistakes a prototype screen for a working feature.
2. Specify the ten requested features as testable functional requirements with acceptance criteria.
3. Specify the web Admin CMS/CRM that lets an authorised team publish app content, handle lecture submissions and administer accounts with least privilege.

### 1.2 Scope

In scope (all proposed unless stated as observed):

| # | Requested feature | Where specified |
|---|---|---|
| 1 | Login / Registration | 4.1 |
| 2 | Profile | 4.2 |
| 3 | Weekly Sadhana Report | 4.3 |
| 4 | Lecture Understanding submission and reply | 4.4 |
| 5 | Basic Media: latest YouTube class and SoundCloud audio | 4.5 |
| 6 | Daily Quotes | 4.6 |
| 7 | Daily Activity / Announcements | 4.7 |
| 8 | Upcoming Yatra | 4.8 |
| 9 | Donation portal entry point | 4.9 |
| 10 | Admin web panel: App Content Management System plus limited CRM/workflow | 4.10 and section 9 |

Out of scope for this draft:

- Implementation, estimates, and any change to app source or dependencies.
- Donor, donation, AutoPay or payment data and flows. The donation portal is an external system (4.9).
- Yatra registration, billing and payment screens. They are static prototypes in the app today (Audit 8.8) and are covered only by OQ-17.
- Scraping, reading or posting to the WhatsApp Channel (AS-05, OQ-24).
- Replacing or integrating the existing Disciple Care Portal (AS-04, OQ-12).
- Social features that the WhatsApp sample shows but nobody requested: reactions, forward counts, comments, sharing and favourites.
- Chat or threaded conversation between a devotee and the lecture team (AS-22).
- A free-form "send any push notification" tool (9.7).
- Visual design of final screens. UI notes here are layout intent only and are "not validated against Stitch" (AS-02, OQ-01).

### 1.3 Reading guide

| Convention | Meaning |
|---|---|
| **Observed** | Behaviour read directly from the code, cited as `file:line` or "Audit x.y". Observed statements appear only in "Current behaviour" subsections and in section 2. |
| **Proposed** | A requirement for new or changed behaviour. Proposed statements appear only in requirement tables and proposal text. |
| `FR-<area>-nnn` | Functional requirement. Areas: AUTH, PRF, SAD, LEC, MED, QOT, ANN, YAT, DON, NAV, NTF, CMS (with sub-areas ACC, DSH, QOT, ANN, MED, YAT, LEC, NTF, USR, AUD, SET) and CRM. IDs are unique and are not reused. |
| `NFR-nnn` | Non-functional requirement (section 5). |
| `DEP-nn` | Dependency (section 13). |
| `OQ-nn`, `AS-nn`, `ACT-nn` | Open question, assumption, owner action in `Open_Questions_and_Assumptions.md`. |
| "shall" | A drafted requirement. Every "shall" is draft pending owner decisions. |
| Acceptance criteria | Written as Given / When / Then so a tester can check them without interpretation. Criteria that depend on an open question are marked "Blocked by OQ-nn" and cannot be executed until it is answered. |
| "Proposed" numbers | Limits, timeouts and targets marked "proposed" are drafting defaults (AS-20), not owner decisions. |

### 1.4 Evidence limits

| Source | What was read | What was not |
|---|---|---|
| Repository code | All of `lib/`, tests, assets, platform configuration (Audit 1 to 5) | Backend source and live API behaviour (Audit 4.1, 8.13) |
| Stitch design project | Nothing. No Stitch tool was available to the audit step or to this step (OQ-01). | Every screen, token and component |
| WhatsApp Channel | One owner-supplied screenshot, described in the brief (Audit 6.4). Content types only. | The channel itself |
| Donor portal login page | Public sign-in page text (Audit 6.2) | Anything behind sign-in. Treated as an external portal (AS-03). |
| Disciple Care Portal login page | Public sign-in page text (Audit 6.2) | Everything behind sign-in. No integration or replacement assumed (AS-04). |
| Yatra websites | Fetch of both URLs failed in the audit environment (Audit 6.2, rows 6 and 7). Not investigated. | Page content and framing behaviour |

Anything that needs a logged-in browser or an unavailable source is "not inspected, access required".

### 1.5 Design and architecture constraints on every requirement

These come from the owner's brief and apply to all sections.

- Keep the existing architecture: Flutter with GetX, feature folders under `lib/modules/<feature>/`, `ApiManager` over Dio, named routes through `PageIdentifier` (Audit 1.2).
- Keep the existing navigation: a three-tab bottom bar with Home, My Registrations and Contact Us, and bottom sheets for login (Audit 3.4). New features add entry points inside existing screens (AS-17, OQ-28).
- Reuse the existing design tokens and shared widgets: `ColorConstant`, `AppTheme`, `AppScaffoldChild`, `AppBottomSheet`, `CustomImageLoader` (Audit 1.2, 6.5). Token consolidation is a separate item (Audit 8.9).
- The Admin CMS reuses the app's visual language (purple primary, Material look). Layouts are not validated against Stitch.

## 2. Current-app baseline (observed behaviour only)

All statements in this section describe the working tree as audited on 2026-11-25 (AS-01, OQ-20). They are not requirements. Citations: "Audit x.y" is a section of `Current_App_Audit_and_Feature_Gap_Matrix.md`. Where a file and line are given they were re-checked for this document.

### 2.1 Status of the ten requested features today

| # | Feature | Audit status | Observed behaviour in one sentence | Audit reference |
|---|---|---|---|---|
| 1 | Login / Registration | Partial | Phone number and 6-digit OTP sign-in exist through bottom sheets. There is no registration form. After a successful code the app calls a navigation method with a route name as a string, which is expected to throw. | 5.1, 7.1 row 1, 8.2 |
| 2 | Profile | Not Implemented | No screen. The profile endpoint constant has no caller and no parser. | 7.1 row 2 |
| 3 | Weekly Sadhana Report | Not Implemented | No code. Search for "sadhana" finds nothing. | 7.1 row 3, 7.2 |
| 4 | Lecture Understanding | Not Implemented | No code. The app only links out to the WhatsApp Channel. | 7.1 row 4 |
| 5 | Basic Media | Partial | YouTube: latest 3 uploads of one hard-coded playlist on Home and an infinite list page. No SoundCloud code. | 7.1 row 5 |
| 6 | Daily Quotes | Not Implemented | No quote area on Home. | 7.1 row 6 |
| 7 | Daily Activity / Announcements | Not Implemented | No feed, no push handling. `firebase_messaging` is declared but unused. | 7.1 row 7, 5.3 |
| 8 | Upcoming Yatra | Partial | Home lists yatras from an API. Tapping any tile opens the same fixed website in an in-app WebView. | 7.1 row 8, 4.5 |
| 9 | Donation portal entry | Not Implemented | No link or button. | 7.1 row 9 |
| 10 | Admin web panel | Not Implemented (in this repo) | No web target. The backend has `/admin/yatras` routes. Whether an admin UI exists is not inspected, access required. | 7.1 row 10, 8.11 |

### 2.2 Platform and architecture facts that constrain the requirements

| Topic | Observed | Evidence |
|---|---|---|
| Platforms in repo | `android/` and `ios/` only. No `web/` folder. | Audit 1.1 |
| Firebase | Initialised at startup. Options exist for Android only. The iOS options throw, so an iOS build is expected to fail at launch (inferred). | Audit 4.6, 5.3, 8.4 |
| Push | No token retrieval, permission request, handlers or tap routing. `POST_NOTIFICATIONS` is declared in the Android manifest. | Audit 5.3 |
| Backend | One base URL for both environments, a Vercel-hosted API. Source not in the repo. | Audit 4.1 |
| API envelope | Success is HTTP 200 or 201 with a success status or non-null data. 15 s timeouts, 2 retries on timeout and 5xx. | Audit 4.2 |
| HTTP cache | In-memory, policy `request`, `maxStale` 5 minutes on all Dio calls. Nothing persists across launches. | Audit 4.2, 5.4 |
| Session storage | Access token, refresh token and the whole verify response in plain `SharedPreferences`. No expiry check, no refresh call. | Audit 5.2 |
| Logout | Dashboard icon sets `isLoggedIn` to false. The token stays in storage and is still sent. | Audit 5.2; `lib/modules/dashboard/dashboard_view.dart:43-50` |
| Roles | Two UI states, guest and logged-in. The server's `role` field is parsed and never read. | Audit 3.1, 5.2 |
| Localisation | None. | Audit 1.2 |
| Offline | Detection exists. The offline hook is an empty method and no screen shows an offline state. | Audit 5.4 |
| Design tokens | Two primary purples (`0xFF6B21A8` in `AppTheme`, `0xFF7C3AED` in `ColorConstant`), `0xFFF3E8FF` tint, grey constants. Material defaults, no custom font, no spacing or radius tokens. | Audit 6.5, 8.9; `lib/core/themes/app_theme.dart:5-23`, `lib/core/themes/colorConstants.dart:4-7` |
| Shared widgets | `AppScaffoldChild`, `AppBottomSheet`, `CustomImageLoader`, `CustomAlertDialog`, `CustomButton`, `PaginatedListView`. Some have no live call site. | Audit 1.2 |
| Assets | A "no data" image (`assets/images/no_data_img.webp`) and a placeholder image exist. | `assets/images/` listing |
| Tests | One template test that is expected to fail. No CI. | Audit 1.4 |
| App name | Four different names across files. | Audit 1.1, OQ-16 |

### 2.3 Navigation as implemented

- `SplashView` waits 2 seconds, then goes to `/dashboard` whether or not the user is logged in (Audit 2.2).
- `DashboardView` has three tabs: Home, My Registrations, Contact Us (`dashboard_view.dart:26`, `:58-60`). Tab 2 opens the Login bottom sheet when `isLoggedIn` is false (`dashboard_view.dart:30-34`).
- Home shows a "YouTube videos" strip (up to 3 items) and "Upcoming Yatras" tiles (Audit 3.2 row 3).
- The "Contact Us" tab shows social and support links, including the WhatsApp Channel, an email address and a toll-free number that looks like a placeholder (Audit 3.2 row 5, OQ-18).
- My Registrations, Registration Details and Bill and Payment History hold hard-coded sample values and call no API (Audit 8.8).
- Settings (dark-mode switch) and `ContactView` exist with no navigation path (Audit 3.1).
- The app has no deep links and no notification tap routing (Audit 4.4).

### 2.4 Known defects that affect the requirements

These are observed or inferred from code, and are not fixed by this document. Whether they are fixed in this programme is OQ-19.

| # | Defect | Evidence |
|---|---|---|
| D-1 | After a correct OTP the app calls `Get.to` with a route-name string. GetX rejects this, so the post-login step is expected to throw. | Audit 5.1, 8.2 |
| D-2 | A rejected OTP returns `false`, which passes a null check and then fails a type conversion, so the "Invalid OTP" message is not reached. | Audit 5.1 |
| D-3 | After login, the reactive `AuthState` is not updated, so Home stays in the guest state until restart. | Audit 5.1 |
| D-4 | "Resend OTP" restarts the timer and calls no API. | Audit 5.1; `lib/modules/login/verifyOtp_view.dart:59-69` |
| D-5 | Logout keeps the token and user model. | Audit 5.2 |
| D-6 | Terms of Service and Privacy Policy are styled text with no link. | `lib/modules/login/login_view.dart:162-178` (Audit 3.2 row 6) |
| D-7 | The YouTube list page shows a permanent end-of-list spinner and is expected to append duplicates after the last page. | Audit 3.2 row 13 |
| D-8 | The yatra WebView has no allow-list, error, progress or back handling. The tapped yatra id does not change the URL. | Audit 4.5, 3.2 row 12 |
| D-9 | Home has no loading, empty, error or offline state. | Audit 8.7 |
| D-10 | Two YouTube API keys sit in the client, and the Home strip is empty when the build-time define is missing. | Audit 8.3, 7.1 row 5 |

### 2.5 What the baseline could not establish

Backend ownership and capability (OQ-08), the Stitch design (OQ-01), the sadhana form (OQ-02), the real yatra URL (OQ-03), and everything behind the two portal sign-in pages. These stay unknown in this document.

## 3. Proposed app navigation and Home composition

### 3.1 Principles (proposed)

- The three-tab bottom bar and its labels stay as they are (FR-NAV-002). New features appear as sections and entry cards on Home, and as an app bar action for Profile. This is provisional (AS-17, OQ-28).
- Home stays readable by guests, as it is today. Features that need an identity (Profile, Weekly Sadhana Report, Lecture Understanding) open the existing Login bottom sheet first (AS-15, OQ-34).
- Each Home section loads independently, so one failure does not blank the page (FR-NAV-004).
- All layout notes are "not validated against Stitch" (AS-02).

### 3.2 Diagram 1: screen map

The diagram shows current screens (solid) and proposed screens (dashed). The unreachable current screens are listed in the note below the diagram and are not part of the map.

```mermaid
flowchart TD
    Splash["Splash (2 s)"] --> Dash["Dashboard shell: 3 tabs"]
    Dash --> Home["Tab 1: Home"]
    Dash --> MyReg["Tab 2: My Registrations (static prototype, login gate)"]
    Dash --> Contact["Tab 3: Contact Us (social and support links)"]
    MyReg -. "guest taps tab" .-> LoginSheet["Login bottom sheet"]
    LoginSheet --> OtpSheet["OTP bottom sheet"]
    Home --> YtList["YouTube list"]
    Home --> YtPlayer["YouTube player"]
    YtList --> YtPlayer
    Home --> YatraWeb["Yatra website (WebView)"]
    Contact --> Ext["External apps and browser"]

    Home -.-> QuoteFull["Quote full-screen view"]
    Home -.-> UrgentBanner["Urgent notice banner"]
    Home -.-> AnnFeed["Announcements feed"]
    AnnFeed -.-> AnnDetail["Announcement detail"]
    Home -.-> MediaList["Media list: classes and audio"]
    MediaList -.-> AudioPlayer["Audio player or SoundCloud link-out"]
    Home -.-> YatraSite["Yatra website entry (WebView or external, OQ-29)"]
    Home -.-> DonateExt["Donation portal (external handoff)"]
    Home -.-> LecEntry["Lecture Understanding entry card"]
    Home -.-> SadEntry["Weekly Sadhana Report entry card"]
    Home -.-> ProfileIcon["Profile (app bar action)"]
    LecEntry -.-> LecNew["New submission"]
    LecEntry -.-> LecList["My submissions list"]
    LecList -.-> LecDetail["Submission detail with reply"]
    SadEntry -.-> SadForm["Current week form"]
    SadEntry -.-> SadHist["Report history"]
    ProfileIcon -.-> ProfileView["Profile view and edit"]
    ProfileView -.-> PrefView["Notification preferences"]
    Push["Push notification tap"] -.-> LecDetail
    Push -.-> AnnDetail
    Push -.-> UrgentBanner

    classDef proposedNode stroke-dasharray: 5 5,stroke:#7C3AED,fill:#F3E8FF,color:#131118;
    class QuoteFull,UrgentBanner,AnnFeed,AnnDetail,MediaList,AudioPlayer,YatraSite,DonateExt,LecEntry,SadEntry,ProfileIcon,LecNew,LecList,LecDetail,SadForm,SadHist,ProfileView,PrefView,Push proposedNode;
```

Note: Settings, Bill and Payment History, `ContactView` and Registration Details exist in code but have no working path from the live UI (Audit 3.1). They are not in the map. Their future is OQ-17 and OQ-18.

### 3.3 Proposed Home composition

Order is proposed, top to bottom. A section with nothing to show follows its empty-state rule in section 6.

| Order | Section | Feature | Guest can see | Requirement |
|---|---|---|---|---|
| 1 | Urgent notice banner (only when an urgent notice is live) | 7 | Yes (AS-15) | FR-ANN-004 |
| 2 | Daily quote card | 6 | Yes | FR-QOT-001 |
| 3 | Today: activity and announcements | 7 | Yes | FR-ANN-001 |
| 4 | Latest class (YouTube) and latest audio (SoundCloud) | 5 | Yes | FR-MED-001, FR-MED-004 |
| 5 | Upcoming Yatras (existing) and yatra website entry | 8 | Yes | FR-YAT-001, FR-YAT-002 |
| 6 | Entry cards: Lecture Understanding, Weekly Sadhana Report | 4, 3 | Visible. Login required to open. | FR-LEC-001, FR-SAD-001 |
| 7 | Donation portal entry | 9 | Yes | FR-DON-001 |

### 3.4 Navigation and shell requirements

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-NAV-001 | Home shall remain the landing tab and shall show the sections in 3.3. | Given the app opens on Home, When the content API returns data for every section, Then the sections appear in the order of 3.3. | AS-17, OQ-28 |
| FR-NAV-002 | The bottom bar shall keep three tabs with the labels Home, My Registrations and Contact Us unless OQ-28 or OQ-17 decides otherwise. | Given the proposed release, When the bottom bar is inspected, Then it has the same three tabs and labels as the current build. | Audit 3.4, OQ-17, OQ-28 |
| FR-NAV-003 | Guests shall be able to view Home sections. A guest who opens Profile, Weekly Sadhana Report or Lecture Understanding shall see the existing Login bottom sheet, and after successful login shall land on the screen they asked for. | Given a guest, When they tap the Lecture Understanding card and complete login, Then the submissions screen opens without further taps. Given a guest who cancels login, Then the app stays on Home. | AS-15, OQ-34, FR-AUTH-005 |
| FR-NAV-004 | Each Home section shall load, fail and retry independently. | Given the quote request fails and the other requests succeed, When Home loads, Then every other section renders and the quote section shows its error state with a Retry action. | Audit 8.7, NFR-006 |
| FR-NAV-005 | Pull-to-refresh on Home shall reload every section and shall bypass the 5-minute in-memory HTTP cache. | Given a quote was published 1 minute ago and Home was loaded 2 minutes ago, When the user pulls to refresh, Then the new quote appears. | Audit 4.2, 8.12, NFR-002 |
| FR-NAV-006 | Every proposed screen shall be reachable by a named route registered through `PageIdentifier` and `PageFactory`, and shall use the shared scaffold and bottom-sheet widgets. | Given any proposed screen, When the route table is inspected, Then the screen has a `PageIdentifier` entry and uses `AppScaffoldChild` or `AppBottomSheet`. | Audit 1.2, 3.2 |

## 4. Proposed features and functional requirements

Each subsection has the same shape: current behaviour (observed), proposed behaviour, requirements. Error, empty, loading and offline states for every screen are in section 6.

### 4.1 Feature 1: Login / Registration

**Current behaviour (observed).** Phone number entry with a fixed `+91` prefix and exactly 10 digits, then a 6-digit OTP with a 60-second countdown. `POST /auth/otp` and `POST /auth/verify` are the only auth calls. There is no registration form. The login text says "log in or create an account", which suggests first-time users are created by the server, but this is an inference only. Defects D-1 to D-6 (section 2.4) apply. Sources: Audit 3.2 rows 6 and 7, 5.1, 5.2, 7.1 row 1.

**Proposed behaviour.** Keep phone-and-OTP as the identity method (AS-07). Make the existing flow work end to end, show proper states, treat the first verified sign-in as registration if the backend creates users on first OTP (OQ-08, OQ-19), and add a safe sign-out. Whether fixing known defects is in this programme is OQ-19. The requirements below describe the target behaviour either way.

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-AUTH-001 | The login sheet shall accept a 10-digit mobile number with the fixed `+91` prefix, digits only, and shall block Continue until the number is valid. | Given 9 digits, When the user taps Continue, Then a validation message appears and no request is sent. Given a non-digit character, Then it is not accepted. | Audit 3.2 row 6, OQ-35 |
| FR-AUTH-002 | Continue shall request an OTP and show a loading state with the button disabled until the response arrives. A server error shall show the server's message. An offline device shall show the offline message from section 6. | Given a valid number and a working server, When Continue is tapped, Then the button shows a progress indicator, a second tap does nothing, and the OTP sheet opens on success. Given an error response, Then its message is shown and the sheet stays. Given no connectivity, Then the offline message is shown instead of the text "null". | Audit 3.2 row 6, 5.4 |
| FR-AUTH-003 | The OTP sheet shall accept 6 digits in single-digit boxes with automatic focus advance, a 60-second countdown, and a masked version of the number actually entered. | Given the number `+91XXXXXXXXXX`, When the OTP sheet opens, Then the masked text shows the first 2 and last 2 digits of that number and not a fixed sample. | Audit 3.2 row 7, D-4 |
| FR-AUTH-004 | Resend shall call the OTP request again, shall be available only when the countdown ends, and shall restart the countdown only if the request succeeds. | Given the countdown is at 0, When Resend is tapped, Then one OTP request is sent. Given the request fails, Then the countdown does not restart and the error is shown. | D-4, OQ-19 |
| FR-AUTH-005 | A correct code shall store the session, update the reactive login state immediately, close the sheets, show a success message and continue to the action that triggered login (or to Home). It shall not open the static Registration Details screen. | Given a correct code, When Verify is tapped, Then within 1 second the Home app bar shows the signed-in state, and no restart is needed. Given login was triggered from the Lecture card, Then that screen opens. | D-1, D-3, OQ-19 |
| FR-AUTH-006 | A wrong, expired or rejected code shall show an inline message, keep the boxes editable, keep the number, and never crash. | Given the server rejects the code, When Verify is tapped, Then the message "Invalid or expired code" (wording to be approved) is shown and the user can retype. | D-2, OQ-19 |
| FR-AUTH-007 | If the backend reports a new account, or the profile is missing required fields, the app shall show a profile completion step before continuing. The required fields are not defined here. | Blocked by OQ-08 and OQ-19. When answered: Given a first-time sign-in, When the code is verified, Then the completion step appears and the app does not continue until the required fields are saved or skipped as the owner decides. | OQ-08, OQ-19 |
| FR-AUTH-008 | At launch the app shall restore the session if a stored session is still valid, and otherwise continue as guest. An expired session shall not fail silently: a protected action shall show the login sheet. | Given a stored session whose expiry has passed, When the user opens Lecture Understanding, Then the login sheet opens. Given a valid session, Then no login prompt appears. Use of the refresh token is conditional on the backend (DEP-02). | Audit 5.2, OQ-08 |
| FR-AUTH-009 | "Terms of Service" and "Privacy Policy" in the login sheet shall be tappable and shall open the documents supplied by the owner. | Blocked by OQ-25 (documents not available). When supplied: Given the login sheet, When "Privacy Policy" is tapped, Then the document opens and returning leaves the entered number intact. | D-6, OQ-25 |
| FR-AUTH-010 | Logout shall ask for confirmation, then clear the access token, the refresh token and the stored user model, unregister the device for push (FR-NTF-003), and return to the guest state. | Given a signed-in user, When they confirm logout, Then local storage holds no token or user model, the Home app bar shows the guest state, and the device no longer receives lecture reply notifications for that account. | D-5, Audit 5.2 |
| FR-AUTH-011 | If the server reports that the account is disabled (FR-CRM-004) or the session was revoked, the app shall sign out and show a plain message. | Given a disabled account, When the next protected request returns the disabled response, Then the app signs out and shows the message. The exact server response is a backend dependency. | DEP-02, OQ-08 |

### 4.2 Feature 2: Profile

**Current behaviour (observed).** No profile screen, route or controller. A profile endpoint constant and request builder exist without a caller or parser (`/api/v2/users/profile-detail`). A "Profile" item appears only in a static bottom bar inside a prototype screen. The stored verify response holds the phone number and user id. Sources: Audit 7.1 row 2, 4.3 row 5.

**Proposed behaviour.** A read-and-edit profile screen reached from an app bar action, plus notification preferences and an account data request. Profile fields are not known because the backend profile was not inspected (OQ-08), so this section specifies behaviour and leaves the field list open.

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-PRF-001 | A signed-in user shall reach Profile from an app bar action on Home. A guest who taps it shall see the login sheet. | Given a signed-in user on Home, When the Profile icon is tapped, Then the profile screen opens. Given a guest, Then the login sheet opens. | OQ-28, FR-NAV-003 |
| FR-PRF-002 | Profile shall show the verified mobile number as read-only and the profile fields held by the backend. | Given a profile with values, When the screen opens, Then each value is shown and the mobile number cannot be edited. The field list is Blocked by OQ-08. | OQ-08 |
| FR-PRF-003 | For each editable field, Profile shall validate input, show a saving state, confirm success, and show the server message on failure without losing the entered text. | Given an invalid value, When Save is tapped, Then a field-level message appears and no request is sent. Given a server error, Then the entered values stay on screen. Editable fields are Blocked by OQ-08 and OQ-19. | OQ-08, OQ-19 |
| FR-PRF-004 | Profile shall offer notification preferences by category (reply published, announcements, urgent notices if OQ-33 allows opting out) and the language preference if OQ-06 requires one. | Blocked by OQ-33 and OQ-06 for the category list. When answered: Given a category switched off, When a matching notification is sent, Then it is not delivered to that device. | OQ-06, OQ-33 |
| FR-PRF-005 | Profile shall offer an account data request (deletion or export) that creates a tracked request visible to the Support Agent role (FR-CRM-006) and shows the request status to the devotee. | Blocked by OQ-10 and OQ-25. When answered: Given the user submits a request, Then a confirmation and a status of "Received" is shown, and the request appears in the CRM queue. | OQ-10, OQ-25 |
| FR-PRF-006 | Profile shall include Logout (FR-AUTH-010). | Given Profile is open, When Logout is confirmed, Then FR-AUTH-010 criteria hold. | FR-AUTH-010 |

### 4.3 Feature 3: Weekly Sadhana Report

**Current behaviour (observed).** Nothing. Search for "sadhana" in the repository found no match (Audit 7.2). The reference the owner pointed to ("check on Stitches.io") was not readable (OQ-02, Audit 6.3).

**Proposed behaviour.** A weekly report that a signed-in devotee fills in, saves as a draft, submits, and later views. The report's items, scoring, week boundary and visibility are not defined by any readable source, so this section specifies the flow only. Anything that would define the form is Blocked by OQ-02 and OQ-21. This feature has no CMS content editing in this draft.

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-SAD-001 | A signed-in devotee shall open the report from an entry card on Home. A guest shall be sent to login first (FR-NAV-003). | Given a signed-in user, When the card is tapped, Then the current-week form opens. | OQ-28 |
| FR-SAD-002 | The form shall show the reporting period it covers, using the week boundary and time zone chosen in OQ-21. | Blocked by OQ-21. When answered: Given the week boundary is set, When the form opens on the first day of a new week, Then the period label shows the new week and a blank form. | OQ-21, AS-09 |
| FR-SAD-003 | The form shall present the items of the owner-approved sadhana form definition, with validation per item. | Blocked by OQ-02 and OQ-21. No field is specified in this document. | OQ-02, OQ-21 |
| FR-SAD-004 | Entries shall be saved as a draft while the user types, shall survive leaving the screen, and shall be restored on return. | Given a partly filled form, When the user leaves and returns, Then the entries are present. | OQ-26 |
| FR-SAD-005 | Submit shall validate required items, ask for confirmation, send the report once, and show the status "Submitted" with the submission time. | Given a complete form, When Submit is confirmed, Then one report is created, the form becomes read-only (unless FR-SAD-006 allows editing), and a double tap creates no second report (NFR-007). | NFR-007 |
| FR-SAD-006 | Editing after submission and late submission for a past week shall follow the rule chosen in OQ-21. | Blocked by OQ-21. | OQ-21 |
| FR-SAD-007 | A history list shall show past reports (period and status, newest first) and open each in read-only view. | Given three submitted weeks, When History opens, Then three rows appear newest first. Given none, Then the empty state of section 6 appears. | Section 6 |
| FR-SAD-008 | A weekly reminder shall be sent only if OQ-21 confirms reminders, and shall be switchable in Profile. | Blocked by OQ-21. | OQ-21, FR-PRF-004 |
| FR-SAD-009 | A report shall be visible only to its author and to roles named by OQ-21. It shall not be shown to the Support Agent role, shall not appear in push text, and shall not be written to logs. | Given a Support Agent, When they open any CRM screen, Then no report content is shown. | OQ-21, NFR-014, NFR-024 |
| FR-SAD-010 | A report may be started offline. Submitting requires connectivity unless OQ-26 allows queued submission. | Given no connectivity, When Submit is tapped, Then the draft stays and the offline message explains that submission needs a connection. | OQ-26 |

### 4.4 Feature 4: Lecture Understanding submission and reply

**Current behaviour (observed).** Nothing in the app. Devotees send their understanding through the WhatsApp Channel today, as the owner describes. The app only links out to the channel (`lib/modules/more/socialmedia/followUsOnSocialMedia.dart:84-87`). A multipart upload helper exists with no caller (Audit 7.1 row 4).

**Proposed behaviour.** A signed-in devotee writes what they understood from a lecture and sends it. The lecture team reviews it in the CMS (9.6). A reply, if given, is written by Guru Maharaj or an explicitly authorised representative, verified, and published. The devotee sees the reply highlighted and receives a notification. A reply is not guaranteed. The flow is in diagram 2 (8.4).

Authorship rule (proposed, applies to every requirement in this feature and to 9.6): a reply is **manually authored and verified** by Guru Maharaj or an explicitly authorised representative. The app shows the attribution that the verifier recorded and shall not imply that Guru Maharaj wrote a reply unless the verifier recorded that. The attribution labels allowed are not decided (OQ-05).

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-LEC-001 | A signed-in devotee shall open Lecture Understanding from a Home entry card. A guest shall be sent to login first. | Given a signed-in user, When the card is tapped, Then the My submissions screen opens with a "New submission" action. | OQ-28, FR-NAV-003 |
| FR-LEC-002 | The submission form shall have a free-text field for what the devotee understood. A lecture reference field and attachments are present only if OQ-22 says so. The form shall reject empty or whitespace-only text and shall enforce the length limit chosen in OQ-22, showing a counter. | Given empty text, When Send is tapped, Then a message appears and nothing is sent. Given text over the limit, Then Send is disabled and the counter shows the excess. The limit and the optional fields are Blocked by OQ-22. | OQ-22 |
| FR-LEC-003 | Send shall ask for confirmation, send once, and show the submission in the list with the status "Submitted", the date and time. | Given valid text, When Send is confirmed, Then the item appears at the top of My submissions with status "Submitted". A double tap creates one item (NFR-007). | NFR-007 |
| FR-LEC-004 | Whether several submissions for one lecture are allowed shall follow OQ-22. | Blocked by OQ-22. | OQ-22 |
| FR-LEC-005 | My submissions shall list the user's submissions, newest first, each with date, a text excerpt and a status of "Submitted" or "Reply published". | Given 3 submissions of which 1 has a published reply, When the list opens, Then 3 rows appear, one with "Reply published". | AS-16 |
| FR-LEC-006 | The detail screen shall show the submitted text and, when a reply is published, the reply text, the published date and the attribution label recorded by the verifier. | Given a published reply with the label "Guru Maharaj's office", When detail opens, Then that label is shown. Given a reply whose label is empty, Then no author name is shown. | OQ-05 |
| FR-LEC-007 | A published reply that the user has not yet opened shall be highlighted: an emphasised row in the list (accent colour from `ColorConstant`), a "New reply" marker, and a count on the Home entry card. Opening the detail clears the highlight on that device and on the user's account. | Given a new published reply, When the user opens the list, Then the row is emphasised and the entry card shows a count of 1. When the detail opens, Then the emphasis and the count clear. The meaning of "highlighted" is provisional (AS-16, OQ-22). | AS-16, OQ-22 |
| FR-LEC-008 | When a reply is published, the submitting devotee shall receive one notification (FR-NTF-001). Tapping it shall open that submission's detail. | See FR-NTF-001. | FR-NTF-001 |
| FR-LEC-009 | While no reply exists, the app shall show neutral wording that does not promise a reply or a time. | Given a submission with no reply, When detail opens, Then the text says the submission was received and does not state that a reply will come. The wording is to be approved by the owner. | OQ-32 |
| FR-LEC-010 | If a submission is closed without a reply, or a published reply is withdrawn, the app shall show what OQ-32 and OQ-05 decide. | Blocked by OQ-05 and OQ-32. | OQ-05, OQ-32 |
| FR-LEC-011 | An unsent submission shall be kept as a local draft. Sending requires connectivity unless OQ-26 allows queued sending. | Given no connectivity, When Send is tapped, Then the text is kept and the offline message is shown. | OQ-26 |
| FR-LEC-012 | Whether a devotee can delete their own submission shall follow OQ-10. | Blocked by OQ-10. | OQ-10 |
| FR-LEC-013 | Submission and reply text shall be visible only to the submitting devotee and the CMS roles in section 7. They shall not be placed in push notification text, analytics or logs. Replies are not shared with other devotees unless OQ-40 decides so. | Given a notification for a reply, When its payload is inspected, Then it holds no submission or reply text. | NFR-014, NFR-023, OQ-40 |

### 4.5 Feature 5: Basic Media (latest YouTube class and SoundCloud audio)

**Current behaviour (observed).** Home shows up to 3 latest uploads of one hard-coded YouTube playlist, fetched directly from the YouTube Data API by the app (`lib/modules/youtubeSample/controllers/youtube_controller.dart:14-43`, `lib/modules/home/home_view.dart:52`). "View All" opens an infinite list. A thumbnail opens an in-app `YoutubePlayer`. The feed is not filtered to "classes". The Home strip stays empty and silent if the build-time key define is missing. Two keys exist in the client. There is no SoundCloud code, package or account in the repository. Sources: Audit 3.2 rows 3, 13 and 14, 4.3 row 6, 7.1 row 5, 8.3.

**Proposed behaviour.** Home shows the latest class video and the latest audio. A media list screen shows more of each. The source of "classes" (channel, playlist or title rule) and the SoundCloud account are owner decisions (OQ-13, OQ-14). The CMS lets an authorised editor configure sources and pin or hide items (9.4).

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-MED-001 | Home shall show a "Latest class" card with thumbnail, title and publish date of the most recent item that matches the class rule. | Given the source holds 5 videos, When Home loads, Then the card shows the newest by publish date unless a pinned item exists (FR-CMS-MED-003). The class rule is Blocked by OQ-14. | OQ-14 |
| FR-MED-002 | Tapping the card shall open the in-app video player, as today. If playback cannot start, the player screen shall show an error with "Open in YouTube". | Given the video is unavailable, When the card is tapped, Then an error message and an "Open in YouTube" action appear. | Audit 3.2 row 14 |
| FR-MED-003 | A "More classes" screen shall list videos newest first with paging, shall stop requesting when the last page is reached, and shall show an error row with Retry when a page fails. | Given 25 videos and a page size of 10, When the user scrolls to the end, Then 25 rows show once, no duplicates appear, and the loading indicator disappears. | D-7 |
| FR-MED-004 | Home shall show a "Latest audio" card with title, date and a play action for the most recent SoundCloud item. | Blocked by OQ-13 and OQ-37 (no account named, access method not investigated). | OQ-13, OQ-37 |
| FR-MED-005 | Audio shall play inside the app or open in the SoundCloud app or browser, as OQ-13 decides. If in-app, the player shall offer play, pause and seek and shall show an error with an "Open in SoundCloud" action when playback fails. | Blocked by OQ-13. | OQ-13 |
| FR-MED-006 | The app shall not hold a YouTube API key. The video list shall come from the backend (DEP-07). | Given a release build, When the compiled sources and resources are searched, Then no YouTube API key is present. Blocked by OQ-14 for the final decision. | OQ-14, NFR-012 |
| FR-MED-007 | The media list shall respect the pin and hide settings made in the CMS (FR-CMS-MED-003, FR-CMS-MED-004). | Given an item is hidden in the CMS, When the list refreshes, Then the item does not appear. | 9.4 |

### 4.6 Feature 6: Daily Quotes

**Current behaviour (observed).** No quote area on Home and no admin content source. The reusable `CustomImageLoader` exists (Audit 7.1 row 6, 3.2 row 3). The WhatsApp sample suggests a Hindi and English image pair with the Maharaj's name as a footer (Audit 6.4, single sample).

**Proposed behaviour.** An admin uploads a quote image and its associated text. The app shows today's quote on Home and opens it full-screen. The number of language variants and the display rule are not decided (OQ-04, OQ-06). This document does not decide them. Every requirement below is written so that it holds for one variant or several, and the variant rule is a clearly marked dependency.

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-QOT-001 | Home shall show a quote card with the published quote image and its associated text for the current date. | Given a quote published for today, When Home loads, Then the card shows its image and text. | OQ-23, AS-09 |
| FR-QOT-002 | "Current date" shall be evaluated in the time zone chosen in OQ-23. When no quote exists for the date, the app shall apply the fallback chosen in OQ-23 (candidates: hide the card, or show the most recent quote with its date). | Blocked by OQ-23. | OQ-23 |
| FR-QOT-003 | The image shall scale to the card width, keep its aspect ratio, show a placeholder while loading and an error placeholder on failure, and open a full-screen view on tap. | Given a slow network, When Home loads, Then the placeholder is visible until the image arrives. Given a broken image URL, Then the error placeholder and the text still show. | Audit 1.2 (`CustomImageLoader`) |
| FR-QOT-004 | If quote variants by language exist, the app shall show them by the rule chosen in OQ-04, and shall never show an empty variant. | Blocked by OQ-04. | OQ-04, OQ-06 |
| FR-QOT-005 | The quote text shall be readable as text (selectable and available to screen readers) and shall serve as the image's accessibility description. | Given a screen reader is on, When the quote card is focused, Then it reads the quote text. | NFR-032 |
| FR-QOT-006 | The app shall show the quote exactly as published and shall add no name or footer of its own. | Given a published quote, When the card is inspected, Then it contains only the CMS image and text. | Audit 6.4 |

### 4.7 Feature 7: Daily Activity / Announcements

**Current behaviour (observed).** No feed, no model, no urgent notice, no push handling. Updates exist only on external channels linked from Contact Us (Facebook, Instagram, YouTube, WhatsApp Channel) (Audit 7.1 row 7).

**Proposed behaviour.** An admin publishing system (9.3) feeds a Home section and a feed screen with five content types seen in the brief and the WhatsApp sample: travel or location update, class update, urgent notice, live link, and daily schedule. The WhatsApp sample is one screenshot and says nothing about volume or other types (AS-05).

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-ANN-001 | Home shall show a "Today" section with currently published, unexpired items, urgent first, then newest first, limited to a proposed 5 items, with a "View all" action. | Given 7 live items of which 1 is urgent, When Home loads, Then 5 rows show, the urgent item is first, and "View all" is present. | OQ-23, AS-20 |
| FR-ANN-002 | An announcements screen shall list published items grouped by date, filterable by type, with paging and pull-to-refresh. | Given items of 3 types, When the filter "Class update" is chosen, Then only those items show. | OQ-36 |
| FR-ANN-003 | An announcement detail screen shall show the fields of its type (table below) and any link. | Given an item of each type, When its detail opens, Then every field filled in the CMS is shown and empty optional fields are omitted. | 4.7.1 |
| FR-ANN-004 | A live urgent notice shall show as a banner at the top of Home until it expires or the user dismisses it. Dismissal is per device and does not hide a later urgent notice. | Given a live urgent notice, When Home loads, Then the banner shows above all sections. When dismissed, Then it stays hidden after restart unless the notice is edited and republished. Dismissal behaviour is proposed. | OQ-33, AS-20 |
| FR-ANN-005 | A live link item shall show title, date and a "Live now" tag while the CMS live flag is on, and shall open its link when tapped. YouTube links open in the in-app player. Any other host opens in the external browser. Only `https` links open. | Given the live flag on, When the item shows, Then the tag is visible. When the flag is turned off in the CMS, Then the tag is gone after the next refresh. Given an `http` or malformed link, Then nothing opens and a message is shown. | OQ-39, NFR-010 |
| FR-ANN-006 | A daily schedule item shall show its date and its rows (time range, session, location) in time order. | Given rows entered out of order, When the item shows, Then rows appear sorted by start time. | 4.7.1 |
| FR-ANN-007 | A travel or location update shall show title, location text, date (or date range) and details. The app shall not request or show the device user's own location for this feature. | Given an update, When it shows, Then location is the published text. No location permission is requested. | 4.7.1 |
| FR-ANN-008 | Expired items shall disappear from Home when their expiry time passes. Whether they remain in the announcements screen as history, and for how long, follows OQ-36. | Given an item that expires at 18:00, When Home is refreshed after 18:00, Then it is not in the Today section. History visibility is Blocked by OQ-36. | OQ-36 |
| FR-ANN-009 | Date and time shall be shown in the time zone chosen in OQ-23 using the existing date helpers in `UtilsCommon`. | Given a published time of 06:00 in the chosen zone, When viewed on a device set to another zone, Then the displayed time is the zone chosen in OQ-23 and the label says which zone. | AS-09, OQ-23 |
| FR-ANN-010 | Announcements shall be readable by guests (AS-15). | Given a guest, When Home loads, Then the section is shown. | AS-15, OQ-34 |

#### 4.7.1 Announcement content types and fields (proposed)

| Type | Required fields | Optional fields | Notes |
|---|---|---|---|
| Travel or location update | Title, location text, start date | End date, details | From the brief. Free text location. No map. |
| Class update | Title, details | Date and time, link | From the brief. |
| Urgent notice | Title, details | Link | May carry a push (section 10). Highest display priority. |
| Live link | Title, link (`https`), date | Live flag, details | From the WhatsApp sample (YouTube live URL, title, date, "Live now"). The flag is set by hand (OQ-39). |
| Daily schedule | Date, one or more rows of (start time, end time, session, location) | Note | From the WhatsApp sample (time range, session, location). |

### 4.8 Feature 8: Upcoming Yatra

**Current behaviour (observed).** Home lists yatras from `GET /admin/yatras?includeClosed=false` (image, name, date range). Tapping any tile calls `GET /admin/yatras/{id}` (result stored, not displayed) and opens `https://yatra.vaisnavaswami.com/` in an `InAppWebView` with no settings. The tapped yatra id does not change the URL. There is no way to open the website without the API list. A second URL `https://hhbavsm.org/yatra` exists only in an unused asset. Both URLs failed when fetched from the audit environment (HTTP 526 and DNS failure), and this was not investigated. Sources: Audit 3.2 row 12, 4.3 rows 3 and 4, 4.4, 4.5, 6.2, 8.6; `lib/modules/yatras/yatraDetails_view.dart:37-41`.

**Proposed behaviour.** Keep the yatra list. Add a direct "Yatra website" entry. Show the site in a hardened in-app WebView or an external browser, as the owner decides (OQ-29). The URL is configuration, not a hard-coded string (OQ-03). Yatra registration, payments and bills stay on the website (OQ-17).

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-YAT-001 | Home shall keep the "Upcoming Yatras" list from the existing API, with loading, empty, error and offline states. | Given the API fails, When Home loads, Then the section shows the error state with Retry instead of blank space. | D-9, Audit 3.2 row 3 |
| FR-YAT-002 | Home shall also offer a "Yatra website" entry that does not depend on the yatra list API. | Given the yatra list API is down, When the entry is tapped, Then the website opens. | OQ-03 |
| FR-YAT-003 | The target URL shall come from configuration managed in the CMS (FR-CMS-YAT-001). If the content API does not exist yet (DEP-01), the URL stays in the app build and changing it needs an app release. | Given a URL changed and published in the CMS, When the app is refreshed, Then the new URL is used (only where DEP-01 is available). | DEP-01, OQ-03 |
| FR-YAT-004 | Whether a tile opens one fixed page or a per-yatra page shall follow OQ-03. | Blocked by OQ-03. | OQ-03 |
| FR-YAT-005 | The link shall open in an in-app WebView or the external browser as configured (OQ-29). | Blocked by OQ-29. | OQ-29 |
| FR-YAT-006 | The WebView shall: load `https` only; keep navigation inside the allowed hosts; open any other host in the external browser; show a progress indicator; show an error page with "Retry" and "Open in browser" when loading fails; block pages with an invalid certificate and show a message; and let the Back action go back through WebView history before closing. | Given a link to a host outside the allow-list inside the page, When it is tapped, Then it opens in the external browser. Given loading fails, Then the error page appears. Given 3 pages visited, When Back is pressed twice, Then the first page shows and a third press closes the screen. | D-8, NFR-010 |
| FR-YAT-007 | The app shall not send the access token, phone number or any user data to the yatra website. | Given any WebView request, When it is inspected, Then it carries no `Authorization` header from the app and no user data in the URL. | NFR-014 |
| FR-YAT-008 | The allowed host list shall be set in CMS Settings (FR-CMS-SET-004). | Given a host removed from the list, When a page on that host is requested, Then it opens in the external browser. | 9.10 |

### 4.9 Feature 9: Donation portal entry point

**Current behaviour (observed).** Nothing in the repository mentions the portal (Audit 7.1 row 9). `url_launcher` with `LaunchMode.externalApplication` is already used for other links (`followUsOnSocialMedia.dart:140-145`).

**Portal facts (reference, owner-supplied; public page read only).** `https://my.vaisnavaswami.com/login` is titled "Sign in · HH Bhakti Ashraya Vaishnava Swami Maharaj". It signs in by mobile number with a 4-digit code by SMS or WhatsApp. Only numbers that have donated can sign in. No API or SSO evidence was found (Audit 6.2), so it is an external portal reached by a link (AS-03).

**Proposed behaviour.** One entry on Home that hands the devotee over to the portal. The app does not process, display, store or log donations, and does not pass identity data unless OQ-11 decides so.

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-DON-001 | Home shall show a donation entry (label to be approved) visible to guests and signed-in users. | Given a guest, When Home loads, Then the entry is visible. | AS-15, OQ-34 |
| FR-DON-002 | Tapping the entry shall open `https://my.vaisnavaswami.com/login` in the external browser or an in-app WebView as OQ-11 decides. The app shall add no query string, header, token or phone number. | Given the entry is tapped, When the opened request is inspected, Then it is exactly the configured URL with no added data. Browser mode is Blocked by OQ-11. | OQ-11, AS-03 |
| FR-DON-003 | Before opening, the app may show one line stating that the user is leaving the app and that sign-in is for numbers that have donated. The wording needs owner approval. | Given the line is enabled, When the entry is tapped, Then the line shows with Continue and Cancel. | OQ-11 |
| FR-DON-004 | If the link cannot be opened, the app shall show a message and offer to copy the link. | Given no handler for the link, When tapped, Then a message with a Copy action appears (today the existing link rows fail silently). | Audit 3.2 row 5 |
| FR-DON-005 | The URL shall be a CMS-managed configuration value (FR-CMS-YAT-002) that follows the same release caveat as FR-YAT-003. | Given the URL is changed and published, When the app is refreshed, Then the entry opens the new URL (only where DEP-01 exists). | DEP-01 |
| FR-DON-006 | Neither the app nor the CMS shall request, show, store or log donor, donation, AutoPay or payment data. | Given the data models of the app and the CMS, When reviewed, Then they hold no such field. | 11 |

### 4.10 Feature 10: Admin web panel (App CMS plus limited CRM)

**Current behaviour (observed).** The repository is a mobile app only. There is no `web/` folder and no admin code in `lib/`. The client calls `/admin/yatras` paths, which suggests an admin API for yatras exists. Whether an admin UI exists is not inspected, access required (Audit 7.1 row 10, 8.11). The existing Disciple Care Portal login page was read only (Audit 6.2). No integration or replacement is assumed (AS-04, OQ-12).

**Proposed behaviour.** A new browser-based panel with these modules: dashboard, quotes, announcements and activity, media, yatra and external links, lecture submissions with replies and moderation, notification management, users and roles, audit log and settings. A limited CRM covers account and workflow administration with least privilege. Each module is specified in section 9. The panel's technology and hosting are not decided (OQ-31).

General panel requirements:

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CMS-ACC-001 | Every page except sign-in shall require an authenticated admin user. | Given no session, When any panel URL is opened, Then the sign-in page shows. | NFR-013 |
| FR-CMS-ACC-002 | Each admin shall have an individual account. Shared accounts shall not be possible. The sign-in method follows OQ-31 and OQ-12. Sign-in shall lock after a proposed 5 failed attempts and shall end idle sessions after a proposed 30 minutes. Roles that can publish shall use a second factor if the owner approves. | Given 5 wrong passwords, When a sixth is tried, Then sign-in is refused with a lock message. Given 30 minutes idle, When the user acts, Then they are sent to sign-in. Method is Blocked by OQ-31. | OQ-12, OQ-31, AS-20 |
| FR-CMS-ACC-003 | Navigation shall show only the modules the signed-in role may use. The server shall also refuse any action the role may not do. | Given a Content Editor, When they call the publish endpoint directly, Then the server answers with an authorisation error and the item stays unpublished. | Section 7, NFR-013 |
| FR-CMS-ACC-004 | Every list shall have search, filter by status, sort and paging, and an empty state. | Given 120 items, When the list opens with a page size of 25, Then 25 rows and paging controls show. | Section 6 |
| FR-CMS-ACC-005 | Editors shall see a warning before leaving a form with unsaved changes. Saving an item that another user changed meanwhile shall be refused with a conflict message and no data loss. | Given two users editing one draft, When the second saves after the first, Then a conflict message shows and the second user's text is kept on screen. | NFR-007 |
| FR-CMS-ACC-006 | The Content Editor shall be able to preview a draft in the app's layout (quote card, announcement row, detail) before submitting it for review. | Given a draft quote, When Preview is opened, Then the card appears with the draft image and text in the app's card proportions. The preview is not validated against Stitch. | AS-02 |
| FR-CMS-ACC-007 | Every state change, publication and permission change shall be written to the audit log (9.9). | Given any listed action, When it completes, Then one audit entry exists for it. | 9.9 |
| FR-CMS-ACC-008 | The panel shall reuse the app's colour tokens (`ColorConstant`, `AppTheme`) and Material look, and shall work on desktop and tablet widths. Phone width is best effort unless OQ-27 says otherwise. | Given a desktop width of 1280 px, When any screen opens, Then it renders without horizontal scrolling. Colours match the app tokens. | OQ-27, NFR-050 |

## 5. Non-functional requirements

NFR IDs are grouped in blocks of ten by category (performance 001 to 009, security 010 to 019, privacy 020 to 029, accessibility and localisation 030 to 039, compatibility 040 to 049, design and architecture 050 to 059, quality 060 to 069, offline 070 to 079, operations 080 to 089). Gaps between numbers are intentional. All numeric targets marked "proposed" are drafting defaults (AS-20, OQ-38).

| ID | Category | Requirement | Acceptance criteria | References |
|---|---|---|---|---|
| NFR-001 | Performance | On a mid-range Android phone on a 4G connection, Home shall show its first content within a proposed 4 seconds from the Home screen appearing, and within a proposed 2 seconds when cached content exists. | Given the stated device and network profile, When Home opens 10 times, Then the median first-content time is within the target. | OQ-38 |
| NFR-002 | Performance | A published item shall be visible in the app within a proposed 60 seconds of its publish time on the next open or refresh. Content endpoints shall use a stale time no greater than a proposed 60 seconds, replacing the current 5-minute cache for them. | Given an item published at T, When the app is refreshed at T plus 60 s, Then the item is shown. | Audit 4.2, 8.12 |
| NFR-003 | Performance | A notification shall be handed to the push provider within a proposed 60 seconds of the triggering publication. Delivery to the device is best effort and not guaranteed. | Given a published urgent notice with push on, When the notification log is read, Then the entry shows "sent to provider" within the target. | OQ-07 |
| NFR-004 | Performance | CMS lists shall load the first page within a proposed 3 seconds with 1,000 records. | Given 1,000 records, When a list opens, Then the first page renders within the target. | AS-20 |
| NFR-005 | Performance | Images shall be cached on the device so that viewing the same image again makes no network request while the cache entry is valid. | Given a quote image already viewed, When Home is reopened offline, Then the image still shows. | Audit 1.3 (`cached_network_image`) |
| NFR-006 | Reliability | The failure of one Home section shall not stop other sections from showing. | See FR-NAV-004. | FR-NAV-004 |
| NFR-007 | Reliability | Create operations from the app (lecture submission, sadhana submit) shall be safe to retry: one user action produces one record. CMS saves shall detect conflicting edits. | Given the same submit request is sent twice with the same request key, When the records are counted, Then there is one. | FR-LEC-003, FR-CMS-ACC-005 |
| NFR-008 | Reliability | The availability target of the content API, the notification service and the CMS shall be set by the backend owner. | Blocked by OQ-08. | OQ-08 |
| NFR-009 | Reliability | CMS and submission data shall be backed up, and a restore shall be tested before launch. | Given a backup, When a restore is run on a test environment, Then the records match. | OQ-08, OQ-10 |
| NFR-010 | Security | All app, WebView and CMS traffic shall use TLS. Links opened by the app shall be `https`. Certificate errors shall block loading. | Given an `http` link or an invalid certificate, When opened, Then the load is refused and a message shows. | FR-YAT-006, FR-ANN-005 |
| NFR-011 | Security | Access and refresh tokens shall be kept in the platform secure store, not in plain `SharedPreferences`. Choosing the storage package is an implementation decision outside this document. | Given a signed-in device, When the app's preference file is read, Then it holds no token. | Audit 5.2, 8.12 |
| NFR-012 | Security | No third-party API key shall be in the client or in the repository. The YouTube feed shall be read through the backend. The existing keys in the source are tracked in ACT-02 and are not repeated here. | Given a release build and the repository, When searched, Then no YouTube key is found. | OQ-14, ACT-02, Audit 8.3 |
| NFR-013 | Security | Every API and CMS action shall be authorised on the server for the caller's role. The default is deny. | Given a call with the wrong role, When it reaches the server, Then it is refused and logged. | Section 7 |
| NFR-014 | Security | App logs, server logs and analytics shall not contain phone numbers, OTP codes, tokens, lecture submission or reply text, or sadhana content. Existing `print` calls that write the phone number and OTP shall not remain in release builds. | Given a release build, When a login and a submission are made, Then the device and server logs contain none of those values. | Audit 8.12 |
| NFR-015 | Security | The CMS shall apply the session and lockout rules in FR-CMS-ACC-002. | See FR-CMS-ACC-002. | FR-CMS-ACC-002 |
| NFR-016 | Security | User text shall be shown as plain text in the app and the CMS. Any HTML or rich text in CMS content shall be sanitised before it is stored or shown. | Given a submission containing a script tag, When shown in the app and the CMS, Then it appears as text and does nothing. | Audit 1.3 (`flutter_html` declared, unused) |
| NFR-017 | Security | Uploads shall be limited to image types and a size chosen in settings (proposed: JPEG, PNG and WebP, up to 2 MB), checked on the server by content and not by file name only, and stripped of location metadata. | Given a renamed non-image file, When uploaded, Then it is refused. Given a photo with GPS data, When stored, Then the stored copy has none. | OQ-38 |
| NFR-018 | Security | The server shall rate-limit OTP requests, OTP verification and submissions. Limits are set by the backend owner. | Blocked by OQ-08. | OQ-08 |
| NFR-020 | Privacy | The app and CMS shall collect only the data a requirement needs. | Given the data models, When reviewed against this document, Then no field exists without a requirement. | OQ-25 |
| NFR-021 | Privacy | Retention periods for submissions, replies, sadhana reports, audit entries and device tokens shall be set by the owner and enforced by scheduled deletion. | Blocked by OQ-10. | OQ-10 |
| NFR-022 | Privacy | A privacy notice and terms shall be reachable from the login sheet and Profile. | See FR-AUTH-009. | OQ-25 |
| NFR-023 | Privacy | Push notification text shall be generic and shall not contain submission text, reply text, sadhana content or the devotee's name. | See FR-NTF-002. | FR-NTF-002 |
| NFR-024 | Privacy | Access to lecture submission text, reply drafts and any sadhana content shall be limited to the roles in section 7. Each view of a submission by an admin shall be written to the audit log. | Given an admin opens a submission, When the audit log is read, Then a "viewed" entry exists with the admin, the item id and the time. | Section 7, 9.9 |
| NFR-030 | Accessibility | Layouts shall stay usable when the system font size is raised to a proposed 200%. | Given the largest system font, When Home and the submission form open, Then no text is cut off and every action is reachable. | AS-20 |
| NFR-031 | Accessibility | Text and controls shall meet a contrast ratio of at least a proposed 4.5 to 1 against their background in light and dark themes. | Given the screens, When measured, Then each text and icon pair meets the ratio. | Audit 8.9 |
| NFR-032 | Accessibility | Icons, images and buttons shall have labels for screen readers. | Given a screen reader, When each new screen is traversed, Then every control is announced with a meaningful name. | FR-QOT-005 |
| NFR-033 | Accessibility | Touch targets shall be at least a proposed 48 by 48 logical pixels. | Given the new screens, When measured, Then each target meets the size. | AS-20 |
| NFR-034 | Localisation | Devanagari text shall render correctly in the app and the CMS wherever Hindi content is allowed. | Blocked by OQ-04 and OQ-06. When answered: Given Hindi text, When shown, Then no characters are missing or broken. | OQ-04, OQ-06 |
| NFR-035 | Localisation | If more than one UI language is required, user-facing strings shall be held in resource files and not in widget code. | Blocked by OQ-06. | OQ-06 |
| NFR-040 | Compatibility | The app shall support Android devices at the minimum SDK defined by the Flutter Gradle plugin used by the project. | Given a device at the minimum level, When the app is installed, Then Home loads. | Audit 1.1 |
| NFR-041 | Compatibility | iOS support shall be claimed only after Firebase and APNs setup is done and tested. | Blocked by OQ-15. | OQ-15, AS-08 |
| NFR-042 | Compatibility | The CMS shall work in the current and previous major versions of Chrome, Edge, Firefox and Safari (proposed). | Given each browser, When the main flows run, Then they pass. | AS-20, OQ-31 |
| NFR-043 | Compatibility | New API fields shall be added in a way that older installed app versions keep working, and the API shall be able to report that an app version is too old. | Given a build from before the change, When the new API is live, Then Home still loads. | DEP-01 |
| NFR-050 | Design | New app screens shall use `ColorConstant` and `AppTheme` tokens and the shared widgets `AppScaffoldChild`, `AppBottomSheet` and `CustomImageLoader`. The CMS shall use the same palette and Material look. | Given a new screen, When its colours are traced, Then each comes from a token. | Audit 6.5 |
| NFR-051 | Architecture | New app code shall follow the existing structure: GetX controllers, `lib/modules/<feature>/` folders, `ApiManager`, `ApiGenerator`, `ApiTaskCode` and `ResponseParser`, and named routes. | Given a new feature, When its folder is reviewed, Then it follows these conventions. | Audit 1.2 |
| NFR-052 | Design | New screens shall add no new hard-coded colour literals. Consolidating the existing four purples is a separate item. | Given a new screen, When searched for `Color(0x`, Then no literal is found. | Audit 8.9 |
| NFR-060 | Quality | Each functional requirement shall be verifiable from its acceptance criteria. The only existing test is a template test that is expected to fail, and repairing it is a separate item. | Given any FR, When a tester follows its criteria, Then a pass or fail result can be recorded without interpretation. | Audit 1.4 |
| NFR-070 | Offline | The last successfully loaded Home content shall be kept across launches and shown with an "offline" notice when there is no connection. | Blocked by OQ-26. | OQ-26 |
| NFR-080 | Operations | The content API, the notification service and the CMS shall have error monitoring and an alert route owned by the backend owner. | Blocked by OQ-08. | OQ-08 |

## 6. Screen states: loading, empty, error, offline

**Observed baseline.** Home has none of these states, the OTP and login sheets show no loading state, and the offline hook is empty (D-9, Audit 5.4, 8.7). The repository has no pattern to copy. The patterns below are proposed and reuse existing parts: `CircularProgressIndicator`, the `no_data_img.webp` and `placeholder.png` assets, and the snackbar and toast helpers in `UtilsCommon` (Audit 3.3).

**Proposed common rules.**

- Loading: a progress indicator in the section or screen. Never a blank area.
- Empty: the no-data image (or an icon) plus one line of text. For Home sections, the "hide or show fallback" rule per section is below.
- Error: a short message plus a Retry action. The message comes from the server when one is given, and is never the text "null".
- Offline: when `ConnectivityService.isConnected` is false, a non-blocking banner "You are offline" on the screen, cached content if it exists (OQ-26), and Retry when connectivity returns.
- Retry never loses typed input.

### 6.1 Mobile app

| Screen or section | Loading | Empty | Error | Offline |
|---|---|---|---|---|
| Home: urgent banner | None (hidden until data arrives) | Hidden | Hidden, no message | Last cached banner if still before expiry (OQ-26), else hidden |
| Home: daily quote | Card-sized placeholder | Per OQ-23 (hide, or show latest with its date) | Message with Retry inside the card | Cached quote with offline notice (OQ-26), else error state |
| Home: Today | Three row placeholders | "Nothing posted for today." | Message with Retry | Cached rows (OQ-26), else error state |
| Home: latest class and audio | Card placeholders | Card hidden if the source has no item | Message with Retry | Thumbnails from cache, play disabled with message |
| Home: Upcoming Yatras | Tile placeholders | "No upcoming yatras." | Message with Retry (today: nothing shown) | Cached list (OQ-26), else error state |
| Yatra website (WebView) | Progress bar | Not applicable | Error page with Retry and "Open in browser" | Error page, text "You are offline" |
| Donation entry | None | Hidden if no URL is configured | Message with Copy link (FR-DON-004) | Opens the external browser, which shows its own offline page |
| Login sheet | Button progress | Not applicable | Server message under the field | "No internet connection" message |
| OTP sheet | Verify and Resend progress | Not applicable | Inline message (FR-AUTH-006) | "No internet connection" message |
| Profile | Field placeholders | Not applicable | Message with Retry | Read-only cached values if any, Save disabled |
| Sadhana form and history | Placeholder rows | History: "No reports yet." | Message with Retry, draft kept | Form usable, Submit shows offline message (FR-SAD-010) |
| Lecture: new submission | Send progress | Not applicable | Message, text kept | Text kept, Send shows offline message |
| Lecture: My submissions and detail | Placeholder rows | "You have not sent any submissions." | Message with Retry | Cached list if any (OQ-26) |
| Announcements feed and detail | Placeholder rows | "No announcements." | Message with Retry | Cached rows (OQ-26) |
| Media list | Placeholder rows | "Nothing to show yet." | Row-level Retry (FR-MED-003) | Thumbnails from cache, play disabled |
| Push permission denied | Not applicable | Not applicable | Profile shows "Notifications are off" with a link to system settings | Not applicable |

### 6.2 Admin CMS

| Screen | Loading | Empty | Error | Offline or connection lost |
|---|---|---|---|---|
| Any list | Table skeleton | "No items match." plus a "Clear filters" action | Message with Retry | Banner "Connection lost. Changes are not saved." |
| Any editor | Field skeleton | Not applicable | Field-level messages, form-level message on save failure, entered data kept | Save disabled with the banner, unsaved warning stays on |
| Image upload | Progress bar | Not applicable | Reason (type, size, content check) | Upload fails with Retry |
| Dashboard | Card skeletons | Cards show 0 | Per-card error with Retry | Banner |
| Lecture queue | Table skeleton | "No submissions in this status." | Message with Retry | Banner |
| Conflict on save | Not applicable | Not applicable | "This item changed. Review the latest version." with both versions viewable | Not applicable |

## 7. Roles and permission matrix

### 7.1 Principle

Least privilege. A role gets only the actions it needs, and no role gets donor or payment data, because the system holds none (FR-DON-006). The roles below are a drafting proposal. The owner has not named roles (OQ-09). A person may hold more than one role only if CMS Settings allow it (AS-18). The server enforces every row (NFR-013).

### 7.2 App roles (observed and proposed)

| Role | Observed today | Proposed |
|---|---|---|
| Guest | Can open Home, YouTube, yatra website and Contact Us. Blocked from tab 2. | Same, plus the new Home sections (quote, announcements, media, yatra entry, donation entry) (AS-15). Blocked from Profile, Sadhana and Lecture Understanding. |
| Devotee (signed in) | Signed-in state exists. The server `role` value is not read by the UI. | Everything a guest can do, plus Profile, Weekly Sadhana Report, Lecture Understanding and notification preferences, on their own data only. |

### 7.3 Admin roles (proposed)

| Code | Role | Purpose | Sees lecture and sadhana text |
|---|---|---|---|
| SA | Super Admin | Manages admin users, roles, settings and the audit log. Does not work on content. | No |
| CE | Content Editor | Drafts quotes, announcements, media configuration and link configuration. Submits them for review. | No |
| CA | Content Approver | Reviews, approves, schedules, publishes, expires and archives content. Manages notifications. | No |
| LT | Lecture Team Member | Triage, assignment and closing of lecture submissions. Drafts replies. | Lecture text: yes. Sadhana: no |
| RV | Reply Verifier | Guru Maharaj or an explicitly authorised representative. Verifies, publishes and withdraws replies. | Lecture text: yes. Sadhana: no |
| SU | Support Agent (CRM) | Devotee account administration and workflow tracking, using metadata only. | No |

Sadhana report content is visible to no admin role until OQ-21 names roles (AS-19).

### 7.4 Permission matrix (admin roles)

Legend: Y = allowed. V = view only. M = metadata only (status, dates, counts, assignee, never text). "-" = not allowed. A star means a condition applies, given in the note column.

| # | Action | SA | CE | CA | LT | RV | SU | Note |
|---|---|---|---|---|---|---|---|---|
| 1 | View dashboard | V | V | V | V | V | V | Each role sees only the cards for its modules (FR-CMS-DSH-002) |
| 2 | View content lists and items (quotes, announcements, media, links) | V | Y | Y | - | - | - | |
| 3 | Create and edit a draft | - | Y | Y | - | - | - | |
| 4 | Delete a draft | - | Y* | Y | - | - | - | CE only own drafts |
| 5 | Submit a draft for review | - | Y | Y | - | - | - | |
| 6 | Approve or reject | - | - | Y* | - | - | - | Not own item when "separate approver" is on (AS-18, OQ-30) |
| 7 | Schedule or publish | - | - | Y* | - | - | - | Same condition as row 6 |
| 8 | Publish an urgent notice | - | - | Y* | - | - | - | Roles allowed are Blocked by OQ-07 and OQ-30 |
| 9 | Change a published link (yatra, donation) | - | - | Y* | - | - | - | CE may draft. Only CA publishes. Always audited |
| 10 | Unpublish, expire early, archive, restore to draft | - | - | Y | - | - | - | |
| 11 | View content item history | V | V | V | - | - | - | |
| 12 | View lecture submission text | - | - | - | Y | Y | - | Each view is audited (NFR-024) |
| 13 | View lecture submission metadata | M | - | - | Y | Y | M | |
| 14 | Assign, triage, close a submission | - | - | - | Y | Y | - | |
| 15 | Draft a reply | - | - | - | Y | Y | - | |
| 16 | Verify and publish a reply | - | - | - | - | Y | - | Authorship rule in 4.4 |
| 17 | Withdraw or edit a published reply | - | - | - | - | Y | - | Rules are Blocked by OQ-05 |
| 18 | View notification log | V | - | Y | - | - | M | |
| 19 | Resend failed or cancel scheduled notification | - | - | Y | - | - | - | |
| 20 | Edit system notification templates | - | - | Y | - | - | - | Approval per OQ-30 |
| 21 | View admin user list | Y | - | - | - | - | - | |
| 22 | Invite, disable admin user, assign role | Y | - | - | - | - | - | Cannot remove the last active SA |
| 23 | Look up devotee account (masked) | - | - | - | - | - | Y | |
| 24 | Disable or enable devotee account, revoke sessions | - | - | - | - | - | Y | |
| 25 | Track account data requests | - | - | - | - | - | Y | Status only, no content (FR-CRM-006) |
| 26 | View sadhana report content | - | - | - | - | - | - | No role until OQ-21 |
| 27 | View donor, donation or payment data | - | - | - | - | - | - | Not held by the system |
| 28 | View audit log | Y | - | - | - | - | - | |
| 29 | Export audit log | Y | - | - | - | - | - | The export is itself logged |
| 30 | Change settings (9.10) | Y | - | - | - | - | - | |
| 31 | Configure reply attribution labels | Y* | - | - | - | - | - | Owner sign-off needed (OQ-05) |

## 8. Content types, lifecycle and workflows

### 8.1 Content types

| Content type | Created by | Approval step | Shown to | Push possible | Retention |
|---|---|---|---|---|---|
| Daily quote (image and text, variants per OQ-04) | CE, CA | Yes (AS-18) | Guests and devotees | No | OQ-36 |
| Announcement: travel or location update | CE, CA | Yes | Guests and devotees | Optional | OQ-36 |
| Announcement: class update | CE, CA | Yes | Guests and devotees | Optional | OQ-36 |
| Announcement: urgent notice | CE, CA | Yes | Guests and devotees | Yes | OQ-36 |
| Announcement: live link | CE, CA | Yes | Guests and devotees | Optional | OQ-36 |
| Announcement: daily schedule | CE, CA | Yes | Guests and devotees | Optional | OQ-36 |
| Media source configuration, pinned or hidden item | CE, CA | Yes | Guests and devotees (effect only) | No | Not applicable |
| Link configuration (yatra website, donation portal) | CE, CA | Yes, publish by CA only | Guests and devotees (effect only) | No | Not applicable |
| Lecture submission | Devotee | No (moderation instead) | Submitter, LT, RV | No | OQ-10 |
| Lecture reply | LT, RV | Yes (verification by RV) | Submitter | Yes (reply published) | OQ-10 |
| Weekly sadhana report | Devotee | No | Author, roles per OQ-21 | Reminder only if OQ-21 | OQ-10 |
| Notification event | System, from content | Follows its source item | Targeted devices | Not applicable | OQ-10 |
| Admin user | SA | Not applicable | SA | No | OQ-10 |
| Audit entry | System | Not applicable | SA | No | OQ-10 |

### 8.2 Content lifecycle (quotes, announcements, media and link configuration)

States: **Draft**, **In review**, **Approved**, **Scheduled**, **Published**, **Expired**, **Archived**. A reviewer may also send an item back with a reason (**Rejected**, which returns to Draft). The approval step can be switched off per content type in Settings if the owner allows (OQ-30).

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> InReview: submit (CE, CA)
    InReview --> Draft: reject with reason (CA)
    InReview --> Approved: approve (CA)
    Approved --> Scheduled: schedule (CA)
    Approved --> Published: publish now (CA)
    Scheduled --> Published: publish time reached (system)
    Scheduled --> Draft: cancel schedule (CA)
    Published --> Expired: expiry time reached (system)
    Published --> Archived: unpublish and archive (CA)
    Expired --> Archived: archive (CA)
    Archived --> Draft: restore as copy (CA)
    Draft --> [*]: delete draft (CE own, CA)
```

| Transition | Who may do it | Rule |
|---|---|---|
| Draft to In review | CE, CA | Required fields complete, validation passes |
| In review to Draft (reject) | CA | A reason is required. Not allowed on own item when "separate approver" is on |
| In review to Approved | CA | Not the item's creator when "separate approver" is on (AS-18) |
| Approved to Scheduled or Published | CA | Publish time and optional expiry time set. An expiry before publish time is refused |
| Scheduled to Published, Published to Expired | System | At the stored time, evaluated in the time zone from OQ-23 |
| Published to Archived (early pull-down) | CA | Reason required. The item leaves the app on the next refresh (NFR-002) |
| Archived to Draft | CA | Creates a new draft copy. The archived record is not changed |
| Delete | CE (own drafts), CA | Only drafts. Published items are archived, never deleted |

### 8.3 Lecture submission and reply lifecycle

Submission states: **New**, **In review** (assigned), **Reply drafted**, **Awaiting verification**, **Reply published**, **Closed without reply** (reason recorded), and for a published reply **Withdrawn**. What the devotee sees for the last two is OQ-32 and OQ-05.

| Transition | Who may do it | Rule |
|---|---|---|
| New to In review | LT, RV | Assigns the item to a person. Each view is audited |
| In review to Reply drafted | LT, RV | Reply text saved as a draft. One editor at a time |
| Reply drafted to Awaiting verification | LT, RV | Submitted to the verifier |
| Awaiting verification to Reply published | RV | The verifier records the attribution label, then verifies and publishes. The verifier's identity and time are stored with the reply. Publishing triggers one notification (FR-NTF-001) |
| Awaiting verification to Reply drafted | RV | Sent back with a reason |
| In review to Closed without reply | LT, RV | Reason from a fixed list in Settings. Devotee display per OQ-32 |
| Reply published to Withdrawn, or edited | RV | Blocked by OQ-05. An edit keeps the earlier version in the history |

### 8.4 Diagram 2: lecture submission, moderation, reply, highlight and notification

```mermaid
sequenceDiagram
    autonumber
    actor Dev as Devotee
    participant App as Mobile app
    participant API as Backend API (dependency)
    participant CMS as Admin CMS
    actor LT as Lecture team (LT)
    actor RV as Reply verifier (RV)
    participant Push as Notification service (FCM)

    Dev->>App: Open Lecture Understanding, write what was understood
    App->>App: Validate text and length
    App->>API: Send submission (one request key)
    API-->>App: Submission id, status Submitted
    App-->>Dev: Shows item in My submissions
    API->>CMS: New item in moderation queue
    LT->>CMS: Open item (view is audited), assign
    alt Reply will be given
        LT->>CMS: Draft reply, send for verification
        RV->>CMS: Review reply, choose attribution label
        alt Verified
            RV->>CMS: Verify and publish
            CMS->>API: Reply published, unread for submitter
            API->>Push: One generic notification for the submitter
            Push-->>Dev: "You have a new reply" (no text of submission or reply)
            Dev->>App: Tap notification
            App->>API: Fetch submission and reply
            App-->>Dev: Detail opens, row highlighted until opened
        else Sent back
            RV->>CMS: Return to draft with reason
        end
    else No reply will be given
        LT->>CMS: Close without reply, record reason
        Note over App,Dev: What the devotee sees is OQ-32
    end
```

### 8.5 Diagram 3: admin content publication to the app dashboard and feed

```mermaid
flowchart LR
    CE["Content Editor or Approver: create draft, preview"] --> Sub["Submit for review"]
    Sub --> Rev{"Content Approver: review"}
    Rev -- "reject with reason" --> CE
    Rev -- "approve" --> Pub{"Publish now or schedule?"}
    Pub -- "schedule" --> Sch["Scheduled: waits for publish time"]
    Pub -- "now" --> Live["Published"]
    Sch -- "publish time reached" --> Live
    Live --> Store["Content API and media storage (dependency DEP-01, DEP-06)"]
    Store --> Fetch["App fetches on open and on refresh"]
    Fetch --> Home["Home sections: banner, quote, Today, media, yatra, donation"]
    Fetch --> Feed["Announcements feed"]
    Live -- "push enabled" --> Notif["Notification service (FCM)"]
    Notif --> Device["Device notification, tap opens the item"]
    Live -- "expiry time reached" --> Exp["Expired: leaves Home"]
    Exp --> Arch["Archived by Content Approver"]
    Live -- "early pull-down" --> Arch
    Live --> Audit["Audit log entry for every transition"]
```

Whether published content reaches the app without an app release depends on DEP-01 (13). The app already reads the yatra list from the backend at runtime (Audit 4.3), so runtime content is an established pattern, but this document does not assume the backend can host the new content types (OQ-08).

## 9. CMS modules

All modules sit behind sign-in (FR-CMS-ACC-001). Who may do what is fixed by the matrix in 7.4. Lifecycles are in 8.2 and 8.3. Every action in this section is written to the audit log (FR-CMS-ACC-007). Layouts are "not validated against Stitch" (AS-02).

Editing a published item (all content modules): the Content Editor or Approver creates a draft revision. The published version stays live until the revision is approved and published. Live-flag changes on a live link and early pull-down are the only changes that do not need a new approval (FR-CMS-ANN-003).

### 9.1 Dashboard

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CMS-DSH-001 | The dashboard shall show, per content module, the number of items in each state (Draft, In review, Scheduled, Published, Expired). | Given 2 drafts and 1 published quote, When the dashboard opens, Then the quote card shows Draft 2 and Published 1. | 8.2 |
| FR-CMS-DSH-002 | The dashboard shall show only the cards for the modules the role may use (matrix row 1). | Given a Support Agent, When the dashboard opens, Then only account and workflow cards show. | 7.4 |
| FR-CMS-DSH-003 | The dashboard shall list items waiting for approval, oldest first, and mark urgent notices. | Given 3 items in review, When the Approver opens the dashboard, Then they are listed oldest first and an urgent one is marked. | 8.2 |
| FR-CMS-DSH-004 | The dashboard shall warn when no quote is published or scheduled for tomorrow and when no daily schedule is published or scheduled for today. | Given no quote for tomorrow, When the dashboard opens, Then a warning names the missing date. The rule's time zone is OQ-23. | OQ-23 |
| FR-CMS-DSH-005 | For roles allowed to see the lecture queue, the dashboard shall show submission counts per status and the age of the oldest open item. The Support Agent sees the same numbers and no text. | Given 4 New and 2 In review, When LT opens the dashboard, Then both counts and the oldest age show. | 8.3 |
| FR-CMS-DSH-006 | The dashboard shall show notifications sent and failed in the last 7 days as totals. | Given 10 sent and 1 failed, When the Approver opens the dashboard, Then both totals show. | 9.7 |
| FR-CMS-DSH-007 | The dashboard shall not show lecture text, sadhana content, phone numbers or any personal field. | Given any role, When the dashboard is inspected, Then no such value is present. | NFR-024 |

### 9.2 Quotes

Fields (proposed): image (required), associated text (required), display date (required), optional expiry time, status, created and updated by and time, variant data per OQ-04.

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CMS-QOT-001 | The editor shall create a quote with an image, associated text and a display date. | Given an image, text and date, When saved, Then a Draft quote exists. Given any of the three missing, Then saving for review is refused with a field message. | 4.6 |
| FR-CMS-QOT-002 | Image upload shall accept only the types and size set in Settings (proposed: JPEG, PNG, WebP, up to 2 MB) and shall show the image after upload. | Given a 3 MB image, When uploaded, Then it is refused with the reason. | NFR-017, OQ-38 |
| FR-CMS-QOT-003 | The text shall have a length limit set in Settings (proposed 500 characters) with a counter. | Given 501 characters, When saving, Then a message shows. | AS-20 |
| FR-CMS-QOT-004 | The system shall warn when two quotes target the same display date (and the same variant when OQ-04 applies) and shall refuse to publish both as the active quote for one date. | Given two approved quotes for one date, When the second is scheduled, Then a conflict message names the first. | OQ-04 |
| FR-CMS-QOT-005 | Language variants, their number and the display rule shall be built as OQ-04 decides. | Blocked by OQ-04. | OQ-04, OQ-06 |
| FR-CMS-QOT-006 | Replacing the image of a published quote shall create a revision and keep the earlier image in the history. | Given a published quote, When the image is replaced, Then the live quote is unchanged until approval and the history lists both images. | 9 intro |
| FR-CMS-QOT-007 | Quote actions shall follow the lifecycle in 8.2 and the roles in 7.4. | Given a Content Editor, When they try to approve, Then the action is not available. | 7.4, 8.2 |

### 9.3 Announcements and activity

Types and fields are in 4.7.1.

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CMS-ANN-001 | The editor shall create an item by choosing one of the five types and filling the fields for that type. | Given type "Daily schedule", When the form opens, Then date, schedule rows and note are offered. Given "Live link", Then title, link, date, live flag and details are offered. | 4.7.1 |
| FR-CMS-ANN-002 | The schedule editor shall allow adding, removing and reordering rows, and shall require each row to have a start time, an end time later than the start, a session and a location. | Given an end time before the start, When saved, Then a row-level message shows. | 4.7.1 |
| FR-CMS-ANN-003 | An Approver shall be able to switch the live flag of a published live link on or off without a new approval, and the change shall be audited. The app shows the change on its next refresh. | Given a live item, When the flag is switched off, Then the "Live now" tag is gone after the next app refresh and an audit entry exists. | FR-ANN-005, OQ-39 |
| FR-CMS-ANN-004 | Every item shall have a publish time and may have an expiry time. An urgent notice shall require an expiry time. | Given an urgent notice without expiry, When submitted for review, Then it is refused. | FR-ANN-004 |
| FR-CMS-ANN-005 | A push option shall be available on every type, with the default off, and shall be allowed only where the content type table in 8.1 says so. Turning it on adds the item to the notification log when published. | Given push on for an urgent notice, When the item is published, Then a notification event is created (section 10). | Section 10, OQ-07 |
| FR-CMS-ANN-006 | Links shall be `https` only. A link to a host outside the allow-list in Settings shall show a warning to the editor and to the Approver. | Given an `http` link, When saved, Then it is refused. Given a host outside the list, Then a warning shows. | NFR-010 |
| FR-CMS-ANN-007 | The editor shall be able to create a new daily schedule from a copy of an earlier one. | Given yesterday's schedule, When "Copy" is used, Then a new Draft with the same rows and a blank date is created. | 4.7.1 |
| FR-CMS-ANN-008 | Title and detail text shall have length limits set in Settings and shall be plain text. | Given text with markup, When shown, Then it displays as text. | NFR-016 |
| FR-CMS-ANN-009 | The module shall not post to, read from or copy content to or from the WhatsApp Channel. | Given the module, When reviewed, Then no WhatsApp integration exists. Whether a copy-ready export is wanted is OQ-24. | AS-05, OQ-24 |

### 9.4 Media

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CMS-MED-001 | The Super Admin or an Approver shall configure the YouTube source (channel or playlist, and the "classes" rule) with no API key shown or typed in the CMS. | Given the source saved, When the page is inspected, Then no key is displayed. The rule is Blocked by OQ-14. | OQ-14, NFR-012 |
| FR-CMS-MED-002 | An Approver shall configure the SoundCloud source (account or playlist). | Blocked by OQ-13 and OQ-37. | OQ-13, OQ-37 |
| FR-CMS-MED-003 | An editor shall be able to pin one item as the "Latest class" or "Latest audio" for a period, subject to approval. | Given a pinned item with an end date, When the end date passes, Then the card returns to the newest item. | FR-MED-001 |
| FR-CMS-MED-004 | An editor shall be able to hide an item from the app, subject to approval. | Given a hidden item, When the app refreshes, Then the item is not listed. | FR-MED-007 |
| FR-CMS-MED-005 | The module shall show the time of the last successful source fetch and the last error. | Given a failed fetch, When the page opens, Then the time of the last success and the error text show. | DEP-07 |

### 9.5 Yatra links and configuration

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CMS-YAT-001 | The module shall hold a "Yatra website" link record: label, `https` URL, display mode (in-app or external, per OQ-29), active flag, and scope (one page for all yatras, or per yatra, per OQ-03). | Given a saved record, When the app refreshes, Then FR-YAT-003 applies. Display mode and scope are Blocked by OQ-29 and OQ-03. | OQ-03, OQ-29 |
| FR-CMS-YAT-002 | The module shall hold a "Donation portal" link record with the URL `https://my.vaisnavaswami.com/login` as the initial value, plus label and display mode (per OQ-11). | Given the record, When opened by the app, Then FR-DON-002 applies. | OQ-11 |
| FR-CMS-YAT-003 | A URL shall be `https`, shall contain no user name or password, and shall be checked against the allow-list in Settings. | Given `https://user:pw@host/`, When saved, Then it is refused. | NFR-010 |
| FR-CMS-YAT-004 | A "Test link" action shall open the URL in a new browser tab with a notice that the destination is outside the CMS. | Given a draft link, When Test is used, Then a new tab opens. | |
| FR-CMS-YAT-005 | Publishing a changed link shall be done only by the Approver, with a reason, and the previous URL shall stay in the history so it can be restored as a draft. | Given a changed donation URL, When a Content Editor submits it, Then only an Approver can publish it, and the history shows the old URL. | 7.4 row 9 |
| FR-CMS-YAT-006 | The module shall not edit yatra names, dates, registrations or payments. Those stay with the existing yatra backend. | Given the module, When reviewed, Then no such field exists. | OQ-08, OQ-12, OQ-17 |

### 9.6 Lecture submissions, replies and moderation

Authorship rule from 4.4 applies: replies are manually authored and verified by Guru Maharaj or an explicitly authorised representative, and the system never fills in or implies Guru Maharaj's name.

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CMS-LEC-001 | A queue shall list submissions with id, submitted time, status, assignee, age and whether a reply exists, filterable by status, assignee and date, and sorted oldest first by default. | Given 30 submissions, When the queue opens, Then they list oldest first with the stated columns. | 8.3 |
| FR-CMS-LEC-002 | Opening an item shall show the full submission text to LT and RV only, and shall write a "viewed" audit entry. | Given a Support Agent, When they request the item, Then the server refuses. Given LT, Then the text shows and the audit entry exists. | NFR-024 |
| FR-CMS-LEC-003 | LT and RV shall be able to assign and reassign an item. | Given a New item, When assigned to a person, Then the status is In review and the assignee shows. | 8.3 |
| FR-CMS-LEC-004 | LT and RV shall be able to close an item without a reply, choosing a reason from the list in Settings (for example "not a question for reply", "duplicate", "inappropriate content"). The reasons shall be an owner-approved list. | Given a close with a reason, When saved, Then the status is Closed without reply and the reason is stored. What the devotee sees is OQ-32. | OQ-32 |
| FR-CMS-LEC-005 | The reply editor shall edit plain text, save drafts automatically, and allow one editor at a time on one reply. | Given two users open one reply, When the second opens it, Then the second sees it locked. | AS-23, NFR-007 |
| FR-CMS-LEC-006 | LT and RV shall be able to send a drafted reply for verification. | Given a draft, When sent, Then the status is Awaiting verification. | 8.3 |
| FR-CMS-LEC-007 | The Reply Verifier shall choose an attribution label from the list in Settings before publishing. There is no default label. The system shall not pre-fill the name of Guru Maharaj. | Given no label chosen, When Verify and publish is used, Then it is refused. | OQ-05, FR-CMS-SET-005 |
| FR-CMS-LEC-008 | "Verify and publish" shall be available only to the Reply Verifier, shall store the verifier's identity and the time with the reply, and shall make the reply visible to the submitter and trigger one notification. | Given a verified reply, When published, Then the submitter sees it, the audit log names the verifier, and one notification event exists. | FR-NTF-001 |
| FR-CMS-LEC-009 | The Reply Verifier shall be able to send a reply back with a reason. | Given a reply sent back, When saved, Then its status is Reply drafted and the reason shows to LT. | 8.3 |
| FR-CMS-LEC-010 | Edit, withdraw and the visible effect on the devotee shall follow OQ-05 and OQ-32. Every version shall be kept in a history. | Blocked by OQ-05 and OQ-32. | OQ-05, OQ-32 |
| FR-CMS-LEC-011 | The module shall offer no export of submission or reply text and no full-text search of submission text. Search is by id, date, status and assignee. | Given the module, When reviewed, Then no such function exists. | NFR-024 |

### 9.7 Notification management

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CMS-NTF-001 | A log shall list notification events: type, source item id, audience, time, status (queued, sent to provider, failed) and aggregate counts accepted and failed. It shall show no personal data and no submission or reply text. | Given a reply notification, When the log opens, Then the row shows type, item id, time and status, and no text or name. | NFR-023 |
| FR-CMS-NTF-002 | The Approver shall be able to edit the generic text of system notifications (reply published, urgent notice, announcement), subject to approval. Templates shall accept no personal fields. | Given a template with a placeholder for a name, When saved, Then it is refused. | NFR-023 |
| FR-CMS-NTF-003 | The Approver shall be able to resend a failed event and cancel a scheduled one. | Given a failed event, When resent, Then a new attempt is logged. | FR-NTF-009 |
| FR-CMS-NTF-004 | An admin shall be able to send a test notification to their own registered device. | Given a registered device, When Test is used, Then only that device receives it. | |
| FR-CMS-NTF-005 | The module shall not provide a free-form broadcast. Whether one is needed, and who may use it, is OQ-07. | Given the module, When reviewed, Then notifications can only be created from content or replies. | OQ-07 |

### 9.8 Users and roles (minimum necessary)

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CMS-USR-001 | The Super Admin shall list admin users with name, work email, role, status and last sign-in. | Given 5 users, When the list opens, Then 5 rows show. | 7.3 |
| FR-CMS-USR-002 | The Super Admin shall invite a user and assign one role. A second role is allowed only if Settings allow it (AS-18). | Given multi-role off, When a second role is assigned, Then it is refused. | OQ-09, AS-18 |
| FR-CMS-USR-003 | The Super Admin shall disable a user and change a user's role. A change shall apply from the user's next request. | Given a role change, When the user next calls the server, Then the new permissions apply. | NFR-013 |
| FR-CMS-USR-004 | The system shall refuse to disable or demote the last active Super Admin. | Given one active Super Admin, When they are disabled, Then the action is refused. | |
| FR-CMS-USR-005 | The module shall hold only name, work email, role, status and sign-in data of admins. It shall hold no devotee data. | Given the module's data model, When reviewed, Then no devotee field exists. | NFR-020 |
| FR-CMS-USR-006 | Sign-in method, invitation mechanism and any link to the existing Disciple Care Portal accounts follow OQ-31 and OQ-12. | Blocked by OQ-31 and OQ-12. | OQ-12, OQ-31 |

### 9.9 Audit logs

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CMS-AUD-001 | The system shall record, for every admin action listed in 7.4 that changes data or views a submission: time, admin id, role, action, item type, item id, state before and after, and the reason where one is required. | Given a publish, When the log is read, Then one entry has these fields. | 7.4 |
| FR-CMS-AUD-002 | Entries shall not be editable or deletable through the CMS or its API. | Given the log, When an edit or delete call is made, Then it is refused. | |
| FR-CMS-AUD-003 | Entries shall hold ids only for lecture and sadhana items. They shall never hold submission, reply or report text. | Given a reply publication, When the entry is read, Then no text is present. | NFR-014 |
| FR-CMS-AUD-004 | The Super Admin shall filter the log by time, admin, action and item, and export it. An export shall itself be logged. | Given an export, When the log is read, Then an "exported" entry exists. | 7.4 rows 28-29 |
| FR-CMS-AUD-005 | Entries shall be kept for the period chosen in OQ-10. | Blocked by OQ-10. | OQ-10 |

### 9.10 Settings

Only the Super Admin changes settings, and every change is audited.

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CMS-SET-001 | Settings shall hold the time zone and the "daily" cut-off used by content scheduling and the app. | Given a changed cut-off, When a quote is scheduled, Then the new rule applies. Value Blocked by OQ-23. | OQ-23, AS-09 |
| FR-CMS-SET-002 | Settings shall hold upload limits (types, size) and text limits. | Given a changed size limit, When an upload exceeds it, Then it is refused. | NFR-017 |
| FR-CMS-SET-003 | Settings shall hold, per content type, whether approval is required and whether the approver must differ from the creator. | Given "separate approver" on, When a creator approves their own item, Then it is refused. | AS-18, OQ-30 |
| FR-CMS-SET-004 | Settings shall hold the list of allowed hosts for links and the WebView. | Given a host removed, When a link to it is saved, Then a warning shows. | FR-YAT-008 |
| FR-CMS-SET-005 | Settings shall hold the list of reply attribution labels. | Blocked by OQ-05. | OQ-05 |
| FR-CMS-SET-006 | Settings shall hold the list of reasons for closing a submission without a reply. | Given a new reason, When saved, Then it is offered in the close action. | FR-CMS-LEC-004 |
| FR-CMS-SET-007 | Settings shall hold notification quiet hours and categories. | Blocked by OQ-07 and OQ-33. | OQ-07, OQ-33 |
| FR-CMS-SET-008 | Settings shall hold the lockout count and idle timeout. | Given the timeout set to 10 minutes, When a user is idle 10 minutes, Then the session ends. | FR-CMS-ACC-002 |
| FR-CMS-SET-009 | Settings shall hold the languages offered, if OQ-06 requires more than one. | Blocked by OQ-06. | OQ-06 |
| FR-CMS-SET-010 | Settings shall hold the multi-role switch. | Given it off, When a second role is assigned, Then it is refused. | AS-18 |

### 9.11 Limited CRM (account and workflow administration)

The CRM is a set of functions for the Support Agent. It is limited to account administration and workflow tracking, and it works on metadata. **It has no access to donor, donation or payment data, and no access to lecture text, reply text, sadhana content or any other sensitive spiritual data.** It does not integrate with the existing Disciple Care Portal (AS-04). The user store and the account fields depend on the backend (OQ-08).

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-CRM-001 | The Support Agent shall find a devotee account by exact mobile number or internal id. Partial and wildcard search shall not exist. | Given a partial number, When searched, Then no result is returned. | NFR-020 |
| FR-CRM-002 | A result shall show: internal id, masked mobile number (last 4 digits only), created date, status (active or disabled), last sign-in time, and whether a push device is registered. The display name shows only if OQ-09 allows. | Given an account, When shown, Then the number is masked and no name is displayed by default. | OQ-08, OQ-09, AS-19 |
| FR-CRM-003 | A result may show, for lecture submissions, counts per status and the time of the latest reply publication, and no text. | Given an account with 2 submissions, When opened, Then counts show and no text. | NFR-024 |
| FR-CRM-004 | The Support Agent shall disable or enable an account, and revoke its sessions, with a required reason. | Given a disabled account, When the app next calls the server, Then FR-AUTH-011 applies. The server behaviour is a dependency. | FR-AUTH-011, DEP-02 |
| FR-CRM-005 | A workflow view shall show lecture queue counts by status and age (metadata only) and the data request list. | Given the view, When opened, Then no submission text appears. | FR-CMS-DSH-005 |
| FR-CRM-006 | The Support Agent shall track account data requests (deletion or export): type, received time, status (Received, In progress, Completed, Rejected), and reason on rejection. Fulfilment of the request is done by the data owner under rules set by OQ-10 and OQ-25. | Given a request from Profile, When it arrives, Then it shows as Received and the devotee's Profile shows the status. | FR-PRF-005, OQ-10, OQ-25 |
| FR-CRM-007 | The CRM shall not display, store or export donor, donation, payment, lecture, reply or sadhana data, tokens or OTP codes. | Given the CRM's data models and screens, When reviewed, Then none of these exist. | FR-DON-006 |
| FR-CRM-008 | Changing a devotee's mobile number is not part of this draft. | Given the CRM, When reviewed, Then no such function exists. | OQ-19 |

## 10. Notification behaviour

Observed today: nothing exists beyond a declared plugin and an Android permission line (Audit 5.3). Everything here is proposed. The provider is assumed to be Firebase Cloud Messaging for drafting only (AS-21, OQ-07). iOS is conditional on OQ-15.

### 10.1 Notification types

| Type | Trigger | Audience | Text (generic, to be approved) | Tap opens |
|---|---|---|---|---|
| Reply published | Reply verified and published (FR-CMS-LEC-008) | The submitting devotee only | "You have a new reply." | That submission's detail |
| Urgent notice | Published urgent notice with push on | Signed-in devices, and guests only if OQ-33 allows | Item title | The announcement detail and Home banner |
| Announcement | Published item of another type with push on | As above | Item title | The announcement detail |
| Weekly sadhana reminder | Only if OQ-21 confirms reminders | Devotees who have not submitted this week | "Your weekly report is due." | The current-week form |

### 10.2 Requirements

| ID | Requirement | Acceptance criteria | References |
|---|---|---|---|
| FR-NTF-001 | Publishing a reply shall send exactly one notification to the submitter's registered devices. Saving a draft, verifying without publishing, or editing a published reply shall send none. | Given a reply published once, When the notification log is read, Then one event exists. Given an edit, Then no second event exists. | FR-CMS-LEC-008 |
| FR-NTF-002 | Notification text shall be generic. It shall not hold submission text, reply text, sadhana content or a devotee's name. | Given any notification payload, When inspected, Then it holds none of these. | NFR-023 |
| FR-NTF-003 | After sign-in and permission grant, the app shall register its push token with the backend against the user, shall update it when it changes, and shall unregister it at logout. A backend endpoint for this was not found in the client (DEP-05). | Given a signed-in device, When the token is refreshed, Then the backend has the new token. Given logout, Then the backend has no token for that user on that device. | Audit 5.3, FR-AUTH-010, OQ-33 |
| FR-NTF-004 | The permission prompt shall appear at a point of value (after the first sign-in or first submission) with a plain explanation, and not at first launch. If denied, the app shall not ask again repeatedly, and Profile shall show that notifications are off with a link to the system settings. | Given a first launch, When Home opens, Then no prompt shows. Given a denial, When Profile opens, Then the state and link show. | NFR-041 |
| FR-NTF-005 | Tapping a notification shall open its target in the foreground, background and terminated states, through the named route table. If the session is invalid, login shall come first. If the target no longer exists or is withdrawn, a friendly message shall show. | Given the app is closed, When the notification is tapped, Then the app starts and opens the target after login if needed. | FR-NAV-006 |
| FR-NTF-006 | While the app is in the foreground, a notification shall show as an in-app banner and not as a system alert. | Given the app open on Home, When a notification arrives, Then a banner shows. | |
| FR-NTF-007 | The same event shall not notify a device twice. Editing a published item shall not resend unless an Approver chooses "notify again", which is audited. | Given an edited urgent notice, When saved, Then no notification is sent. | FR-CMS-NTF-003 |
| FR-NTF-008 | Quiet hours and the override for urgent notices shall follow OQ-07 and OQ-33. | Blocked by OQ-07 and OQ-33. | OQ-07, OQ-33 |
| FR-NTF-009 | On a provider failure the system shall retry up to a proposed 3 times, remove tokens that the provider reports as invalid, and show the final status in the log. | Given an invalid token, When a send fails, Then the token is removed and the event shows the failure. | AS-20 |
| FR-NTF-010 | Opening a reply from a notification shall clear its highlight (FR-LEC-007). | Given a tap, When detail opens, Then the highlight clears. | FR-LEC-007 |

## 11. Privacy and security constraints

### 11.1 Data classification

| Data | Class | Held where | Who may see it | Notes |
|---|---|---|---|---|
| Mobile number | Personal | Backend user store, app session storage | The devotee. Support Agent sees a masked form only | Observed in plain preferences today (Audit 5.2) |
| Access and refresh tokens, OTP codes | Credential | Device, backend | Nobody in the CMS | NFR-011, NFR-014 |
| Lecture submissions and replies | Sensitive: personal and spiritual | Backend (DEP-04) | The submitter, LT, RV | NFR-024, OQ-10 |
| Weekly sadhana reports | Sensitive: personal and spiritual | Backend (DEP-03) | The author. Admin roles per OQ-21 (none by default) | AS-19 |
| Quotes, announcements, media and link configuration | Public once published | Backend, media storage | Everyone once published | Drafts are internal |
| Admin accounts | Personal | CMS user store | SA | FR-CMS-USR-005 |
| Audit entries | Internal | Audit store | SA | Ids only for sensitive items |
| Device push tokens | Personal | Backend | System only. Support Agent sees "registered yes or no" | FR-CRM-002 |
| Donor, donation, AutoPay and payment data | Out of scope | Held by the external donor portal only | Nobody in this system | FR-DON-006, FR-CRM-007 |

### 11.2 Constraints

- The app is not the system of record for any donor or payment data, and the CMS cannot reach it.
- All requirements marked "least privilege" are enforced on the server, not only hidden in screens (NFR-013).
- Lecture and sadhana text is never placed in push text, logs, analytics, audit entries or the dashboard (NFR-014, NFR-023, FR-CMS-AUD-003).
- WebViews receive no tokens or user data (FR-YAT-007). The donation handoff passes no data unless OQ-11 decides otherwise (FR-DON-002).
- Retention, deletion and export rules wait for OQ-10 and OQ-25. No legal conclusion is drawn in this draft.
- **Secrets.** No key or credential is written in this document. The YouTube and Firebase keys in the client source are tracked as ACT-02. The Stitch key that was pasted into chat should be rotated (ACT-01). The design of the key handling for new work is: third-party keys live on the server (NFR-012), and CMS screens never display secrets (FR-CMS-MED-001).
- The existing OTP login sends the bearer token with every request, including login calls (Audit 4.2). Whether this matters on the server is unknown (OQ-08).
- Release builds are signed with the debug key today (Audit 1.1). A release key is needed before any store release (DEP-12).

## 12. Integration assumptions and context diagram

### 12.1 Systems

| System | Status | Relationship in this FRS | Assumption or evidence |
|---|---|---|---|
| BHAVApp (Flutter) | Existing | Gains new screens and API calls | Audit 1 to 5 |
| Yatra backend API (Vercel host) | Existing, owner not identified | Today: OTP auth, yatra list and detail. May or may not host the new content types | Audit 4.1, OQ-08, AS-06 |
| Content, submission and configuration API | Proposed (new, or an extension of the backend) | Serves quotes, announcements, media, links, submissions, replies, sadhana, device tokens | DEP-01 to DEP-05 |
| Admin CMS and CRM web panel | Proposed | Used by the admin roles in section 7 | OQ-31 |
| Media storage | Proposed | Holds quote images | DEP-06 |
| Notification service (Firebase Cloud Messaging) | Proposed use of an existing Firebase project (Android options only) | Sends push messages | Audit 4.6, AS-21, OQ-07, OQ-15 |
| YouTube Data API and player | Existing (client-side key today) | Feed moves to the backend. Player stays | OQ-14 |
| SoundCloud | Proposed, access method not investigated | Latest audio | OQ-13, OQ-37 |
| Yatra website | Existing external | Opened by link or WebView. No API assumed | OQ-03, OQ-29 |
| Donor portal `my.vaisnavaswami.com` | Existing external | External handoff by link. No API or SSO assumed | AS-03, OQ-11 |
| Disciple Care Portal `admin.vaisnavaswami.com` | Existing external | No integration, no replacement assumed | AS-04, OQ-12 |
| WhatsApp Channel | Existing external | Link only. No scraping, no posting | AS-05, OQ-24 |

### 12.2 Diagram 4: context and integration

```mermaid
flowchart LR
    subgraph Existing["Existing systems"]
        App["BHAVApp Flutter app (Android, iOS pending)"]
        Backend["Yatra backend API (Vercel host, owner not identified)"]
        YT["YouTube Data API and player"]
        FB["Firebase project (Android options only)"]
        YatraSite["Yatra website (external)"]
        Donor["Donor portal my.vaisnavaswami.com (external)"]
        DCP["Disciple Care Portal admin.vaisnavaswami.com (external)"]
        WA["WhatsApp Channel (link only)"]
    end
    subgraph Proposed["Proposed components"]
        CMS["Admin CMS and CRM web panel"]
        CAPI["Content, submission and config API (DEP-01 to DEP-05)"]
        Media["Media storage (DEP-06)"]
        Notif["Notification service on FCM (DEP-05)"]
        AuditLog["Audit log store"]
        SC["SoundCloud (access method open, OQ-37)"]
    end

    App -- "existing: OTP sign-in, yatra list" --> Backend
    App -- "proposed: content, submissions, sadhana, device token" --> CAPI
    Backend -. "may be the same system (OQ-08)" .- CAPI
    CMS --> CAPI
    CAPI --> Media
    CAPI --> AuditLog
    CAPI -- "feed fetch, key held server-side" --> YT
    CAPI -- "latest audio (OQ-13)" --> SC
    CAPI --> Notif
    Notif --> FB
    FB -- "push" --> App
    App -- "existing: in-app player" --> YT
    App -- "WebView or browser (OQ-29)" --> YatraSite
    App -- "external handoff, no data passed" --> Donor
    App -- "existing: link" --> WA
    CMS -. "no integration assumed (AS-04)" .- DCP

    classDef proposedNode stroke-dasharray: 5 5,stroke:#7C3AED,fill:#F3E8FF,color:#131118;
    class CMS,CAPI,Media,Notif,AuditLog,SC proposedNode;
```

## 13. Dependencies

| ID | Dependency | Needed by | Owner | Status | References |
|---|---|---|---|---|---|
| DEP-01 | A content and configuration API that serves quotes, announcements, media and link configuration to the app at runtime. **Only with this API can content change without an app release.** Without it, links and content that are compiled into the app need a new release. | Features 5 to 9, 10 | Backend owner (to be named) | Not known if it exists | OQ-08, AS-06 |
| DEP-02 | User and profile API: user creation on first OTP, profile fields, session refresh, account disable and session revoke | Features 1, 2, CRM | Backend owner | Not inspected, access required | OQ-08, OQ-19 |
| DEP-03 | Sadhana API and storage, and the owner-approved form definition | Feature 3 | Backend owner, sadhana programme owner | Form not available | OQ-02, OQ-21 |
| DEP-04 | Lecture submission API, moderation store, reply store and versioning | Feature 4, 10 | Backend owner | Not known | OQ-05, OQ-22 |
| DEP-05 | Device token store and notification sender, Firebase setup for the platforms in scope (Android options exist, iOS options and APNs do not) | Notifications | Backend owner, product owner | Android partly ready, iOS not | Audit 5.3, OQ-07, OQ-15 |
| DEP-06 | Image storage and delivery for quote images | Feature 6 | Backend owner | Not known | NFR-005, NFR-017 |
| DEP-07 | Server-side fetch of the YouTube feed with a server-held key | Feature 5 | Backend owner | Not known | OQ-14 |
| DEP-08 | A confirmed access method for SoundCloud (embed, API or link-out), with any account approval it needs. Not investigated in this draft. | Feature 5 | Product owner | Open | OQ-13, OQ-37 |
| DEP-09 | CMS hosting, technology choice and sign-in method | Feature 10 | Product owner, backend owner | Open | OQ-12, OQ-31 |
| DEP-10 | Server-side role checks. The login response carries a `role` value that no code reads today. | Feature 10, all APIs | Backend owner | Not known | Audit 5.2, OQ-09 |
| DEP-11 | Owner inputs: Terms and Privacy documents, sadhana form, Stitch export or MCP access, approved notification and empty-state wording, role list | Features 1, 3, 4, 10 | Product owner | Open | OQ-01, OQ-02, OQ-09, OQ-25 |
| DEP-12 | Store readiness: release signing key (debug key in use), Play Console and Apple developer accounts | Release | Product owner | Not known | Audit 1.1, OQ-15 |
| DEP-13 | Availability of the yatra website and donor portal. The yatra website returned HTTP 526 and the alternate URL did not resolve in the audit environment. This was not investigated. | Features 8, 9 | Website owners | Not known | OQ-03 |
| DEP-14 | Working login. Every signed-in feature depends on the sign-in flow working end to end. | Features 1 to 4 | App team | Defects D-1 to D-5 | OQ-19 |
| DEP-15 | A fixed baseline of the working tree, since the audit read uncommitted changes | All | App team | Open | OQ-20 |

## 14. Open questions and assumptions used

The full text of every question is in `Open_Questions_and_Assumptions.md`. This FRS resolves none of them. A requirement that depends on a question says "Blocked by OQ-nn" or lists it under References.

### 14.1 Questions and the requirements they block

| OQ | Subject | Requirements affected |
|---|---|---|
| OQ-01 | Stitch access | All UI notes, FR-CMS-ACC-006, FR-CMS-ACC-008 |
| OQ-02 | Sadhana report reference | FR-SAD-003 |
| OQ-03 | Canonical yatra URL, per-yatra or fixed | FR-YAT-002, FR-YAT-003, FR-YAT-004, FR-CMS-YAT-001 |
| OQ-04 | Hindi and English quote variants | FR-QOT-004, FR-CMS-QOT-004, FR-CMS-QOT-005, NFR-034 |
| OQ-05 | Who authors, verifies and may edit replies | FR-LEC-006, FR-LEC-010, FR-CMS-LEC-007, FR-CMS-LEC-010, FR-CMS-SET-005, matrix rows 16, 17, 31 |
| OQ-06 | Languages | FR-PRF-004, FR-QOT-004, FR-CMS-SET-009, NFR-034, NFR-035 |
| OQ-07 | Notification provider, senders, quiet hours | FR-NTF-008, FR-CMS-NTF-005, FR-CMS-SET-007, NFR-003 |
| OQ-08 | Backend ownership and capability | DEP-01 to DEP-07, FR-AUTH-007, FR-AUTH-011, FR-PRF-002, FR-PRF-003, FR-CRM-002, NFR-008, NFR-009, NFR-018, NFR-080 |
| OQ-09 | Admin roles | Section 7, FR-CMS-USR-002, FR-CRM-002 |
| OQ-10 | Retention and deletion | FR-LEC-012, FR-PRF-005, FR-CMS-AUD-005, FR-CRM-006, NFR-009, NFR-021 |
| OQ-11 | Donation portal display mode and data passing | FR-DON-002, FR-DON-003, FR-CMS-YAT-002 |
| OQ-12 | Relationship to the Disciple Care Portal | FR-CMS-USR-006, FR-CMS-YAT-006, FR-CMS-ACC-002 |
| OQ-13 | SoundCloud account and playback | FR-MED-004, FR-MED-005, FR-CMS-MED-002 |
| OQ-14 | YouTube class rule and key handling | FR-MED-001, FR-MED-006, FR-CMS-MED-001, NFR-012 |
| OQ-15 | iOS scope | NFR-041, DEP-05, DEP-12 |
| OQ-16 | App name | All user-facing text, notification sender name |
| OQ-17 | Static registration and payment screens | FR-NAV-002, FR-CMS-YAT-006 |
| OQ-18 | Support contact details | Contact Us tab (unchanged by this draft) |
| OQ-19 | Fixing login defects, registration | FR-AUTH-004 to FR-AUTH-007, FR-PRF-003, FR-CRM-008, DEP-14 |
| OQ-20 | Working-tree baseline | Section 2, DEP-15 |
| OQ-21 | Sadhana rules and visibility | FR-SAD-002, FR-SAD-003, FR-SAD-006, FR-SAD-008, FR-SAD-009, matrix row 26 |
| OQ-22 | Submission content, highlight meaning | FR-LEC-002, FR-LEC-004, FR-LEC-007 |
| OQ-23 | Time zone, "daily" cut-off, no-content fallback | FR-QOT-002, FR-ANN-009, FR-CMS-DSH-004, FR-CMS-SET-001 |
| OQ-24 | WhatsApp posting help | FR-CMS-ANN-009 |
| OQ-25 | Privacy and data protection rules | FR-AUTH-009, FR-PRF-005, FR-CRM-006, NFR-020, NFR-022 |
| OQ-26 | Offline expectations | FR-SAD-004, FR-SAD-010, FR-LEC-011, NFR-070, section 6 |
| OQ-27 | Stitch use for the CMS and desktop variants | FR-CMS-ACC-008 |
| OQ-28 | New: entry points for new features and any notification inbox | FR-NAV-001, FR-NAV-002, FR-PRF-001, FR-SAD-001, FR-LEC-001 |
| OQ-29 | New: yatra website display mode | FR-YAT-005, FR-CMS-YAT-001 |
| OQ-30 | New: approval step and separate approver per content type | 8.2, FR-CMS-SET-003, matrix rows 6 to 8 |
| OQ-31 | New: CMS technology, hosting, sign-in method and second factor | FR-CMS-ACC-002, FR-CMS-USR-006, NFR-042 |
| OQ-32 | New: what the devotee sees when no reply will come | FR-LEC-009, FR-LEC-010, FR-CMS-LEC-004, FR-CMS-LEC-010 |
| OQ-33 | New: guests, opt-out and urgent override in notifications | FR-ANN-004, FR-PRF-004, FR-NTF-003, FR-NTF-008, FR-CMS-SET-007 |
| OQ-34 | New: guest visibility of Home content | FR-NAV-003, FR-ANN-010, FR-DON-001 |
| OQ-35 | New: non-Indian mobile numbers | FR-AUTH-001 |
| OQ-36 | New: how long past content stays visible | FR-ANN-002, FR-ANN-008, 8.1 |
| OQ-37 | New: SoundCloud access method | FR-MED-004, FR-CMS-MED-002, DEP-08 |
| OQ-38 | New: quote image specifications and drafting numbers | FR-CMS-QOT-002, NFR-001, NFR-017 |
| OQ-39 | New: live flag set by hand or detected | FR-ANN-005, FR-CMS-ANN-003 |
| OQ-40 | New: may a reply be shared with other devotees | FR-LEC-013 |

### 14.2 Assumptions used

| ID | Short form | Used in |
|---|---|---|
| AS-01 | Current app is the audited working tree | Section 2 |
| AS-02 | Visual language from the repo, "not validated against Stitch" | UI notes |
| AS-03 | Donor portal is an external handoff | 4.9 |
| AS-04 | No integration with or replacement of the Disciple Care Portal | 4.10, 9.11 |
| AS-05 | WhatsApp Channel not scraped or integrated | 4.7, 9.3 |
| AS-06 | Backend capability unknown, new needs written as dependencies | Section 13 |
| AS-07 | Phone and OTP stays the identity method | 4.1 |
| AS-08 | iOS conditional | NFR-041 |
| AS-09 | Dates in India Standard Time for drafting | FR-ANN-009 |
| AS-10 | Hindi and English only considered | Quotes |
| AS-11 | Static prototype screens are design references | 1.2 |
| AS-12 and AS-13 | Documentation only. No secrets | Whole document |
| AS-14 | Unknown stays unknown | Whole document |
| AS-15 | Home content is visible to guests | 3.3, FR-NAV-003, FR-ANN-010 |
| AS-16 | "Highlighted" means an unread-reply marker | FR-LEC-007 |
| AS-17 | New features enter through Home cards and an app bar action, with the bottom bar unchanged | Section 3 |
| AS-18 | Approval is on by default, the approver differs from the creator, and one role per person unless Settings allow more | 8.2, 7.4 |
| AS-19 | Least privilege defaults: no admin role sees sadhana content, and Super Admin and Support Agent do not see lecture text | 7.3 |
| AS-20 | Numeric defaults marked "proposed" are drafting values | NFRs, FR-ANN-001 |
| AS-21 | Firebase Cloud Messaging is assumed for drafting | Section 10 |
| AS-22 | One reply per submission, no thread or chat | 1.2, 4.4 |
| AS-23 | Submission and reply text is plain text | FR-CMS-LEC-005, NFR-016 |

## 15. Traceability

| Feature | Requirements | Audit rows | Main open questions |
|---|---|---|---|
| 1 Login / Registration | FR-AUTH-001 to 011 | 3.2 rows 6 and 7, 5.1, 5.2, 7.1 row 1 | OQ-08, OQ-19, OQ-25, OQ-35 |
| 2 Profile | FR-PRF-001 to 006 | 7.1 row 2, 4.3 row 5 | OQ-06, OQ-08, OQ-10, OQ-33 |
| 3 Weekly Sadhana Report | FR-SAD-001 to 010 | 7.1 row 3, 6.3 | OQ-02, OQ-21, OQ-26 |
| 4 Lecture Understanding | FR-LEC-001 to 013, FR-CMS-LEC-001 to 011 | 7.1 row 4, 6.4 | OQ-05, OQ-10, OQ-22, OQ-32, OQ-40 |
| 5 Basic Media | FR-MED-001 to 007, FR-CMS-MED-001 to 005 | 3.2 rows 3, 13, 14, 7.1 row 5, 8.3 | OQ-13, OQ-14, OQ-37 |
| 6 Daily Quotes | FR-QOT-001 to 006, FR-CMS-QOT-001 to 007 | 7.1 row 6, 6.4 | OQ-04, OQ-06, OQ-23, OQ-38 |
| 7 Daily Activity / Announcements | FR-ANN-001 to 010, FR-CMS-ANN-001 to 009 | 7.1 row 7, 6.4, 5.3 | OQ-07, OQ-23, OQ-33, OQ-36, OQ-39 |
| 8 Upcoming Yatra | FR-YAT-001 to 008, FR-CMS-YAT-001 to 006 | 3.2 row 12, 4.4, 4.5, 8.6 | OQ-03, OQ-29, OQ-17 |
| 9 Donation portal entry | FR-DON-001 to 006, FR-CMS-YAT-002 | 7.1 row 9, 6.2 | OQ-11 |
| 10 Admin web panel and CRM | FR-CMS-ACC, DSH, QOT, ANN, MED, YAT, LEC, NTF, USR, AUD, SET, FR-CRM-001 to 008 | 7.1 row 10, 8.11 | OQ-09, OQ-12, OQ-27, OQ-30, OQ-31 |
| Cross-cutting | FR-NAV-001 to 006, FR-NTF-001 to 010, NFR-001 to 080 | 5.3, 5.4, 8.7, 8.12 | OQ-07, OQ-15, OQ-26 |
