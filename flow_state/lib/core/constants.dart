/// App-wide constants. Tune the focus-score numbers here (SRS Section 7).
class AppConstants {
  AppConstants._();

  static const String appName = 'FlowState';

  // --- Interruption tracking (SRS 7.1) ---
  /// Leaving the app for less than this does not count as an interruption.
  static const Duration gracePeriod = Duration(seconds: 3);

  // --- Focus score weights (SRS 7.3) ---
  static const double focusRatioWeight = 60;
  static const double streakRatioWeight = 25;
  static const double completionWeight = 15;
  static const double penaltyPerInterruption = 3;
  static const double maxPenalty = 30;

  // --- Score bands (SRS 7.5): minimum score for each band ---
  static const int greatMinScore = 80;
  static const int goodMinScore = 60;
  static const int fairMinScore = 40;

  // --- Sessions ---
  static const int defaultSessionMinutes = 25;

  // --- Settings keys (shared_preferences) ---
  static const String prefThemeMode = 'theme_mode';
  static const String prefDefaultLength = 'default_length';

  // --- Database ---
  static const String dbName = 'flowstate.db';
  static const int dbVersion = 1;
}
