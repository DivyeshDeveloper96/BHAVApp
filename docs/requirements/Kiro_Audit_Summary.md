# Kiro Audit Summary: BHAVApp Requirements Package

| Field | Value |
|---|---|
| Document | Kiro Audit Summary |
| Version | 0.1 |
| Date | 2026-11-25 (from the `date` command) |
| Status | Draft |
| Repository | `BHAVApp` (Flutter), branch `dev_divyaShyamDas`, HEAD `eeeddb6` |
| Scope | One-page overview of the audit and the FRS package. Detail is in the other four documents. |

No API key, token or credential appears in this document or in the other four.

## 1. Current-app facts (brief)

- Flutter mobile app, package `bhavapp`, version `1.0.0+1`. Only `android/` and `ios/` targets exist. No web target (`pubspec.yaml:1`, `:5`).
- State management and routing use GetX. Networking uses Dio over one backend host on `vercel.app` (`lib/core/network/Base/Network Manager/ApiUrls.dart:11`). No flavours and no localisation.
- The app has phone-number and OTP sign-in with known defects, a Home tab with a yatra list and the latest 3 YouTube uploads of one hard-coded playlist, a yatra WebView that always opens `https://yatra.vaisnavaswami.com/`, and a "Contact Us" tab with external links (including the WhatsApp Channel).
- `firebase_messaging` is declared, but no push code exists in `lib/`. Firebase options exist for Android only, and iOS throws (`lib/flutter_options.dart:14-17`).
- Tests: one template widget test, which by reading cannot pass. It was not run.
- The audit read the working tree, which has uncommitted changes against HEAD (OQ-20). Line numbers in the audit refer to that state.
- Nothing was run, and no network call was made by the audit to any app API.

## 2. Feature status summary

This table matches section 7.1 of `Current_App_Audit_and_Feature_Gap_Matrix.md`.

| # | Requested feature | Status |
|---|---|---|
| 1 | Login / Registration | Partial (phone OTP login exists with defects. No registration or profile step) |
| 2 | Profile | Not Implemented |
| 3 | Weekly Sadhana Report | Not Implemented |
| 4 | Lecture Understanding submission and reply | Not Implemented |
| 5 | Basic Media (latest YouTube class, SoundCloud audio) | Partial (YouTube only, not filtered to classes. No SoundCloud) |
| 6 | Daily Quotes | Not Implemented |
| 7 | Daily Activity / Announcements | Not Implemented |
| 8 | Upcoming Yatra (website in WebView) | Partial (list from API, fixed website URL in a WebView, no hardening) |
| 9 | Donation portal entry point | Not Implemented |
| 10 | Admin web panel (CMS and limited CRM) | Not Implemented in this repo. External admin tooling: Unknown |

No feature is fully Implemented. Only the external admin tooling in feature 10 is Unknown.

## 3. Sources that could not be accessed

| Source | What happened |
|---|---|
| Stitch design project `6396100755044634195` | The Stitch MCP tools were **not reachable**. The tool catalogue of the audit step, of the FRS step and of this step lists no Stitch tools (only GitHub, search, file, shell and fetch tools). A public fetch of the project URL returned no readable content. The MCP configuration file was deliberately not opened. The owner's statement that the MCP is connected is recorded, and the workflow session cannot see it (OQ-01). Nothing from Stitch was read. Every screen layout in the FRS is marked "not validated against Stitch". No design-versus-repo discrepancy table was produced. |
| Weekly Sadhana Report reference | The owner said "check on Stitches.io" without a project or screen name. The repo has no match for `sadhana`. The report's fields are not specified anywhere (OQ-02, OQ-21). |
| WhatsApp Channel | The channel itself was not inspected (the fetch returned no readable content). It is known only from one owner screenshot, which is a chat attachment and is not in the repo. The audit's description of it is secondhand. It shows Hindi and English quote posts, a live-stream link post and a text schedule post. One screenshot is a single sample. |
| "Attached prompt document" | A chat attachment, not in the repo. Not read by the audit. |
| Yatra website `https://yatra.vaisnavaswami.com/` | The fetch failed with HTTP 526 from the audit environment. Content not read. |
| Alternate yatra URL `https://hhbavsm.org/yatra` | The fetch failed with a DNS error. Content not read. |
| Donor portal `https://my.vaisnavaswami.com/login` | Public login page text only. Nothing behind sign-in. |
| Existing admin portal `https://admin.vaisnavaswami.com` (Disciple Care Portal) | Public login page text only. Features, roles and data are unknown. |
| SoundCloud account | No account is named anywhere. |
| Backend source and live API behaviour | Not available. |
| `android/app/google-services.json` | Deliberately not read, to avoid handling credentials. |

## 4. Important unresolved questions

The full register (OQ-01 to OQ-40, with assumptions AS-01 to AS-23) is in `Open_Questions_and_Assumptions.md`. All items below are Open.

| ID | Question |
|---|---|
| OQ-01 | Are the Stitch MCP tools reachable from the workflow session? They were not. Is the server attached to the IDE only? |
| OQ-02, OQ-21 | Where is the Weekly Sadhana Report reference (which Stitch project and screen, or another document), and what are its fields, frequency and rules? |
| OQ-03 | Which yatra website URL is canonical: `https://yatra.vaisnavaswami.com/` (used by the WebView) or `https://hhbavsm.org/yatra` (only in an unused asset)? One fixed page or one page per yatra? |
| OQ-04 | Do daily quotes need separate Hindi and English variants (two images, one bilingual image, or text plus image)? |
| OQ-05 | Who writes, verifies and publishes Guru Maharaj's replies to lecture submissions? |
| OQ-08 | Who owns and hosts the backend, and can it serve CMS content without an app release? |
| OQ-09 | Which roles does the Admin CMS need? |
| OQ-11 | Does the donation portal open in the external browser or in an in-app WebView? |
| OQ-12 | How does the new Admin CMS relate to the existing Disciple Care Portal? |
| OQ-14 | Should the YouTube section be limited to classes, and should the key move to the backend? |
| OQ-15 | Is iOS in scope for the first release (Firebase options and APNs are missing)? |
| OQ-20 | Which working-tree state is the baseline for "current app"? |

## 5. Review findings still unresolved

The review verdict is **APPROVED** with no findings (`review.json` has an empty findings list). There are three non-blocking notes from the reviewer. None needed action for approval:

1. NFR-012 and FR-MED-006 phrase "no YouTube key in the client" as a requirement, and the final decision is blocked by OQ-14 (Open). It must not be read as settled.
2. FRS section 4.4 states, on the owner's word, that devotees send understandings through the WhatsApp Channel today. The audit describes the channel as a one-way broadcast. The wording needs confirming with the owner.
3. The five Mermaid diagrams were not rendered. Render them once before circulating the DOCX.

Also not done: the DOCX was not opened in Word, so the page layout and the TOC field refresh were not checked visually.

## 6. Security note

A Stitch key was pasted into the chat by the owner. It is not written in any file. It is recorded only as an exposed key that should be rotated (ACT-01). The YouTube and Firebase keys found in the client source are written as `[REDACTED]` and tracked as ACT-02.

## 7. Deliverables

All under `docs/requirements/`:

1. `FRS_Devotee_Companion_App_Admin_CMS.docx`
2. `FRS_Devotee_Companion_App_Admin_CMS.md`
3. `Current_App_Audit_and_Feature_Gap_Matrix.md`
4. `Open_Questions_and_Assumptions.md`
5. `Kiro_Audit_Summary.md` (this file)
