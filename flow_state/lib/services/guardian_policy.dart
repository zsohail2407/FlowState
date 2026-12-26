/// How firmly the Guardian acts. The user picks this (SRS 9.2).
enum Strictness { gentle, firm, strict }

/// What the Guardian does right now (SRS 9.2).
///   none      -> nothing to do (the assignment is done)
///   reminder  -> only alarms and the companion's mood
///   interrupt -> opening a blocked app shows the cover
///   lock      -> blocked apps stay covered until a focus session is done
enum GuardianLevel { none, reminder, interrupt, lock }

/// How the companion feels (SRS 9.7).
enum CompanionMood { happy, waiting, worried, panicking, celebrating }

/// The rules of the Deadline Guardian (F13, SRS Section 9).
///
/// Pure Dart: you pass in plain values and the current time, so there is
/// no database, no screen and no DateTime.now() here. Easy to unit test.
class GuardianPolicy {
  GuardianPolicy._();

  // --- Strictness timeline (SRS 9.2) ---
  static const Duration interruptWindow = Duration(hours: 24);
  static const Duration lockWindow = Duration(hours: 4);

  // --- Alarms (SRS 9.3) ---
  static const Duration lastAlarmBefore = Duration(minutes: 15);

  // --- Defaults, the user can change them in Settings (SRS 9.5, 9.6) ---
  static const int defaultScreenTimeRate = 5; // focused min per earned min
  static const int defaultScreenTimeCap = 30; // earned min per day
  static const int defaultPassLimit = 3; // 5-minute passes per day
  static const int defaultExitLimit = 2; // emergency exits per day

  // ---------- alarms ----------

  /// 1.5 x the estimate: the work plus some spare time.
  static Duration _window(int estimateMinutes) =>
      Duration(seconds: (estimateMinutes < 0 ? 0 : estimateMinutes) * 90);

  /// When the user should begin: deadline - 1.5 x estimate.
  static DateTime startBy({
    required DateTime deadline,
    required int estimateMinutes,
  }) =>
      deadline.subtract(_window(estimateMinutes));

  /// All alarms still to come, earliest first (SRS 9.3).
  /// With W = deadline - startBy, they ring when the time left is
  /// W, W/2, W/4, W/8 and 15 minutes.
  static List<DateTime> alarmTimes({
    required DateTime deadline,
    required int estimateMinutes,
    required DateTime now,
    bool isDone = false,
  }) {
    if (isDone) return [];

    final w = _window(estimateMinutes);
    // a Set removes doubles (e.g. when W/8 is exactly 15 minutes)
    final timesLeft = <Duration>{w, w ~/ 2, w ~/ 4, w ~/ 8, lastAlarmBefore};

    return timesLeft
        .where((left) => left > Duration.zero)
        .map((left) => deadline.subtract(left))
        .where((time) => time.isAfter(now)) // skip alarms in the past
        .toList()
      // for short tasks W/8 rings after the 15 minute alarm, so sort
      ..sort();
  }

  // ---------- strictness ----------

  /// What the Guardian does for one assignment right now (SRS 9.2).
  /// An overdue assignment stays at its strongest level until it is done.
  static GuardianLevel level({
    required DateTime deadline,
    required Strictness strictness,
    required DateTime now,
    bool isDone = false,
  }) {
    if (isDone) return GuardianLevel.none;
    if (strictness == Strictness.gentle) return GuardianLevel.reminder;

    final remaining = deadline.difference(now);
    if (remaining > interruptWindow) return GuardianLevel.reminder;
    if (strictness == Strictness.strict && remaining <= lockWindow) {
      return GuardianLevel.lock;
    }
    return GuardianLevel.interrupt;
  }

  // ---------- mood ----------

  /// The companion's mood for the nearest assignment (SRS 9.7).
  /// Compares the time left with the work left.
  static CompanionMood mood({
    required DateTime deadline,
    required int estimateMinutes,
    required int focusedMinutes,
    required DateTime now,
    bool isDone = false,
    bool justFinished = false,
  }) {
    if (isDone) {
      return justFinished ? CompanionMood.celebrating : CompanionMood.happy;
    }

    final remaining = deadline.difference(now);
    // Overdue is checked first: even if all the planned minutes are done,
    // the work is still not handed in.
    if (remaining <= Duration.zero) return CompanionMood.panicking;

    final minutesLeft = estimateMinutes - focusedMinutes;
    if (minutesLeft <= 0) return CompanionMood.happy;

    final need = Duration(minutes: minutesLeft);
    if (remaining >= need * 2) return CompanionMood.happy;
    if (remaining >= need) return CompanionMood.worried;
    return CompanionMood.panicking;
  }

  /// The mood when there is no unfinished assignment (SRS 9.7).
  static CompanionMood moodWithoutAssignment({required bool focusedToday}) =>
      focusedToday ? CompanionMood.happy : CompanionMood.waiting;

  // ---------- screen time, passes and exits ----------

  /// Minutes of blocked apps earned today (SRS 9.6).
  /// Pass the total focused minutes of the day, so the daily cap is right.
  static int earnedMinutes(
    int focusedMinutesToday, {
    int rate = defaultScreenTimeRate,
    int dailyCap = defaultScreenTimeCap,
  }) {
    if (focusedMinutesToday <= 0 || rate <= 0 || dailyCap <= 0) return 0;
    final earned = focusedMinutesToday ~/ rate;
    return earned > dailyCap ? dailyCap : earned;
  }

  /// Can the user still take a 5-minute pass today?
  static bool canTakePass(int usedToday, {int limit = defaultPassLimit}) =>
      usedToday < limit;

  /// Can the user still use the emergency exit today?
  static bool canUseExit(int usedToday, {int limit = defaultExitLimit}) =>
      usedToday < limit;
}
