# FlowState — Task Order & Dependencies

Who does what, in what order, and what each task is waiting for. Task details live in [SRS1.0.md, Section 14](SRS1.0.md#14-team-roles--work-split).

| Member | Area | Task IDs |
| --- | --- | --- |
| **Zoha** | App shell, Auth & Profile | Z1–Z10 |
| **Zainab** (Group Leader) | Focus Session | F1–F10 |
| **Ali** | Data, History & Analytics | A1–A10 |

**How to read this file:** work through the steps from top to bottom. Tasks in the same step can be done **at the same time** by different people. A task may only start when everything in its **Waits for** column is done. "Nothing" means it can start right away.

**✅ = done**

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
| ✅ **Z4** | Zoha | Firebase setup and connection | Z1 |
| ✅ **A1** | Ali | Models: Subject, FocusSession, Interruption, Insight | Z1 |

### Step 3 — Build on the foundation (Week 1–2)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| ✅ **Z3** | Zoha | Routes and bottom navigation shell | Z1, Z2 |
| ✅ **A2** | Ali | `DatabaseHelper` (tables, versioning) | A1 |
| ✅ **F1** | Zainab | `FocusScoreCalculator` + unit tests | A1 |
| ✅ **F4** | Zainab | `SessionProvider` | A1 |
| ✅ **A6** | Ali | `InsightsEngine` rules IN-01 to IN-03 + tests | A1 |

### Step 4 — Data layer and auth (Week 2)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| ✅ **A3** | Ali | `SessionRepository` and `SubjectRepository` | A1, A2 |
| ✅ **Z5** | Zoha | Auth service, Splash, Login, Sign Up, Forgot Password | Z2, Z4 |

> **A3 is the most important task in the project.** Session saving, History, Stats and Home all depend on it.

### Step 5 — Session flow starts (Week 2)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| ✅ **F2** | Zainab | New Session screen | Z2, Z3, A3 |
| ✅ **Z6** | Zoha | Logout and auth-state routing | Z3, Z5 |
| ✅ **A10** | Ali | Seed demo data script (can wait until Week 6) | A3 |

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
| ✅ **F6** | Zainab | Save finished session and interruptions | F1, F5, A3 |

> **F6 unlocks Ali's History, Stats and Home.** Until sessions are really saved, those screens have nothing to show.

### Step 9 — Show the saved data (Week 3–4)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| ✅ **F7** | Zainab | Summary screen + score ring | F1, F6 |
| ✅ **A4** | Ali | History list, swipe-to-delete with Undo | A3, Z3, F6 |
| ✅ **A5** | Ali | Stats screen: week chart | A3, F6 |

### **HALFWAY MARK — end of Week 3**

Done by now: **Z1–Z6, F1–F7, A1–A4.** Demo: sign up → start session → leave app 3+ s → finish → Summary → History → swipe-delete + Undo → log out and in.

### Step 10 — Analytics and gestures (Week 4–5)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| **A7** | Ali | Insights screen, `insight_card`, `stat_card` | A6, Z3 |
| **A8** | Ali | Session Detail screen, Home with real data | A3, F6, A4 |
| **F8** | Zainab | Hold-to-end button, double-tap pause | F3 |
| **F9** | Zainab | Recovery of unfinished sessions, animations | F6, F7 |
| ✅ **Z7** | Zoha | Manage Subjects screen | A3, Z3 |
| **Z8** | Zoha | Profile & Settings, `SettingsProvider` | Z2, Z5 |

### Step 11 — Polish (Week 5–6)

| Task | Who | What | Waits for |
| --- | --- | --- | --- |
| **A9** | Ali | Stats month view, remaining insight rules | A5, A6 |
| **F10** | Zainab | Widget tests for session widgets | F7, F8 |
| **Z9** | Zoha | Light theme, empty states, shell polish | Z2, all screens exist |
| **Z10** | Zoha | Login widget test; PR reviews | Z5 |

### Step 12 — Final (Week 6, everyone)

Bug fixing on real Android phones, final report, demo rehearsal.

---

## 2. Each Person's Own Order

Do your tasks in this order. "Needs" shows which teammate's work you must wait for.

### Zoha — App shell, Auth & Profile

| # | Task | Week | Needs from a teammate |
| --- | --- | --- | --- |
| 1 | ✅ Z1 Project setup | 1 | Nothing, you start the project |
| 2 | ✅ Z2 Theme | 1 | Nothing |
| 3 | ✅ Z4 Firebase | 1 | Nothing |
| 4 | ✅ Z3 Routes and nav shell | 1 | Nothing |
| 5 | ✅ Z5 Auth screens | 2 | Nothing |
| 6 | ✅ Z6 Logout and routing | 2 | Nothing |
| 7 | Z10 Login test, PR reviews | 3+ | Nothing |
| 8 | ✅ Z7 Manage Subjects | 5 | **Ali's A3** (repositories) |
| 9 | Z8 Profile & Settings | 5 | Nothing |
| 10 | Z9 Light theme and polish | 5–6 | Other screens being finished |

### Zainab — Focus Session

| # | Task | Week | Needs from a teammate |
| --- | --- | --- | --- |
| 1 | ✅ F1 Score calculator + tests | 1–2 | **Ali's A1** (models) |
| 2 | ✅ F4 SessionProvider | 2 | **Ali's A1** (models) |
| 3 | ✅ F2 New Session screen | 2 | **Zoha's Z2, Z3** (theme, nav) and **Ali's A3** (repositories) |
| 4 | ✅ F3 Active Session screen | 2 | Nothing new |
| 5 | ✅ F5 FocusTracker | 3 | Nothing new |
| 6 | ✅ F6 Save session | 3 | **Ali's A3** (repositories) |
| 7 | ✅ F7 Summary + score ring | 3 | Nothing new |
| 8 | F8 Hold-to-end, double-tap | 5 | Nothing new |
| 9 | F9 Recovery, animations | 5 | Nothing new |
| 10 | F10 Widget tests | 5–6 | Nothing new |

### Ali — Data, History & Analytics

| # | Task | Week | Needs from a teammate |
| --- | --- | --- | --- |
| 1 | ✅ A1 Models | 1 | **Zoha's Z1** (project exists) |
| 2 | ✅ A2 DatabaseHelper | 1 | Nothing new |
| 3 | ✅ A3 Repositories | 1–2 | Nothing new |
| 4 | ✅ A6 InsightsEngine + tests | 2–3 | Nothing new |
| 5 | ✅ A4 History list | 3 | **Zoha's Z3** (nav) and **Zainab's F6** (saved sessions) |
| 6 | ✅ A5 Stats week chart | 4 | **Zainab's F6** (saved sessions) |
| 7 | A7 Insights screen | 4 | **Zoha's Z3** (nav) |
| 8 | A8 Session Detail, Home data | 4 | **Zainab's F6** |
| 9 | A9 Month view, more rules | 5 | Nothing new |
| 10 | ✅ A10 Seed data | 6 | Nothing new |

---

## 3. Who Is Waiting for Whom

| If this is late… | …these people are blocked |
| --- | --- |
| **Zoha's Z1** (project setup) | Everyone |
| **Ali's A1** (models) | Zainab (F1, F4) and Ali's own A2, A3, A6 |
| **Ali's A3** (repositories) | Zainab (F2, F6) and Zoha (Z7) |
| **Zoha's Z3** (nav shell) | Zainab (F2) and Ali (A4, A7) |
| **Zainab's F6** (save session) | Ali (A4, A5, A8) and Zainab's own F7, F9 |

**Critical chain — must not slip:**

`Z1 → A1 → A2 → A3 → F2 → F3 → F5 → F6 → A4 / A5 / A8`

If any link is late, the halfway demo is at risk. Check this chain at the start of every week.
