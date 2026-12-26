# FlowState — Product \& Software Requirements Specification (PRD + SRS)

|  |  |
| --- | --- |
| **Project** | FlowState: a focus-analysis mobile app |
| **Course** | Mobile Application Development (Dart \& Flutter), BSCS Semester III, ITU |
| **Group** | Group 12 |
| **Members** | Zainab Tariq (BSCS25086), Group Leader · Zoha Sohail (BSCS25020) · Ali Zafar Awan (BSCS25042) |
| **Document version** | 1.2 (draft): login **and** data moved to **Supabase** (Supabase Auth + PostgreSQL), replacing Firebase Auth and local SQLite; app runs on Android, web and Windows (see [14.5](#145-change-moving-to-supabase-v12)) |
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
| G4 | Show solid Flutter skills | The app uses: multiple screens \& navigation, forms, state management, a cloud database (Supabase PostgreSQL), authentication (Supabase Auth), app lifecycle, custom drawing, charts and gestures |

### 2.3 Non-Goals (what FlowState will NOT do)

- Block or lock other apps.
- Social features, friends, leaderboards.
- iOS and macOS versions.
- Working fully offline (Supabase has no offline cache; see FR-SYNC-02).
- Full app-switch tracking on iOS (not allowed by iOS).

### 2.4 Target Platform

- **Primary:** Android phones, Android 7.0 (API 24) and newer.
- **Also supported:** **Web** (Chrome) and **Windows** desktop. The same account shows the same data on every device, because data is stored in Supabase.
- **Development only:** Linux desktop (`flutter run -d linux`). Supabase works there, so it's handy for testing on Linux laptops, but we don't demo on it.
- **Not configured:** iOS, macOS.
- On web and Windows, "leaving the app" means switching to another tab or window. App-usage features stay Android-only.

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
| **Must** | Sign up / log in / log out (Supabase Auth) · New Session · Active Session with interruption tracking · Pause/resume · Focus Score \& Summary · Supabase database (per-user, same data on every device) · History (list, delete, edit note) · Stats chart (week) · Insights (at least 3 rules) · Core gestures (swipe-to-delete, long-press to end, double-tap pause) · Dark theme |
| **Should** | Forgot password · Session note · Subjects management with drag-to-reorder · Stats month view · Recover an unfinished session after the app was killed · Keep screen awake during session · Light theme option · Profile screen |
| **Could** | Which-app-distracted-me tracking (Android Usage Access) · Mute alerts (Do Not Disturb) · "Session finished" notification · Export history as CSV · Pinch-to-zoom on chart |
| **Won't (this course)** | App blocking · Social features · iOS app tracking · iOS/macOS builds · Full offline mode |

---

## 5. Screens \& Navigation

### 5.1 Screen List

| # | Screen | Purpose | From wireframe/mockup |
| --- | --- | --- | --- |
| S1 | Splash | Show logo, check if logged in, route to Login or Home | (new) |
| S2 | Login | Email + password, link to Sign Up and Forgot Password | Wireframe 1, Storyboard 1 |
| S3 | Sign Up | Name, email, password, confirm password | Storyboard 1 |
| S4 | Forgot Password | Step 1: email field, sends a 6-digit code. Step 2: code + new password | Storyboard 1 |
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
| FR-AUTH-06 | Let a user reset their password: Supabase emails a 6-digit code, the user types the code and a new password in the app (no web link needed, works on every platform). | Should |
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
| FR-ACT-09 | Save the session's progress **on the device** (`shared_preferences`) at start, on each interruption and on pause, so it can be recovered if the app is killed. This works without internet. The local copy is deleted only after the finished session is saved to Supabase. | Should |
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
| FR-SUM-06 | If saving to Supabase fails (no internet), show "Couldn't save. Check your internet." with a **Retry** button. The session is not lost while the screen is open. | Must |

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

### 6.11 Cloud Data \& Sync (FR-SYNC)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-SYNC-01 | Save subjects, sessions and interruptions in the Supabase database, tagged with the logged-in user's id, so logging in on another device (phone, web, Windows) shows the same data. | Must |
| FR-SYNC-02 | The app needs internet to load and save data. Without internet, screens show a friendly "No internet" message with **Retry** instead of crashing. A running session keeps working offline (it only lives on the device until it's finished, see FR-ACT-09 and FR-SUM-06). | Must |
| FR-SYNC-03 | A user can only read and write their own rows (Row Level Security, see [10.4](#104-row-level-security-rls)). | Must |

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
| Accounts (login) | **Supabase Auth** (email + password) | `supabase_flutter` |
| Subjects, sessions, interruptions | **Supabase PostgreSQL database** (online) | `supabase_flutter` |
| Small settings (theme, default length) and the **unfinished session** (FR-ACT-09) | Key-value storage on the device | `shared_preferences` |

Every row has a `user_id` column (the Supabase user id, a UUID text like `"3f2a…"`). Row Level Security (10.4) lets a user see and change only rows with their own `user_id`, so two people never see each other's data, on any device.

> **Changed in v1.2:** v1.0 used a local SQLite database (`sqflite`) and Firebase Auth; v1.1 planned Cloud Firestore. Both are replaced by **Supabase**: one free service for login and database. Because Supabase is a real SQL database (PostgreSQL), the tables are almost the same as our old SQLite tables, the IDs stay `int`, and foreign keys, `UNIQUE` and `ON DELETE CASCADE` work again, so very little Dart code changes.

### 10.2 Data Model (logical)

Same tables and relationships as the SQLite version. `interruptions` gets a `user_id` column too, so its security rule is as simple as the others.

```
┌──────────────┐ 1      * ┌──────────────────┐ 1      * ┌──────────────────┐
│   subjects   │──────────│     sessions     │──────────│  interruptions   │
├──────────────┤          ├──────────────────┤          ├──────────────────┤
│ id (PK)      │          │ id (PK)          │          │ id (PK)          │
│ user_id      │          │ user_id          │          │ user_id          │
│ name         │          │ subject_id (FK)  │          │ session_id (FK)  │
│ color        │          │ goal             │          │ left_at          │
│ sort_order   │          │ planned_seconds  │          │ returned_at      │
│ created_at   │          │ started_at       │          │ duration_seconds │
└──────────────┘          │ ended_at         │          │ app_name         │
                          │ paused_seconds   │          └──────────────────┘
                          │ active_seconds   │
                          │ distraction_sec… │
                          │ interruption_cnt │
                          │ longest_streak_s │
                          │ focus_score      │
                          │ status           │
                          │ note             │
                          └──────────────────┘
```

### 10.3 Tables (SQL)

Saved in `flow_state/supabase/schema.sql` and run **once** in the Supabase dashboard: **SQL Editor → New query → paste → Run**.

- Column names stay `snake_case`, the same as the old SQLite columns, so the models' `toMap()` / `fromMap()` don't change.
- Times stay **milliseconds since epoch** (`bigint`), easy to compare and sort.
- IDs are `bigint` made by the database (`generated always as identity`), so in Dart they are still `int`.
- `color` is `bigint` because ARGB colors like `0xFFA8C8EC` are too big for a normal `int` column.
- `user_id` fills itself in with `default auth.uid()` (the logged-in user), so the app doesn't have to send it for interruptions.

```sql
-- FlowState tables. Run once in Supabase: SQL Editor → New query → Run.

create table subjects (
  id          bigint generated always as identity primary key,
  user_id     uuid   not null default auth.uid()
              references auth.users on delete cascade,
  name        text   not null,
  color       bigint not null,
  sort_order  int    not null default 0,
  created_at  bigint not null
);
-- "DSA" and "dsa" count as the same name (was COLLATE NOCASE in SQLite)
create unique index subjects_user_name on subjects (user_id, lower(name));

create table sessions (
  id                     bigint generated always as identity primary key,
  user_id                uuid   not null default auth.uid()
                         references auth.users on delete cascade,
  subject_id             bigint not null references subjects(id) on delete cascade,
  goal                   text,
  planned_seconds        int    not null,
  started_at             bigint not null,
  ended_at               bigint,
  paused_seconds         int    not null default 0,
  active_seconds         int    not null default 0,
  distraction_seconds    int    not null default 0,
  interruption_count     int    not null default 0,
  longest_streak_seconds int    not null default 0,
  focus_score            int,
  status                 text   not null,   -- 'completed' | 'ended_early' ('active' kept for old code)
  note                   text
);
create index sessions_user_time on sessions (user_id, started_at);

create table interruptions (
  id               bigint generated always as identity primary key,
  user_id          uuid   not null default auth.uid()
                   references auth.users on delete cascade,
  session_id       bigint not null references sessions(id) on delete cascade,
  left_at          bigint not null,
  returned_at      bigint,
  duration_seconds int    not null default 0,
  app_name         text
);
create index interruptions_session on interruptions (session_id);
```

**What the database now does for us (less Dart code than Firestore would need):**

| Rule | How |
| --- | --- |
| No duplicate subject names (ignoring case) | The unique index. Inserting a duplicate throws a `PostgrestException` with `code == '23505'`; the repository turns it into a friendly "You already have a subject with that name." |
| Deleting a session deletes its interruptions | `on delete cascade` on `interruptions.session_id` |
| Deleting a subject deletes its sessions (FR-SET-04, after the user confirms) | `on delete cascade` on `sessions.subject_id`. The "does this subject have sessions?" check (`countSessions`) stays in Dart |
| New IDs | `generated always as identity`. Don't send `id` when inserting (the models already skip it when it's `null`) |

### 10.4 Row Level Security (RLS)

Also in `schema.sql`, run right after the tables. **Without these lines every logged-in user could read everyone's data**, and with RLS on but no policy, every query returns nothing.

```sql
alter table subjects      enable row level security;
alter table sessions      enable row level security;
alter table interruptions enable row level security;

create policy "own subjects" on subjects for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "own sessions" on sessions for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "own interruptions" on interruptions for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
```

### 10.5 Queries (used by History, Stats \& Insights)

All Supabase code lives in the repositories. The repository methods keep **the same names and parameters** as the SQLite version (`insert`, `getByRange(userId, from, to)`, `getFinished`, `delete`, …), so providers and screens don't change.

```dart
final _db = Supabase.instance.client;

// Sessions in one week (Stats week view)
final rows = await _db
    .from('sessions')
    .select()
    .eq('user_id', userId)
    .neq('status', 'active')
    .gte('started_at', from.millisecondsSinceEpoch)
    .lt('started_at', to.millisecondsSinceEpoch)
    .order('started_at');
final sessions = rows.map(FocusSession.fromMap).toList();

// Insert and get the row back (with its new id)
final row = await _db.from('sessions').insert(session.toMap()).select().single();
final saved = FocusSession.fromMap(row);

// Insert all interruptions of a session in one call
await _db.from('interruptions').insert([for (final i in list) i.toMap()]);

// Delete a session (its interruptions go with it: cascade)
await _db.from('sessions').delete().eq('id', sessionId);
```

Averages per day and per subject are still calculated in Dart (`week_stats.dart`, `InsightsEngine`), so they don't change.

### 10.6 Dart Models

Each table has a Dart class with `toMap()` and `fromMap()`:

- `Subject` (`lib/models/subject.dart`)
- `FocusSession` (`lib/models/focus_session.dart`), named `FocusSession` so it doesn't clash with other "Session" names (Supabase also has a `Session` class)
- `Interruption` (`lib/models/interruption.dart`)
- `Insight` (not stored, calculated): `title`, `finding`, `advice`, `icon`

**No change in v1.2:** IDs stay `int?` (`null` until saved), `userId` stays `String` (now the Supabase user id instead of the Firebase one). Only the comments that say "Firebase" need updating.

### 10.7 Internet \& Data Changes

- Supabase has **no offline cache**. Every load and save needs internet (FR-SYNC-02). A running session is kept on the device until it's finished (FR-ACT-09), so losing internet mid-session loses nothing.
- Catch errors in providers and show a message with Retry. Supabase throws `PostgrestException` for database errors and a `SocketException` / `ClientException` when there's no internet.
- **Adding a column later:** run `alter table sessions add column x int not null default 0;` in the SQL Editor, add it to `schema.sql`, and give it a default in `fromMap()` (`map['x'] ?? 0`). There are no database versions to bump any more.

---

## 11. Non-Functional Requirements

| ID | Category | Requirement |
| --- | --- | --- |
| NFR-01 | Performance | App opens to Home in under 3 seconds on a mid-range phone. |
| NFR-02 | Performance | Screens scroll smoothly (60 fps) with 500+ sessions in History (use `ListView.builder`). |
| NFR-03 | Accuracy | Session time and time away are correct to within ±1 second, measured from timestamps. |
| NFR-04 | Reliability | No data loss if the app is killed during a session (Should, see FR-ACT-09). |
| NFR-05 | Reliability | Loading and saving data needs internet (Supabase has no offline cache). With no internet the app never crashes: screens show "No internet" with Retry, a running session keeps going, and an unsaved finished session can be retried (FR-SUM-06, FR-ACT-09). The login stays remembered offline. |
| NFR-06 | Battery | No background service. Tracking only uses lifecycle events and timestamps. |
| NFR-07 | Privacy | Session data is stored in the team's Supabase project under the user's own account and protected by Row Level Security (10.4). Only the public (anon/publishable) key is in the app, never the secret key. No ads or analytics. |
| NFR-13 | Portability | The same code runs on Android, web (Chrome) and Windows. No package that only works on mobile may be used for core features. |
| NFR-08 | Security | Passwords are handled only by Supabase Auth, never stored by the app. |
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
| Login + cloud database | `supabase_flutter` | One package for Supabase Auth (email/password) and the PostgreSQL database; works on Android, web and Windows |
| Database tests | `mock_supabase_http_client` (dev only) | A fake Supabase in memory, so repository tests need no internet |
| Settings + unfinished session | `shared_preferences` | Save theme, default length, and the running session for recovery |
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
 Repositories ── all database code lives here: SessionRepository, SubjectRepository
      │
      ▼
 Supabase (PostgreSQL + Auth) / SharedPreferences
```

Rule: **screens never call Supabase directly.** They go through providers. Only `AuthService` touches `Supabase.instance.client.auth`, and only the repositories touch `Supabase.instance.client.from(...)`.

### 12.3 Folder Structure

```
lib/
├── main.dart                 # starts Supabase, runs the app
├── app.dart                  # MaterialApp, theme, routes, providers
├── core/
│   ├── theme.dart            # colors, text styles, dark & light themes
│   ├── constants.dart        # grace period, score weights, etc.
│   ├── supabase_config.dart  # Project URL + public anon key (never the secret key)
│   └── formatters.dart       # duration & date helpers
├── models/
│   ├── subject.dart
│   ├── focus_session.dart
│   ├── interruption.dart
│   └── insight.dart
├── data/
│   ├── session_repository.dart  # Supabase: sessions + interruptions
│   ├── subject_repository.dart  # Supabase: subjects
│   └── demo_seeder.dart         # demo data (debug only)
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
supabase/
└── schema.sql                # tables + RLS policies (10.3, 10.4), next to pubspec.yaml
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
| Dart: `Stream` | Supabase `onAuthStateChange` → auto-route to Login/Home |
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
| Cloud database: Supabase PostgreSQL (SQL tables, foreign keys, queries), CRUD | Subjects, sessions, interruptions |
| Security: Row Level Security policies | Each user sees only their own data |
| Multi-platform builds | Same app on Android, web and Windows |
| Key-value storage: `shared_preferences` | Theme, default length |
| Authentication: Supabase Auth | Login / sign up / reset with a code |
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
| **1** | App shell, Auth \& Profile | Project setup, theme, routes, bottom nav, Supabase project setup, Splash, Login, Sign Up, Forgot Password, Profile \& Settings, Manage Subjects, merging \& reviewing PRs |
| **2** | Focus Session | `FocusTracker`, `FocusScoreCalculator` (+ tests), New Session, Active Session, Summary, score ring widget, hold-to-end button, recovery of unfinished sessions |
| **3** | Data, History \& Analytics | Supabase tables and RLS policies, repositories, models, History, Session Detail, Stats with charts, `InsightsEngine` (+ tests), Insights screen |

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

**✅ = done · 🔄 = was done, must be redone or re-tested for the Supabase change (see [14.5](#145-change-moving-to-supabase-v12)).** Progress ticks are kept up to date in [TASK\_ORDER.md](TASK_ORDER.md).

**Zoha: App shell, Auth \& Profile**

| ID | Task | Week |
| --- | --- | --- |
| ✅ Z1 | Project setup, packages, folder structure, `constants.dart`, `formatters.dart` | 1 |
| ✅ Z2 | `core/theme.dart` (dark theme first) | 1 |
| ✅ Z3 | `app.dart`, named routes, bottom navigation shell with empty screens | 1 |
| 🔄 Z4 | ~~Firebase~~ → **Supabase setup:** create the Supabase account and project, turn off "Confirm email", code-style reset email, `supabase_config.dart`, `Supabase.initialize` in `main.dart`, remove all Firebase files, INTERNET permission, invite teammates (steps in [14.5](#145-change-moving-to-supabase-v12)) | 1, redo now |
| 🔄 Z5 | `AuthService`, `AuthProvider`, Splash, Login, Sign Up, Forgot Password. **Redo:** rewrite `AuthService` with Supabase Auth, same public methods; Forgot Password becomes code + new password | 2, redo now |
| 🔄 Z6 | Logout and auth-state routing (`authStateChanges()` → Login/Home). **Re-test:** stream now comes from Supabase `onAuthStateChange` | 2 |
| 🔄 Z7 | `SubjectRepository` UI wiring: Manage Subjects screen (add, edit, delete, reorder). **Re-test** with Supabase, including the duplicate-name message | 5 |
| Z8 | Profile \& Settings screen, `SettingsProvider` (theme, default length); edit name with Supabase `updateUser` | 5 |
| Z9 | Light theme, empty states, polish of shell screens | 5 |
| Z10 | Login form widget test; review and merge PRs throughout | 3-6 |

**Zainab: Focus Session**

| ID | Task | Week |
| --- | --- | --- |
| ✅ F1 | `FocusScoreCalculator` (pure Dart) and its unit tests | 1-2 |
| 🔄 F2 | New Session screen (form, subject picker, length). **Re-test:** subjects now load from Supabase; show an error if offline | 2 |
| ✅ F3 | Active Session screen: countdown with `Timer.periodic`, pause/resume, state machine (12.4) | 2 |
| ✅ F4 | `SessionProvider` (the active session) | 2 |
| ✅ F5 | `FocusTracker`: `AppLifecycleListener`, 3 s grace period, interruption logging | 3 |
| 🔄 F6 | Save finished session and interruptions via repositories. **Re-test** saving to Supabase; **add** "Couldn't save" + Retry on Summary when offline (FR-SUM-06) | 3, redo now |
| ✅ F7 | Summary screen with score ring (`score_ring.dart`, `CustomPainter`) | 3 |
| F8 | `hold_to_confirm_button.dart`, double-tap pause gesture | 5 |
| F9 | Recovery of unfinished sessions **saved in `shared_preferences`** (FR-ACT-09, not the database), animations (score count-up, ring fill) | 5 |
| F10 | Widget tests for session widgets | 5-6 |

**Ali: Data, History \& Analytics**

| ID | Task | Week |
| --- | --- | --- |
| ✅ A1 | Models: `Subject`, `FocusSession`, `Interruption`, `Insight`. No redo: IDs stay `int`; only change "Firebase user id" comments to "Supabase user id" | 1 |
| 🔄 A2 | ~~`DatabaseHelper`~~ → **Supabase tables:** write `supabase/schema.sql` (tables 10.3 + RLS 10.4), run it in the SQL Editor; delete `database_helper.dart`, remove `sqflite`, `path`, `sqflite_common_ffi` | 1, redo now |
| 🔄 A3 | `SessionRepository` and `SubjectRepository` (CRUD, `getByRange`). **Redo:** rewrite with Supabase (same method names), tests with `mock_supabase_http_client` | 1-2, redo now |
| 🔄 A4 | `HistoryProvider`, History list (`ListView.builder`, swipe-to-delete with Undo). **Re-test** with Supabase (delete happens after Undo closes; cascade removes interruptions); add "No internet" + Retry | 3 |
| ✅ A5 | Stats screen: week bar chart (no change, uses `getByRange`) | 4 |
| ✅ A6 | `InsightsEngine` rules IN-01 to IN-03 and its unit tests (no change: pure Dart, IDs stay `int`) | 4 |
| A7 | Insights screen and `insight_card.dart`, `stat_card.dart` | 4 |
| A8 | Session Detail screen, Home screen showing real data | 4 |
| A9 | Stats month view, remaining insight rules | 5 |
| 🔄 A10 | Seed demo data script for the demo. **Redo:** insert through the Supabase repositories; "clear demo data" deletes the user's subjects (cascade removes the rest) | 6, redo now |

**Shared (all, Week 6):** bug fixing on real Android phones, final report, demo rehearsal.

### 14.3 Task Dependencies

For a step-by-step view of who does what and in what order, see [TASK\_ORDER.md](TASK_ORDER.md). "Depends on" means the task cannot be finished (or properly tested) until the listed task is done. Tasks with no dependency can start on day one.

| Task | Owner | Depends on | Why |
| --- | --- | --- | --- |
| ✅ Z1 Project setup | Zoha | none | Everyone else needs the project skeleton, so this goes first |
| ✅ Z2 Theme | Zoha | Z1 | Needs the project and `constants.dart` |
| ✅ Z3 Routes and nav shell | Zoha | Z1, Z2 | Screens are placed inside the shell and use the theme |
| 🔄 Z4 Supabase account, project and connection | Zoha | Z1 | Needs packages added; nobody has a Supabase account yet |
| 🔄 Z5 Auth screens and service | Zoha | Z2, Z4 | Uses theme and Supabase Auth |
| 🔄 Z6 Logout and auth routing | Zoha | Z3, Z5 | Routes depend on the shell and on auth state |
| 🔄 Z7 Manage Subjects (re-test) | Zoha | A3 | Needs `SubjectRepository` |
| Z8 Profile \& Settings | Zoha | Z5, Z2 | Needs the logged-in user and theme switching |
| Z9 Light theme and polish | Zoha | Z2, all screens exist | Polishes finished screens |
| ✅ A1 Models | Ali | Z1 | Needs the project to exist (can be drafted in parallel) |
| 🔄 A2 Supabase tables and RLS | Ali | A1, Z4 | Tables mirror the models; the Supabase project must exist |
| 🔄 A3 Repositories | Ali | A1, A2 | Read and write models through Supabase |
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
`Z1 → A1 → A2 → A3 → F6 → A4 / A5 / A8`. **For the Supabase change (v1.2) it is `Z4 (Supabase project) → A2 (tables) → A3 (repositories) → re-tests`**, with Z5 (auth) in parallel to A2/A3. If the data layer (Ali) is late, Zainab cannot save sessions and Ali's own History and Stats have no data. So Ali's Week 1 tasks are top priority for the whole team.

**Parallel work in Week 1:** after Z1 is done, Zoha (theme, nav, Supabase), Ali (models, database) and Zainab (score calculator, using the formula in Section 7) can all work at the same time.

### 14.4 Halfway Mark (end of Week 3)

The project is 6 weeks long, so the halfway mark is the **end of Week 3**, matching the "Tracking + Score" milestone. At this point FlowState must be able to run one complete focus session from start to finish and show it in History.

**Must be implemented by halfway:**

| Owner | Done by halfway |
| --- | --- |
| **Zoha** | Z1 to Z6: project setup, theme, routes, bottom nav, Supabase connected, Sign Up / Login / Logout / Forgot Password working, auth-state routing; Login widget test; first PR reviews done |
| **Zainab** | F1 to F7: score calculator with passing unit tests, New Session, Active Session with countdown and pause, interruption tracking with 3 s grace period, session and interruptions saved, Summary screen with score ring |
| **Ali** | A1 to A4: all models, Supabase tables with RLS, both repositories, History list with swipe-to-delete and Undo |

**Halfway demo scenario (everyone must be able to show this on a real Android phone):**

1. Sign up, log in.
2. Start a New Session (subject, length).
3. Background the app for more than 3 seconds, return, then finish the session.
4. Summary shows a correct focus score and interruption count.
5. The session appears in History; swipe-to-delete works and Undo restores it.
6. Log out and log back in; the data is still there.

**Halfway checklist:**

- [ ] Packages added, folder structure matches Section 12.3
- [ ] Supabase Auth works (sign up, log in, log out, reset with code)
- [ ] Supabase tables exist with RLS on; sessions, subjects and interruptions can be saved and read (and show up on a second device)
- [ ] `FocusScoreCalculator` unit tests pass (`flutter test`)
- [ ] Interruptions detected only after the 3 s grace period
- [ ] Summary screen shows score, band and interruptions
- [ ] History list loads real sessions; swipe-to-delete with Undo works
- [ ] Bottom navigation shows placeholder screens for Stats, Insights and Profile
- [ ] All work is merged to `main` through reviewed pull requests

**Not required by halfway (planned for Weeks 4 to 6):** Stats charts, Insights engine and screen, Session Detail, real data on Home, Manage Subjects and Profile \& Settings screens, month view, hold-to-end button, session recovery, light theme, animations, seed data.

### 14.5 Change: Moving to Supabase (v1.2)

**What changed:** login moves from Firebase Auth to **Supabase Auth**, and subjects, sessions and interruptions move from the local SQLite database to the **Supabase PostgreSQL database**. The planned Cloud Firestore move (v1.1) is **cancelled**; it was never built. The app targets **Android, web and Windows** (decisions D1, D2 in [Section 18](#18-open-decisions)).

**Why Supabase:**

- One free service for both login and database, one dashboard, one package (`supabase_flutter`).
- It's a real SQL database: our SQLite tables move over almost unchanged, IDs stay `int`, and `UNIQUE`, foreign keys and `ON DELETE CASCADE` still work. With Firestore all of that would have been rewritten in Dart.
- `supabase_flutter` runs on Android, web, Windows (and Linux, handy for testing), and data follows the user to every device.

**What we give up:** there's no offline cache like Firestore's. The app needs internet to load and save. A running session lives on the device until it's finished (FR-ACT-09), and a failed save shows Retry (FR-SUM-06).

**How to do it without breaking each other's work:**

1. **Zoha (Z4), first, about 30–45 min. Nobody has a Supabase account yet:**
   1. Go to **supabase.com → Start your project** and sign up (easiest: "Continue with GitHub"). The **Free** plan is enough.
   2. **New project**: name `flowstate`, choose a strong **database password** (save it in the group chat's pinned notes, not in Git), region closest to Pakistan (e.g. Mumbai / `ap-south-1`). Wait 1–2 minutes while it starts.
   3. **Authentication → Sign In / Providers → Email:** keep Email on, turn **"Confirm email" off** (so sign-up logs straight in and we don't hit the email limit).
   4. **Authentication → Emails → Reset Password** template: replace the link with the code: `Your FlowState reset code is {{ .Token }}` (needed for FR-AUTH-06).
   5. **Project Settings → API Keys:** copy the **Project URL** and the **publishable / `anon` key** into `lib/core/supabase_config.dart`. This key is safe to put in the app because RLS protects the data. **Never** put the `service_role` / secret key in the app or in Git.
   6. **Organization → Team → Invite:** add Ali and Zainab so everyone can see the tables and logs.
   7. In the code: add `supabase_flutter`; in `main.dart` replace `Firebase.initializeApp(...)` with `await Supabase.initialize(url: SupabaseConfig.url, anonKey: SupabaseConfig.anonKey);`.
   8. Remove Firebase: `firebase_core`, `firebase_auth` from `pubspec.yaml`; delete `lib/firebase_options.dart`, `firebase.json`, `android/app/google-services.json`, and the `com.google.gms.google-services` lines in `android/settings.gradle.kts` and `android/app/build.gradle.kts`.
   9. Add `<uses-permission android:name="android.permission.INTERNET"/>` to `android/app/src/main/AndroidManifest.xml` (release builds need it to reach Supabase).
2. **Zoha (Z5, Z6), right after Z4:** rewrite the inside of `AuthService` with `Supabase.instance.client.auth`. **Keep the same public methods** (`authStateChanges()`, `currentUser`, `signUp`, `signIn`, `sendPasswordReset`, `signOut`) and the same `AuthUser` / `AuthException` classes, so screens and `AuthProvider` don't change:
   - `signUp(email:, password:, data: {'name': name})`. The name lives in `user.userMetadata?['name']`.
   - `signInWithPassword(email:, password:)`, `signOut()`.
   - `authStateChanges()` = `auth.onAuthStateChange.map((e) => _toAuthUser(e.session?.user))`.
   - Forgot password: `resetPasswordForEmail(email)`, then the user types the code and a new password: `verifyOTP(type: OtpType.recovery, email:, token:)` then `updateUser(UserAttributes(password: newPassword))`.
   - Supabase also has a class called `AuthException`. Import it with a prefix (`import 'package:supabase_flutter/supabase_flutter.dart' as sb;`) so it doesn't clash with ours. Map its `code` (`invalid_credentials`, `user_already_exists`, `weak_password`, `email_address_invalid`, `over_email_send_rate_limit`) to friendly messages; `AuthRetryableFetchException` means no internet.
3. **Ali (A2, A3, A10), one PR on branch `feature/supabase`, after Z4:**
   - Write `flow_state/supabase/schema.sql` (10.3 + 10.4), run it in **SQL Editor**, check the three tables and their RLS policies in **Table Editor**.
   - Delete `lib/data/database_helper.dart`; remove `sqflite`, `path` and (dev) `sqflite_common_ffi`; add `mock_supabase_http_client` as a dev dependency.
   - Rewrite both repositories with `Supabase.instance.client` (10.5). **Keep the same method names and parameters.** Let each repository take an optional `SupabaseClient` in its constructor so tests can pass a mock.
   - Turn Postgres error `23505` into the "subject already exists" error the Manage Subjects screen already shows.
   - Rewrite the demo seeder: insert through the repositories; "clear demo data" deletes the user's subjects (cascade removes their sessions and interruptions).
   - Fix tests (`repositories_test.dart`, `demo_seeder_test.dart`); `flutter analyze` and `flutter test` must pass.
4. **After both PRs are merged, everyone re-tests their own 🔄 tasks on Android and in Chrome:** Zainab F2, F6; Zoha Z6, Z7; Ali A4.
5. **Windows build:** needs a Windows PC with Visual Studio 2022 ("Desktop development with C++"). Run `flutter run -d windows` there.

**Tasks affected:**

| Task | Owner | What to do again |
| --- | --- | --- |
| Z4 Firebase → Supabase setup | Zoha | Create account and project, auth settings, keys in `supabase_config.dart`, `Supabase.initialize`, remove Firebase, INTERNET permission, invite teammates |
| Z5 Auth service and screens | Zoha | Rewrite `AuthService` with Supabase Auth (same methods); Forgot Password becomes code + new password |
| Z6 Logout and auth routing | Zoha | Re-test: the stream now comes from `onAuthStateChange` |
| Z7 Manage Subjects | Zoha | Re-test add/rename/delete/reorder and the duplicate-name message |
| A2 DatabaseHelper → Supabase tables | Ali | `schema.sql` with tables + RLS, run it; remove SQLite |
| A3 Repositories | Ali | Rewrite with Supabase, same method names; tests with `mock_supabase_http_client` |
| A4 History | Ali | Re-test swipe-delete + Undo; add a "No internet" message with Retry |
| A10 Seed data | Ali | Seed through repositories; clear = delete the user's subjects |
| F2 New Session | Zainab | Re-test subject picker (subjects now load from Supabase) |
| F6 Save session | Zainab | Re-test saving; add "Couldn't save" + Retry on Summary (FR-SUM-06) |

**Not affected:** Z1–Z3, F1, F3–F5, F7, A1 (models keep `int` IDs; only fix "Firebase" in comments), A5, A6. They only need the normal check on web. **Changed but not started yet:** F9 (recovery now saves to `shared_preferences`, not the database), Z8 (edit name with `updateUser(UserAttributes(data: {'name': …}))`).

---

## 15. Milestones

Weeks are counted from the day the team approves this document. Adjust to the course deadline.

| Week | Milestone | Done when |
| --- | --- | --- |
| 1 | **Foundation** | Packages added, folder structure, theme, bottom nav with empty screens, models, Supabase project with tables and RLS, Supabase connected |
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
| Repositories | Insert, read, update, delete with a fake Supabase client (`mock_supabase_http_client`). The fake doesn't run SQL rules, so cascade delete, unique names and RLS are checked by hand on the real project (M13, M14, M10) |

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
| M9 | Log in, turn on airplane mode, do a short session and finish it | The session runs normally; Summary shows "Couldn't save" + Retry. Turn internet on, tap Retry: saved, and it appears in History and on another device |
| M10 | Log out, log in as another user | No data from the first user is shown |
| M11 | Do a session on the phone, then log in with the same account in Chrome (`flutter run -d chrome`) | The same session is in History and Stats |
| M12 | Run on Windows (`flutter run -d windows`), log in | Same data as on the phone; a session can be done and saved |
| M13 | Add a subject "DSA", then try to add "dsa" | Friendly "already exists" message, no crash |
| M14 | Delete a session that had interruptions, wait for the Undo snackbar to close, then open Supabase **Table Editor → interruptions** | That session's interruptions are gone too (cascade) |
| M15 | Forgot Password: enter email, type the 6-digit code from the email and a new password | Logged in; the new password works next time |

---

## 17. Risks \& Limitations

| Risk / Limitation | Impact | Plan |
| --- | --- | --- |
| Locking the screen also counts as "leaving the app" | Honest breaks with the screen off become interruptions | Keep the screen on (FR-ACT-08); tell users to use **Pause** for breaks |
| Knowing *which* app was opened needs Usage Access (Android only) | IN-07 may not work for every user | It's a Could-have; the rest of the app doesn't depend on it |
| iOS restricts app tracking | Limited iOS support | Android-first, stated in scope |
| Android may kill the app in the background | Session could be lost | Save progress to the DB on each event (FR-ACT-09) |
| Switching to Supabase late in the project | Login and data code must be redone while other work continues | Do Z4 the same day; keep `AuthService` and repository method names the same so screens don't change; small PRs merged quickly |
| Nobody has used Supabase before | Setup mistakes block everyone | Follow the step list in 14.5 exactly; Zoha invites both teammates to the project so anyone can check tables and logs |
| Team members learning Flutter at different speeds | Uneven progress | Week 1 pair-programming session; review each other's PRs to learn |
| Scope creep | Unfinished Must features | Strict MoSCoW: no Could item until all Must items pass the checklist |
| Merge conflicts in shared files (`app.dart`, `theme.dart`) | Lost work | One owner per shared file; small, frequent PRs |
| Supabase move (v1.2) touches auth and data code used by everyone | Teammates' branches break when Firebase/SQLite files are removed | Merge the Supabase PRs quickly; teammates pull `main` before continuing. Models keep `int` IDs, so most code is untouched |
| RLS forgotten or wrong | Everyone sees everyone's data, or every query returns an empty list | Run the RLS part of `schema.sql` (10.4); the dashboard warns about tables without RLS; test with two accounts (M10) |
| Secret (`service_role`) key put in the app or Git | Anyone could read and delete all data | Only the public anon/publishable key goes in `supabase_config.dart` |
| Free plan **pauses a project after about a week with no activity** | App can't log in or load data on demo day | Use the app at least every few days; the day before the demo open the dashboard and press **Restore** if it is paused |
| Free plan sends only a few auth emails per hour | Password-reset codes stop arriving during testing | "Confirm email" is off, so only resets send email; don't spam reset during testing |
| No offline cache | No internet = can't load or save | Clear "No internet" messages with Retry; running sessions are kept on the device (FR-ACT-09, FR-SUM-06) |
| Windows support in FlutterFire is meant for development | Possible bugs on Windows | Demo on Android and web first; Windows is a bonus |
| Linux desktop isn't a tested target | Small bugs on `-d linux` | Fine for quick testing on Linux laptops; demo on Android and Chrome |

---

## 18. Open Decisions

The team should agree on these before Week 1 ends:

| # | Question | Recommendation |
| --- | --- | --- |
| D1 | Which login? | ✅ **Decided (v1.2): Supabase Auth** (email + password), replacing Firebase Auth, so login and data live in one service. |
| D2 | Where is the data stored? | ✅ **Decided (v1.2): Supabase PostgreSQL only**, replacing local SQLite (the v1.1 Firestore plan is cancelled), so data syncs across devices and the app runs on Android, web and Windows. See [14.5](#145-change-moving-to-supabase-v12). |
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
| **Supabase** | An online backend with login (Supabase Auth) and a PostgreSQL database, used through the `supabase_flutter` package |
| **PostgreSQL** | The SQL database inside Supabase; data lives in tables and rows, like our old SQLite database |
| **RLS (Row Level Security)** | Rules inside the database that decide which rows each logged-in user may read or write |
| **Anon / publishable key** | The public key the app uses to talk to Supabase; safe in the app because RLS protects the data |
| **Service role / secret key** | A key that ignores RLS; never put it in the app or in Git |
| **SQL Editor / Table Editor** | Pages in the Supabase dashboard to run SQL and to look at the rows in a table |
| **Cascade delete** | `on delete cascade`: deleting a row also deletes the rows that point to it |
