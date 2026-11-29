# FlowState — Product and Software Requirements Specification (PRD + SRS)

|  |  |
| --- | --- |
| **Project** | FlowState: a focus-analysis mobile app |
| **Course** | Mobile Application Development (Dart and Flutter), BSCS Semester III, ITU |
| **Group** | Group 12 (3 members) |
| **Time budget** | **2 to 2.5 weeks**, alongside 3 other course projects |
| **Document version** | 2.0: scope cut to fit the time budget |
| **Status** | For team review |

> **One-line pitch:** FlowState doesn't just tell you to focus, it measures how you *actually* focused and shows you how to improve.

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Product Overview (PRD)](#2-product-overview-prd)
3. [Scope: What We Build and What We Skip](#3-scope-what-we-build-and-what-we-skip)
4. [User Stories](#4-user-stories)
5. [Screens and Navigation](#5-screens-and-navigation)
6. [Functional Requirements](#6-functional-requirements)
7. [Focus Tracking and Score Rules](#7-focus-tracking-and-score-rules)
8. [Insights Rules](#8-insights-rules)
9. [Gestures](#9-gestures)
10. [Database Design](#10-database-design)
11. [Non-Functional Requirements](#11-non-functional-requirements)
12. [Technical Design](#12-technical-design)
13. [Flutter Learning Map](#13-flutter-learning-map)
14. [Team Roles and Work Split](#14-team-roles-and-work-split)
15. [Schedule (17 days)](#15-schedule-17-days)
16. [Testing Plan](#16-testing-plan)
17. [Risks and Limitations](#17-risks-and-limitations)
18. [Decisions](#18-decisions)
19. [Future Work](#19-future-work)
20. [Glossary](#20-glossary)

---

## 1. Introduction

### 1.1 Purpose

This document describes **what** FlowState must do and **how** the team will build it in **2 to 2.5 weeks**, part-time, while also working on three other course projects. Every feature here was chosen to be small enough for Flutter beginners to finish in that time.

### 1.2 Problem

Students sit for a 2-hour "study session" but truly focus for maybe 40 minutes. Phones, other apps and their own wandering minds keep pulling them away. Existing focus apps are just timers: they say *"go focus"* but never show *how well* you focused. **You can't fix what you can't see.**

### 1.3 Solution

FlowState runs a study session and records every time the user leaves the app and how long they were gone. At the end it gives a **Focus Score (0–100)**. After a few sessions it shows simple **insights** like "you focus best 8–10 AM".

### 1.4 Example

Same student, same day, two 45-minute sessions:

| Metric | Session 1 (10 AM) | Session 2 (9 PM) |
| --- | --- | --- |
| Time studied | 45 min | 45 min |
| Interruptions | 1 | 8 |
| Time away | 3 min | 8 min |
| Longest streak | 30 min | 9 min |
| **Focus Score** | **85** | **45** |

Same time, very different focus. (The calculation is in [Section 7.4](#74-worked-examples).)

---

## 2. Product Overview (PRD)

### 2.1 Goals

| # | Goal | How we know it's met |
| --- | --- | --- |
| G1 | Measure real focus, not just time | Every finished session shows interruptions, time away, longest streak and a Focus Score |
| G2 | Turn data into advice | After 3+ sessions the Insights screen shows 3 personal insights |
| G3 | Easy to use | A new user can start their first session within 60 seconds of signing up |
| G4 | Show the course's core Flutter skills | Screens and navigation, forms, state management, Firebase login, a local SQL database, app lifecycle, a chart and gestures |
| G5 | Finish on time | All **Must** items work on a real Android phone by Day 15 |

### 2.2 Target Platform

- **Android phones only** (Android 7.0 / API 24 and newer). iOS is not tested.

### 2.3 Design Direction

From our Assignment 01 mockups: **dark theme only**, near-black background, soft **light-blue accent**, rounded cards, bold headings, a circular score ring. Bottom navigation: **Home · Stats · Insights · History**.

---

## 3. Scope: What We Build and What We Skip

We use **MoSCoW** priorities. **Must** = the app we demo. **Should** = only after every Must works. **Won't** = not in this project, listed under [Future Work](#19-future-work).

| Priority | Features |
| --- | --- |
| **Must** | Sign up, log in, log out (Firebase) · Start a session (subject, goal, length) · Countdown with interruption tracking · Pause / resume · Long-press to end · Focus Score and Summary · Save sessions in SQLite · History list with swipe-to-delete · Home with real numbers · Stats: weekly bar chart + 2 cards · Insights: 3 rules · Dark theme |
| **Should** | Forgot-password email · Note on the Summary screen · Pull-to-refresh on History · Keep the screen awake during a session · "Add sample data" button for the demo · Animated score ring |
| **Won't (this project)** | Which-app tracking (Usage Access) · Do Not Disturb · Notifications · Cloud sync / Firestore · Month view · Subject management screen · Session detail screen · Recovering a session after the app is killed · Light theme · iOS |

**Rule:** nobody starts a Should item until every Must item works. If the team falls behind, cut items in the order given in [Section 15.3](#153-if-we-fall-behind).

---

## 4. User Stories

| ID | As a… | I want to… | So that… | Priority |
| --- | --- | --- | --- | --- |
| US-01 | new user | create an account with name, email and password | my sessions are saved under my account | Must |
| US-02 | returning user | stay logged in | I don't type my password every time | Must |
| US-03 | user | start a session with a subject, goal and length | the session has a clear purpose | Must |
| US-04 | user | see a countdown and my interruption count | I stay aware of my focus | Must |
| US-05 | user | pause and resume | a real break doesn't hurt my score | Must |
| US-06 | user | get a Focus Score at the end | I know how well I focused | Must |
| US-07 | user | see and delete past sessions | I can review my history | Must |
| US-08 | user | see a weekly chart | I can see if I'm improving | Must |
| US-09 | user | read insights about my focus | I know when and how I focus best | Must |
| US-10 | user | reset my password | I can get back in if I forget it | Should |
| US-11 | user | add a note after a session | I remember what helped | Should |

---

## 5. Screens and Navigation

### 5.1 Screen List (9 screens)

| # | Screen | Contents | From our wireframes |
| --- | --- | --- | --- |
| S1 | Login | Email, password, Log in button, links to Sign Up and Forgot Password | Wireframe 1 |
| S2 | Sign Up | Name, email, password, confirm password | Storyboard 1 |
| S3 | Home | Greeting, average score ring (last 7 days), today's focus time, **Start Session** button | Wireframe 2 |
| S4 | New Session | Subject, goal, length chips (15 / 25 / 45 / 60 min), **Begin Focus** | Wireframe 3, Mockup 2 |
| S5 | Active Session | Subject, countdown ring, interruption count, Pause and End buttons | Wireframe 4 |
| S6 | Summary | Score ring, message, focus time, interruptions, best streak, note (Should), Done | Wireframe 5, Mockup 3 |
| S7 | Stats | Weekly bar chart, "Total focus" card, "Average score" card | Mockup 1 |
| S8 | Insights | 3 insight cards, or "Complete N more sessions" message | Storyboard 3 |
| S9 | History | List of sessions with subject, date and score | Storyboard 3 |

**Forgot Password** is a simple dialog on the Login screen, not its own screen. **Log out** is an icon in the Home app bar, so we don't need a Profile screen.

### 5.2 Navigation Flow

```
App start ──(StreamBuilder on Firebase auth state)──┐
                                                    │
        not logged in ◄─────────────────────────────┴──────► logged in
              │                                                 │
      Login ◄──► Sign Up                              Bottom Nav (4 tabs)
                                                        ├── Home ──► New Session ──► Active Session ──► Summary ──► back to Home
                                                        ├── Stats
                                                        ├── Insights
                                                        └── History
```

- Active Session hides the bottom nav and blocks the back button (`PopScope`), so the user can't leave by accident.
- After **Summary → Done**, the session screens are cleared (`Navigator.popUntil`) and the user lands on Home.

---

## 6. Functional Requirements

"The app shall…" is implied.

### 6.1 Login (FR-AUTH)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-AUTH-01 | Sign up with name, email, password (min 6 characters, Firebase's minimum) and confirm password. Save the name as the Firebase display name. | Must |
| FR-AUTH-02 | Check fields before submitting: valid email, password length, passwords match, name not empty. Show errors under the fields. | Must |
| FR-AUTH-03 | Log in with email and password. Show a readable message for wrong password, unknown email or no internet. | Must |
| FR-AUTH-04 | Stay logged in after closing the app. | Must |
| FR-AUTH-05 | Log out from the Home app bar and go back to Login. | Must |
| FR-AUTH-06 | Show a loading spinner and disable the button while waiting for Firebase. | Must |
| FR-AUTH-07 | "Forgot password?" dialog sends a reset email. | Should |

### 6.2 Home (FR-HOME)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-HOME-01 | Greet the user by first name. | Must |
| FR-HOME-02 | Show a ring with the average Focus Score of the last 7 days, or "—" if there are no sessions. | Must |
| FR-HOME-03 | Show today's total focused time (e.g. "1h 20m"). | Must |
| FR-HOME-04 | **Start Session** button opens New Session. | Must |

### 6.3 New Session (FR-NEW)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-NEW-01 | Subject text field (required, max 40 characters). Show the user's previous subjects as tappable chips to fill it quickly. | Must |
| FR-NEW-02 | Goal text field (optional, max 100 characters). | Must |
| FR-NEW-03 | Length chips: 15, 25, 45, 60 min. In debug builds, also show a **1 min** chip for testing and the demo. | Must |
| FR-NEW-04 | **Begin Focus** is disabled until a subject is entered. | Must |

### 6.4 Active Session (FR-ACT)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-ACT-01 | Show the remaining time (mm:ss) inside a ring that empties as time passes. | Must |
| FR-ACT-02 | Detect leaving and returning to the app and record interruptions (rules in [Section 7](#7-focus-tracking-and-score-rules)). | Must |
| FR-ACT-03 | Show the live interruption count. | Must |
| FR-ACT-04 | Pause / Resume button (and double-tap anywhere). While paused, the countdown stops and leaving the app is not counted. | Must |
| FR-ACT-05 | End requires a **2-second long-press** on End, with a filling progress bar. A quick tap shows "Hold to end". | Must |
| FR-ACT-06 | When the time reaches 0, go to Summary automatically. If the user was away when time ran out, the session ends at the planned time. | Must |
| FR-ACT-07 | Sessions shorter than 30 seconds are not saved (show a message). | Must |
| FR-ACT-08 | Keep the screen on during the session (`wakelock_plus`). | Should |

### 6.5 Summary (FR-SUM)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-SUM-01 | Show the Focus Score in a ring with a message for its score band ([7.5](#75-score-bands)). | Must |
| FR-SUM-02 | Show focus time, interruptions and best streak. | Must |
| FR-SUM-03 | Save the session and its interruptions to the database. | Must |
| FR-SUM-04 | Note field "A note for future you" (max 200 characters), saved with the session. | Should |
| FR-SUM-05 | Score counts up from 0 with an animation. | Should |

### 6.6 History (FR-HIST)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-HIST-01 | List all sessions, newest first. Each row: subject, date and time, length, score (colored by band). | Must |
| FR-HIST-02 | Swipe left to delete, with an **Undo** snackbar. | Must |
| FR-HIST-03 | Show "No sessions yet" when the list is empty. | Must |
| FR-HIST-04 | Pull down to refresh. | Should |

### 6.7 Stats (FR-STAT)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-STAT-01 | Bar chart of the average Focus Score for each of the last 7 days. Days without sessions show an empty bar. | Must |
| FR-STAT-02 | Tapping a bar shows its exact value (built into `fl_chart`). | Must |
| FR-STAT-03 | Two cards: total focus time this week, average score this week. | Must |

### 6.8 Insights (FR-INS)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-INS-01 | With fewer than 3 sessions, show "Complete N more sessions to unlock insights". | Must |
| FR-INS-02 | Otherwise show the 3 insights from [Section 8](#8-insights-rules), each as a card with a title, the finding and one line of advice. | Must |

### 6.9 Demo Helper (FR-DEMO)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-DEMO-01 | In debug builds only, a hidden button (long-press the app title on Home) adds about 15 sample sessions over the last 7 days, so Stats and Insights have data on demo day. | Should |

---

## 7. Focus Tracking and Score Rules

### 7.1 How We Detect Leaving the App

Flutter's `AppLifecycleListener` tells us when the app goes to the background and comes back.

- App goes to **`paused` / `hidden`** → remember `leftAt = DateTime.now()`.
- App comes back (**`resumed`**) → `away = now − leftAt`.
- If `away` is **3 seconds or more**, it counts as an **interruption**. Shorter visits are ignored.
- `inactive` alone (pulling down the notification shade) does **not** count.
- While the user has **paused** the session, leaving the app does not count.

**Important:** calculate time from timestamps (`DateTime.now()`). Don't count timer ticks, because timers don't run while the app is in the background. A `Timer.periodic(1 second)` is only used to redraw the countdown.

### 7.2 Measurements

| Symbol | Name | Meaning |
| --- | --- | --- |
| P | Planned time | Length the user chose |
| T | Session time | Start to end, minus time paused |
| D | Distraction time | Total time away (all interruptions) |
| N | Interruptions | Number of interruptions |
| L | Longest streak | Longest stretch with no interruption |

### 7.3 Focus Score Formula

```
focusRatio  = (T − D) / T        // how much of the time you were actually here
streakRatio = L / T              // how long your best unbroken stretch was
completion  = min(T / P, 1)      // did you finish the planned time?
penalty     = min(N × 3, 30)     // each interruption costs 3 points, max 30

score = clamp(round(60 × focusRatio + 25 × streakRatio + 15 × completion − penalty), 0, 100)
```

This is one small pure-Dart function (`calculateFocusScore`) in `lib/logic/focus_score.dart`, with unit tests.

### 7.4 Worked Examples

**Session 1** (P = T = 45 min, D = 3 min, N = 1, L = 30 min)
`60 × 42/45 + 25 × 30/45 + 15 − 3 = 56.0 + 16.7 + 15 − 3 = 84.7 → 85`

**Session 2** (P = T = 45 min, D = 8 min, N = 8, L = 9 min)
`60 × 37/45 + 25 × 9/45 + 15 − 24 = 49.3 + 5.0 + 15 − 24 = 45.3 → 45`

### 7.5 Score Bands

| Score | Label | Color | Message |
| --- | --- | --- | --- |
| 80–100 | Great | Mint | "Great focus, {name}!" |
| 60–79 | Good | Light blue | "Good session, {name}." |
| 40–59 | Fair | Amber | "Some distractions crept in." |
| 0–39 | Tough | Coral | "Tough one. Try a shorter session next time." |

---

## 8. Insights Rules

Three rules, all written in Dart over the user's list of sessions (`lib/logic/insights.dart`). Each rule only appears once its data is available.

| ID | Insight | Rule | Shown when | Example |
| --- | --- | --- | --- | --- |
| IN-01 | Best time of day | Group sessions by start hour into 2-hour slots (8–10, 10–12, …). The slot with the highest average score wins. | A slot has 2+ sessions | "You focus best 8–10 AM. Plan hard topics then." |
| IN-02 | Best subject | Subject with the highest average score. | A subject has 2+ sessions | "You focus best on Database Systems." |
| IN-03 | When focus breaks | Average minute of the **first** interruption across sessions that had one. | 2+ sessions with an interruption | "Your focus usually breaks around 22 min. Try 20-minute sessions." |

---

## 9. Gestures

| ID | Gesture | Where | Action | Flutter widget | Priority |
| --- | --- | --- | --- | --- | --- |
| GS-01 | Swipe left | History row | Delete, with Undo | `Dismissible` | Must |
| GS-02 | Long-press 2 s | End button | End the session | `GestureDetector` + `AnimationController` | Must |
| GS-03 | Double-tap | Active Session screen | Pause / resume | `GestureDetector(onDoubleTap)` | Must |
| GS-04 | Tap a bar | Stats chart | Show exact value | `fl_chart` touch tooltip | Must |
| GS-05 | Pull down | History | Refresh | `RefreshIndicator` | Should |
| GS-06 | Long-press | Home title (debug) | Add sample data | `GestureDetector(onLongPress)` | Should |

Each gesture also has a visible button or hint, so users who don't know it can still do the action.

---

## 10. Database Design

### 10.1 Where Data Lives

| Data | Where | Package |
| --- | --- | --- |
| Accounts | Firebase Authentication | `firebase_auth` |
| Sessions and interruptions | **SQLite** on the phone | `sqflite`, `path` |

Each session row stores the Firebase `user_id`, so two accounts on one phone never see each other's data.

### 10.2 Tables (one-to-many)

```
┌──────────────────────────┐ 1        * ┌──────────────────────┐
│         sessions         │────────────│    interruptions     │
├──────────────────────────┤            ├──────────────────────┤
│ id (PK)                  │            │ id (PK)              │
│ user_id                  │            │ session_id (FK)      │
│ subject                  │            │ left_at              │
│ goal                     │            │ duration_seconds     │
│ planned_seconds          │            └──────────────────────┘
│ started_at               │
│ ended_at                 │
│ active_seconds      (T)  │
│ distraction_seconds (D)  │
│ interruption_count  (N)  │
│ longest_streak_sec  (L)  │
│ focus_score              │
│ note                     │
└──────────────────────────┘
```

### 10.3 SQL

Times are stored as **milliseconds since epoch** (`INTEGER`), because SQLite has no date type and integers sort easily.

```sql
CREATE TABLE sessions (
  id                      INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id                 TEXT    NOT NULL,
  subject                 TEXT    NOT NULL,
  goal                    TEXT,
  planned_seconds         INTEGER NOT NULL,
  started_at              INTEGER NOT NULL,
  ended_at                INTEGER NOT NULL,
  active_seconds          INTEGER NOT NULL,
  distraction_seconds     INTEGER NOT NULL,
  interruption_count      INTEGER NOT NULL,
  longest_streak_seconds  INTEGER NOT NULL,
  focus_score             INTEGER NOT NULL,
  note                    TEXT
);

CREATE TABLE interruptions (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id        INTEGER NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
  left_at           INTEGER NOT NULL,
  duration_seconds  INTEGER NOT NULL
);
```

Turn on foreign keys in `onConfigure` (`PRAGMA foreign_keys = ON`) so deleting a session also deletes its interruptions.

A session is saved **once, at the end** (FR-SUM-03): insert the session, then its interruptions, inside one `db.transaction`.

### 10.4 Database Methods (`DatabaseHelper`)

All SQL lives in this one class. Screens never write SQL.

| Method | Used by |
| --- | --- |
| `Future<int> insertSession(FocusSession s, List<Interruption> list)` | Summary |
| `Future<List<FocusSession>> getSessions(String userId)` | History, Stats, Insights, Home |
| `Future<List<Interruption>> getInterruptions(int sessionId)` | Insights (IN-03) |
| `Future<void> deleteSession(int id)` | History |
| `Future<void> updateNote(int id, String note)` | Summary (Should) |

### 10.5 Dart Models

- `FocusSession` (`lib/models/focus_session.dart`) with `toMap()` / `fromMap()`
- `Interruption` (`lib/models/interruption.dart`) with `toMap()` / `fromMap()`
- `Insight` (not stored): `title`, `message`, `advice`

---

## 11. Non-Functional Requirements

| ID | Category | Requirement |
| --- | --- | --- |
| NFR-01 | Accuracy | Session time and time away are correct to within ±1 second (timestamps, not ticks). |
| NFR-02 | Offline | Everything except sign up, login and password reset works without internet. |
| NFR-03 | Battery | No background service; tracking uses only lifecycle events. |
| NFR-04 | Privacy | Session data stays on the phone. Passwords are handled only by Firebase. |
| NFR-05 | Usability | Buttons at least 48×48 dp; delete always offers Undo. |
| NFR-06 | Consistency | All colors and text styles come from `lib/theme.dart`. |
| NFR-07 | Code quality | `flutter analyze` shows no errors before merging to `main`. |

---

## 12. Technical Design

### 12.1 Packages

| Need | Package |
| --- | --- |
| Login | `firebase_core`, `firebase_auth` |
| State management | `provider` |
| Database | `sqflite`, `path` |
| Chart | `fl_chart` |
| Date formatting | `intl` |
| Keep screen on (Should) | `wakelock_plus` |

### 12.2 Architecture (kept simple)

```
Screens (widgets)  ──read / call──►  Providers (ChangeNotifier)  ──►  DatabaseHelper (sqflite)
                                            │                       └►  FirebaseAuth
                                            └──►  logic/ (pure Dart: score, insights)
```

- **Screens** only draw UI and call provider methods.
- **Providers** hold state: `AuthProvider` (current user) and `SessionProvider` (the active session and the session list).
- **`logic/`** is plain Dart with no Flutter imports, which makes it easy to unit test.

### 12.3 Folder Structure

```
lib/
├── main.dart                  # Firebase.initializeApp, runApp, providers
├── theme.dart                 # dark theme, colors, text styles
├── models/
│   ├── focus_session.dart
│   └── interruption.dart
├── data/
│   └── database_helper.dart
├── logic/
│   ├── focus_score.dart       # calculateFocusScore + score bands
│   └── insights.dart          # the 3 insight rules
├── providers/
│   ├── auth_provider.dart
│   └── session_provider.dart
├── screens/
│   ├── login_screen.dart
│   ├── sign_up_screen.dart
│   ├── main_shell.dart        # bottom navigation
│   ├── home_screen.dart
│   ├── new_session_screen.dart
│   ├── active_session_screen.dart
│   ├── summary_screen.dart
│   ├── stats_screen.dart
│   ├── insights_screen.dart
│   └── history_screen.dart
└── widgets/
    ├── score_ring.dart        # CustomPainter ring, used on Home, Active Session and Summary
    └── hold_to_end_button.dart
test/
├── focus_score_test.dart
└── insights_test.dart
```

### 12.4 Active Session States

```
 [running] ──app hidden──► [away] ──app resumed (≥3 s = interruption)──► [running]
     │  ▲
pause│  │resume
     ▼  │
  [paused]  (leaving the app is ignored here)

 [running] ──time up OR hold End──► [finished] ──► calculate score ──► Summary (save)
```

---

## 13. Flutter Learning Map

Where each course topic shows up in FlowState. Useful for the demo and viva.

| Course topic | Where it's used |
| --- | --- |
| Dart classes, null safety, `toMap` / `fromMap` | Models |
| `async` / `await`, `Future` | Firebase calls, database calls |
| `Stream` + `StreamBuilder` | Firebase auth state decides Login vs Home |
| Lists and collection methods (`where`, `map`, `fold`) | Insights rules, Stats |
| Stateless vs Stateful widgets | Cards vs Active Session |
| Layouts (`Column`, `Row`, `Stack`, `Expanded`) | Every screen |
| `ListView.builder` | History |
| Navigation (`push`, `pushReplacement`, `popUntil`) | Session flow |
| Bottom navigation (`NavigationBar`) | Main shell |
| Forms and validation (`Form`, `TextFormField`) | Login, Sign Up, New Session |
| State management (`provider`, `ChangeNotifier`) | Auth and sessions |
| App lifecycle (`AppLifecycleListener`) | Interruption tracking |
| `Timer` | Countdown |
| SQLite (`sqflite`), SQL, CRUD | Saving, listing and deleting sessions |
| Firebase Authentication | Sign up, log in, log out |
| Theming (`ThemeData`) | Dark theme |
| `CustomPainter` | Score ring |
| Animation (`AnimationController`) | Hold-to-end button |
| Gestures | See [Section 9](#9-gestures) |
| Charts (third-party package) | Stats |
| Snackbars and dialogs | Undo delete, forgot password |
| Unit tests | Score and insights |

---

## 14. Team Roles and Work Split

Each member owns one area from data to UI. Swap areas if the team prefers.

| Member | Area | Owns |
| --- | --- | --- |
| **Member 1** | App shell and Login | Firebase setup, `main.dart`, `theme.dart`, `AuthProvider`, Login, Sign Up, forgot-password dialog, bottom navigation, Home screen, merging PRs |
| **Member 2** | Focus Session | New Session, Active Session (lifecycle tracking, timer, pause, double-tap), hold-to-end button, `focus_score.dart` + tests, Summary, score ring widget |
| **Member 3** | Data and Analytics | Models, `DatabaseHelper`, `SessionProvider` list methods, History (swipe delete, undo, refresh), Stats chart, `insights.dart` + tests, Insights screen, sample-data button |

**Day 1 together (about 1 hour):** agree on the `FocusSession` and `Interruption` fields ([Section 10](#10-database-design)) and the `DatabaseHelper` method names. Member 1 pushes the empty app shell with the theme. After that, all three can work in parallel without waiting on each other.

**Git:** one branch per feature, small pull requests to `main`, and a teammate glances at each one before merging. See [GIT_GUIDE.md](../GIT_GUIDE.md).

---

## 15. Schedule (17 days)

Assumes about 1–2 hours per person per day, alongside other courses.

### 15.1 Plan

| Days | Phase | Member 1 | Member 2 | Member 3 | Done when |
| --- | --- | --- | --- | --- | --- |
| 1–3 | **Setup** | Firebase project, `flutterfire configure`, theme, bottom nav with empty tabs | Score function + unit tests | Models, `DatabaseHelper` (create tables, insert, get) | App runs with 4 empty tabs; score tests pass; DB saves and reads a test row |
| 4–7 | **Core** | Login, Sign Up, logout, auth gate | New Session, Active Session with countdown and pause | History list from DB, swipe-to-delete + Undo | A user can sign up, start a session and see the countdown |
| 8–11 | **Tracking** | Home screen with real numbers | Interruption tracking, hold-to-end, Summary, save to DB | Stats chart and cards | **Full loop works:** login → session → leave app → Summary → History → Stats |
| 12–14 | **Insights and polish** | Forgot password, loading states, error messages | Score ring polish, wakelock, note | Insights rules + tests + screen, sample-data button | All **Must** items pass the checklist in [16.2](#162-manual-checklist-real-android-phone) |
| 15–17 | **Buffer and demo** | Everyone: fix bugs on real phones, screenshots, report, rehearse demo | | | Demo-ready APK built (`flutter build apk`) |

### 15.2 Milestone Checks

- **End of Day 7:** login works and a session can start. If not, the whole team helps the blocked area first.
- **End of Day 11:** the full loop works end to end. This is the most important checkpoint.
- **End of Day 14:** feature freeze. After this, only bug fixes.

### 15.3 If We Fall Behind

Cut in this order, top first:

1. All **Should** items (forgot password, note, wakelock, pull-to-refresh, animation)
2. Insight IN-03 (keep IN-01 and IN-02)
3. Double-tap to pause (keep the Pause button)
4. Stats cards (keep the chart)

Never cut: login, session + interruption tracking, score, saving to the database, History with swipe-to-delete. Those are the heart of the project.

---

## 16. Testing Plan

### 16.1 Unit Tests (`flutter test`)

| File | Checks |
| --- | --- |
| `focus_score_test.dart` | Example sessions give 85 and 45; no interruptions gives 100; score stays within 0–100; penalty stops at 30 |
| `insights_test.dart` | Fewer than 3 sessions gives no insights; the correct best slot, best subject and average first interruption on sample data |

### 16.2 Manual Checklist (real Android phone)

| # | Steps | Expected |
| --- | --- | --- |
| M1 | Sign up, close the app, reopen | Still logged in, on Home |
| M2 | Start a 1-min session and stay in the app | Score 100, 0 interruptions |
| M3 | Start a session, open WhatsApp for 10 s, come back, repeat once | 2 interruptions, about 20 s away |
| M4 | Leave the app for 2 s | Not counted |
| M5 | Pause, leave for 10 s, come back, resume | Not counted; timer didn't move while paused |
| M6 | Tap End quickly, then hold End for 2 s | Quick tap shows a hint; holding ends the session |
| M7 | Finish a session, open History | New session is at the top |
| M8 | Swipe it left, tap Undo | It comes back |
| M9 | Log out, log in as another user | The first user's sessions don't appear |

---

## 17. Risks and Limitations

| Risk / Limitation | Plan |
| --- | --- |
| Firebase setup problems block login | Do it on Day 1. Others work on screens that don't need login meanwhile. |
| Locking the screen counts as leaving the app | Keep the screen on (FR-ACT-08); tell users to press Pause for breaks. |
| If Android kills the app mid-session, that session is lost | Accepted for this project; it's saved only at the end. |
| We can't see *which* app the user opened | Out of scope; listed in Future Work. |
| Little real data for Insights by demo day | Sample-data button (FR-DEMO-01), and the team logs real study sessions from Day 11. |
| Other course deadlines eat into the time | Feature freeze on Day 14 and the cut list in [15.3](#153-if-we-fall-behind). |
| Merge conflicts in `main.dart` / `theme.dart` | Only Member 1 edits these; others ask. |

---

## 18. Decisions

| # | Decision |
| --- | --- |
| D1 | ✅ **Firebase Auth** (email and password) for login. |
| D2 | ✅ Session data stays in **local SQLite** only (no cloud sync). |
| D3 | ✅ **`provider`** for state management. |
| D4 | ✅ Interruption grace period: **3 seconds**. |
| D5 | ✅ Score weights **60 / 25 / 15, −3 per interruption**. Tune after real use if scores feel unfair. |

---

## 19. Future Work

Not built in this project, but good to mention in the report and demo as next steps:

- Detect **which app** distracted the user (Android Usage Access).
- Do Not Disturb during sessions, and a "session finished" notification.
- Cloud backup with Firestore, so data follows the account across phones.
- Month view, session detail screen, subject management.
- Recover a session if the app is killed.
- More insights: best weekday, ideal session length, weekly trend.
- Light theme and iOS support.

---

## 20. Glossary

| Term | Meaning |
| --- | --- |
| **Session** | One focused study period with a subject, goal and planned length |
| **Interruption** | Leaving the app for 3 seconds or more during a running session |
| **Distraction time** | Total time spent outside the app during a session |
| **Longest streak** | Longest stretch of a session with no interruption |
| **Focus Score** | 0–100 number for session quality ([Section 7](#7-focus-tracking-and-score-rules)) |
| **Insight** | A pattern found across sessions, with advice |
| **App lifecycle** | The states a Flutter app moves through: resumed, inactive, hidden, paused, detached |
| **MoSCoW** | Prioritization: Must, Should, Could, Won't |
| **PRD / SRS** | Product Requirements Document / Software Requirements Specification |
| **CRUD** | Create, Read, Update, Delete |
