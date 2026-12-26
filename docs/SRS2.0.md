# FlowState — Product & Software Requirements Specification (PRD + SRS) v2.0

|  |  |
| --- | --- |
| **Project** | FlowState: a focus-analysis and deadline-guardian app |
| **Course** | Mobile Application Development (Dart & Flutter), BSCS Semester III, ITU |
| **Group** | Group 12 |
| **Members** | Zainab Tariq (BSCS25086), Group Leader · Zoha Sohail (BSCS25020) · Ali Zafar Awan (BSCS25042) |
| **Document version** | **2.0 (main SRS)**. Merges SRS v1.2 (the course plan, already partly built, with Supabase) and the SRS v2.0 vision draft, plus the decisions of 26 December 2026 |
| **Supersedes** | `docs/previous_docs/SRS1.0.md` (v1.2) and the v2.0 vision draft |
| **Deadline** | About **6 to 7 January 2027**: the complete app running, a presentation and an evaluation |
| **Task list** | [TASK_ORDER.md](TASK_ORDER.md): what is done, what is left, who does it, in what order |

> **One-line pitch:** FlowState measures how you *actually* focused, and a mascot you choose and name makes sure your assignments get finished on time.

---

## What changed since v1.2

| Area | v1.2 (before) | v2.0 (now) |
| --- | --- | --- |
| **Idea** | A focus timer with a score and insights | The same, **plus the Deadline Guardian**: assignments with deadlines, smart alarms, an app-blocking cover that gets stricter as the deadline nears, earned screen time and proof of completion |
| **Mascot** | None | A **companion** the user picks from 3 characters (different animals or pixel characters) and **names**. It shows moods (happy, worried, panicking, celebrating) and grows. The art is drawn by Zoha |
| **Honest data** | Counts leaving the app | Adds a **"Why did you leave?"** prompt, allowed and distracting apps chosen by the user, and a fairer score |
| **Habit** | None | **Daily streak** |
| **Devices** | Same account on phone, web and Windows | **Android phone + web app.** A session started on one can be seen and guarded on the other. Windows desktop app: not planned |
| **Backend** | Supabase (planned, 🔄 redo in progress) | Supabase, unchanged: Auth, PostgreSQL, Storage (proof photos), Realtime |
| **Strictness** | Never blocks anything | **Opt-in** Gentle / Firm / Strict. Ending a session is always allowed |
| **Insights** | 3 rules built, 8 planned | **12 rules** |
| **Social** | None | Only a **leaderboard**, last priority |
| **Plan** | 6 weeks | **11 days**, in three build tiers (A / B / C, see [Section 4](#4-scope--priorities)) |

What was **kept** from v1.2: everything already built (auth screens, theme, navigation, score calculator, session flow, History, Stats, Manage Subjects, models, insights engine), the score formula, the layered architecture and the course material (learning map, testing plan, risks).

What was **left out** of the v2.0 vision draft (kept only as a roadmap in [Appendix A](#appendix-a-vision-draft-and-what-happened-to-each-idea)): the Windows agent, the browser extension, the Herd (friends, leagues, duels), the AI coach, Wear OS, the Meadow and diary, and most of the emotional-moment features.

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Product Overview (PRD)](#2-product-overview-prd)
3. [Users & User Stories](#3-users--user-stories)
4. [Scope & Priorities](#4-scope--priorities)
5. [Screens & Navigation](#5-screens--navigation)
6. [Functional Requirements](#6-functional-requirements)
7. [Focus Tracking & Score Rules](#7-focus-tracking--score-rules)
8. [Insights Rules](#8-insights-rules)
9. [The Deadline Guardian](#9-the-deadline-guardian)
10. [The Companion (Mascot)](#10-the-companion-mascot)
11. [Streaks & Leaderboard](#11-streaks--leaderboard)
12. [Devices & the Web App](#12-devices--the-web-app)
13. [Gestures](#13-gestures)
14. [Data & Database Design (Supabase)](#14-data--database-design-supabase)
15. [Non-Functional Requirements](#15-non-functional-requirements)
16. [Technical Design](#16-technical-design)
17. [Flutter Learning Map & Evaluation Notes](#17-flutter-learning-map--evaluation-notes)
18. [Team Roles & Work Split](#18-team-roles--work-split)
19. [Timeline & Checkpoints](#19-timeline--checkpoints)
20. [Testing Plan](#20-testing-plan)
21. [Risks & Limitations](#21-risks--limitations)
22. [Decisions](#22-decisions)
23. [Glossary](#23-glossary)
24. [Appendices](#appendix-a-vision-draft-and-what-happened-to-each-idea)

---

## 1. Introduction

### 1.1 Purpose

This document describes **what** FlowState must do and **how** the team builds it. It is the single reference for all three members, and the basis for the final presentation, the evaluation and the report. The step-by-step plan is in [TASK_ORDER.md](TASK_ORDER.md).

### 1.2 Problem

Students sit for a 2-hour "study session" but truly focus for maybe 40 minutes. Phones, other apps and their own wandering minds keep pulling them away, and deadlines arrive before the work is done. Existing apps fall short in three ways:

| Kind of tool | Why it falls short |
| --- | --- |
| **Timers** (Pomodoro apps) | They count time, not focus. Two hours on the timer can hide one hour of scrolling. |
| **Blockers** (app limits) | They punish and force. People bypass them and resent them. They also don't know *what* you have to finish. |
| **Trackers** (screen-time apps) | They show numbers with no kindness and no "so what do I do now?". |

**You can't fix what you can't see, and you won't keep going with something that makes you feel bad.**

### 1.3 Solution

FlowState has two halves that work together:

1. **The focus mirror.** It runs a study session, quietly records every time the user leaves, how long they were gone and the longest unbroken stretch, and asks *why* they left. At the end it gives a **Focus Score (0–100)** with an explanation. Over many sessions it finds **patterns** ("you focus best 9–11 AM") and turns them into advice.
2. **The Deadline Guardian.** The user adds assignments with a deadline and a time estimate. A **companion** (a mascot the user chose and named) knows what is due, sets alarms that become more frequent, covers distracting apps when work is pending (as strict as the user chose), lets focus sessions earn back screen time, and celebrates when the work is done and proved.

### 1.4 Example

Same student, same day, two 45-minute sessions (the score maths is in [Section 7.5](#75-focus-score-formula)):

| Metric | Session 1 (10 AM) | Session 2 (9 PM) |
| --- | --- | --- |
| Time studied | 45 min | 45 min |
| Interruptions | 1 | 8 |
| Time away | 3 min | 8 min |
| Longest streak | 30 min | 9 min |
| **Focus Score** | **85** | **45** |

Same time, very different focus. After a week FlowState says: *"Study hard topics in the morning."* And with a database assignment due in 4 hours, the companion looks worried and the Instagram cover says: *"Your Database report is due in 4 hours. Finish it first, then come back."*

### 1.5 Definitions

See the [Glossary](#23-glossary).

---

## 2. Product Overview (PRD)

### 2.1 Vision

Become the student's honest "focus mirror" and kind deadline guardian: an app that measures real focus, helps the student plan, and makes it easy to start.

### 2.2 Product principles

| # | Principle | In practice |
| --- | --- | --- |
| P1 | **Encourage by default, firm only when you ask** | Nothing is locked unless the user turned on Firm or Strict. Ending a session is always possible. The wording of this principle may be tuned by whoever owns the related task |
| P2 | **Honest, not harsh** | The numbers are real and explained, always paired with "here's what might help" |
| P3 | **Kind by default** | The companion worries or panics about deadlines, but never shames, scolds or suffers. Missing a day is never punished |
| P4 | **Private by design** | Summaries sync to the user's own Supabase account; nobody else can read them (Row Level Security) |
| P5 | **Value from session one** | The first session already shows a score and an explanation |
| P6 | **Keep it explainable** | Every feature maps to a Flutter concept the team can defend in the evaluation ([Section 17](#17-flutter-learning-map--evaluation-notes)) |

### 2.3 Goals

| # | Goal | How we know it's met |
| --- | --- | --- |
| G1 | Measure real focus, not just time | Every completed session shows interruptions, time away, longest streak, a Focus Score and an explanation |
| G2 | Make the data honest | The user can say *why* they left; "Needed it" and allowed apps are treated fairly |
| G3 | Turn data into advice | After 5+ sessions the Insights screen shows at least 3 personal insights (up to 12) |
| G4 | Help finish deadlines | An assignment with a deadline produces alarms, a companion mood, and (if enabled) a cover over distracting apps |
| G5 | Feel calm and easy to use | A new user can start their first session within 60 seconds of signing up |
| G6 | Build attachment | The user chooses and names a companion that reacts to their day |
| G7 | Show solid Flutter skills | Multiple screens, forms, state management, a cloud database, authentication, storage, lifecycle, notifications, custom drawing, animation, charts, gestures, web build, platform features ([Section 17](#17-flutter-learning-map--evaluation-notes)) |

### 2.4 Non-goals

- iOS and macOS versions (iOS does not allow app blocking).
- A Windows desktop app and a browser extension (roadmap only).
- Real-money features, ads, selling data.
- Public profiles, friends, chat, leagues (only a leaderboard, last priority).
- Recording the content of other apps, screenshots, keystrokes, audio or camera (the camera is used only when the user takes a proof photo).
- Working fully offline: the app needs internet to load and save data (see [FR-SYNC-02](#6-functional-requirements)). A running session keeps working offline.
- Forcing the user to study: the user can always end a session or use the emergency exit.

### 2.5 Target platforms

- **Primary:** Android phones, Android 7.0 (API 24) and newer. App blocking, alarms and app-usage features are Android-only.
- **Second platform:** **Web** (Chrome). Same account, same data. On the web, "leaving the app" means switching to another tab or window. Android-only features are hidden on the web.
- **Development only:** Windows and Linux desktop builds may run for testing, but they are not demoed.
- **Not supported:** iOS, macOS.

### 2.6 Design direction

Taken from our mockups (Assignment 01): **dark theme**, near-black background, **soft light-blue accent** with a mint gradient for highlights, rounded cards, big bold headings, a circular score ring. Calm, minimal, no clutter. The companion is **pixel art** (drawn by Zoha) on top of the clean UI. Bottom navigation: **Home · Assignments · Stats · Insights · History** (see [Section 5](#5-screens--navigation)). A light theme is a Tier B item.

---

## 3. Users & User Stories

### 3.1 Persona

**Ayesha, 20, CS student.** Studies in the evening with her phone beside her. Feels busy all day but her grades don't reflect it. Has three assignments due this week and keeps ending up on Instagram. Wants to know *when* and *why* she loses focus, and wants something that nudges her to start before it's too late, without a complicated app.

### 3.2 User stories

| ID | As a… | I want to… | So that… | Priority | Tier |
| --- | --- | --- | --- | --- | --- |
| US-01 | new user | create an account with name, email and password | my sessions are saved under my name | Must | A |
| US-02 | returning user | log in and stay logged in | I don't type my password every time | Must | A |
| US-03 | user | start a session with a subject, a goal and a length | the session has a clear purpose | Must | A |
| US-04 | user | see a countdown and my interruption count while studying | I stay aware of my focus | Must | A |
| US-05 | user | pause and resume a session | a real break doesn't hurt my score | Must | A |
| US-06 | user | get a Focus Score and an explanation at the end | I know how well I focused and why | Must | A |
| US-07 | user | write a short note after a session | I remember what helped or hurt | Should | A |
| US-08 | user | browse, edit and delete my past sessions | I can review and clean up my history | Must | A |
| US-09 | user | see charts of my scores by week and month | I can see if I'm improving | Must | A |
| US-10 | user | read personal insights | I know when and how I focus best | Must | A |
| US-11 | user | see which apps pull me away most | I know my biggest distraction | Could | B |
| US-12 | user | silence notifications during a session | fewer things pull me away | Could | C |
| US-13 | user | reset my password | I can get back in if I forget it | Should | A |
| US-14 | user | manage my subjects | session setup is quick | Should | A |
| US-15 | user | say why I left the session with one tap | my score is fair and my insights are real | Must | A |
| US-16 | user | choose which apps count as distractions or are fine | the app understands how I study | Must | A/B |
| US-17 | user | add assignments with a deadline and an estimate | the app knows what I must finish | Must | A |
| US-18 | user | get alarms that start early and get more frequent near the deadline | I start in time | Should | B |
| US-19 | user | have a mascot cover distracting apps while work is pending, as strict as I choose | I'm reminded to work | Should | B |
| US-20 | user | earn a few minutes of blocked apps by finishing focus sessions | scrolling becomes a reward | Should | B |
| US-21 | user | upload a photo of my finished work to mark an assignment done | I can't just tap "done" | Should | B |
| US-22 | user | always be able to end a session or use an emergency exit | I stay in control | Must | A |
| US-23 | user | choose a companion and give it a name | it feels like mine | Must | A |
| US-24 | user | see my companion happy, worried or panicking depending on my deadlines | I feel the deadline | Must | A |
| US-25 | user | keep a daily streak | I build a habit | Must | A |
| US-26 | user | pick a timer technique (Pomodoro and others) with its own breaks | the timer fits how I study | Should | A |
| US-27 | user | start a session on my laptop's browser and see it on my phone | all my devices agree | Should | B |
| US-28 | user | see who studied the most today | I feel motivated | Could | C |

---

## 4. Scope & Priorities

We use **MoSCoW** priorities (Must / Should / Could / Won't) for *how important* a requirement is, and **build tiers** for *when* it gets built. We have about 11 days, so the tiers decide the order of work:

| Tier | Meaning | Rule |
| --- | --- | --- |
| **A: must be done** | The app is complete and demoable with these | Everything in A is built, tested and merged before anything in B starts to take over the team |
| **B: if A is solid** | The Guardian's phone features and the cross-device link | Started in parallel only by people who have finished their A tasks |
| **C: roadmap** | Nice to have | Only if time is left; otherwise described as future work |

| Tier | Features |
| --- | --- |
| **A** | Everything planned in v1.2, running on Supabase (auth, subjects, sessions, interruptions, History, Stats, Insights up to 12 rules, Profile & Settings) · "Why did you leave?" prompt with allowed/distracting apps · timer techniques with planned breaks · assignments (add, edit, list, done) and sessions linked to an assignment · Guardian logic (strictness levels, mood, alarm times, screen-time maths) as tested pure Dart · companion (3 characters, name it, moods, growth, speech bubbles) · daily streak · ending a session with double confirmation · web build working for all A screens |
| **B** | Smart alarms · app-usage detection (Usage Access) · blocked-app picker and the **cover** over distracting apps (Gentle and Firm) · earned screen time · proof photo · shared sessions between phone and web with tab-focus detection · light theme · session recovery after the app is killed |
| **C** | Strict final-hours lock · leaderboard · browser extension · push notifications to wake the phone (FCM) · AI check of proof photos · Forest-style growth visuals · medals and awards · streak freeze and repair |

**Cut order if we fall behind** (drop from the top): leaderboard → Strict final-hours lock → phone locking from a web session → proof photo → alarm escalation (keep one alarm) → companion growth stages → light theme → session recovery. Tier A is never cut.

---

## 5. Screens & Navigation

### 5.1 Screen list

Status: ✅ built · 🔄 built, re-test after Supabase · ⬜ not started.

| # | Screen | Purpose | Status | Tier |
| --- | --- | --- | --- | --- |
| S1 | Splash | Show logo, check if logged in, route to Login or Home | 🔄 | A |
| S2 | Login | Email + password, link to Sign Up and Forgot Password | 🔄 | A |
| S3 | Sign Up | Name, email, password, confirm password | 🔄 | A |
| S4 | Forgot Password | Step 1: email, sends a 6-digit code. Step 2: code + new password | 🔄 | A |
| S5 | Home | Companion and its mood, streak, today's focus time, average score ring, "Best: 9–11 AM" chip, nearest assignment card, **Start Session** | ⬜ (placeholder) | A |
| S6 | New Session | Subject, optional assignment, goal, timer technique and length, mute alerts toggle, **Begin Focus** | 🔄 | A |
| S7 | Active Session | Subject, countdown ring, companion beside it, interruption counter, Pause / End (hold, then confirm twice), "Why did you leave?" sheet on return | 🔄 | A |
| S8 | Summary | Score ring, message, score explanation, focus time, interruptions, best streak, companion reaction, streak and earned time, progress on the assignment, note | 🔄 | A |
| S9 | Stats | Week/Month toggle, bar chart, total focus card, best streak card, consistency dots | ✅ (month view ⬜) | A |
| S10 | Insights | Insight cards (up to 12 rules) | ⬜ (placeholder) | A |
| S11 | History | Past sessions grouped by day, swipe to delete with Undo | 🔄 | A |
| S12 | Session Detail | All numbers for one session, interruptions with reasons, note | ⬜ | A |
| S13 | Profile & Settings | Name, email, **character and companion name**, default length and technique, **strictness**, theme, manage subjects, blocked apps, privacy, delete all data, log out | 🔄 (minimal) | A |
| S14 | Manage Subjects | Add, rename, delete, drag to reorder | 🔄 | A |
| S15 | Assignments | List (pending first, done below), add / edit, due-in labels | ⬜ | A |
| S16 | Assignment Detail | Deadline, estimate, progress, linked sessions, **Mark as done** with proof photo | ⬜ | A (photo B) |
| S17 | Choose Your Companion | Pick one of 3 characters and name it (first launch and in Settings) | ⬜ | A |
| S18 | Guardian Settings | Strictness, blocked apps, allowed / distracting rules, pass limits | ⬜ | B |
| S19 | Alarms | General alarm, custom alarms, per-assignment alarm preview | ⬜ | B |
| S20 | Block Cover (Android overlay) | Companion + "Your X is due in 4 hours" + Start session / 5-minute pass / emergency exit | ⬜ | B |
| S21 | Privacy | What is stored, where, who can see it | ⬜ | A |
| S22 | Leaderboard | Who focused the most today / this week | ⬜ | C |

### 5.2 Navigation flow

```
Splash ──(not logged in)──► Login ◄──► Sign Up
   │                          │
   │                          └──► Forgot Password
   │
   └──(logged in)──► Main Shell (Bottom Nav)
         (first launch: Choose Your Companion)
                        ├── Home ──► New Session ──► Active Session ──► Summary ──► Home
                        ├── Assignments ──► Assignment Detail (Mark done + proof)
                        ├── Stats
                        ├── Insights
                        └── History ──► Session Detail
                     Avatar (any tab) ──► Profile & Settings ──► Manage Subjects
                                                             ──► Guardian Settings ──► Blocked apps, Alarms
                                                             ──► Privacy
```

Rules:

- The **Active Session** screen hides the bottom nav and blocks the Android back button (it shows "Hold the End button to finish").
- After **Summary → Done**, the user returns to Home and the session stack is cleared.
- The **Block Cover** is an Android overlay, not part of this navigation tree.

---

## 6. Functional Requirements

Format: **ID · Requirement · Priority · Tier**. "The app shall…" is implied. Requirements from v1.2 keep their IDs.

### 6.1 Authentication (FR-AUTH) — Supabase Auth

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-AUTH-01 | Let a user sign up with name, email, password (min 8 chars) and confirm password. | Must | A |
| FR-AUTH-02 | Validate fields before submitting: valid email, password length, passwords match, name not empty. Show the error under the field. | Must | A |
| FR-AUTH-03 | Let a user log in with email and password and show a clear message for wrong credentials or no internet. | Must | A |
| FR-AUTH-04 | Keep the user logged in between app launches until they log out. | Must | A |
| FR-AUTH-05 | Let a user log out from Profile; return to Login. | Must | A |
| FR-AUTH-06 | Let a user reset their password: Supabase emails a 6-digit code, the user types the code and a new password in the app. | Should | A |
| FR-AUTH-07 | Show a loading indicator and disable the button while a request is in progress. | Must | A |

### 6.2 Home (FR-HOME)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-HOME-01 | Greet the user by first name. | Must | A |
| FR-HOME-02 | Show a score ring with the average Focus Score of the last 7 days (or "—" if none). | Must | A |
| FR-HOME-03 | Show today's total focused time as h / min. | Must | A |
| FR-HOME-04 | Show the "best time" chip from Insights when available. | Should | A |
| FR-HOME-05 | A **Start Session** button opens New Session. | Must | A |
| FR-HOME-06 | If an unfinished session is found (app was killed), offer **Resume** or **Finish now**. | Should | B |
| FR-HOME-07 | Show the **companion** in the mood for the nearest unfinished assignment ([10.4](#104-moods)), with a speech bubble. | Must | A |
| FR-HOME-08 | Show the **daily streak** (days) with a small flame or star icon. | Must | A |
| FR-HOME-09 | Show a card for the nearest unfinished assignment ("Database report · due in 4 h") that opens its detail. | Must | A |

### 6.3 New Session (FR-NEW)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-NEW-01 | Pick a subject from the user's list or type a new one (saved automatically). | Must | A |
| FR-NEW-02 | Optional goal text (max 100 characters). | Must | A |
| FR-NEW-03 | Pick a length: 25, 45 or 60 min chips, or a custom length from 5 to 180 min. | Must | A |
| FR-NEW-04 | The last used subject and length are pre-selected. | Should | A |
| FR-NEW-05 | Mute alerts toggle: turns on Do Not Disturb during the session (asks permission the first time). | Could | C |
| FR-NEW-06 | **Begin Focus** is disabled until a subject is chosen. | Must | A |
| FR-NEW-07 | Pick a **timer technique** ([9.4](#94-timer-techniques)): Pomodoro, 52/17, 90/20, Custom or No breaks. The technique sets the work length and the planned breaks. | Should | A |
| FR-NEW-08 | Optionally pick an **assignment** to work on; the session is linked to it. If the user opens New Session from an assignment, it is pre-selected. | Must | A |

### 6.4 Active Session (FR-ACT)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-ACT-01 | Show a countdown (mm:ss) inside a ring that empties as time passes. | Must | A |
| FR-ACT-02 | Detect when the user leaves the app and comes back ([Section 7](#7-focus-tracking--score-rules)); record each as an interruption. | Must | A |
| FR-ACT-03 | Show the live interruption count. | Must | A |
| FR-ACT-04 | Pause/Resume: while paused, the countdown stops and leaving the app is **not** counted. | Must | A |
| FR-ACT-05 | End: the user **holds End for 2 seconds** (filling progress indicator); a normal tap shows "Hold to end". After the hold, the app asks **twice** ("End this session?" then "Are you sure? Your progress so far is saved"). Ending is always allowed and releases any app cover. | Must | A |
| FR-ACT-06 | When the countdown reaches 0, the session completes automatically and opens Summary. | Must | A |
| FR-ACT-07 | If the planned time ends while the user is away, the session ends at the planned end time; time away is counted only up to that moment. | Must | A |
| FR-ACT-08 | Keep the screen on during the session. | Should | A |
| FR-ACT-09 | Save the session's progress **on the device** (`shared_preferences`) at start, on each interruption and on pause, so it can be recovered if the app is killed. Delete the local copy only after the finished session is saved to Supabase. | Should | B |
| FR-ACT-10 | Sessions shorter than 1 minute of active time are not saved (the user is told). | Must | A |
| FR-ACT-11 | Show a notification when the planned time is over and the user is outside the app. | Could | C |
| FR-ACT-12 | Show the **companion** beside the ring in a calm "focused" state. It looks up when the user returns from an interruption. It is silent and never covers the timer. | Must | A |
| FR-ACT-13 | **Planned breaks** from the timer technique are not interruptions. The timer shows "Break: 5:00", then returns to work with a soft sound. | Should | A |
| FR-ACT-14 | Double-tap on the screen pauses or resumes. | Must | A |

### 6.5 Summary (FR-SUM)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-SUM-01 | Show the Focus Score in an animated ring (counts up from 0). | Must | A |
| FR-SUM-02 | Show a message based on the score band ([7.6](#76-score-bands)). | Must | A |
| FR-SUM-03 | Show focus time, interruptions, best streak and time away. | Must | A |
| FR-SUM-04 | Optional note "A note for future you" (max 300 characters). | Should | A |
| FR-SUM-05 | **Done** saves the note and returns to Home. | Must | A |
| FR-SUM-06 | If saving to Supabase fails (no internet), show "Couldn't save. Check your internet." with a **Retry** button. The session is not lost while the screen is open. | Must | A |
| FR-SUM-07 | **Score explanation:** tapping the score shows each component and every point gained or lost in plain words ([7.5](#75-focus-score-formula)). | Must | A |
| FR-SUM-08 | The **companion reacts** to the result (celebrating, proud, encouraging, comforting) with one speech-bubble line. | Must | A |
| FR-SUM-09 | Show the updated **daily streak**, and (Tier B) the screen-time minutes earned. | Must | A |
| FR-SUM-10 | If the session was linked to an assignment, show progress ("40 of 90 planned minutes done") and offer **Mark as done** if the estimate is reached. | Must | A |

### 6.6 History (FR-HIST)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-HIST-01 | List all sessions, newest first, grouped by day. Each row: subject, start time, length, score with color. | Must | A |
| FR-HIST-02 | Filter by subject. | Should | A |
| FR-HIST-03 | Tap a row to open Session Detail: all numbers, the list of interruptions with their reasons, and the note. | Must | A |
| FR-HIST-04 | Swipe left to delete, with an **Undo** snackbar for 4 seconds. | Must | A |
| FR-HIST-05 | Swipe right to edit the note. | Should | A |
| FR-HIST-06 | Show a friendly empty state when there is no data. | Must | A |

### 6.7 Stats (FR-STAT)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-STAT-01 | Week view: bar chart of average Focus Score per day; today highlighted. | Must | A |
| FR-STAT-02 | Month view: average score per week, or per day. | Should | A |
| FR-STAT-03 | Cards: total focus time, best streak, change vs previous period. | Must | A |
| FR-STAT-04 | Consistency: dots for the last 7 days ("5 of 7 days"). | Should | A |
| FR-STAT-05 | Swipe left/right on the chart to move to the previous/next week or month. | Should | A |
| FR-STAT-06 | Tap a bar to see that day's exact average and session count. | Should | A |

### 6.8 Insights (FR-INS)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-INS-01 | Until the user has 5 completed sessions, show "Complete N more sessions to unlock insights" with a progress bar. | Must | A |
| FR-INS-02 | Show at least best time of day, focus drop-off point and best subject. | Must | A |
| FR-INS-03 | Also show the other rules in [Section 8](#8-insights-rules) when their minimum data exists (12 rules in total). | Should | A |
| FR-INS-04 | Each insight card shows a title, the finding and one line of advice. | Must | A |
| FR-INS-05 | Insights are recalculated each time the screen opens. | Must | A |

### 6.9 Profile, Settings & Subjects (FR-SET)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-SET-01 | Show name and email; let the user edit their name (Supabase `updateUser`). | Should | A |
| FR-SET-02 | Set default session length and default timer technique. | Should | A |
| FR-SET-03 | Switch between dark and light theme; remember the choice. | Should | B |
| FR-SET-04 | Manage subjects: add, rename, delete (ask first if sessions use it), drag to reorder. *(built)* | Should | A |
| FR-SET-05 | "Delete all my data" with a confirmation dialog where the user types DELETE. | Should | A |
| FR-SET-06 | Log out. *(built)* | Must | A |
| FR-SET-07 | Change the companion character and its name. | Must | A |
| FR-SET-08 | Choose the default **strictness** (Gentle / Firm / Strict). | Must | A |
| FR-SET-09 | **Privacy screen:** what is stored (sessions, interruptions, assignments, proof photos, app names), that it is in the user's own Supabase account protected by Row Level Security, that the project team can see data in the Supabase dashboard, and how to delete everything. | Must | A |

### 6.10 App Usage Tracking (FR-USAGE) — Android only

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-USAGE-01 | Explain why the permission is useful, then open Android's **Usage Access** settings so the user can allow it. | Could | B |
| FR-USAGE-02 | If allowed, record the main app used during each interruption (its name). | Could | B |
| FR-USAGE-03 | If not allowed, on web or iOS, everything else still works; the "top distracting app" insight is hidden. | Could | B |

### 6.11 Cloud Data & Sync (FR-SYNC)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-SYNC-01 | Save subjects, sessions, interruptions, assignments and settings in Supabase, tagged with the logged-in user's id, so logging in on another device shows the same data. | Must | A |
| FR-SYNC-02 | The app needs internet to load and save data. Without internet, screens show a friendly "No internet" message with **Retry** instead of crashing. A running session keeps working offline. | Must | A |
| FR-SYNC-03 | A user can only read and write their own rows (Row Level Security, [14.4](#144-row-level-security-rls)). | Must | A |

### 6.12 "Why did you leave?" (FR-WHY)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-WHY-01 | When the user returns from a counted interruption, show a bottom sheet with one-tap reasons: **Needed it · Notification · Bored · Quick break · Someone interrupted · Other**. It is dismissible and never pauses the timer. | Must | A |
| FR-WHY-02 | The sheet shows what was detected: "Away 3 min" (and, with Usage Access, "Instagram · 3 min"). | Must | A |
| FR-WHY-03 | **Needed it** removes the interruption from the score (within the cap in [7.4](#74-reasons-and-fairness)) and offers "Always allow this app?" (Tier B, with app names). | Must | A |
| FR-WHY-04 | Unanswered prompts can be answered later from Session Detail. | Should | A |
| FR-WHY-05 | If ignored 5 times in a row, the sheet shrinks to a small chip. It can be turned off in Settings. | Could | C |

### 6.13 Assignments (FR-ASG)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-ASG-01 | Add an assignment with a **title**, optional subject, **deadline** (date and time) and **estimated time** (minutes). | Must | A |
| FR-ASG-02 | List assignments: unfinished first, sorted by deadline, each with "due in 4 h" / "overdue by 1 day"; finished ones below. | Must | A |
| FR-ASG-03 | Edit and delete an assignment (delete asks first). | Must | A |
| FR-ASG-04 | Show progress: focused minutes in linked sessions compared with the estimate. | Must | A |
| FR-ASG-05 | **Mark as done.** In Gentle mode no proof is needed. In Firm and Strict mode a **proof photo** is required (FR-ASG-06). | Must | A |
| FR-ASG-06 | **Proof of completion:** the user takes a photo of the finished work with the **camera inside the app** (not from the gallery), sees a preview and confirms it shows their work. The photo is stored privately in Supabase Storage. The app does not verify its content (see [9.9](#99-proof-of-completion)). | Should | B |
| FR-ASG-07 | Marking an assignment done cancels its alarms, releases its cover, and triggers the companion's celebration. | Must | A |
| FR-ASG-08 | Each assignment may override the default strictness. | Should | B |

### 6.14 Alarms (FR-ALM)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-ALM-01 | For an unfinished assignment, schedule a **start-by alarm** at `deadline − 1.5 × estimate` and then **more frequent alarms** as the deadline approaches ([9.3](#93-smart-alarms)). | Should | B |
| FR-ALM-02 | Alarms are cancelled when the assignment is marked done or deleted, and rescheduled when its deadline or estimate changes. | Should | B |
| FR-ALM-03 | A **general daily alarm** ("Study time") the user can set once, with an on/off switch. | Should | B |
| FR-ALM-04 | **Custom alarms:** the user can add their own alarms (time, label, repeat days). | Should | B |
| FR-ALM-05 | Ask for the notification and exact-alarm permissions with a short explanation before the first alarm. | Must (if alarms) | B |
| FR-ALM-06 | Alarms work when the app is closed and after a phone restart. | Should | B |

### 6.15 Guardian: Blocking, Strictness & Screen Time (FR-GRD)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-GRD-01 | The user chooses a **strictness**: Gentle, Firm or Strict (default Gentle). Nothing is ever blocked in Gentle mode. | Must | A (setting) / B (effect) |
| FR-GRD-02 | The user picks the **blocked apps** from the installed apps. A default list (Instagram, YouTube, TikTok, Facebook, Snapchat, X, Reddit, Netflix) is pre-selected for the ones that are installed and the user can change it. | Must | B |
| FR-GRD-03 | The user can mark any app as **Distraction** or **Allowed** (for the score). Unknown apps are asked about once, in the Summary. | Must | A (rule) / B (names) |
| FR-GRD-04 | While an assignment is unfinished, opening a blocked app shows the **cover** ([9.5](#95-the-cover)): the companion and "Your {assignment} is due in {time}. Finish it first, then come back." with **Start a focus session**, a **5-minute pass** and an **emergency exit**. | Should | B |
| FR-GRD-05 | Strictness grows as the deadline nears ([9.2](#92-strictness-timeline)). | Should | B |
| FR-GRD-06 | **5-minute pass:** a short break that uncovers blocked apps for 5 minutes; limited per day (default 3, adjustable). | Should | B |
| FR-GRD-07 | **Emergency exit:** a button that releases the cover after a **10-second wait**; limited per day (default 2). It always works. | Must (if blocking) | B |
| FR-GRD-08 | **Earned screen time:** every completed focus minute earns screen time (default 1 minute per 5 focused minutes). While there is earned time, blocked apps open normally and the balance counts down. Capped per day (default 30 minutes). | Should | B |
| FR-GRD-09 | Ending the running focus session always releases the cover. | Must | A |
| FR-GRD-10 | **Strict, final hours:** in the last 4 hours, blocked apps stay covered until one focus session linked to that assignment is completed (at least 15 minutes, or 25% of the estimate if that is less). The emergency exit still works. | Could | C |
| FR-GRD-11 | A foreground service keeps the guard running only while the Guardian is needed (an unfinished assignment with Firm/Strict, or a running session), with a visible notification. | Must (if blocking) | B |

### 6.16 Companion (FR-CMP)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-CMP-01 | On first launch the user **picks one of 3 characters** and **names it**. The choice and name can be changed in Settings. | Must | A |
| FR-CMP-02 | The companion has the same set of **states** for every character ([10.3](#103-states-art-list)). | Must | A |
| FR-CMP-03 | The companion's **mood** follows the nearest unfinished assignment and the user's day ([10.4](#104-moods)). | Must | A |
| FR-CMP-04 | The companion "talks" with a **speech bubble** and a small bobbing animation. | Must | A |
| FR-CMP-05 | The companion **grows** through 4 stages from total focused hours ([10.5](#105-growth)). Growth never goes backwards. | Should | A |
| FR-CMP-06 | The companion appears on Home, beside the timer, on Summary, on the cover and in Choose Your Companion. | Must | A |
| FR-CMP-07 | The companion never shames, scolds, suffers or gets hurt ([10.6](#106-rules)). | Must | A |

### 6.17 Streak & Leaderboard (FR-STK / FR-LDR)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-STK-01 | A day counts for the **daily streak** if the user completed at least 10 focused minutes that day (local time). | Must | A |
| FR-STK-02 | Show the current and best streak on Home and Stats. | Must | A |
| FR-STK-03 | A missed day resets the current streak to 0 with a kind message; the best streak is kept. | Must | A |
| FR-STK-04 | A streak freeze or repair. | Could | C |
| FR-LDR-01 | **Leaderboard:** an opt-in board of daily and weekly focused minutes, showing display names only. | Could | C |
| FR-LDR-02 | Anyone can hide themselves from the leaderboard at any time. | Must (if built) | C |

### 6.18 Devices & Web (FR-DEV)

| ID | Requirement | Priority | Tier |
| --- | --- | --- | --- |
| FR-DEV-01 | The app runs in Chrome with the same account and data. Android-only features are hidden on the web. | Must | A |
| FR-DEV-02 | On the web, leaving the tab or window counts as an interruption using the same rules as on the phone (grace period 5 seconds). | Should | A |
| FR-DEV-03 | **Shared sessions:** a session started on one device is visible on the user's other devices ("Session running on Chrome · 18:42 left"), and pausing or ending it updates all of them within about 3 seconds. | Should | B |
| FR-DEV-04 | While a shared session runs on the web, the phone's Guardian treats it as an active focus session (blocked apps are covered). It ends when the session ends. | Should | B |
| FR-DEV-05 | Each interruption records which device it happened on (`phone` or `web`). | Should | B |

---

## 7. Focus Tracking & Score Rules

### 7.1 How we detect leaving the app

Flutter tells the app when it moves to the background and back, using `AppLifecycleListener` (or `WidgetsBindingObserver`). On the web the same events fire when the tab is hidden or the window loses focus.

- **Left the app:** state becomes `hidden` / `paused` → save `leftAt = DateTime.now()`.
- **Came back:** state becomes `resumed` → save `returnedAt = DateTime.now()`.
- **Interruption** = one leave + return pair, **only if** the user was gone for the **grace period or longer**: **3 seconds on the phone, 5 seconds on the web** (a quick alt-tab on a computer is normal).
- `inactive` alone (for example pulling down the notification shade) is **not** an interruption.
- While the session is **paused by the user** or in a **planned break**, leaving the app is not counted.

**Important:** all times come from real timestamps (`DateTime.now()`), never from counting timer ticks. A `Timer.periodic` of 1 second only *redraws* the countdown, so the timer is right even if the app was in the background.

### 7.2 Which app was it (Android, Tier B)

With **Usage Access** allowed, the foreground app during an interruption is recorded (its label). It is stored with the interruption and shown in the Why sheet, Session Detail and the "top distracting app" insight. Without it, everything still works with "Away 3 min".

### 7.3 Measurements

| Symbol | Name | Meaning |
| --- | --- | --- |
| P | Planned time | Length the user chose (seconds) |
| T | Session time | Start to end, **minus** time paused and planned breaks |
| D | Distraction time | Total time away across all **counted** interruptions |
| N | Interruptions | Number of counted interruptions |
| F\_t | Focused time | T − D |
| L | Longest streak | Longest stretch with no counted interruption |

### 7.4 Reasons and fairness

| Reason tag | Effect on the score |
| --- | --- |
| **Needed it** | The interruption is **not counted** (removed from D and N), **up to a cap of 25% of T** per session. Beyond the cap it counts normally and the explanation says so kindly. |
| **Notification, Bored, Other, no answer** | Counts normally |
| **Quick break** | Counts, but if it lasted 2 minutes or less and happened at least 20 minutes into the session, its penalty point is halved |
| **Someone interrupted** | Counts for D, but gives **no penalty point** (not the user's fault) |

An app the user marked **Allowed** never creates a counted interruption. An app the user marked **Distraction** always counts. For other apps, the interruption counts normally. Planned breaks and paused time never count.

### 7.5 Focus Score formula

The formula and weights are **unchanged from v1.2**. Only the inputs D, N and L now come from *counted* interruptions.

```
focusRatio   = (T − D) / T            // how much of the session you were actually here
streakRatio  = L / T                  // how long your best unbroken stretch was
completion   = min(T / P, 1)          // did you finish the planned time?
penalty      = min(N × 3, 30)         // each interruption costs 3 points, max 30

raw   = 60 × focusRatio + 25 × streakRatio + 15 × completion − penalty
score = clamp(round(raw), 0, 100)
```

This formula lives in **one pure Dart class** (`FocusScoreCalculator`, built) with unit tests.

**Worked examples** (the second one is the original Session 2)

```
Session 1 (P = T = 45 min, D = 3, N = 1, L = 30)       Session 2 (P = T = 45 min, D = 8, N = 8, L = 9)
60 × (42/45) = 56.0                                    60 × (37/45) = 49.3
25 × (30/45) = 16.7                                    25 × (9/45)  =  5.0
15 × 1       = 15.0                                    15 × 1       = 15.0
penalty      = −3                                      penalty      = −24
raw = 84.7  →  score = 85                              raw = 45.3  →  score = 45
```

**Score explanation** (FR-SUM-07) shows these same numbers in words:

```
Your score: 74  (Good)
  +52  You were with it for 52 of 60 minutes
  +13  Your longest stretch was 31 minutes
  +15  You finished the full session
  − 6  2 interruptions
  Not counted: 3 min in the dictionary (you said you needed it)
  Tip: your first interruption came at 22 min. Try a 20-minute session with a short break.
```

### 7.6 Score bands

| Score | Label | Color | Summary message |
| --- | --- | --- | --- |
| 80–100 | Great | Mint | "Great focus, {name}." |
| 60–79 | Good | Light blue | "Good session, {name}." |
| 40–59 | Fair | Amber | "Some distractions crept in." |
| 0–39 | Tough | Coral | "Tough one. Showing up still counts. Try a shorter session next time." |

---

## 8. Insights Rules

All insights use the user's **completed sessions** only. Each rule needs a minimum amount of data before it appears. They live in **one pure Dart class** (`InsightsEngine`, IN-01 to IN-03 built) that takes a list of sessions and returns `Insight` objects, so it can be unit-tested without the UI.

| ID | Insight | Rule | Min. data | Example output | Tier | Status |
| --- | --- | --- | --- | --- | --- | --- |
| IN-01 | Best time of day | Group sessions by start time into 2-hour slots. Highest average score. | 5 sessions, slot has ≥ 2 | "You focus best 9–11 AM. Plan hard topics then." | A | ✅ |
| IN-02 | Focus drop-off | Median minute of the **first** interruption. | 5 sessions with ≥ 1 interruption | "Your focus usually breaks around 40 min. Try 35-minute sessions with a short break." | A | ✅ |
| IN-03 | Best subject | Subject with the highest average score. | Subject has ≥ 2 sessions | "You focus best on Database Systems." | A | ✅ |
| IN-04 | Hardest subject | Subject with the lowest average score. | Subject has ≥ 2 sessions | "DSA sessions score lowest. Start them when you're fresh." | A | ⬜ |
| IN-05 | Best weekday | Weekday with the highest average score. | 7 sessions over ≥ 3 weekdays | "Tuesdays are your strongest days." | A | ⬜ |
| IN-06 | Ideal length | Compare sessions ≤ 30, 31–50, > 50 min. | ≥ 2 in two groups | "Your 25-min sessions score 15 points higher than 60-min ones." | A | ⬜ |
| IN-07 | Top distracting app | App name with the most total time across interruptions. | Usage Access on, ≥ 3 interruptions with app names | "Instagram took 42 min of your focus this week." | B | ⬜ |
| IN-08 | Trend | This week's average vs last week's. | Sessions in both weeks | "Your focus is up 8% from last week." | A | ⬜ |
| IN-09 | Why you leave | Share of each reason tag. | ≥ 10 tagged interruptions | "60% of your breaks are boredom, mostly after 25 minutes." | A | ⬜ |
| IN-10 | Consistency | Days with a session in the last 30. | 14 days of use | "You studied 18 of the last 30 days. That's real consistency." | A | ⬜ |
| IN-11 | On-time rate | Share of finished assignments completed before their deadline. | ≥ 3 finished assignments | "You finished 4 of 5 assignments on time." | A | ⬜ |
| IN-12 | Where you drift | Compare interruptions per hour on phone vs web. | ≥ 3 sessions per device | "You drift more on your phone than on your laptop." | B | ⬜ |

---

## 9. The Deadline Guardian

The Guardian connects **assignments** to **focus**: it knows what is due, helps the student start, and, only if the student chose it, makes distraction harder. The pure logic lives in one tested Dart class (`GuardianPolicy`); the phone-specific parts (alarms, cover, app detection) are thin layers on top.

### 9.1 How it fits together

```
 Assignments (title, deadline, estimate, done?)
        │
        ▼
 GuardianPolicy (pure Dart, unit-tested)
   ├─ startBy(assignment)            → when you need to begin
   ├─ alarmTimes(assignment, now)    → when alarms ring
   ├─ level(assignment, strictness, now) → none / reminder / interrupt / lock
   ├─ mood(assignment, focusedMin, now)  → happy / worried / panicking
   └─ earnedMinutes / canTakePass    → screen-time wallet and pass limits
        │
        ├──► Alarms (notifications)          Tier B
        ├──► Companion mood on Home/Session  Tier A
        └──► Cover over blocked apps (Android) Tier B
```

### 9.2 Strictness timeline

The user picks **Gentle**, **Firm** or **Strict** (globally in Settings, optionally per assignment). The level of action for an unfinished assignment depends on how much time is left:

| Time left | Gentle | Firm | Strict |
| --- | --- | --- | --- |
| More than 24 h | Friendly reminders | Friendly reminders | Friendly reminders |
| Last 24 h | Friendly reminders | **Interrupt:** opening a blocked app shows the cover (pass, start session or emergency exit) | **Interrupt** (same as Firm) |
| Last 4 h | Friendly reminders | Interrupt | **Lock:** blocked apps stay covered until a focus session is completed (Tier C). Emergency exit always works |

"Friendly reminders" means the alarms and the companion's mood. **Gentle never covers anything.** Ending a session and the emergency exit always work, because the app can never truly force anyone off their phone.

### 9.3 Smart alarms

For each unfinished assignment (Tier B):

- `startBy = deadline − 1.5 × estimate`. The **first alarm** rings at `startBy` ("Time to start: {title}").
- Then alarms get **more frequent**: with `W = deadline − startBy`, alarms ring when the time left equals `W/2`, `W/4`, `W/8` and **15 minutes before the deadline**. Alarms already in the past are skipped.
- If the assignment is marked done, edited or deleted, all its alarms are cancelled and rescheduled.
- A **general daily alarm** and **custom alarms** are separate and never depend on assignments.
- Implementation: scheduled local notifications with exact timing. On Android the user grants the notification and exact-alarm permissions first.

### 9.4 Timer techniques

A technique sets the work length and the planned breaks. Planned breaks are never interruptions.

| Technique | Work | Break | Long break |
| --- | --- | --- | --- |
| **Pomodoro** | 25 min | 5 min | 15 min after 4 rounds |
| **52 / 17** | 52 min | 17 min | none |
| **90 / 20** | 90 min | 20 min | none |
| **Custom** | user's choice (5–180) | user's choice (0–60) | none |
| **No breaks** | the full length | none | none |

These are separate from the Guardian's **5-minute pass**, which uncovers blocked apps for a while.

### 9.5 The cover

On Android, with **Usage Access** and **Display over other apps** allowed, a small foreground service checks which app is in front. If it is a blocked app, strictness says "interrupt", and an assignment is unfinished, the **cover** appears over it:

> **{Companion name}** (in its current mood): "Your **Database report** is due in **4 hours**. Finish it first, then come back."
> **[Start a focus session]  [5-minute pass (2 left today)]  [Emergency exit]**

- **Start a focus session** opens FlowState on New Session with the assignment pre-selected.
- **5-minute pass** uncovers blocked apps for 5 minutes (default 3 per day).
- **Emergency exit** waits 10 seconds (visible countdown), then uncovers blocked apps (default 2 per day).
- The cover is a window drawn over other apps, not a lock: the user can still switch away, and ending the session always releases it.

### 9.6 Earned screen time

Each completed focus minute earns screen time: **1 minute of blocked-app time per 5 focused minutes**, capped at **30 minutes per day** (both adjustable in Settings). While the balance is above 0, blocked apps open without the cover and the balance counts down while a blocked app is in front. The balance is saved per day in Supabase (`screen_time`).

### 9.7 Moods follow the deadline

The companion's mood for the nearest unfinished assignment is computed in `GuardianPolicy.mood`:

```
remaining = deadline − now
need      = max(estimate − focusedMinutesOnThisAssignment, 0)

need == 0 or assignment done      → happy (celebrating once, when it was just finished)
remaining ≥ 2 × need              → happy        ("on track")
need ≤ remaining < 2 × need       → worried      ("falling behind")
remaining < need  (or overdue)    → panicking
```

With no unfinished assignment, the mood comes from the day: focused today → happy, not yet → waiting.

### 9.8 Ending a session and the emergency exit

The user decides, not the app:

- **Ending a focus session** is always possible: hold End for 2 seconds, then confirm twice. The second dialog warns once that the session ends and blocked apps stay available. Accidental taps never end it.
- **Emergency exit** (on the cover) is for "I really need my phone now": 10-second wait, 2 per day by default.

### 9.9 Proof of completion

To mark an assignment done in Firm or Strict mode, the user takes a **photo of the finished work** with the in-app camera. The photo is stored privately in Supabase Storage (`proofs/{user_id}/{assignment_id}.jpg`), shown on the assignment, and the user confirms it shows the work.

**What this is and is not:** it is a speed bump that stops a one-tap "done". The app does **not** check that the photo matches the assignment (for example an English page for an Urdu assignment). An AI check of the photo against the title is on the roadmap (Tier C). We say this plainly in the presentation.

### 9.10 Android limits we must be honest about

| Limit | What it means |
| --- | --- |
| Android only | iOS has no equivalent, so the cover is Android-only |
| Permissions | The user must allow Usage Access and Display over other apps; both are explained before asking |
| A cover, not a lock | The user can uninstall FlowState, force-stop it or use safe mode |
| Battery savers | Some phone brands kill background services, so the cover may stop. We tell the user to exclude FlowState from battery optimisation |
| Detection delay | The foreground app is checked about once a second, so the cover may appear a moment late |
| Play Store | We do not use the Accessibility API; we install an APK for the course. Play Store release would need a policy review |

---

## 10. The Companion (Mascot)

### 10.1 Concept

The companion is a **pixel-art character the user picks and names**. It is the face of the Guardian: it feels the deadline (happy, worried, panicking), celebrates finished work and sits quietly beside the timer. It is **not** a cow and not a single mascot: the user chooses one of **3 characters** (different animals or pixel characters, drawn by Zoha), each with the **same states**.

### 10.2 Choosing and naming

- On first launch, **Choose Your Companion** shows the 3 characters; the user taps one and types a name (1 to 20 characters).
- The choice and name are saved in `profiles` and can be changed in Settings (S13).
- Everywhere the app says "your companion", it uses the user's name for it.

### 10.3 States (art list)

Every character is drawn with the **same list of states**, so the app can switch between them in code. Each state has **2 frames** (a simple loop) minimum.

| State key | When it is shown |
| --- | --- |
| `idle` | Home, nothing special |
| `focused` | Beside the timer during a session |
| `lookup` | The user returned from an interruption |
| `happy` | On track; good result |
| `worried` | Falling behind a deadline |
| `panicking` | Deadline very close or overdue |
| `celebrating` | Assignment done, great session, streak milestone |
| `sleeping` | Late at night, or the user has been away |
| `talking` | Shown with a speech bubble (mouth open) |

Art spec for the files: PNG with a transparent background, **32 × 32 pixels per frame**, shown scaled by whole numbers (×4, ×6) without smoothing. Files: `assets/companions/{character}/{state}_{frame}.png` (for example `assets/companions/fox/happy_1.png`). Until the art exists, a plain placeholder shape per state lets everyone keep working.

### 10.4 Moods

Moods map to states: on track → `happy`; falling behind → `worried`; deadline close or overdue → `panicking`; finished → `celebrating`; session running → `focused`. The logic is `GuardianPolicy.mood` ([9.7](#97-moods-follow-the-deadline)). The companion **talks** with a speech bubble and a small up-and-down bob:

| Moment | Example line |
| --- | --- |
| Greeting | "Good morning, {name}. Ready for a short one?" |
| On track | "You're on track. Keep going." |
| Falling behind | "Your report is due in 6 hours. Want to start now?" |
| Panicking | "Only 2 hours left! One focus session can still save this." |
| Back after an interruption | "Welcome back." |
| Great session | "That was a deep one. {L} minutes without a break." |
| Tough session | "Tough one. Showing up still counts." |
| Assignment done | "You did it! Time to unwind." |

### 10.5 Growth

The companion grows through 4 stages from the user's **total focused hours** (computed in Dart from sessions; nothing extra is stored): **Baby** (0 h), **Young** (2 h), **Grown** (10 h), **Legend** (30 h). Growth never goes backwards. If there is not time to draw four stages, growth is shown with a small badge or size change instead.

### 10.6 Rules

1. The companion is **never sad, hurt, sick, dying or ashamed**. It may worry or panic about a deadline; it never blames the user.
2. It never compares the user with other people.
3. During a session it is silent and still, except the welcome-back line.
4. Caring for it takes no daily effort (no feeding or chores).

---

## 11. Streaks & Leaderboard

### 11.1 Daily streak (Tier A)

A day counts if the user has at least **10 focused minutes** in completed sessions that day (device local time). The streak is the number of consecutive counting days up to today (today does not break it until the day ends). It is computed in one pure Dart class (`StreakCalculator`) from the session list, so it needs no extra table and is easy to test. Home and Stats show the current and best streak.

### 11.2 Leaderboard (Tier C, last)

An opt-in board showing display names and focused minutes for **today** and **this week**, from a view in Supabase that exposes only opted-in users. Anyone can hide themselves. No other social features are planned.

---

## 12. Devices & the Web App

### 12.1 Levels

| Level | What it does | Tier |
| --- | --- | --- |
| **1. Same account everywhere** | Log in on the phone and in Chrome and see the same data | A |
| **2. Tab-focus detection on the web** | Leaving the tab or window during a web session counts as an interruption (5-second grace) using the same `FocusTracker` | A |
| **3. Shared session** | A session started on one device appears on the other; pause and end sync within about 3 seconds | B |
| **4. Phone guard from the web** | While a web session runs, the phone's cover treats it as an active focus session | B |
| **5. Laptop app tracking** (which tab or app) | Needs a browser extension or desktop app | C |

### 12.2 How shared sessions work

A session belongs to the **user**, not to a device.

1. The device that starts the session writes one row to `live_sessions` (status `running`, subject, planned seconds, start time).
2. Every other logged-in device of the user listens to that table with Supabase Realtime (`.stream()`), shows "Session running on {device}" and follows pause, resume and end.
3. Each device saves its own interruptions with its `device` value. When the session ends, the host saves the session as usual.
4. If the phone app is closed, it does not see the change until it is opened (push notifications to wake it are Tier C).

### 12.3 What the web cannot do

A browser cannot see other apps or tabs, so the web version records *that* the user left, not *where* they went. Alarms, the cover and app usage are Android-only and hidden on the web.

---

## 13. Gestures

| ID | Gesture | Where | Action | Flutter widget | Priority | Tier |
| --- | --- | --- | --- | --- | --- | --- |
| GS-01 | Swipe left | History row | Delete with Undo | `Dismissible` | Must | A |
| GS-02 | Hold 2 s, then confirm twice | Active Session → End | End session | `GestureDetector` + `AnimationController` | Must | A |
| GS-03 | Double-tap | Active Session | Pause / resume | `GestureDetector` (`onDoubleTap`) | Must | A |
| GS-04 | Swipe right | History row | Edit note | `Dismissible` (`confirmDismiss`) | Should | A |
| GS-05 | Drag to reorder | Manage Subjects | Change subject order | `ReorderableListView` | Should | A (built) |
| GS-06 | Horizontal swipe | Stats chart | Previous / next week or month | `PageView` or drag | Should | A |
| GS-07 | Tap bar | Stats chart | Show that day's details | `fl_chart` touch callback | Should | A |
| GS-08 | Pull down | History | Refresh list | `RefreshIndicator` | Should | A |
| GS-09 | Swipe up | Home | Quick-start last subject & length | `onVerticalDragEnd` | Could | C |
| GS-10 | Pinch | Stats chart | Zoom between week and month | `onScaleUpdate` | Could | C |
| GS-11 | Tap companion | Home | Companion says something | `GestureDetector` | Could | B |

Every gesture also has a visible alternative.

---

## 14. Data & Database Design (Supabase)

### 14.1 Storage choice

| Data | Where | Package |
| --- | --- | --- |
| Accounts (login) | **Supabase Auth** (email + password) | `supabase_flutter` |
| Subjects, sessions, interruptions, assignments, settings, screen-time balance | **Supabase PostgreSQL** | `supabase_flutter` |
| Proof photos | **Supabase Storage** (private bucket `proofs`) | `supabase_flutter` |
| Shared sessions between devices | `live_sessions` table + **Realtime** | `supabase_flutter` |
| Small local settings and the **unfinished session** | Key-value storage on the device | `shared_preferences` |

Every row has a `user_id` (the Supabase user id). Row Level Security lets a user see and change only their own rows, on any device.

### 14.2 Tables

**Already in v1.2 (`flow_state/supabase/schema.sql`, being created in A2):** `subjects`, `sessions`, `interruptions` (see [14.3](#143-sql)). IDs stay `int` in Dart (`bigint` in Postgres). Times are milliseconds since epoch.

**Added in v2.0:**

| Table | Purpose | Key columns |
| --- | --- | --- |
| `profiles` | One row per user: companion and settings | `user_id` (pk), `display_name`, `companion_character`, `companion_name`, `strictness`, `default_length_min`, `default_technique`, `theme`, `pass_limit`, `exit_limit`, `screen_time_rate`, `screen_time_cap_min`, `leaderboard_opt_in` |
| `assignments` | Deadlines | `id`, `user_id`, `subject_id` (nullable), `title`, `due_at`, `estimate_min`, `status` (`pending`/`done`), `strictness` (nullable override), `done_at`, `proof_path`, `created_at` |
| `app_rules` | The user's own app choices | `id`, `user_id`, `package_name`, `label`, `is_distraction`, `is_blocked` |
| `screen_time` | Earned and used screen time per day | `user_id`, `day` (date), `earned_sec`, `used_sec`, `passes_used`, `exits_used` (primary key `user_id, day`) |
| `live_sessions` | Shared sessions across devices | `id`, `user_id`, `device`, `subject_id`, `planned_seconds`, `started_at`, `status`, `paused_at`, `updated_at` |

**Added columns:** `interruptions.reason` (text), `interruptions.counted` (bool, default true), `interruptions.device` (text, default `'phone'`); `sessions.assignment_id` (nullable), `sessions.technique` (text, default `'custom'`), `sessions.device` (text).

### 14.3 SQL

```sql
-- v1.2 tables: see flow_state/supabase/schema.sql (subjects, sessions, interruptions)

alter table interruptions add column reason  text;
alter table interruptions add column counted boolean not null default true;
alter table interruptions add column device  text    not null default 'phone';

create table profiles (
  user_id              uuid primary key default auth.uid() references auth.users on delete cascade,
  display_name         text,
  companion_character  text,                       -- 'fox', 'cat', ... (keys of the 3 characters)
  companion_name       text,
  strictness           text   not null default 'gentle',   -- gentle | firm | strict
  default_length_min   int    not null default 25,
  default_technique    text   not null default 'pomodoro',
  theme                text   not null default 'dark',
  pass_limit           int    not null default 3,
  exit_limit           int    not null default 2,
  screen_time_rate     int    not null default 5,  -- focused minutes that earn 1 minute
  screen_time_cap_min  int    not null default 30,
  leaderboard_opt_in   boolean not null default false
);

create table assignments (
  id           bigint generated always as identity primary key,
  user_id      uuid   not null default auth.uid() references auth.users on delete cascade,
  subject_id   bigint references subjects(id) on delete set null,
  title        text   not null,
  due_at       bigint not null,
  estimate_min int    not null,
  status       text   not null default 'pending',  -- pending | done
  strictness   text,                                -- null = use the profile's
  done_at      bigint,
  proof_path   text,
  created_at   bigint not null
);
create index assignments_user_due on assignments (user_id, due_at);

alter table sessions add column assignment_id bigint references assignments(id) on delete set null;
alter table sessions add column technique text not null default 'custom';
alter table sessions add column device    text not null default 'phone';

create table app_rules (
  id             bigint generated always as identity primary key,
  user_id        uuid not null default auth.uid() references auth.users on delete cascade,
  package_name   text not null,
  label          text not null,
  is_distraction boolean not null default true,
  is_blocked     boolean not null default false,
  unique (user_id, package_name)
);

create table screen_time (
  user_id     uuid   not null default auth.uid() references auth.users on delete cascade,
  day         date   not null,
  earned_sec  int    not null default 0,
  used_sec    int    not null default 0,
  passes_used int    not null default 0,
  exits_used  int    not null default 0,
  primary key (user_id, day)
);

create table live_sessions (
  id              bigint generated always as identity primary key,
  user_id         uuid   not null default auth.uid() references auth.users on delete cascade,
  device          text   not null,
  subject_id      bigint references subjects(id) on delete set null,
  planned_seconds int    not null,
  started_at      bigint not null,
  status          text   not null default 'running',  -- running | paused | ended
  paused_at       bigint,
  updated_at      bigint not null
);
```

### 14.4 Row Level Security (RLS)

Every table above gets the **same pattern** (as in v1.2). Without it every logged-in user could read everyone's data, and with RLS on but no policy every query returns nothing:

```sql
alter table assignments enable row level security;
create policy "own assignments" on assignments for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
-- repeat for: profiles, app_rules, screen_time, live_sessions
```

**Storage:** the `proofs` bucket is **private**, with a policy that allows a user to read and write only files whose first folder is their own user id. For `live_sessions`, Realtime must be enabled for the table in the Supabase dashboard. The **leaderboard** (Tier C) is a separate view that exposes only opted-in users' display name and focused minutes.

### 14.5 Dart models

Each table has a Dart class with `toMap()` and `fromMap()`: `Subject`, `FocusSession`, `Interruption`, `Insight` (built), and new `Assignment`, `AppRule`, `ScreenTimeDay`, `Profile`, `LiveSession`. IDs stay `int?`. New columns get defaults in `fromMap()` (`map['reason']`, `map['counted'] ?? true`) so old rows never crash.

### 14.6 Internet & data changes

- Supabase has **no offline cache**: every load and save needs internet (FR-SYNC-02). A running session is kept on the device until it is finished.
- Catch errors in providers and show a message with **Retry**. Supabase throws `PostgrestException` for database errors and a `SocketException` / `ClientException` without internet.
- **Adding a column later:** run `alter table … add column …` in the SQL Editor, add it to `schema.sql`, and give it a default in `fromMap()`.

---

## 15. Non-Functional Requirements

| ID | Category | Requirement |
| --- | --- | --- |
| NFR-01 | Performance | App opens to Home in under 3 seconds on a mid-range phone. |
| NFR-02 | Performance | Screens scroll smoothly (60 fps) with 500+ sessions in History (`ListView.builder`). Companion animation must not drop frames. |
| NFR-03 | Accuracy | Session time and time away are correct to ±1 second, measured from timestamps. |
| NFR-04 | Reliability | No data loss if the app is killed during a session (Tier B, FR-ACT-09). |
| NFR-05 | Reliability | Loading and saving needs internet. With no internet the app never crashes: screens show "No internet" with Retry, a running session keeps going, and an unsaved finished session can be retried. |
| NFR-06 | Battery | No background service except the Guardian's foreground service, which runs only when needed and shows a notification. |
| NFR-07 | Privacy | Data is in the user's own Supabase account under Row Level Security. Only the public (anon/publishable) key is in the app, never the secret key. No ads or analytics. The Privacy screen says this honestly. |
| NFR-08 | Security | Passwords are handled only by Supabase Auth. Proof photos are in a private bucket. |
| NFR-09 | Usability | Tap targets at least 48×48 dp; text readable at system font size 130%. |
| NFR-10 | Usability | Every destructive action (delete, log out, delete all data, end session) asks for confirmation or offers Undo. |
| NFR-11 | Consistency | Colors, fonts and spacing come from one theme file (`core/theme.dart`), not hard-coded in screens. |
| NFR-12 | Code quality | `flutter analyze` shows zero errors and warnings before each merge to `main`. |
| NFR-13 | Portability | The same code runs on Android and web. Android-only features sit behind interfaces with web-safe fallbacks; no mobile-only package in core features. |
| NFR-14 | Kindness | Every user-facing string follows the tone guide ([Appendix B](#appendix-b-tone-of-voice)). |
| NFR-15 | Explainability | Every feature has a one-line "how it works" the team can say in the evaluation ([Section 17](#17-flutter-learning-map--evaluation-notes)). |

---

## 16. Technical Design

### 16.1 Tech stack & packages

| Need | Package | Status |
| --- | --- | --- |
| UI | Flutter + Material 3 | ✅ |
| State management | `provider` (kept: simple, enough for this app) | ✅ |
| Login + cloud database + storage + realtime | `supabase_flutter` | 🔄 replaces Firebase |
| Database tests | `mock_supabase_http_client` (dev) | 🔄 |
| Settings + unfinished session | `shared_preferences` | ⬜ |
| Charts | `fl_chart` | ✅ |
| Keep screen on | `wakelock_plus` | ✅ |
| Dates | `intl` | ✅ |
| Alarms and notifications | `flutter_local_notifications`, `timezone` | ⬜ (Tier B) |
| Proof photo | `image_picker` | ⬜ (Tier B) |
| Permissions | `permission_handler` | ⬜ (Tier B) |
| App usage and cover | plugin first (for example `usage_stats`, `flutter_overlay_window`, an installed-apps plugin); custom Kotlin only if a plugin does not work | ⬜ (Tier B, owner TBD) |
| Sprites | `Image.asset` with `FilterQuality.none` and a small `Timer` or `AnimationController` for frames | ⬜ |

> **Remove:** `firebase_core`, `firebase_auth`, `sqflite`, `path`, `sqflite_common_ffi` (done by Z4 and A2).

### 16.2 Architecture

```
 Screens (UI widgets)
      │  read state / call methods
      ▼
 Providers (ChangeNotifier) ── hold app state, notify UI on change
      │
      ▼
 Services ── pure logic: FocusTracker, FocusScoreCalculator, InsightsEngine,
      │      GuardianPolicy, StreakCalculator, AuthService, AlarmService
      │      (platform pieces behind interfaces: Blocker, UsageReader)
      ▼
 Repositories ── all database code: SessionRepository, SubjectRepository,
      │          AssignmentRepository, ProfileRepository, ...
      ▼
 Supabase (PostgreSQL + Auth + Storage + Realtime) / SharedPreferences
```

Rule: **screens never call Supabase directly.** They go through providers. Only `AuthService` touches `Supabase.instance.client.auth`, and only the repositories touch `.from(...)` and `.storage`. Platform features (cover, usage reader) sit behind small interfaces with a fake for tests and for the web.

### 16.3 Folder structure (additions in bold)

```
lib/
├── main.dart                 # starts Supabase, runs the app
├── app.dart                  # MaterialApp, theme, routes, providers
├── core/                     # theme, constants, formatters, validators, routes, supabase_config
├── models/                   # subject, focus_session, interruption, insight, **assignment, app_rule, profile, live_session**
├── data/                     # session_repository, subject_repository, demo_seeder, **assignment_repository, profile_repository, screen_time_repository**
├── services/                 # auth_service, focus_tracker, focus_score_calculator, insights_engine, week_stats,
│                             #   **guardian_policy, streak_calculator, alarm_service, blocker (interface), usage_reader (interface)**
├── providers/                # auth, session, history, stats, subject, **assignment, companion, settings, guardian**
├── screens/                  # auth, home, session, stats, insights, history, profile, **assignments, companion, guardian**
└── widgets/                  # score_ring, stat_card, **companion_view, speech_bubble, hold_to_confirm_button, insight_card**
assets/companions/{character}/{state}_{frame}.png
supabase/schema.sql
```

### 16.4 Active session state machine (unchanged, built)

```
          Begin Focus
 [idle] ─────────────► [running] ◄──── resume ────┐
                        │   │  ▲                   │
          app hidden ≥ grace│  │ app resumed       │
                        ▼   │  │                   │
                     [away] ┘  │              [paused / break]
                               │                   ▲
                 pause (button/double-tap) ────────┘
                        │
     time is up / hold End + confirm twice
                        ▼
                    [finished] ──► calculate score ──► save ──► Summary
```

---

## 17. Flutter Learning Map & Evaluation Notes

Which concept each part of the app teaches, and **how to explain it** in the evaluation.

| Course topic | Where FlowState uses it | One-line explanation for the evaluation |
| --- | --- | --- |
| Dart basics: classes, null safety | Models (`FocusSession`, `Assignment`) | "Each table is a Dart class with `toMap` and `fromMap`." |
| `async` / `await`, `Future` | Supabase calls, login | "Network calls return Futures; screens show loading and error states." |
| `Stream` | Supabase `onAuthStateChange`, Realtime `live_sessions` | "A stream pushes new values; the app reacts without polling." |
| Collections (`map`, `where`, `fold`) | `InsightsEngine`, `StreakCalculator`, `WeekStats` | "Insights are plain functions over the list of sessions." |
| Stateless vs Stateful widgets | Stat cards vs Active Session | "State that changes lives in a StatefulWidget or a provider." |
| Layout, `ListView.builder` | Every screen, History, Assignments | "Lists build only what is on screen." |
| Navigation, named routes, `pushNamedAndRemoveUntil` | Session flow, logout | "Logout clears the whole stack so Back can't return." |
| Bottom navigation: `NavigationBar` + `IndexedStack` | Main shell | "Each tab keeps its state." |
| Forms and validators | Login, Sign Up, New Session, Add Assignment | "Fields validate before a request is sent." |
| State management: `provider` | Auth, session, history, companion, guardian | "Providers hold state; widgets rebuild when it changes." |
| App lifecycle: `AppLifecycleListener` | Interruption tracking (phone and web) | "Leaving the app fires a lifecycle event; we time it with timestamps." |
| Timers | Countdown refresh | "The timer only redraws; time comes from `DateTime.now()`." |
| Cloud database + SQL + RLS | Supabase tables and policies | "Row Level Security means a user can only read their own rows." |
| Storage | Proof photos | "Files go to a private bucket under the user's folder." |
| Authentication | Supabase Auth, 6-digit code reset | "Passwords never touch our code." |
| Theming | `core/theme.dart`, light and dark | "One theme file; no hard-coded colors." |
| Custom drawing | Score ring and countdown ring (`CustomPainter`) | "We paint the ring ourselves from a progress value." |
| Animation | Score count-up, hold-to-end fill, companion bob and frames | "An `AnimationController` drives the value; the UI follows it." |
| Gestures | See [Section 13](#13-gestures) | "Each gesture has a visible alternative." |
| Charts | Stats (`fl_chart`) | "Bars come from the weekly averages." |
| Dialogs and snackbars | Confirmations, Undo | "Destructive actions can be undone or confirmed." |
| Notifications and permissions | Alarms, Usage Access, overlay | "We ask permission when the feature is first used." |
| Platform features / plugins | Cover, usage reader | "Android-only code sits behind an interface, with a fake for tests and web." |
| Multi-platform builds | Android + web | "The same code runs on both; Android-only parts are hidden on the web." |
| Testing: unit and widget | Score, insights, guardian policy, streaks, auth, subjects | "Pure logic is tested without the UI." |

---

## 18. Team Roles & Work Split

Each member owns one area from database to UI. **Zoha** also owns all companion art and design. The Android native/plugin work (blocker, app usage, alarm permissions) is **TBD** (to be decided by the team). Full task lists, order and dependencies are in [TASK_ORDER.md](TASK_ORDER.md).

| Member | Area | Owns |
| --- | --- | --- |
| **Zoha Sohail** (BSCS25020) | App shell, Auth, Profile, **Companion & design**, **Assignments UI and alarms** | Supabase project and auth, theme, Profile & Settings, mascot art (3 characters), companion widget and provider, choose-your-companion, Assignments screens, proof photo, Guardian settings, smart alarms, PR reviews |
| **Zainab Tariq** (BSCS25086), Group Leader | Focus Session and Guardian logic | Session flow (New / Active / Summary), "Why did you leave?" prompt, timer techniques, `GuardianPolicy`, session-to-assignment link, streak, earned screen time, recovery, tests |
| **Ali Zafar Awan** (BSCS25042) | Data, History, Analytics and Web | Supabase tables and RLS, repositories (including assignments and profile), History, Stats, Insights (12 rules), Session Detail, Home with real data, web build checks, shared sessions, leaderboard |
| **TBD** | Android native / plugin layer | Usage Access detection, the cover, installed-apps list, exact-alarm permission |

**Shared:** everyone writes their own tests, tests on a real Android phone, and helps with the report, slides and rehearsal.

**Git workflow:** one branch per member (`zoha`, `zainab`, `ali`), a pull request to `main`, at least one teammate reviews before merging. See [GIT_GUIDE.md](../GIT_GUIDE.md).

---

## 19. Timeline & Checkpoints

About 11 days, counted from 27 December 2026. Adjust the dates if the start day changes.

| Days | Dates | Phase | Done when |
| --- | --- | --- | --- |
| D1–D2 | 27–28 Dec | **Phase 0: Supabase** (critical) | Supabase project exists; login works with Supabase; tables, RLS and repositories work; `main` builds and tests pass. Art and pure-Dart work start in parallel |
| D3–D7 | 29 Dec – 2 Jan | **Phase 1: Tier A** | Assignments, Why prompt, techniques, companion, streak, Insights, Session Detail, Home, Settings; web build runs |
| D6–D9 | 1–4 Jan | **Phase 2: Tier B** (only by people whose Tier A tasks are done) | Alarms, cover, earned time, proof photo, shared sessions, light theme |
| D9 evening | 4 Jan | **Feature freeze** | No new features; only fixes |
| D10 | 5 Jan | **Test and fix** | Real-phone test day (manual checklist), report and slides ready |
| D11–D12 | 6–7 Jan | **Presentation, evaluation, buffer** | Rehearsal done; Supabase project not paused (open the dashboard the day before) |

**Daily rule:** merge to `main` at least once a day through a reviewed PR; pull `main` before starting work.

---

## 20. Testing Plan

### 20.1 Unit tests (pure Dart, `flutter test`)

| Test | Checks |
| --- | --- |
| `FocusScoreCalculator` ✅ | Both worked examples give 85 and 45; zero interruptions → high score; clamped to 0–100; penalty capped at 30; "Needed it" removes up to 25% of T |
| `FocusTracker` ✅ | 2-second leave ignored; 3-second counted; web grace 5 s; leaving while paused or in a break ignored; away past the end time is cut |
| `InsightsEngine` ✅ | Fewer than 5 sessions → none; correct best slot, median drop-off, best subject; the new rules IN-04 to IN-12 on sample data |
| `GuardianPolicy` | `startBy`, alarm times (and skipping past ones), `level` for each strictness and time-left case, `mood` for each branch of 9.7, earned minutes and daily cap, pass and exit limits |
| `StreakCalculator` | Days with ≥ 10 min count; a gap resets; today not yet counted doesn't break it; best streak kept |
| Repositories 🔄 | Insert, read, update, delete with `mock_supabase_http_client` (cascade, unique names and RLS are checked by hand) |

### 20.2 Widget tests

Login form errors; Begin Focus disabled without a subject; History empty state; Why sheet shows the six reasons and records the choice; hold-to-end asks twice; Choose Your Companion needs a name; Assignments list sorts by deadline; Mark done requires a photo in Firm mode.

### 20.3 Manual test checklist (real Android phone + Chrome)

| # | Steps | Expected |
| --- | --- | --- |
| M1 | Start a 5-min session, stay in the app | Score near 100, 0 interruptions |
| M2 | Open WhatsApp for 20 s, return; repeat twice | 2 interruptions, about 40 s away, Why sheet each time |
| M3 | Leave the app for 2 s and come back | Not counted |
| M4 | Pause, leave 30 s, resume | Not counted |
| M5 | 5-min session, leave for 6 minutes | Session ends at 5:00; Summary on return |
| M6 | Kill the app mid-session, reopen | Home offers Resume / Finish (Tier B) |
| M7 | Swipe a History row left, tap Undo | Row comes back |
| M8 | Tap End quickly; then hold End and confirm twice | "Hold to end" hint; then the session ends only after two confirmations |
| M9 | Airplane mode, finish a session | "Couldn't save" + Retry; saves after internet returns |
| M10 | Log in as another user | No data from the first user |
| M11 | Same account in Chrome | Same sessions, subjects and assignments |
| M12 | Add an assignment due in 3 h with a 2 h estimate | Companion looks worried or panicking per 9.7; card on Home |
| M13 | Pick a Pomodoro session | Planned break appears and does not count |
| M14 | Choose a character and name it, restart the app | Name and character are remembered |
| M15 | Alarms (Tier B): assignment due in 20 min | Alarm rings at the computed times; cancelled when marked done |
| M16 | Cover (Tier B): Firm, assignment due in 5 h, open Instagram | Cover appears; pass and emergency exit work and are limited |
| M17 | Earned time (Tier B): finish a 25-min session, open Instagram | Opens without the cover until the balance runs out |
| M18 | Proof (Tier B): mark done in Firm mode | Camera opens; photo saved; companion celebrates |
| M19 | Shared session (Tier B): start in Chrome | The phone shows "Session running on Chrome"; ending in Chrome ends it on the phone |
| M20 | Streak: sessions on 3 days in a row, skip one | Streak shows 3, then resets after the gap |

---

## 21. Risks & Limitations

| Risk / limitation | Impact | Plan |
| --- | --- | --- |
| **Only about 11 days left** | Unfinished work | Build tiers and a cut order ([Section 4](#4-scope--priorities)); Tier A is never cut; feature freeze on 4 Jan |
| Moving to Supabase late | Login and data code redone while others work | Z4 and A2 first, the same day; keep `AuthService` and repository method names so screens don't change |
| Nobody has used Supabase before | Setup mistakes block everyone | Follow the setup steps in TASK_ORDER; invite teammates to the project |
| RLS forgotten or wrong | Everyone sees everyone's data, or queries return nothing | Run the RLS statements; test with two accounts (M10) |
| Secret (`service_role`) key in the app or Git | Anyone can read and delete all data | Only the public key goes in `supabase_config.dart` |
| Free Supabase plan pauses after about a week of inactivity | App can't log in on demo day | Use the app every few days; the day before, open the dashboard and press **Restore** |
| App cover and alarms are Android-specific and depend on the phone brand | May not work on every phone | Limits listed in [9.10](#910-android-limits-we-must-be-honest-about); test on the demo phone early; this is why they are Tier B |
| Native/plugin work has no owner yet | Tier B stalls | Decide the owner by Day 3; plugins first, custom Kotlin only if needed |
| Proof photo can't be verified | Someone uploads the wrong picture | Described honestly as friction; AI check is roadmap |
| Art takes longer than code | Companion looks unfinished | Placeholder shapes per state; 2 frames per state; fall back to fewer growth stages |
| Locking the screen counts as leaving the app | Honest breaks become interruptions | Keep the screen on; tell users to use Pause for breaks |
| Android kills the app in the background | Session lost | Save progress on the device (FR-ACT-09, Tier B) |
| Merge conflicts in shared files (`app.dart`, `theme.dart`, `routes.dart`) | Lost work | One owner per shared file; small, frequent PRs; pull `main` daily |
| Team learning Flutter at different speeds | Uneven progress | Review each other's PRs; keep features explainable (Section 17) |
| Scope creep | Unfinished Tier A | No Tier B/C task is started by someone with open Tier A tasks |

---

## 22. Decisions

### 22.1 Decided (26 December 2026)

| # | Decision |
| --- | --- |
| D1 | **Backend: Supabase** (Auth, PostgreSQL, Storage, Realtime). Firebase is dropped. |
| D2 | **Extend the current project** (`flow_state/`); no fresh monorepo. Rewrite the repositories; keep the models, score calculator and insights engine. |
| D3 | **Platforms: Android + web.** App blocking is Android-only. No Windows app or extension in this build. |
| D4 | **Strictness is opt-in:** Gentle / Firm / Strict. The user can always end a session (two confirmations) and use the emergency exit (10-second wait). |
| D5 | **Breaks depend on the timer technique** (Pomodoro and others). The Guardian's pass is separate. |
| D6 | **Earned screen time** is capped per day. Default 1 minute per 5 focused minutes, 30 minutes a day. |
| D7 | **Proof of completion** is a photo taken in the app; no automatic verification. |
| D8 | **Blocked apps:** the user picks them, starting from a default list. **Neutral apps:** the user decides whether each is a distraction. |
| D9 | **Alarms:** a general daily alarm, custom alarms, and per-assignment alarms; built-in timer techniques. |
| D10 | **Companion:** 3 selectable characters, named by the user, drawn by Zoha, same state list, speech bubbles + a small bob, moods and growth only. |
| D11 | **"Why did you leave?"** is in. **Daily streak** is in. **12 insights.** Grace period 3 s phone / 5 s web. |
| D12 | **Social:** only a leaderboard, and last. |
| D13 | **Privacy:** summaries sync to the user's own cloud account; a Privacy screen explains it. |
| D14 | **State management:** keep `provider`. |
| D15 | **Course material** is kept and updated (Sections 17–21). |

### 22.2 Still open

| # | Question | Suggestion |
| --- | --- | --- |
| O1 | Who owns the Android native/plugin work (K1–K4)? | Decide by Day 3 (30 Dec) |
| O2 | Push notifications (FCM) to wake the phone when a web session starts? | Not in this build (Tier C); the phone follows shared sessions while the app is open |
| O3 | Names of the 3 characters | Zoha decides with the art |
| O4 | Daily limits for the 5-minute pass and emergency exit | Defaults: 3 passes, 2 exits; adjustable |
| O5 | Whether any of Tier B is promised in the evaluation | Decide at the Day 6 checkpoint, based on progress |

---

## 23. Glossary

| Term | Meaning |
| --- | --- |
| **Session** | One focused study period with a subject, goal and planned length |
| **Interruption** | One time the user left the app for longer than the grace period during a running session |
| **Counted interruption** | An interruption that is not removed by "Needed it" or an Allowed app |
| **Focus Score** | 0–100 number describing session quality ([Section 7](#7-focus-tracking--score-rules)) |
| **Insight** | A personal pattern found across many sessions, with advice |
| **Assignment** | Work with a title, a deadline and a time estimate |
| **Guardian** | The part of FlowState that watches deadlines: alarms, moods, the cover |
| **Companion** | The mascot the user picks and names |
| **Strictness** | Gentle, Firm or Strict: how firmly the Guardian acts |
| **Cover** | The Android overlay shown over a blocked app |
| **Pass / Emergency exit** | A 5-minute uncovering / a 10-second-wait uncovering of blocked apps |
| **Earned screen time** | Minutes of blocked-app use earned by focusing |
| **Timer technique** | Pomodoro, 52/17, 90/20, Custom or No breaks |
| **RLS** | Row Level Security: database rules that limit each user to their own rows |
| **MoSCoW** | Must, Should, Could, Won't |
| **Tier A / B / C** | Build order: must be done / if time / roadmap |

---

## Appendix A: Vision draft and what happened to each idea

| Idea in the v2.0 vision draft | Decision |
| --- | --- |
| Moo, a single cow companion | Replaced by **3 choosable, nameable characters** (Tier A) |
| Moo language and haptics, diary, Meadow, needs and feeding, breeds, mini-games | **Dropped** (moods and growth only) |
| Daily streak | **Kept** (Tier A); hay bales, repair → Tier C |
| "Why did you leave?" prompt, allowed apps, score explanation | **Kept** (Tier A) |
| Android app tracking and nudges (Kotlin) | **Kept** as the Android layer (Tier B, owner TBD, plugin-first) |
| Deep Mode, auto Do Not Disturb, overlay nudges | Folded into the **Guardian cover and strictness** |
| Windows Rust agent, browser extension | **Roadmap**; the web app covers shared sessions and tab-focus detection |
| Cross-device sessions | **Kept** at levels 1–4 (Tier A/B) |
| Supabase, offline-first | Supabase **kept**; offline-first **dropped** (internet needed, running session safe) |
| The Herd: friends, streaks, playdates, leagues, duels, barns | **Dropped**; only a **leaderboard** (Tier C) |
| Insights 20 rules, experiments, AI coach | **12 rules**; experiments and AI coach on the roadmap |
| Planning: goals, exam countdown, scheduler, calendar | **Replaced by Assignments and alarms** |
| Rituals, bad-day mode, letters, gratitude jar, Wrapped | **Roadmap** |
| Widgets, Quick Settings tile, Wear OS | **Roadmap** |
| Light theme | Tier B |
| Privacy centre | A short **Privacy screen** (Tier A) |
| Success metrics, positioning, personas | Not needed for the course; the one persona is kept |

## Appendix B: Tone of voice

Short sentences, second person, plain words. Honest, then hopeful: every hard truth comes with one doable next step.

| Do | Don't |
| --- | --- |
| "Tough one. Showing up still counts." | "You failed to focus." |
| "Welcome back." | "You got distracted again!" |
| "Your report is due in 6 hours. Want to start now?" | "You're going to fail this!" |
| "Only 2 hours left! One focus session can still save this." | "You wasted your time." |
| "You might focus better in the morning." | "You are bad at evening studying." |

The companion may sound worried or panicked about a deadline, but it never blames, mocks or scolds.

## Appendix C: Roadmap (after the course)

Strict final-hours lock, leaderboard, browser extension and Windows app for laptop tracking, push notifications to wake the phone, AI check of proof photos, Forest-style growth visuals, medals and awards, streak freeze, light/dark seasonal themes, widgets, friend features, exam countdown and calendar sync, experiments, the AI coach.
