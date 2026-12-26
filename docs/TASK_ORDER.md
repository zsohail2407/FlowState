# FlowState — Task Order & Dependencies (v2.0)

Who does what, in what order, and what each task is waiting for. The requirements behind each task are in [SRS2.0.md](SRS2.0.md). The older plan (SRS v1.2 and its task order) is kept in `previous_docs/`.

| Member | Area | Task IDs |
| --- | --- | --- |
| **Zoha** | App shell, Auth, Profile, **Companion & design**, Assignments UI, alarms | Z1–Z17 |
| **Zainab** (Group Leader) | Focus Session and Guardian logic | F1–F16 |
| **Ali** | Data, History, Analytics and Web | A1–A15 |
| **TBD** | Android native / plugin layer (blocker, app usage) | K1–K4 |
| **Everyone** | Report, slides, test day, evaluation | R1–R5 |

**Legend:** ✅ done, nothing more to do · 🔄 built, must be **redone or re-tested for Supabase** · ⬜ not started.
**Tier:** **A** must be done · **B** if Tier A is solid · **C** roadmap (see [SRS2.0 Section 4](SRS2.0.md#4-scope--priorities)).
**Days:** D1 = 27 Dec 2026 … D9 = 4 Jan (feature freeze) … D11 = 6 Jan (presentation / deadline), D12 = 7 Jan (buffer). Shift the dates if the start day changes.

**How to read this file:** work from the top. Tasks in the same step can be done **at the same time** by different people. A task may only start when everything in its **Waits for** column is done. "Nothing" means you can start on day one. **Nobody starts a Tier B or C task while they still have an open Tier A task.**

---

## 1. Where we are today (from `main`)

### 1.1 Done, nothing more to do ✅

| Task | Who | What exists on `main` |
| --- | --- | --- |
| ✅ **Z1** | Zoha | Project setup, packages, folder structure, `constants.dart`, `formatters.dart` |
| ✅ **Z2** | Zoha | Theme (`core/theme.dart`), dark, from the Assignment 01 mockups |
| ✅ **Z3** | Zoha | Named routes, bottom navigation shell |
| ✅ **A1** | Ali | Models: `Subject`, `FocusSession`, `Interruption`, `Insight` (IDs stay `int`) |
| ✅ **A5** | Ali | Stats screen: week bar chart, focus cards, `week_stats.dart` |
| ✅ **A6** | Ali | `InsightsEngine` with IN-01 to IN-03 and tests |
| ✅ **F1** | Zainab | `FocusScoreCalculator` with unit tests |
| ✅ **F3** | Zainab | Active Session screen: countdown, pause/resume |
| ✅ **F4** | Zainab | `SessionProvider` |
| ✅ **F5** | Zainab | `FocusTracker`: lifecycle, 3 s grace period, interruption logging |
| ✅ **F7** | Zainab | Summary screen with the score ring (`score_ring.dart`) |

### 1.2 Built on Firebase/SQLite, must be redone or re-tested for Supabase 🔄

| Task | Who | What exists | What is still needed |
| --- | --- | --- | --- |
| 🔄 **Z4** | Zoha | Firebase project and `firebase_options.dart` | **Redo:** Supabase project and connection; delete Firebase files |
| 🔄 **Z5** | Zoha | `AuthService`, `AuthProvider`, Splash, Login, Sign Up, Forgot Password (Firebase) | **Redo:** rewrite `AuthService` with Supabase Auth, same public methods; Forgot Password becomes code + new password |
| 🔄 **Z6** | Zoha | Logout + auth-state routing (`AuthRouter`), minimal Profile | **Re-test** with the Supabase `onAuthStateChange` stream |
| 🔄 **Z7** | Zoha | Manage Subjects screen, `SubjectProvider`, tests (merged on `main`) | **Re-test** with the Supabase repository, including the duplicate-name message |
| 🔄 **A2** | Ali | `DatabaseHelper` (SQLite) | **Redo:** `supabase/schema.sql` with tables and RLS; delete `database_helper.dart` |
| 🔄 **A3** | Ali | `SessionRepository`, `SubjectRepository` (SQLite) | **Redo:** rewrite with Supabase, **same method names**; tests with `mock_supabase_http_client` |
| 🔄 **A4** | Ali | History list, swipe-to-delete with Undo | **Re-test**; add "No internet" + Retry |
| 🔄 **A10** | Ali | Demo seeder (debug button on Profile) | **Redo** through the Supabase repositories |
| 🔄 **F2** | Zainab | New Session screen | **Re-test** (subjects now load from Supabase); show an error if offline |
| 🔄 **F6** | Zainab | Saving a finished session and its interruptions | **Re-test**; **add** "Couldn't save" + Retry on Summary (FR-SUM-06) |

### 1.3 Still placeholders on `main`
Home screen, Insights screen, Session Detail, and every new Guardian, assignment and companion screen.

---

## 2. What is left, by person

### 2.1 Zoha: App shell, Auth, Profile, Companion & design

| ID | Tier | Task | Waits for | Target |
| --- | --- | --- | --- | --- |
| 🔄 **Z4** | A | Supabase project and connection (steps in 3.1), remove Firebase | Nothing | D1 |
| 🔄 **Z5** | A | `AuthService` + Forgot Password with Supabase | Z4 | D1–D2 |
| 🔄 **Z6** | A | Re-test logout and auth routing | Z5 | D3 |
| 🔄 **Z7** | A | Re-test Manage Subjects | A3 | D3 |
| ⬜ **Z8** | A | Profile & Settings: edit name (`updateUser`), default length and technique, **strictness** picker, theme switch (light is B), **Privacy screen** (FR-SET-09), delete all data, `SettingsProvider` | Z5, A11 | D4–D5 |
| ⬜ **Z9** | B | Light theme, empty states, shell polish | Z2, all screens exist | D8 |
| ⬜ **Z10** | A | Login widget test (largely covered already), PR reviews throughout | Z5 | all |
| ⬜ **Z11** | A | **Mascot art:** 3 characters × the shared state list (idle, focused, lookup, happy, worried, panicking, celebrating, sleeping, talking), 32×32 PNG, 2 frames each, in `assets/companions/` ([SRS 10.3](SRS2.0.md#103-states-art-list)) | Nothing (placeholders until it lands) | D1–D6 |
| ⬜ **Z12** | A | `CompanionView` (sprite + frames + speech bubble + bob animation) and `CompanionProvider` (character, name, mood from `GuardianPolicy`, growth stage) | A11 (profile), F13 (mood) | D3–D5 |
| ⬜ **Z13** | A | **Choose Your Companion** screen: pick one of 3, name it; also in Settings | Z12, A11 | D5 |
| ⬜ **Z14** | A | **Assignments**: list, add/edit/delete, Assignment Detail with progress, Mark as done (photo comes in Z17) | A12, Z3 | D3–D6 |
| ⬜ **Z15** | B | **Guardian Settings**: blocked-apps picker, allowed/distraction rules, pass and exit limits, screen-time rate | K2, F13, Z8 | D7–D8 |
| ⬜ **Z16** | B | **Smart alarms**: `AlarmService` with local notifications; assignment alarms, general daily alarm, custom alarms; permissions | Z14, F13, K4 | D7–D8 |
| ⬜ **Z17** | B | **Proof photo**: in-app camera, preview and confirm, upload to Storage, required in Firm/Strict | Z14, A12 (bucket) | D7–D8 |

### 2.2 Zainab: Focus Session and Guardian logic

| ID | Tier | Task | Waits for | Target |
| --- | --- | --- | --- | --- |
| 🔄 **F2** | A | Re-test New Session subject picker | Steps 1–2 merged | D3 |
| 🔄 **F6** | A | Re-test saving; add "Couldn't save" + Retry on Summary | Steps 1–2 merged | D3 |
| ⬜ **F8** | A | **Hold-to-end** button (`hold_to_confirm_button.dart`) + **confirm twice**, double-tap pause | F3 | D3–D4 |
| ⬜ **F9** | B | Recovery of unfinished sessions in `shared_preferences`, animations (score count-up, ring fill) | F6, F7 | D7 |
| ⬜ **F10** | A | Widget tests for session widgets (end flow, Why sheet, techniques) | F8, F11 | D4–D8 |
| ⬜ **F11** | A | **"Why did you leave?"** bottom sheet, `reason` and `counted` on interruptions, "Needed it" with the 25% cap, update `FocusScoreCalculator` + tests | A11 (model fields) | D2–D4 |
| ⬜ **F12** | A | **Timer techniques** (Pomodoro, 52/17, 90/20, Custom, No breaks) with planned breaks in the session engine; technique picker in New Session | Nothing | D2–D4 |
| ⬜ **F13** | A | **`GuardianPolicy`** (pure Dart + tests): `startBy`, `alarmTimes`, `level` (strictness × time left), `mood`, earned minutes and caps, pass/exit limits ([SRS Section 9](SRS2.0.md#9-the-deadline-guardian)) | Nothing (takes plain values) | D1–D3 |
| ⬜ **F14** | A | **Session ↔ assignment:** pick an assignment in New Session, progress and "Mark as done?" on Summary | Z14, A12 | D5–D6 |
| ⬜ **F15** | A | **`StreakCalculator`** (pure Dart + tests) and streak on Summary | Nothing | D2–D3 |
| ⬜ **F16** | B | **Earned screen time**: wallet read/write (`screen_time`), earn on completed sessions, daily cap | F13, A11 | D7–D8 |

### 2.3 Ali: Data, History, Analytics and Web

| ID | Tier | Task | Waits for | Target |
| --- | --- | --- | --- | --- |
| 🔄 **A2** | A | `supabase/schema.sql` (tables + RLS), run it; delete `database_helper.dart`; remove `sqflite`, `path`, `sqflite_common_ffi` | Z4 | D1 |
| 🔄 **A3** | A | Rewrite `SessionRepository` and `SubjectRepository` with Supabase; tests | A2 | D1–D2 |
| 🔄 **A10** | A | Demo seeder through the repositories | A3 | D2 |
| 🔄 **A4** | A | Re-test History; "No internet" + Retry | Steps 1–2 merged | D3 |
| ⬜ **A11** | A | **Schema v2:** new columns (`interruptions.reason/counted/device`, `sessions.assignment_id/technique/device`) and tables `profiles`, `app_rules`, `screen_time`, `live_sessions` with RLS; update `Interruption` and `FocusSession`; new models `Profile`, `AppRule`, `ScreenTimeDay`, `LiveSession`; `ProfileRepository` | A2, A3 | D2–D3 |
| ⬜ **A12** | A | **Assignments:** table + RLS, `Assignment` model, `AssignmentRepository` (CRUD, pending list, mark done); **Storage bucket `proofs`** (private) with policy | A2 | D2–D3 |
| ⬜ **A7** | A | Insights screen, `insight_card`, wire the engine | A6, Z3 | D3–D5 |
| ⬜ **A9** | A | Stats **month view** and insight rules **IN-04 to IN-12** with tests | A5, A6, F11 (reasons), A12 | D4–D6 |
| ⬜ **A8** | A | **Session Detail** (interruptions with reasons) and **Home with real data** (score ring, today, best-time chip, companion, streak, assignment card) | A3, F6, A4, Z12, F15, Z14 | D4–D7 |
| ⬜ **A13** | A | **Web check:** run in Chrome after each merge, fix anything that doesn't work on web, verify login + session + History on web | Z5, A3 | D3, D8, D9 |
| ⬜ **A14** | B | **Shared sessions:** `live_sessions` repository and provider, "Session running on {device}" banner, pause/end sync, phone guard follows a web session, interruption `device` field | A11, F13, K3 | D7–D9 |
| ⬜ **A15** | C | **Leaderboard** (opt-in, display names only) | A11 | only if time |

### 2.4 Android native / plugin layer (owner TBD)

Plugin first (for example `usage_stats`, `flutter_overlay_window`, an installed-apps plugin). Write custom Kotlin only if a plugin does not work on the demo phone. All of these are Tier B.

| ID | Tier | Task | Waits for | Target |
| --- | --- | --- | --- | --- |
| ⬜ **K1** | B | Usage Access permission screen and **foreground-app reader** (app name for interruptions, FR-USAGE) | F11 | D6–D7 |
| ⬜ **K2** | B | **Installed-apps list** for the blocked-app picker | Nothing | D6 |
| ⬜ **K3** | B | **The cover:** foreground guard service + overlay (companion, message, Start session / 5-minute pass / emergency exit with 10 s wait) | K1, K2, F13, Z12 | D7–D9 |
| ⬜ **K4** | B | Notification and exact-alarm permissions, and alarm reliability test on the real phone | Nothing | D6–D7 |

### 2.5 Everyone

| ID | Task | Target |
| --- | --- | --- |
| ⬜ **R1** | Final report | D9–D10 |
| ⬜ **R2** | Slides and demo script | D9–D10 |
| ⬜ **R3** | Evaluation preparation: each member can explain their features using [SRS2.0 Section 17](SRS2.0.md#17-flutter-learning-map--evaluation-notes) | D10–D11 |
| ⬜ **R4** | **Real-phone test day** with the manual checklist M1–M20 ([SRS2.0 Section 20](SRS2.0.md#20-testing-plan)) | D10 |
| ⬜ **R5** | The day before the demo: open the Supabase dashboard and press **Restore** if the project is paused | D10 |

---

## 3. Step-by-step order

### Step 1: Supabase (D1–D2). Nobody starts new work on auth or repositories until Steps 1 and 2 are merged

| Order | Task | Who | Waits for |
| --- | --- | --- | --- |
| 1 | 🔄 **Z4** Supabase project and connection | Zoha | Nothing |
| 2a | 🔄 **Z5** `AuthService` and Forgot Password | Zoha | Z4 |
| 2b | 🔄 **A2** `schema.sql`, tables and RLS; remove SQLite | Ali | Z4 |
| 3 | 🔄 **A3** repositories; 🔄 **A10** seeder | Ali | A2 |
| 4 | **One PR each:** `feature/supabase-auth` (Zoha), `feature/supabase-data` (Ali). `flutter analyze` and `flutter test` must pass | Zoha, Ali | Z5, A3, A10 |

**In parallel on D1, no one is blocked (all Nothing):** Zoha starts **Z11** art; Zainab starts **F13**, **F12**, **F15** (pure Dart); Ali drafts the SQL for **A11/A12**.

### Step 2: Re-test (D3)

🔄 Z6, Z7 (Zoha), F2, F6 (Zainab), A4 (Ali), after Step 1 is merged. Everyone runs the app on the phone **and** in Chrome (`flutter run -d chrome`). Ali runs **A13** once.

### Step 3: Schema v2 and the data every feature needs (D2–D3)

| Task | Who | Waits for |
| --- | --- | --- |
| ⬜ **A11** schema v2 + models + `ProfileRepository` | Ali | A2, A3 |
| ⬜ **A12** assignments + `proofs` bucket | Ali | A2 |

These two unblock Z8, Z12, Z13, Z14, F11, F14.

### Step 4: Tier A features (D3–D7)

| Zoha | Zainab | Ali |
| --- | --- | --- |
| Z8 Settings and Privacy | F8 hold-to-end ×2 + double-tap | A7 Insights screen |
| Z12 CompanionView + provider | F11 Why sheet + reasons (score) | A9 month view + IN-04…IN-12 |
| Z13 Choose and name companion | F12 timer techniques | A8 Session Detail + Home |
| Z14 Assignments screens | F13 GuardianPolicy, F15 streak | A13 web checks |
| Z11 art continues | F14 session ↔ assignment, F10 tests | |

### Step 5 (D5–D6): **Checkpoint 1.** Tier A review. Each person demonstrates their Tier A tasks on the phone and in Chrome. Anything unfinished gets help before anyone starts Tier B

### Step 6: Tier B (D6–D9), only by people whose Tier A tasks are done

| Zoha | Zainab | Ali | TBD |
| --- | --- | --- | --- |
| Z16 alarms, Z17 proof photo, Z15 Guardian settings, Z9 light theme | F16 earned screen time, F9 recovery | A14 shared sessions | K1 usage, K2 apps list, K3 the cover, K4 alarms permission |

### Step 7: Freeze, test and present (D9–D12)

| Day | What |
| --- | --- |
| **D9 evening (4 Jan)** | **Feature freeze.** Merge everything that works; hide or remove what doesn't |
| **D10 (5 Jan)** | R4 test day, R5 Supabase check, R1 report, R2 slides |
| **D11 (6 Jan)** | R3 evaluation rehearsal; submission and presentation |
| **D12 (7 Jan)** | Buffer |

---

## 3.1 Z4 in detail: Supabase setup (about 30–45 minutes)

Nobody has a Supabase account yet. Full steps are also in `previous_docs/SRS1.0.md`, section 14.5.

1. **supabase.com → Start your project**, sign up (easiest: "Continue with GitHub"). The **Free** plan is enough.
2. **New project:** name `flowstate`, a strong **database password** (keep it in a private note, not in Git), region closest to Pakistan (Mumbai, `ap-south-1`). Wait 1–2 minutes.
3. **Authentication → Sign In / Providers → Email:** keep Email on, turn **"Confirm email" off**.
4. **Authentication → Emails → Reset Password:** replace the link with `Your FlowState reset code is {{ .Token }}`.
5. **Project Settings → API Keys:** copy the **Project URL** and the **publishable / anon key** into `lib/core/supabase_config.dart`. **Never** put the `service_role` / secret key in the app or Git.
6. **Organization → Team → Invite:** add Ali and Zainab.
7. Code: add `supabase_flutter`; in `main.dart` replace `Firebase.initializeApp(...)` with `await Supabase.initialize(url: SupabaseConfig.url, anonKey: SupabaseConfig.anonKey);`.
8. Remove Firebase: `firebase_core`, `firebase_auth` from `pubspec.yaml`; delete `lib/firebase_options.dart`, `firebase.json`, `android/app/google-services.json`, and the `com.google.gms.google-services` lines in `android/settings.gradle.kts` and `android/app/build.gradle.kts`.
9. Add `<uses-permission android:name="android.permission.INTERNET"/>` to `android/app/src/main/AndroidManifest.xml`.
10. For later (Ali, A12 and A14): create a **private Storage bucket `proofs`** and turn on **Realtime** for `live_sessions`.

---

## 4. Dependency table

| Task | Owner | Waits for | Why |
| --- | --- | --- | --- |
| Z4 | Zoha | Nothing | The Supabase project must exist first |
| Z5 | Zoha | Z4 | Uses Supabase Auth |
| A2 | Ali | Z4 | Tables are created in the project |
| A3, A10 | Ali | A2 | Repositories read and write the tables |
| Z6, Z7, F2, F6, A4 | Zoha, Zainab, Ali | Z5, A3 | Re-tests need both PRs merged |
| A11 | Ali | A2, A3 | New columns and tables extend the schema |
| A12 | Ali | A2 | Assignments table and the bucket |
| F11 | Zainab | A11 | Needs the new `Interruption` fields |
| F12, F13, F15 | Zainab | Nothing | Pure Dart; no database needed |
| F8 | Zainab | F3 | Gestures on the Active Session screen |
| F14 | Zainab | Z14, A12 | Needs the assignments screens and repository |
| Z8 | Zoha | Z5, A11 | Needs the logged-in user and the `profiles` table |
| Z12 | Zoha | A11, F13 | Needs the profile (character, name) and the mood function |
| Z13 | Zoha | Z12, A11 | Needs the companion widget and where to save the choice |
| Z14 | Zoha | A12, Z3 | Needs the assignments repository and the nav shell |
| A7 | Ali | A6, Z3 | Engine output inside the shell |
| A9 | Ali | A5, A6, F11, A12 | Month view, and rules that use reasons and assignments |
| A8 | Ali | A3, F6, A4, Z12, F15, Z14 | Real sessions, and the companion, streak and assignment card on Home |
| A13 | Ali | Z5, A3 | Needs login and data to test on web |
| Z15 | Zoha | K2, F13, Z8 | App list, rules and settings |
| Z16 | Zoha | Z14, F13, K4 | Assignments, alarm times and permissions |
| Z17 | Zoha | Z14, A12 | Mark-as-done flow and the bucket |
| F16 | Zainab | F13, A11 | Wallet maths and the `screen_time` table |
| K1 | TBD | F11 | App names go into interruptions and the Why sheet |
| K3 | TBD | K1, K2, F13, Z12 | The cover uses the app reader, the picker data, the policy and the companion |
| A14 | Ali | A11, F13, K3 | The phone guard follows web sessions |

### Critical chains (must not slip)
1. **`Z4 → A2 → A3 → (A11, A12) → F11 / Z14 / F14 / A8`.** Everything that touches data goes through this. If it is late, almost nothing else can be finished.
2. **`F13 (GuardianPolicy) → Z12 (moods) → K3 (the cover)`.** The cover needs the policy and the companion.
3. **`Z11 (art) → Z12 → Z13`.** Art can start on D1, and placeholders keep everyone moving.

---

## 5. If we fall behind: cut in this order

1. Leaderboard (A15, Tier C)
2. Strict final-hours lock (part of K3)
3. Phone guard from a web session (part of A14)
4. Proof photo (Z17)
5. Alarm escalation: keep one alarm per assignment (Z16)
6. Companion growth stages (Z12): use a badge instead
7. Light theme (Z9)
8. Session recovery (F9)

**Tier A is never cut.** If Tier A itself is late at Checkpoint 1 (D5–D6), nobody starts Tier B until it is caught up.

---

## 6. Rules for working together

- One branch per member (`zoha`, `zainab`, `ali`). Merge `origin/main` into your branch before opening a PR. One teammate reviews every PR.
- Merge to `main` at least once a day; pull `main` before starting work.
- Shared files (`app.dart`, `routes.dart`, `theme.dart`, `pubspec.yaml`) get small PRs, merged quickly.
- `flutter analyze` and `flutter test` pass before every merge.
- When a task is finished, change its row to ✅ in this file in the same PR.
