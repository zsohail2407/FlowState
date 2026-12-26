# FlowState — Task Order & Dependencies

Who does what, in what order, and what each task is waiting for. Task details live in [SRS1.0.md, Section 14](SRS1.0.md#14-team-roles--work-split).

| Member | Area | Task IDs |
| --- | --- | --- |
| **Zoha** | App shell, Auth & Profile | Z1–Z10 |
| **Zainab** (Group Leader) | Focus Session | F1–F10 |
| **Ali** | Data, History & Analytics | A1–A10 |

**How to read this file:** work through the steps from top to bottom. Tasks in the same step can be done **at the same time** by different people. A task may only start when everything in its **Waits for** column is done. "Nothing" means it can start right away.

**✅ = done · 🔄 = was done, must be redone or re-tested for the Supabase change**

---

## 0. Supabase Change — Do This First (v1.2)

We are moving **login** from Firebase Auth and **data** from the local SQLite database to **Supabase** (Supabase Auth + a PostgreSQL database). Data then follows the user to every device, and the app runs on **Android, web and Windows**. The earlier Cloud Firestore plan (v1.1) is **cancelled**; it was never built. Full details: [SRS1.0.md, 14.5](SRS1.0.md#145-change-moving-to-supabase-v12) and [Section 10](SRS1.0.md#10-data--database-design).

**Good news:** Supabase is a SQL database like SQLite, so the tables stay almost the same and **IDs stay `int`**. Models, the score calculator, the tracker, Insights and Stats don't change.

Do these in order. Nobody should start new work on auth or repositories until steps 2 and 3 are merged.

| Order | Task | Who | What to do | Waits for |
| --- | --- | --- | --- | --- |
| 1 | 🔄 **Z4** | Zoha | **Nobody has a Supabase account yet.** Sign up at supabase.com (Free plan, "Continue with GitHub" is easiest), create project `flowstate` (save the DB password somewhere private, region Mumbai). Authentication: turn **"Confirm email" off**; change the **Reset Password** email to show the code `{{ .Token }}`. Copy **Project URL** + **anon/publishable key** into `lib/core/supabase_config.dart` (never the secret key). Add `supabase_flutter`, call `Supabase.initialize` in `main.dart`. Remove Firebase: packages, `firebase_options.dart`, `firebase.json`, `google-services.json`, google-services Gradle lines. Add the INTERNET permission. Invite Ali and Zainab to the project | Nothing |
| 2a | 🔄 **Z5** | Zoha | Rewrite the inside of `AuthService` with Supabase Auth. **Keep the same public methods** so screens don't change. Name goes in user metadata. Forgot Password becomes: email → 6-digit code + new password | Z4 |
| 2b | 🔄 **Z6** | Zoha | Re-test logout and auto-routing (stream now from `onAuthStateChange`) | Z5 |
| 3a | 🔄 **A2** | Ali | Write `flow_state/supabase/schema.sql` (tables + RLS, SRS 10.3–10.4) and run it in **SQL Editor**. Delete `database_helper.dart`; remove `sqflite`, `path`, `sqflite_common_ffi` | Z4 |
| 3b | 🔄 **A3** | Ali | Rewrite `SessionRepository` and `SubjectRepository` with Supabase, **same method names**. Postgres error `23505` → "subject already exists". Tests with `mock_supabase_http_client` | A2 |
| 3c | 🔄 **A10** | Ali | Seed demo data through the repositories; "clear" deletes the user's subjects (cascade removes sessions and interruptions) | A3 |
| 3d | Fix the build | Ali | `flutter analyze` and `flutter test` must pass. **One PR: `feature/supabase`** | A2, A3, A10 |
| 4 | 🔄 **A4** | Ali | Re-test History swipe-delete + Undo; add "No internet" + Retry | Steps 2 and 3 merged |
| 4 | 🔄 **F2** | Zainab | Re-test New Session subject picker (subjects load from Supabase) | Steps 2 and 3 merged |
| 4 | 🔄 **F6** | Zainab | Re-test saving a session; **add** "Couldn't save" + Retry on Summary when offline (FR-SUM-06) | Steps 2 and 3 merged |
| 4 | 🔄 **Z7** | Zoha | Re-test Manage Subjects: add, rename, delete, reorder, duplicate-name message | Steps 2 and 3 merged |
| 5 | Cross-device check | Everyone | Same account on phone + Chrome (`flutter run -d chrome`) shows the same data. Two different accounts never see each other's data. Windows (`flutter run -d windows`) needs a Windows PC with Visual Studio 2022 C++ | Step 4 |

**Not affected (stay ✅):** Z1–Z3, F1, F3–F5, F7, A1 (only change "Firebase user id" comments to "Supabase user id"), A5, A6. Just check them once on web.

**Not started yet, but now done differently:** F9 recovery saves the running session in `shared_preferences` (not the database); Z8 edits the name with Supabase `updateUser`.

> If you have a branch with unmerged work, pull `main` after the Supabase PRs are merged. Anything that imported `firebase_auth`, `sqflite` or `database_helper.dart` must go through `AuthService` or the repositories instead.

---

## 1. Step-by-Step Order

### Step 1 — Start here (Week 1)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| ✅ **Z1** | Zoha | Project setup, packages, folder structure, constants | Nothing |

> Everyone is blocked until Z1 is done. Do it on day one and push it to `main`.

### Step 2 — Foundation, in parallel (Week 1)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| ✅ **Z2** | Zoha | Theme (`core/theme.dart`) | Z1 |
| 🔄 **Z4** | Zoha | ~~Firebase~~ **Supabase** account, project and connection. **Redo now** (Section 0, step 1) | Z1 |
| ✅ **A1** | Ali | Models: Subject, FocusSession, Interruption, Insight (no redo, IDs stay `int`) | Z1 |

### Step 3 — Build on the foundation (Week 1–2)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| ✅ **Z3** | Zoha | Routes and bottom navigation shell | Z1, Z2 |
| 🔄 **A2** | Ali | ~~`DatabaseHelper`~~ **Supabase tables + RLS** (`schema.sql`), remove SQLite | A1, Z4 |
| ✅ **F1** | Zainab | `FocusScoreCalculator` + unit tests | A1 |
| ✅ **F4** | Zainab | `SessionProvider` | A1 |
| ✅ **A6** | Ali | `InsightsEngine` rules IN-01 to IN-03 + tests (no change) | A1 |

### Step 4 — Data layer and auth (Week 2)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| 🔄 **A3** | Ali | `SessionRepository` and `SubjectRepository`. **Redo:** rewrite with Supabase, same method names | A1, A2 |
| 🔄 **Z5** | Zoha | Auth service, Splash, Login, Sign Up, Forgot Password. **Redo:** Supabase Auth; reset with a code | Z2, Z4 |

> **A3 is the most important task in the project.** Session saving, History, Stats and Home all depend on it.

### Step 5 — Session flow starts (Week 2)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| 🔄 **F2** | Zainab | New Session screen. **Re-test** with subjects from Supabase | Z2, Z3, A3 |
| 🔄 **Z6** | Zoha | Logout and auth-state routing. **Re-test** with Supabase | Z3, Z5 |
| 🔄 **A10** | Ali | Seed demo data script. **Redo:** through the Supabase repositories | A3 |

### Step 6 — Active session (Week 2)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| ✅ **F3** | Zainab | Active Session screen: countdown, pause, state machine | F2 |

### Step 7 — Tracking (Week 3)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| ✅ **F5** | Zainab | `FocusTracker`: lifecycle, 3 s grace period, interruptions | F3, F4 |

### Step 8 — Save sessions (Week 3)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| 🔄 **F6** | Zainab | Save finished session and interruptions. **Re-test** with Supabase; add "Couldn't save" + Retry | F1, F5, A3 |

> **F6 unlocks Ali's History, Stats and Home.** Until sessions are really saved, those screens have nothing to show.

### Step 9 — Show the saved data (Week 3–4)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| ✅ **F7** | Zainab | Summary screen + score ring | F1, F6 |
| 🔄 **A4** | Ali | History list, swipe-to-delete with Undo. **Re-test** with Supabase; add "No internet" + Retry | A3, Z3, F6 |
| ✅ **A5** | Ali | Stats screen: week chart | A3, F6 |

### **HALFWAY MARK — end of Week 3**

Done by now: **Z1–Z6, F1–F7, A1–A4.** Demo: sign up → start session → leave app 3+ s → finish → Summary → History → swipe-delete + Undo → log out and in.

### Step 10 — Analytics and gestures (Week 4–5)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| **A7** | Ali | Insights screen, `insight_card`, `stat_card` | A6, Z3 |
| **A8** | Ali | Session Detail screen, Home with real data | A3, F6, A4 |
| **F8** | Zainab | Hold-to-end button, double-tap pause | F3 |
| **F9** | Zainab | Recovery of unfinished sessions (saved in `shared_preferences`), animations | F6, F7 |
| 🔄 **Z7** | Zoha | Manage Subjects screen. **Re-test** with Supabase | A3, Z3 |
| **Z8** | Zoha | Profile & Settings, `SettingsProvider`; edit name with Supabase `updateUser` | Z2, Z5 |

### Step 11 — Polish (Week 5–6)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| **A9** | Ali | Stats month view, remaining insight rules | A5, A6 |
| **F10** | Zainab | Widget tests for session widgets | F7, F8 |
| **Z9** | Zoha | Light theme, empty states, shell polish | Z2, all screens exist |
| **Z10** | Zoha | Login widget test; PR reviews | Z5 |

### Step 12 — Final (Week 6, everyone)

Bug fixing on real Android phones, final report, demo rehearsal. **The day before the demo, open the Supabase dashboard and make sure the project isn't paused** (free projects pause after about a week without use; press **Restore** if so).

---

## 2. Each Person's Own Order

Do your tasks in this order. "Needs" shows which teammate's work you must wait for.

### Zoha — App shell, Auth & Profile

| # | Task | Week | Needs from a teammate |
| --- | --- | --- | --- |
| 1 | ✅ Z1 Project setup | 1 | Nothing, you start the project |
| 2 | ✅ Z2 Theme | 1 | Nothing |
| 3 | 🔄 Z4 **Supabase** account, project, connection; remove Firebase. **Do first, now** | now | Nothing |
| 4 | ✅ Z3 Routes and nav shell | 1 | Nothing |
| 5 | 🔄 Z5 Auth service with Supabase Auth, reset with code | now | Nothing |
| 6 | 🔄 Z6 Logout and routing (re-test) | now | Nothing |
| 7 | Z10 Login test, PR reviews | 3+ | Nothing |
| 8 | 🔄 Z7 Manage Subjects (re-test) | 5 | **Ali's Supabase PR** (Section 0, step 3) |
| 9 | Z8 Profile & Settings | 5 | Nothing |
| 10 | Z9 Light theme and polish | 5–6 | Other screens being finished |

### Zainab — Focus Session

| # | Task | Week | Needs from a teammate |
| --- | --- | --- | --- |
| 1 | ✅ F1 Score calculator + tests | 1–2 | **Ali's A1** (models) |
| 2 | ✅ F4 SessionProvider | 2 | **Ali's A1** (models) |
| 3 | 🔄 F2 New Session screen (re-test) | 2 | **Zoha's Z5 + Ali's Supabase PR** (Section 0, steps 2–3) |
| 4 | ✅ F3 Active Session screen | 2 | Nothing new |
| 5 | ✅ F5 FocusTracker | 3 | Nothing new |
| 6 | 🔄 F6 Save session (re-test, add "Couldn't save" + Retry) | 3 | **Zoha's Z5 + Ali's Supabase PR** (Section 0, steps 2–3) |
| 7 | ✅ F7 Summary + score ring | 3 | Nothing new |
| 8 | F8 Hold-to-end, double-tap | 5 | Nothing new |
| 9 | F9 Recovery (in `shared_preferences`), animations | 5 | Nothing new |
| 10 | F10 Widget tests | 5–6 | Nothing new |

### Ali — Data, History & Analytics

| # | Task | Week | Needs from a teammate |
| --- | --- | --- | --- |
| 1 | ✅ A1 Models (no redo; fix "Firebase" comments) | 1 | Nothing |
| 2 | 🔄 A2 Supabase tables + RLS (was DatabaseHelper) | now | **Zoha's Z4** (Supabase project exists, you're invited) |
| 3 | 🔄 A3 Repositories (rewrite with Supabase) | now | Nothing new |
| 3b | 🔄 A10 Seed data (through repositories), fix build, open `feature/supabase` PR | now | Nothing new |
| 4 | ✅ A6 InsightsEngine + tests (no change) | 2–3 | Nothing new |
| 5 | 🔄 A4 History list (re-test, add "No internet" + Retry) | after PR | Nothing new |
| 6 | ✅ A5 Stats week chart | 4 | **Zainab's F6** (saved sessions) |
| 7 | A7 Insights screen | 4 | **Zoha's Z3** (nav) |
| 8 | A8 Session Detail, Home data | 4 | **Zainab's F6** |
| 9 | A9 Month view, more rules | 5 | Nothing new |

---

## 3. Who Is Waiting for Whom

| If this is late… | …these people are blocked |
| --- | --- |
| **Zoha's Z4 redo** (Supabase account and project) | Everyone: Zoha's Z5, Ali's A2/A3, and every re-test |
| **Zoha's Z5 redo** (Supabase Auth) | Everyone's testing: without login, no data can be saved or read (RLS) |
| **Ali's Supabase PR** (Section 0, step 3) | Everyone's re-tests (F2, F6, Z7, A4) and any new work that uses repositories |
| **Zoha's Z1** (project setup) | Everyone |
| **Ali's A1** (models) | Zainab (F1, F4) and Ali's own A2, A3, A6 |
| **Ali's A3** (repositories) | Zainab (F2, F6) and Zoha (Z7) |
| **Zoha's Z3** (nav shell) | Zainab (F2) and Ali (A4, A7) |
| **Zainab's F6** (save session) | Ali (A4, A5, A8) and Zainab's own F7, F9 |

**Critical chain — must not slip:**

`Z1 → A1 → A2 → A3 → F2 → F3 → F5 → F6 → A4 / A5 / A8`

**For the Supabase change right now:** `Z4 → (Z5 ∥ A2 → A3) → re-tests (F2, F6, Z7, A4)`

If any link is late, the demo is at risk. Check this chain at the start of every week.
