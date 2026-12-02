# FlowState — Product \& Software Requirements Specification (PRD + SRS)

|  |  |
| --- | --- |
| **Project** | FlowState: a focus-analysis mobile app |
| **Course** | Mobile Application Development (Dart \& Flutter), BSCS Semester III, ITU |
| **Group** | Group 12 |
| **Members** | Zainab Tariq (BSCS25086), Group Leader · Zoha Sohail (BSCS25020) · Ali Zafar Awan (BSCS25042) |
| **Document version** | 1.0 (draft) |
| **Status** | For team review |

> **One-line pitch:** FlowState doesn't just tell you to focus, it measures how you *actually* focused and shows you how to improve.

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Product Overview (PRD)](#2-product-overview-prd)
3. [Users \& User Stories](#3-users--user-stories)
4. [Scope \& Priorities](#4-scope--priorities)
5. [Screens \& Navigation](#5-screens--navigation)
6. [Functional Requirements](#6-functional-requirements)
7. [Focus Tracking \& Score Rules](#7-focus-tracking--score-rules)
8. [Insights Rules](#8-insights-rules)
9. [Gestures](#9-gestures)
10. [Data \& Database Design](#10-data--database-design)
11. [Non-Functional Requirements](#11-non-functional-requirements)
12. [Technical Design](#12-technical-design)
13. [Flutter Learning Map](#13-flutter-learning-map)
14. [Team Roles \& Work Split](#14-team-roles--work-split)
15. [Milestones](#15-milestones)
16. [Testing Plan](#16-testing-plan)
17. [Risks \& Limitations](#17-risks--limitations)
18. [Open Decisions](#18-open-decisions)
19. [Glossary](#19-glossary)

---

## 1. Introduction

### 1.1 Purpose

This document describes **what** FlowState must do and **how** the team plans to build it. It is the single reference for all three members while building the app, and the basis for the final course demo and report.

### 1.2 Problem

Students sit for a 2-hour "study session" but truly focus for maybe 40 minutes. Phones, other apps and their own wandering minds keep pulling them away. Existing focus apps are just timers: they say *"go focus"* but never show *how well* you focused. **You can't fix what you can't see.**

### 1.3 Solution

FlowState runs a study session and quietly records every time the user leaves the app, how long they were gone, and their longest unbroken stretch. At the end it gives a **Focus Score (0–100)**. Over many sessions it finds **patterns** ("you focus best 9–11 AM", "your focus breaks around 40 minutes") and turns them into advice.

### 1.4 Example

Same student, same day, two 45-minute sessions:

| Metric | Session 1 (10 AM) | Session 2 (9 PM) |
| --- | --- | --- |
| Time studied | 45 min | 45 min |
| Interruptions | 1 | 8 |
| Time away | 3 min | 8 min |
| Longest streak | 30 min | 9 min |
| **Focus Score** | **85** | **45** |

Same time, very different focus. After a week FlowState says: *"Study hard topics in the morning."* (The score calculation is shown in [Section 7.4](#74-worked-examples).)

### 1.5 Definitions

See the [Glossary](#19-glossary) at the end.

---

## 2. Product Overview (PRD)

### 2.1 Vision

Become the student's honest "focus mirror": a simple app that measures real focus and helps the student plan better study sessions.

### 2.2 Goals

| # | Goal | How we know it's met |
| --- | --- | --- |
| G1 | Measure real focus, not just time | Every completed session shows interruptions, time away, longest streak and a Focus Score |
| G2 | Turn data into advice | After 5+ sessions the Insights screen shows at least 3 personal insights |
| G3 | Feel calm and easy to use | A new user can start their first session within 60 seconds of signing up |
| G4 | Show solid Flutter skills | The app uses: multiple screens \& navigation, forms, state management, a local SQL database, authentication, app lifecycle, custom drawing, charts and gestures |

### 2.3 Non-Goals (what FlowState will NOT do)

- Block or lock other apps.
- Social features, friends, leaderboards.
- Web or desktop versions.
- Full app-switch tracking on iOS (not allowed by iOS).

### 2.4 Target Platform

- **Primary:** Android phones, Android 7.0 (API 24) and newer.
- **Secondary:** iOS builds may run, but app-usage features are Android-only.

### 2.5 Design Direction

Taken from our mockups (Assignment 01): **dark theme**, near-black background, **soft light-blue accent** (`#A8C8EC`-ish) with a mint gradient for highlights, rounded cards, big bold headings, a circular score ring. Calm, minimal, no clutter. Bottom navigation bar with **Home · Stats · Insights · History**.

---

## 3. Users \& User Stories

### 3.1 Persona

**Ayesha, 20, CS student.** Studies in the evening with her phone beside her. Feels busy all day but her grades don't reflect it. Wants to know *when* and *why* she loses focus, without a complicated app.

### 3.2 User Stories

| ID | As a… | I want to… | So that… | Priority |
| --- | --- | --- | --- | --- |
| US-01 | new user | create an account with name, email and password | my sessions are saved under my name | Must |
| US-02 | returning user | log in and stay logged in | I don't type my password every time | Must |
| US-03 | user | start a session with a subject, a goal and a length | the session has a clear purpose | Must |
| US-04 | user | see a countdown and my interruption count while studying | I stay aware of my focus | Must |
| US-05 | user | pause and resume a session | a real break doesn't hurt my score | Must |
| US-06 | user | get a Focus Score and summary at the end | I know how well I focused | Must |
| US-07 | user | write a short note after a session | I remember what helped or hurt | Should |
| US-08 | user | browse, edit and delete my past sessions | I can review and clean up my history | Must |
| US-09 | user | see charts of my scores by week and month | I can see if I'm improving | Must |
| US-10 | user | read personal insights | I know when and how I focus best | Must |
| US-11 | user | see which apps pull me away most | I know my biggest distraction | Could |
| US-12 | user | silence notifications during a session | fewer things pull me away | Could |
| US-13 | user | reset my password | I can get back in if I forget it | Should |
| US-14 | user | manage my subjects (add, rename, reorder, delete) | session setup is quick | Should |

---

## 4. Scope \& Priorities

We use **MoSCoW** priorities. The **Must** list is our minimum passing product. We only start **Should** items when all **Must** items work, and **Could** items only after that.

| Priority | Features |
| --- | --- |
| **Must** | Sign up / log in / log out · New Session · Active Session with interruption tracking · Pause/resume · Focus Score \& Summary · SQLite database · History (list, delete, edit note) · Stats chart (week) · Insights (at least 3 rules) · Core gestures (swipe-to-delete, long-press to end, double-tap pause) · Dark theme |
| **Should** | Forgot password · Session note · Subjects management with drag-to-reorder · Stats month view · Recover an unfinished session after the app was killed · Keep screen awake during session · Light theme option · Profile screen |
| **Could** | Which-app-distracted-me tracking (Android Usage Access) · Mute alerts (Do Not Disturb) · "Session finished" notification · Cloud backup (Firestore) · Export history as CSV · Pinch-to-zoom on chart |
| **Won't (this course)** | App blocking · Social features · iOS app tracking · Web/desktop |

---

## 5. Screens \& Navigation

### 5.1 Screen List

| # | Screen | Purpose | From wireframe/mockup |
| --- | --- | --- | --- |
| S1 | Splash | Show logo, check if logged in, route to Login or Home | (new) |
| S2 | Login | Email + password, link to Sign Up and Forgot Password | Wireframe 1, Storyboard 1 |
| S3 | Sign Up | Name, email, password, confirm password | Storyboard 1 |
| S4 | Forgot Password | Email field, sends reset link | Storyboard 1 |
| S5 | Home | Today's focus time, last/average Focus Score ring, "Best: 9–11 AM" chip, **Start Session** button | Wireframe 2 |
| S6 | New Session | Subject (pick or type), goal, length (25/45/60 or custom), mute alerts toggle, **Begin Focus** | Wireframe 3, Mockup 2 |
| S7 | Active Session | Subject title, countdown ring, interruption counter, Pause / End | Wireframe 4 |
| S8 | Summary | Score ring, message ("Great focus, Ayesha."), focus time, interruptions, best streak, note field, Done | Wireframe 5, Mockup 3 |
| S9 | Stats | Week/Month toggle, bar chart of daily average score, total focus card, best streak card, consistency dots | Mockup 1, Storyboard 3 |
| S10 | Insights | Insight cards (best time, focus drop-off, best subject, …) | Storyboard 3 |
| S11 | History | List of past sessions (subject, date, score), tap for detail | Storyboard 3 |
| S12 | Session Detail | All numbers for one session + list of interruptions + note | (new) |
| S13 | Profile \& Settings | Name, email, default length, theme, manage subjects, delete all data, log out (opened from the avatar top-right) | (new, avatar in mockups) |
| S14 | Manage Subjects | Add, rename, delete, drag to reorder subjects | (new) |

### 5.2 Navigation Flow

```
Splash ──(not logged in)──► Login ◄──► Sign Up
   │                          │
   │                          └──► Forgot Password
   │
   └──(logged in)──► Main Shell (Bottom Nav)
                        ├── Home ──► New Session ──► Active Session ──► Summary ──► Home
                        ├── Stats
                        ├── Insights
                        └── History ──► Session Detail
                     Avatar (any tab) ──► Profile & Settings ──► Manage Subjects
```

Rules:

- The **Active Session** screen hides the bottom nav and blocks the Android back button (it shows "Hold the End button to finish" instead). This stops accidental exits.
- After **Summary → Done**, the user returns to Home and the session stack is cleared (the user can't press Back into a finished session).

---

## 6. Functional Requirements

Format: **ID · Requirement · Priority**. "The app shall…" is implied.

### 6.1 Authentication (FR-AUTH)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-AUTH-01 | Let a user sign up with name, email, password (min 8 chars) and confirm password. | Must |
| FR-AUTH-02 | Validate fields before submitting: valid email format, password length, passwords match, name not empty. Show the error under the field. | Must |
| FR-AUTH-03 | Let a user log in with email and password and show a clear message for wrong credentials or no internet. | Must |
| FR-AUTH-04 | Keep the user logged in between app launches until they log out. | Must |
| FR-AUTH-05 | Let a user log out from Profile; return to Login. | Must |
| FR-AUTH-06 | Let a user request a password-reset email. | Should |
| FR-AUTH-07 | Show a loading indicator and disable the button while a request is in progress. | Must |

### 6.2 Home (FR-HOME)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-HOME-01 | Greet the user by first name. | Must |
| FR-HOME-02 | Show a score ring with the average Focus Score of the last 7 days (or "—" if none). | Must |
| FR-HOME-03 | Show today's total focused time as h / min. | Must |
| FR-HOME-04 | Show the "best time" chip from Insights when available. | Should |
| FR-HOME-05 | A **Start Session** button opens New Session. | Must |
| FR-HOME-06 | If an unfinished session is found (app was killed), offer **Resume** or **Finish now**. | Should |

### 6.3 New Session (FR-NEW)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-NEW-01 | Pick a subject from the user's list or type a new one (new subjects are saved automatically). | Must |
| FR-NEW-02 | Optional goal text (max 100 characters). | Must |
| FR-NEW-03 | Pick a length: 25, 45 or 60 min chips, or a custom length from 5 to 180 min. | Must |
| FR-NEW-04 | The last used subject and length are pre-selected. | Should |
| FR-NEW-05 | Mute alerts toggle: turns on Do Not Disturb during the session (asks permission the first time). | Could |
| FR-NEW-06 | **Begin Focus** is disabled until a subject is chosen. | Must |

### 6.4 Active Session (FR-ACT)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-ACT-01 | Show a countdown (mm:ss) inside a ring that empties as time passes. | Must |
| FR-ACT-02 | Detect when the user leaves the app and when they come back (see [Section 7](#7-focus-tracking--score-rules)); record each as an interruption. | Must |
| FR-ACT-03 | Show the live interruption count. | Must |
| FR-ACT-04 | Pause/Resume: while paused, the countdown stops and leaving the app is **not** counted. | Must |
| FR-ACT-05 | End: the user must **long-press End for 2 seconds** (with a filling progress indicator). A normal tap shows "Hold to end". | Must |
| FR-ACT-06 | When the countdown reaches 0, the session completes automatically and opens Summary. | Must |
| FR-ACT-07 | If the planned time ends while the user is away, the session ends at the planned end time; time away is counted only up to that moment. | Must |
| FR-ACT-08 | Keep the screen on during the session so the phone doesn't lock by itself. | Should |
| FR-ACT-09 | Save the session's progress to the database at start, on each interruption and on pause, so it can be recovered if the app is killed. | Should |
| FR-ACT-10 | Sessions shorter than 1 minute of active time are not saved (user is told). | Must |
| FR-ACT-11 | Show a notification when the planned time is over and the user is outside the app. | Could |

### 6.5 Summary (FR-SUM)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-SUM-01 | Show the Focus Score in an animated ring (counts up from 0). | Must |
| FR-SUM-02 | Show a message based on the score band (see [7.5](#75-score-bands)). | Must |
| FR-SUM-03 | Show focus time, interruptions, best streak and time away. | Must |
| FR-SUM-04 | Optional note "A note for future you" (max 300 characters). | Should |
| FR-SUM-05 | **Done** saves the note and returns to Home. | Must |

### 6.6 History (FR-HIST)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-HIST-01 | List all sessions, newest first, grouped by day ("Today", "Yesterday", date). Each row: subject, start time, length, score with color. | Must |
| FR-HIST-02 | Filter by subject. | Should |
| FR-HIST-03 | Tap a row to open Session Detail with all numbers and the list of interruptions. | Must |
| FR-HIST-04 | Swipe left to delete, with an **Undo** snackbar for 4 seconds. | Must |
| FR-HIST-05 | Swipe right to edit the note. | Should |
| FR-HIST-06 | Show a friendly empty state ("No sessions yet — start your first one") when there is no data. | Must |

### 6.7 Stats (FR-STAT)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-STAT-01 | Week view: bar chart of average Focus Score per day (Mon–Sun); today's bar highlighted. | Must |
| FR-STAT-02 | Month view: average score per week, or per day for the month. | Should |
| FR-STAT-03 | Cards: total focus time this period, best streak this period, change vs previous period (e.g. "↑ 8%"). | Must |
| FR-STAT-04 | Consistency: dots for the last 7 days, filled if at least one session was completed that day ("5 of 7 days"). | Should |
| FR-STAT-05 | Swipe left/right on the chart to move to the previous/next week or month. | Should |
| FR-STAT-06 | Tap a bar to see that day's exact average and session count. | Should |

### 6.8 Insights (FR-INS)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-INS-01 | Until the user has 5 completed sessions, show "Complete N more sessions to unlock insights" with a progress bar. | Must |
| FR-INS-02 | Show at least these insights (rules in [Section 8](#8-insights-rules)): best time of day, focus drop-off point, best subject. | Must |
| FR-INS-03 | Also show: best weekday, ideal session length, top distracting app. | Should / Could |
| FR-INS-04 | Each insight card shows a title, the finding, and one line of advice. | Must |
| FR-INS-05 | Insights are recalculated each time the screen opens. | Must |

### 6.9 Profile, Settings \& Subjects (FR-SET)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-SET-01 | Show name and email; let the user edit their name. | Should |
| FR-SET-02 | Set default session length. | Should |
| FR-SET-03 | Switch between dark and light theme; remember the choice. | Should |
| FR-SET-04 | Manage subjects: add, rename, delete (only if no sessions use it, or ask to also delete those sessions), drag to reorder. | Should |
| FR-SET-05 | "Delete all my data" with a confirmation dialog where the user types DELETE. | Should |
| FR-SET-06 | Log out. | Must |

### 6.10 App Usage Tracking (FR-USAGE) — Android only

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-USAGE-01 | Explain why the permission is useful, then open Android's **Usage Access** settings so the user can allow it. | Could |
| FR-USAGE-02 | If allowed, record the main app used during each interruption (its name). | Could |
| FR-USAGE-03 | If not allowed or on iOS, everything else still works; the "top distracting app" insight is hidden. | Could |

---

## 7. Focus Tracking \& Score Rules

### 7.1 How We Detect Leaving the App

Flutter tells the app when it moves to the background and back, using `AppLifecycleListener` (or `WidgetsBindingObserver`).

- **Left the app:** state becomes `hidden` / `paused` → save `leftAt = DateTime.now()`.
- **Came back:** state becomes `resumed` → save `returnedAt = DateTime.now()`.
- **Interruption** = one leave + return pair, **only if** the user was gone for **3 seconds or more** (grace period, so a quick accidental swipe doesn't count).
- `inactive` alone (for example pulling down the notification shade) is **not** an interruption.
- While the session is **paused by the user**, leaving the app is not counted.

**Important:** all times are calculated from real timestamps (`DateTime.now()`), never by counting timer ticks. A `Timer.periodic` of 1 second only *redraws* the countdown. This makes the timer correct even if the app was in the background.

### 7.2 Measurements

| Symbol | Name | Meaning |
| --- | --- | --- |
| P | Planned time | Length the user chose (seconds) |
| T | Session time | Time from start to end, **minus** time paused by the user |
| D | Distraction time | Total time away across all interruptions |
| N | Interruptions | Number of counted interruptions |
| F\_t | Focused time | T − D |
| L | Longest streak | Longest stretch of focused time with no interruption |

### 7.3 Focus Score Formula

```
focusRatio   = (T − D) / T            // how much of the session you were actually here
streakRatio  = L / T                  // how long your best unbroken stretch was
completion   = min(T / P, 1)          // did you finish the planned time?
penalty      = min(N × 3, 30)         // each interruption costs 3 points, max 30

raw   = 60 × focusRatio + 25 × streakRatio + 15 × completion − penalty
score = clamp(round(raw), 0, 100)
```

Why these weights: being present matters most (60), deep unbroken focus matters next (25), and finishing what you planned gives a small bonus (15). Each interruption also costs points, because switching itself breaks concentration even when it's short.

This formula lives in **one pure Dart class** (`FocusScoreCalculator`) with unit tests, so the team can tune the numbers later in one place.

### 7.4 Worked Examples

**Session 1** (P = T = 45 min, D = 3 min, N = 1, L = 30 min)

```
60 × (42/45) = 56.0
25 × (30/45) = 16.7
15 × 1       = 15.0
penalty      = −3
raw = 84.7  →  score = 85
```

**Session 2** (P = T = 45 min, D = 8 min, N = 8, L = 9 min)

```
60 × (37/45) = 49.3
25 × (9/45)  =  5.0
15 × 1       = 15.0
penalty      = −24
raw = 45.3  →  score = 45
```

### 7.5 Score Bands

| Score | Label | Color | Summary message |
| --- | --- | --- | --- |
| 80–100 | Great | Mint | "Great focus, {name}." |
| 60–79 | Good | Light blue | "Good session, {name}." |
| 40–59 | Fair | Amber | "Some distractions crept in." |
| 0–39 | Tough | Coral | "Tough one. Try a shorter session next time." |

---

## 8. Insights Rules

All insights use the user's **completed sessions** only. Each rule needs a minimum amount of data before it appears.

| ID | Insight | Rule | Min. data | Example output |
| --- | --- | --- | --- | --- |
| IN-01 | Best time of day | Group sessions by start time into 2-hour slots (6–8, 8–10, …). Pick the slot with the highest average score. | 5 sessions, slot has ≥ 2 | "You focus best 9–11 AM. Plan hard topics then." |
| IN-02 | Focus drop-off | For each session, take the minute of the **first** interruption. Use the median across sessions. | 5 sessions with ≥ 1 interruption | "Your focus usually breaks around 40 min. Try 35-minute sessions with a short break." |
| IN-03 | Best subject | Subject with the highest average score. | Subject has ≥ 2 sessions | "You focus best on Database Systems." |
| IN-04 | Hardest subject | Subject with the lowest average score. | Subject has ≥ 2 sessions | "DSA sessions score lowest. Start them when you're fresh." |
| IN-05 | Best weekday | Weekday with the highest average score. | 7 sessions over ≥ 3 weekdays | "Tuesdays are your strongest days." |
| IN-06 | Ideal length | Compare average score of sessions ≤ 30, 31–50, \> 50 min. | ≥ 2 in two groups | "Your 25-min sessions score 15 points higher than 60-min ones." |
| IN-07 | Top distracting app | App name with the most total time across interruptions. | Usage Access on, ≥ 3 interruptions with app names | "Instagram took 42 min of your focus this week." |
| IN-08 | Trend | This week's average vs last week's. | Sessions in both weeks | "Your focus is up 8% from last week. Keep going!" |

These rules live in **one pure Dart class** (`InsightsEngine`) that takes a list of sessions and returns a list of `Insight` objects, so it can be unit-tested without the UI.

---

## 9. Gestures

| ID | Gesture | Where | Action | Flutter widget | Priority |
| --- | --- | --- | --- | --- | --- |
| GS-01 | Swipe left | History row | Delete with Undo | `Dismissible` | Must |
| GS-02 | Long-press (2 s) | Active Session → End | End session, with progress fill | `GestureDetector` (`onLongPressStart/End`) + `AnimationController` | Must |
| GS-03 | Double-tap | Active Session screen | Pause / resume | `GestureDetector` (`onDoubleTap`) | Must |
| GS-04 | Swipe right | History row | Edit note | `Dismissible` (`confirmDismiss`) | Should |
| GS-05 | Drag to reorder | Manage Subjects | Change subject order | `ReorderableListView` | Should |
| GS-06 | Horizontal swipe | Stats chart | Previous / next week or month | `GestureDetector` (`onHorizontalDragEnd`) or `PageView` | Should |
| GS-07 | Tap bar | Stats chart | Show that day's details | `fl_chart` touch callback | Should |
| GS-08 | Pull down | History | Refresh list | `RefreshIndicator` | Should |
| GS-09 | Swipe up | Home | Quick-start last subject \& length | `GestureDetector` (`onVerticalDragEnd`) | Could |
| GS-10 | Pinch | Stats chart | Zoom between week and month | `GestureDetector` (`onScaleUpdate`) | Could |

Every gesture also has a visible alternative (a button or menu), so users who don't know the gesture can still do the action.

---

## 10. Data \& Database Design

### 10.1 Storage Choice

| Data | Where | Package |
| --- | --- | --- |
| Accounts (login) | Firebase Authentication | `firebase_auth` |
| Subjects, sessions, interruptions | **Local SQLite database** on the phone | `sqflite`, `path` |
| Small settings (theme, default length) | Key-value storage | `shared_preferences` |

Every row has a `user_id` (the Firebase user id), so two people logging in on the same phone never see each other's data.

### 10.2 Entity–Relationship Diagram

```
┌──────────────┐ 1      * ┌──────────────────┐ 1      * ┌──────────────────┐
│   subjects   │──────────│     sessions     │──────────│  interruptions   │
├──────────────┤          ├──────────────────┤          ├──────────────────┤
│ id (PK)      │          │ id (PK)          │          │ id (PK)          │
│ user_id      │          │ user_id          │          │ session_id (FK)  │
│ name         │          │ subject_id (FK)  │          │ left_at          │
│ color        │          │ goal             │          │ returned_at      │
│ sort_order   │          │ planned_seconds  │          │ duration_seconds │
│ created_at   │          │ started_at       │          │ app_name         │
└──────────────┘          │ ended_at         │          └──────────────────┘
                          │ paused_seconds   │
                          │ active_seconds   │
                          │ distraction_sec… │
                          │ interruption_cnt │
                          │ longest_streak_s │
                          │ focus_score      │
                          │ status           │
                          │ note             │
                          └──────────────────┘
```

### 10.3 SQL Schema

Times are stored as **milliseconds since epoch** (`INTEGER`), because SQLite has no real date type and integers are easy to compare and sort.

```
CREATE TABLE subjects (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     TEXT    NOT NULL,
  name        TEXT    NOT NULL,
  color       INTEGER NOT NULL,          -- ARGB color value
  sort_order  INTEGER NOT NULL DEFAULT 0,
  created_at  INTEGER NOT NULL,
  UNIQUE (user_id, name)
);

CREATE TABLE sessions (
  id                    INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id               TEXT    NOT NULL,
  subject_id            INTEGER NOT NULL REFERENCES subjects(id),
  goal                  TEXT,
  planned_seconds       INTEGER NOT NULL,
  started_at            INTEGER NOT NULL,
  ended_at              INTEGER,               -- NULL while active
  paused_seconds        INTEGER NOT NULL DEFAULT 0,
  active_seconds        INTEGER NOT NULL DEFAULT 0,   -- T
  distraction_seconds   INTEGER NOT NULL DEFAULT 0,   -- D
  interruption_count    INTEGER NOT NULL DEFAULT 0,   -- N
  longest_streak_seconds INTEGER NOT NULL DEFAULT 0,  -- L
  focus_score           INTEGER,               -- NULL until finished
  status                TEXT    NOT NULL,      -- 'active' | 'completed' | 'ended_early'
  note                  TEXT
);

CREATE TABLE interruptions (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id        INTEGER NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
  left_at           INTEGER NOT NULL,
  returned_at       INTEGER,                   -- NULL while still away
  duration_seconds  INTEGER NOT NULL DEFAULT 0,
  app_name          TEXT                       -- only with Usage Access
);

CREATE INDEX idx_sessions_user_time ON sessions(user_id, started_at);
CREATE INDEX idx_interruptions_session ON interruptions(session_id);
```

Note: `sqflite` needs `PRAGMA foreign_keys = ON` in `onConfigure` for `ON DELETE CASCADE` to work.

### 10.4 Example Queries (used by Stats \& Insights)

```
-- Average score per day for one week (Stats week view)
SELECT date(started_at / 1000, 'unixepoch', 'localtime') AS day,
       AVG(focus_score) AS avg_score,
       COUNT(*)         AS sessions
FROM sessions
WHERE user_id = ? AND status != 'active'
  AND started_at BETWEEN ? AND ?
GROUP BY day;

-- Average score per subject (Insights IN-03 / IN-04)
SELECT s.name, AVG(x.focus_score) AS avg_score, COUNT(*) AS n
FROM sessions x JOIN subjects s ON s.id = x.subject_id
WHERE x.user_id = ? AND x.status != 'active'
GROUP BY s.id
HAVING n >= 2
ORDER BY avg_score DESC;
```

### 10.5 Dart Models

Each table has a Dart class with `toMap()` and `fromMap()` so `sqflite` can save and load it:

- `Subject` (`lib/models/subject.dart`)
- `FocusSession` (`lib/models/focus_session.dart`), named `FocusSession` so it doesn't clash with other "Session" names
- `Interruption` (`lib/models/interruption.dart`)
- `Insight` (not stored, calculated): `title`, `finding`, `advice`, `icon`

### 10.6 Database Versioning

The database starts at **version 1**. Any later change to tables (for example a new column) bumps the version and adds the change in `onUpgrade`, so teammates' phones with old data don't crash.

---

## 11. Non-Functional Requirements

| ID | Category | Requirement |
| --- | --- | --- |
| NFR-01 | Performance | App opens to Home in under 3 seconds on a mid-range phone. |
| NFR-02 | Performance | Screens scroll smoothly (60 fps) with 500+ sessions in History (use `ListView.builder`). |
| NFR-03 | Accuracy | Session time and time away are correct to within ±1 second, measured from timestamps. |
| NFR-04 | Reliability | No data loss if the app is killed during a session (Should, see FR-ACT-09). |
| NFR-05 | Reliability | The app works fully **offline** after login; only sign-up, login and password reset need internet. |
| NFR-06 | Battery | No background service. Tracking only uses lifecycle events and timestamps. |
| NFR-07 | Privacy | All session data stays on the phone. App names (if tracked) are stored locally only. No ads or analytics. |
| NFR-08 | Security | Passwords are handled only by Firebase Auth, never stored by the app. |
| NFR-09 | Usability | All tap targets at least 48×48 dp; text readable with system font size at 130%. |
| NFR-10 | Usability | Every destructive action (delete, log out, delete all data) asks for confirmation or offers Undo. |
| NFR-11 | Consistency | Colors, fonts and spacing come from one theme file (`lib/core/theme.dart`), not hard-coded in screens. |
| NFR-12 | Code quality | `flutter analyze` shows zero errors and warnings before each merge to `main`. |

---

## 12. Technical Design

### 12.1 Tech Stack \& Packages

| Need | Package | Why |
| --- | --- | --- |
| UI | Flutter + Material 3 | Course framework |
| State management | `provider` | Officially recommended for beginners, simple to learn |
| Local database | `sqflite`, `path` | SQL database on the phone |
| Login | `firebase_core`, `firebase_auth` | Ready-made, secure email/password login |
| Settings | `shared_preferences` | Save theme and default length |
| Charts | `fl_chart` | Bar charts with touch support |
| Keep screen on | `wakelock_plus` | Stops the phone locking during a session |
| Dates | `intl` | Formatting "Mon 24 Nov", "9:30 AM" |
| *(Could)* Notifications | `flutter_local_notifications` | "Session finished" alert |
| *(Could)* App usage | `usage_stats` or our own platform channel | Which app the user switched to (Android) |

### 12.2 Architecture

A simple layered structure, easy for beginners to follow:

```
 Screens (UI widgets)
      │  read state / call methods
      ▼
 Providers (ChangeNotifier) ── hold app state, notify UI on change
      │
      ▼
 Services ── pure logic: FocusTracker, FocusScoreCalculator, InsightsEngine, AuthService
      │
      ▼
 Repositories ── all SQL lives here: SessionRepository, SubjectRepository
      │
      ▼
 DatabaseHelper (sqflite) / Firebase Auth / SharedPreferences
```

Rule: **screens never write SQL and never call Firebase directly.** They go through providers.

### 12.3 Folder Structure

```
lib/
├── main.dart                 # starts Firebase, runs the app
├── app.dart                  # MaterialApp, theme, routes, providers
├── core/
│   ├── theme.dart            # colors, text styles, dark & light themes
│   ├── constants.dart        # grace period, score weights, etc.
│   └── formatters.dart       # duration & date helpers
├── models/
│   ├── subject.dart
│   ├── focus_session.dart
│   ├── interruption.dart
│   └── insight.dart
├── data/
│   ├── database_helper.dart  # opens DB, creates tables, migrations
│   ├── session_repository.dart
│   └── subject_repository.dart
├── services/
│   ├── auth_service.dart
│   ├── focus_tracker.dart    # lifecycle listening + interruption logic
│   ├── focus_score_calculator.dart
│   └── insights_engine.dart
├── providers/
│   ├── auth_provider.dart
│   ├── session_provider.dart # the active session
│   ├── history_provider.dart
│   └── settings_provider.dart
├── screens/
│   ├── auth/      (splash, login, sign_up, forgot_password)
│   ├── home/
│   ├── session/   (new_session, active_session, summary)
│   ├── stats/
│   ├── insights/
│   ├── history/   (history, session_detail)
│   └── profile/   (profile, manage_subjects)
└── widgets/
    ├── score_ring.dart       # CustomPainter circular ring
    ├── stat_card.dart
    ├── insight_card.dart
    └── hold_to_confirm_button.dart
test/
├── focus_score_calculator_test.dart
├── insights_engine_test.dart
└── widgets/ (login_form_test.dart, …)
```

### 12.4 Active Session State Machine

```
          Begin Focus
 [idle] ─────────────► [running] ◄──── resume ────┐
                        │   │  ▲                   │
          app hidden ≥3s│   │  │ app resumed       │
                        ▼   │  │                   │
                     [away] ┘  │              [paused]
                               │                   ▲
                 pause (button/double-tap) ────────┘
                        │
     time is up / hold End
                        ▼
                    [finished] ──► calculate score ──► save ──► Summary
```

---

## 13. Flutter Learning Map

Since we are learning Dart and Flutter in this course, here is which concept each part of the app teaches. This also helps in the final viva/demo: we can point to where each topic is used.

| Course topic | Where FlowState uses it |
| --- | --- |
| Dart basics: classes, constructors, `final`, null safety | Models (`FocusSession`, `Subject`) |
| Dart: `async` / `await`, `Future` | Database calls, login |
| Dart: `Stream` | Firebase `authStateChanges()` → auto-route to Login/Home |
| Dart: collections (`map`, `where`, `fold`, `groupBy`) | `InsightsEngine` |
| Stateless vs Stateful widgets | Stat cards (stateless) vs Active Session (stateful) |
| Layout: `Column`, `Row`, `Stack`, `Expanded`, `Padding` | Every screen |
| Lists: `ListView.builder` | History |
| Navigation: `Navigator.push`, named routes, `pushAndRemoveUntil` | Session flow, logout |
| Bottom navigation: `NavigationBar` + `IndexedStack` | Main shell |
| Forms: `Form`, `TextFormField`, validators | Login, Sign Up, New Session |
| State management: `provider`, `ChangeNotifier` | Auth, active session, history |
| App lifecycle: `AppLifecycleListener` | Interruption tracking |
| Timers: `Timer.periodic` | Countdown refresh |
| Local database: `sqflite`, SQL, CRUD | Subjects, sessions, interruptions |
| Key-value storage: `shared_preferences` | Theme, default length |
| Authentication: Firebase Auth | Login / sign up / reset |
| Theming: `ThemeData`, `ColorScheme`, dark mode | `core/theme.dart` |
| Custom drawing: `CustomPainter` | Score ring \& countdown ring |
| Animations: `AnimationController`, `TweenAnimationBuilder` | Score count-up, hold-to-end fill |
| Gestures: `GestureDetector`, `Dismissible`, `ReorderableListView` | See [Section 9](#9-gestures) |
| Charts (third-party package) | Stats screen |
| Dialogs \& snackbars | Delete confirm, Undo |
| Permissions \& platform features | Usage Access, Do Not Disturb (Could) |
| Testing: unit \& widget tests | Score calculator, insights, login form |

---

## 14. Team Roles \& Work Split

Each member owns one area from database to UI, so everyone learns the full stack. **This split is a suggestion; swap areas as the team prefers.**

| Member | Area | Owns |
| --- | --- | --- |
| **1** | App shell, Auth \& Profile | Project setup, theme, routes, bottom nav, Firebase setup, Splash, Login, Sign Up, Forgot Password, Profile \& Settings, Manage Subjects, merging \& reviewing PRs |
| **2** | Focus Session | `FocusTracker`, `FocusScoreCalculator` (+ tests), New Session, Active Session, Summary, score ring widget, hold-to-end button, recovery of unfinished sessions |
| **3** | Data, History \& Analytics | `DatabaseHelper`, repositories, models, History, Session Detail, Stats with charts, `InsightsEngine` (+ tests), Insights screen |

**Shared:** everyone writes their own widget tests, and everyone tests on a real Android phone.

**Interfaces to agree on in Week 1** (so people can work in parallel):

1. The model classes (`Subject`, `FocusSession`, `Interruption`): Ali writes them first.
2. Repository method names, e.g. `SessionRepository.insert(FocusSession)`, `getByRange(userId, from, to)`: Ali proposes, everyone agrees.
3. The theme (`core/theme.dart`): Zoha writes it first.

**Git workflow:** one branch per feature (`feature/login`, `feature/active-session`, …), a pull request to `main`, at least one teammate reviews before merging. See [GIT\_GUIDE.md](../GIT_GUIDE.md).

### 14.1 Member Assignment (randomly drawn)

The three areas above were assigned to members by a random shuffle, so the split is neutral. Zainab remains Group Leader (coordination and final say on disputes) regardless of the area she drew.

| Member | Area |
| --- | --- |
| **Zoha Sohail** (BSCS25020) | Member 1: App shell, Auth \& Profile |
| **Zainab Tariq** (BSCS25086), Group Leader | Member 2: Focus Session |
| **Ali Zafar Awan** (BSCS25042) | Member 3: Data, History \& Analytics |

### 14.2 Task List per Member

Task IDs are used in the dependency table in 14.3. Week numbers match [Section 15](#15-milestones).

**Zoha: App shell, Auth \& Profile**

| ID | Task | Week |
| --- | --- | --- |
| ✅ Z1 | Project setup, packages, folder structure, `constants.dart`, `formatters.dart` | 1 |
| ✅ Z2 | `core/theme.dart` (dark theme first) | 1 |
| ✅ Z3 | `app.dart`, named routes, bottom navigation shell with empty screens | 1 |
| ✅ Z4 | Firebase project setup and connection (`main.dart`) | 1 |
| ✅ Z5 | `AuthService`, `AuthProvider`, Splash, Login, Sign Up, Forgot Password | 2 |
| ✅ Z6 | Logout and auth-state routing (`authStateChanges()` → Login/Home) | 2 |
| ✅ Z7 | `SubjectRepository` UI wiring: Manage Subjects screen (add, edit, delete, reorder) | 5 |
| Z8 | Profile \& Settings screen, `SettingsProvider` (theme, default length) | 5 |
| Z9 | Light theme, empty states, polish of shell screens | 5 |
| Z10 | Login form widget test; review and merge PRs throughout | 3-6 |

**Zainab: Focus Session**

| ID | Task | Week |
| --- | --- | --- |
| F1 | `FocusScoreCalculator` (pure Dart) and its unit tests | 1-2 |
| F2 | New Session screen (form, subject picker, length) | 2 |
| F3 | Active Session screen: countdown with `Timer.periodic`, pause/resume, state machine (12.4) | 2 |
| F4 | `SessionProvider` (the active session) | 2 |
| F5 | `FocusTracker`: `AppLifecycleListener`, 3 s grace period, interruption logging | 3 |
| F6 | Save finished session and interruptions via repositories | 3 |
| F7 | Summary screen with score ring (`score_ring.dart`, `CustomPainter`) | 3 |
| F8 | `hold_to_confirm_button.dart`, double-tap pause gesture | 5 |
| F9 | Recovery of unfinished sessions, animations (score count-up, ring fill) | 5 |
| F10 | Widget tests for session widgets | 5-6 |

**Ali: Data, History \& Analytics**

| ID | Task | Week |
| --- | --- | --- |
| A1 | Models: `Subject`, `FocusSession`, `Interruption`, `Insight` | 1 |
| A2 | `DatabaseHelper`: open DB, create tables, versioning | 1 |
| A3 | `SessionRepository` and `SubjectRepository` (CRUD, `getByRange`) | 1-2 |
| A4 | `HistoryProvider`, History list (`ListView.builder`, swipe-to-delete with Undo) | 3 |
| A5 | Stats screen: week bar chart | 4 |
| A6 | `InsightsEngine` rules IN-01 to IN-03 and its unit tests | 4 |
| A7 | Insights screen and `insight_card.dart`, `stat_card.dart` | 4 |
| A8 | Session Detail screen, Home screen showing real data | 4 |
| A9 | Stats month view, remaining insight rules | 5 |
| A10 | Seed demo data script for the demo | 6 |

**Shared (all, Week 6):** bug fixing on real Android phones, final report, demo rehearsal.

### 14.3 Task Dependencies

For a step-by-step view of who does what and in what order, see [TASK\_ORDER.md](TASK_ORDER.md). "Depends on" means the task cannot be finished (or properly tested) until the listed task is done. Tasks with no dependency can start on day one.

| Task | Owner | Depends on | Why |
| --- | --- | --- | --- |
| ✅ Z1 Project setup | Zoha | none | Everyone else needs the project skeleton, so this goes first |
| ✅ Z2 Theme | Zoha | Z1 | Needs the project and `constants.dart` |
| ✅ Z3 Routes and nav shell | Zoha | Z1, Z2 | Screens are placed inside the shell and use the theme |
| ✅ Z4 Firebase setup | Zoha | Z1 | Needs packages added |
| ✅ Z5 Auth screens and service | Zoha | Z2, Z4 | Uses theme and Firebase |
| ✅ Z6 Logout and auth routing | Zoha | Z3, Z5 | Routes depend on the shell and on auth state |
| ✅ Z7 Manage Subjects | Zoha | A3 | Needs `SubjectRepository` |
| Z8 Profile \& Settings | Zoha | Z5, Z2 | Needs the logged-in user and theme switching |
| Z9 Light theme and polish | Zoha | Z2, all screens exist | Polishes finished screens |
| A1 Models | Ali | Z1 | Needs the project to exist (can be drafted in parallel) |
| A2 DatabaseHelper | Ali | A1, Z1 | Tables mirror the models |
| A3 Repositories | Ali | A1, A2 | Read and write models through the database |
| A4 History list | Ali | A3, Z3, F6 | Needs repositories, a nav tab, and saved sessions to show |
| A5 Stats chart | Ali | A3, F6 | Needs saved session data |
| A6 InsightsEngine | Ali | A1 | Pure Dart; needs only the models (test with fake lists) |
| A7 Insights screen | Ali | A6, Z3 | Displays engine output inside the shell |
| A8 Session Detail and Home | Ali | A3, F6, A4 | Needs real saved sessions and the list to open from |
| A9 Month view, more rules | Ali | A5, A6 | Extends existing work |
| A10 Seed data | Ali | A3 | Inserts through repositories |
| F1 Score calculator | Zainab | A1 | Needs `FocusSession` and `Interruption` fields (can start from the formula in Section 7) |
| F2 New Session screen | Zainab | Z2, Z3, A3 | Theme, route, and subjects from the repository |
| F3 Active Session screen | Zainab | F2, Z2 | Starts from the New Session choices |
| F4 SessionProvider | Zainab | A1 | Holds a `FocusSession` |
| F5 FocusTracker | Zainab | F3, F4 | Works on the running session state |
| F6 Save session | Zainab | F1, F5, A3 | Needs the score, interruptions, and repositories |
| F7 Summary and score ring | Zainab | F1, F6 | Displays the saved score |
| F8 Hold-to-end, double-tap | Zainab | F3 | Gestures on the Active Session screen |
| F9 Recovery and animations | Zainab | F6, F7 | Needs saving to work first |
| F10 Widget tests | Zainab | F7, F8 | Tests finished widgets |

**Critical chain (the one that must not slip):**
`Z1 → A1 → A2 → A3 → F6 → A4 / A5 / A8`. If the data layer (Ali) is late, Zainab cannot save sessions and Ali's own History and Stats have no data. So Ali's Week 1 tasks are top priority for the whole team.

**Parallel work in Week 1:** after Z1 is done, Zoha (theme, nav, Firebase), Ali (models, database) and Zainab (score calculator, using the formula in Section 7) can all work at the same time.

### 14.4 Halfway Mark (end of Week 3)

The project is 6 weeks long, so the halfway mark is the **end of Week 3**, matching the "Tracking + Score" milestone. At this point FlowState must be able to run one complete focus session from start to finish and show it in History.

**Must be implemented by halfway:**

| Owner | Done by halfway |
| --- | --- |
| **Zoha** | Z1 to Z6: project setup, theme, routes, bottom nav, Firebase connected, Sign Up / Login / Logout / Forgot Password working, auth-state routing; Login widget test; first PR reviews done |
| **Zainab** | F1 to F7: score calculator with passing unit tests, New Session, Active Session with countdown and pause, interruption tracking with 3 s grace period, session and interruptions saved, Summary screen with score ring |
| **Ali** | A1 to A4: all models, database with tables, both repositories, History list with swipe-to-delete and Undo |

**Halfway demo scenario (everyone must be able to show this on a real Android phone):**

1. Sign up, log in.
2. Start a New Session (subject, length).
3. Background the app for more than 3 seconds, return, then finish the session.
4. Summary shows a correct focus score and interruption count.
5. The session appears in History; swipe-to-delete works and Undo restores it.
6. Log out and log back in; the data is still there.

**Halfway checklist:**

- [ ] Packages added, folder structure matches Section 12.3
- [ ] Firebase auth works (sign up, log in, log out, reset)
- [ ] SQLite database creates all tables; sessions, subjects and interruptions can be saved and read
- [ ] `FocusScoreCalculator` unit tests pass (`flutter test`)
- [ ] Interruptions detected only after the 3 s grace period
- [ ] Summary screen shows score, band and interruptions
- [ ] History list loads real sessions; swipe-to-delete with Undo works
- [ ] Bottom navigation shows placeholder screens for Stats, Insights and Profile
- [ ] All work is merged to `main` through reviewed pull requests

**Not required by halfway (planned for Weeks 4 to 6):** Stats charts, Insights engine and screen, Session Detail, real data on Home, Manage Subjects and Profile \& Settings screens, month view, hold-to-end button, session recovery, light theme, animations, seed data.

---

## 15. Milestones

Weeks are counted from the day the team approves this document. Adjust to the course deadline.

| Week | Milestone | Done when |
| --- | --- | --- |
| 1 | **Foundation** | Packages added, folder structure, theme, bottom nav with empty screens, models, database creates tables, Firebase connected |
| 2 | **Auth + Session core** | Sign up / log in / log out work; New Session → Active Session with countdown and pause |
| 3 | **Tracking + Score** | Interruptions detected and saved; score calculated (tests passing); Summary screen; History list with swipe-to-delete |
| 4 | **Analytics** | Stats week chart, Insights IN-01 to IN-03, Session Detail, Home shows real data |
| 5 | **Should-haves + polish** | Remaining gestures, month view, subjects management, recovery, light theme, empty states, animations |
| 6 | **Test \& demo prep** | Bug fixing on real phones, seed demo data, final report, demo script rehearsal; Could-haves only if time is left |

**Demo tip:** start logging real study sessions from Week 3 so the Insights screen has genuine data on demo day.

---

## 16. Testing Plan

### 16.1 Unit Tests (pure Dart, run with `flutter test`)

| Test | Checks |
| --- | --- |
| `FocusScoreCalculator` | Both worked examples give 85 and 45; zero interruptions → high score; score never below 0 or above 100; penalty capped at 30 |
| Interruption logic | 2-second leave ignored; 3-second leave counted; leaving while paused ignored; away past the end time is cut at the end time |
| `InsightsEngine` | Fewer than 5 sessions → no insights; correct best slot, median drop-off and best subject on sample data |
| Repositories | Insert, read, update, delete with an in-memory test database (`sqflite_common_ffi`) |

### 16.2 Widget Tests

- Login form shows errors for an empty email and a short password.
- Begin Focus is disabled until a subject is chosen.
- History shows the empty state when there are no sessions.

### 16.3 Manual Test Checklist (real Android phone)

| # | Steps | Expected |
| --- | --- | --- |
| M1 | Start a 5-min session, stay in the app | Score near 100, 0 interruptions |
| M2 | Start a session, open WhatsApp for 20 s, return; repeat twice | 2 interruptions, \~40 s away |
| M3 | Leave the app for 2 s and come back | Not counted |
| M4 | Pause, leave the app for 30 s, return, resume | Not counted; countdown didn't move while paused |
| M5 | Start a 5-min session, leave for 6 minutes | Session ends at 5:00; Summary on return |
| M6 | Kill the app from recents mid-session, reopen | Home offers Resume / Finish |
| M7 | Swipe a History row left, tap Undo | Row comes back |
| M8 | Tap End quickly | "Hold to end" hint, session continues |
| M9 | Turn on airplane mode after login and use the app | Everything except auth works |
| M10 | Log out, log in as another user | No data from the first user is shown |

---

## 17. Risks \& Limitations

| Risk / Limitation | Impact | Plan |
| --- | --- | --- |
| Locking the screen also counts as "leaving the app" | Honest breaks with the screen off become interruptions | Keep the screen on (FR-ACT-08); tell users to use **Pause** for breaks |
| Knowing *which* app was opened needs Usage Access (Android only) | IN-07 may not work for every user | It's a Could-have; the rest of the app doesn't depend on it |
| iOS restricts app tracking | Limited iOS support | Android-first, stated in scope |
| Android may kill the app in the background | Session could be lost | Save progress to the DB on each event (FR-ACT-09) |
| Firebase setup issues (SHA keys, `google-services.json`) | Blocks login in Week 1 | Do it on Day 1; fallback: temporary local login so others aren't blocked |
| Team members learning Flutter at different speeds | Uneven progress | Week 1 pair-programming session; review each other's PRs to learn |
| Scope creep | Unfinished Must features | Strict MoSCoW: no Could item until all Must items pass the checklist |
| Merge conflicts in shared files (`app.dart`, `theme.dart`) | Lost work | One owner per shared file; small, frequent PRs |

---

## 18. Open Decisions

The team should agree on these before Week 1 ends:

| # | Question | Recommendation |
| --- | --- | --- |
| D1 | Login with **Firebase Auth** or fully **offline (local) accounts**? | ✅ **Decided: Firebase Auth** (email + password). Secure, teaches a real backend, matches our login wireframes. |
| D2 | Keep data only on the phone, or also back it up to **Firestore**? | Local SQLite only for the Must version; Firestore backup as a Could. |
| D3 | State management: `provider` or `riverpod`? | `provider`: simpler and enough for this app. |
| D4 | Are the score weights (60 / 25 / 15, −3 per interruption) right? | Keep them, test on our own sessions in Week 3, tune if scores feel unfair. |
| D5 | Grace period for an interruption: 3 s, 5 s or 10 s? | 3 s, tune after real use. |

---

## 19. Glossary

| Term | Meaning |
| --- | --- |
| **Session** | One focused study period with a subject, goal and planned length |
| **Interruption** | One time the user left the app for 3 seconds or more during a running session |
| **Distraction time** | Total time spent outside the app during a session |
| **Longest streak** | Longest stretch of a session with no interruption |
| **Focus Score** | 0–100 number describing session quality ([Section 7](#7-focus-tracking--score-rules)) |
| **Insight** | A personal pattern found across many sessions, with advice |
| **App lifecycle** | The states a Flutter app moves through: resumed, inactive, hidden, paused, detached |
| **MoSCoW** | Prioritization: Must, Should, Could, Won't |
| **PRD** | Product Requirements Document: *what* we build and *why* |
| **SRS** | Software Requirements Specification: detailed, testable requirements |
| **CRUD** | Create, Read, Update, Delete |
