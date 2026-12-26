# FlowState

> **FlowState measures how you *actually* focused, and a mascot you choose and name makes sure your assignments get finished on time.**

FlowState is a Flutter app for students, for **Android** and the **web**. It is our Mobile Application Development project (BSCS Semester III, ITU, Group 12).

**Status:** in development. The table under [Project status](#project-status) shows what works today and what is still planned.

## Why FlowState?

You can sit for a 2-hour "study session" and truly focus for 40 minutes, while your deadlines keep getting closer. Existing apps only solve part of this:

| Kind of app | Why it falls short |
| --- | --- |
| **Timers** | They count time, not focus |
| **Blockers** | They force you, and don't know what you have to finish |
| **Trackers** | They show numbers, but not what to do next |

## How it works

FlowState has two halves that work together.

### 1. The focus mirror

1. **Start a session.** Pick a subject, a goal and a length or timer technique (Pomodoro, 52/17, 90/20, Custom or No breaks).
2. **Study.** The app records each time you leave, how long you were away and your longest unbroken stretch. Pauses and planned breaks don't count.
3. **Say why you left.** One tap: needed it, notification, bored, quick break, someone interrupted or other. This keeps the score fair.
4. **Get a Focus Score out of 100**, with an explanation of every point.
5. **See your patterns.** After 5 sessions, insights appear, such as *"You focus best 9–11 AM. Plan hard topics then."*

### 2. The Deadline Guardian

1. **Add an assignment** with a deadline and a time estimate, and link your focus sessions to it.
2. **Your companion reacts.** Choose one of 3 pixel-art characters and name it. It is happy when you're on track, worried when you fall behind, and panicking when time is nearly up. It never blames you.
3. **Get alarms** that start early and become more frequent near the deadline.
4. **Choose how strict it is** (Android only):

   | Mode | What it does |
   | --- | --- |
   | **Gentle** (default) | Reminders only. Never covers an app |
   | **Firm** | In the last 24 hours, covers the distracting apps you picked |
   | **Strict** | Like Firm, plus a planned lock in the last 4 hours until you finish a focus session |

5. **Earn screen time.** Every 5 focused minutes earn 1 minute of your blocked apps, up to 30 minutes a day.
6. **Finish it.** In Firm and Strict mode, you take a photo of the finished work to mark it done.

You stay in control: you can always end a session, and the cover always has an emergency exit (2 a day by default).

## Example

Same student, same day, two sessions:

| | Session 1 (10 AM) | Session 2 (9 PM) |
| --- | --- | --- |
| Time studied | 45 min | 45 min |
| Interruptions | 1 | 8 |
| Time away | 3 min | 8 min |
| Longest streak | 30 min | 9 min |
| **Focus Score** | **85** | **45** |

The time is the same, but the focus is very different.

### How the score is calculated

```
score = 60 × (time focused / session time)
      + 25 × (longest streak / session time)
      + 15 × (session time / planned time)
      − 3 per interruption (at most 30)
```

The result is rounded and kept between 0 and 100.

## Project status

✅ built · 🔄 built, moving to Supabase · 🚧 partly built · ⬜ planned

| Feature | Status |
| --- | --- |
| Focus timer with pause and resume, leave detection, Focus Score | ✅ |
| Weekly stats | ✅ |
| Sign up, log in, reset password | 🔄 |
| Subjects, saved sessions, History | 🔄 |
| Insights | 🚧 3 of 12 rules built, screen planned |
| Guardian rules: alarm times, strictness, moods, earned time | 🚧 logic built and tested, not connected to the app yet |
| Home screen with real data, month view, session details | ⬜ |
| "Why did you leave?" and score explanation | ⬜ |
| Timer techniques with planned breaks | ⬜ |
| Assignments | ⬜ |
| Companion | ⬜ |
| Daily streak (10 focused minutes a day) | ⬜ |
| Web version | ⬜ |
| Alarms, app cover, proof photo, sessions shared between phone and web | ⬜ if time allows |
| Strict lock, leaderboard | ⬜ last priority |

## Limits

- **Internet is needed** to load and save data. A running session keeps working offline.
- **App blocking, alarms and app names are Android only.** On the web, the app will know that you left the tab, but not where you went.
- **The cover is not a real lock.** You can still switch away from it or uninstall the app.
- **Proof photos are not checked** by the app. They only stop a one-tap "done".

## Privacy

With the move to Supabase, your data is saved in your own account, and database rules (Row Level Security) stop other users from reading it. The project team can see stored data in the Supabase dashboard. There are no ads, and the app never records your screen, your typing or what you do inside other apps.

## Tech stack

| Need | Used |
| --- | --- |
| App | Flutter, Dart, Material 3 |
| State management | `provider` |
| Login, database, photos, live sync | Supabase (replacing Firebase and SQLite) |
| Charts | `fl_chart` |
| Tests | `flutter_test` |

The code is split into layers: **screens → providers → services and repositories → database**. Screens never talk to the database directly.

```
flow_state/lib/
├── core/        theme, routes, constants, validators
├── models/      Subject, FocusSession, Interruption, Insight
├── data/        repositories (all database code)
├── services/    pure logic: score, focus tracking, insights, Guardian rules
├── providers/   app state
├── screens/     one folder per area of the app
└── widgets/     shared widgets
```

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) and an Android phone or emulator.

```bash
cd flow_state
flutter pub get
flutter run
```

Before every merge:

```bash
flutter analyze
flutter test
```

## Team

| Member | Area |
| --- | --- |
| **Zainab Tariq** (Group Leader) | Focus sessions and Guardian logic |
| **Zoha Sohail** | App shell, login, profile, companion, assignment screens |
| **Ali Zafar Awan** | Database, History, Stats, Insights, web |

## Documents

- [SRS 2.0](docs/SRS2.0.md): the full requirements
- [Task order](docs/TASK_ORDER.md): who does what, and when
- [Git guide](GIT_GUIDE.md): how we work with branches
