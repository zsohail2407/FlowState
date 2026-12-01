import 'package:flutter/foundation.dart';

import '../data/session_repository.dart';
import '../services/week_stats.dart';

/// Holds the Stats screen's numbers (A5). MainShell calls [load] each time
/// the Stats tab is opened, so new sessions show up.
class StatsProvider extends ChangeNotifier {
  /// Tests pass a fake repository; the app uses the real one.
  StatsProvider({SessionRepository? sessions})
    : _sessionRepo = sessions ?? SessionRepository();

  final SessionRepository _sessionRepo;

  WeekStats? _week;
  bool _loading = false;
  String? _error;

  /// This week's numbers, or null before the first load.
  WeekStats? get week => _week;

  /// True only for the first load, so later reloads don't flash a spinner.
  bool get isLoading => _loading && _week == null;

  String? get error => _error;

  /// Reads this week and last week from the database.
  /// [now] is only passed by tests.
  Future<void> load(String userId, {DateTime? now}) async {
    final today = now ?? DateTime.now();
    final monday = WeekStats.mondayOf(today);
    final lastMonday = DateTime(monday.year, monday.month, monday.day - 7);
    final nextMonday = DateTime(monday.year, monday.month, monday.day + 7);

    _loading = true;
    _error = null;
    notifyListeners();
    try {
      // One query for both weeks, then split at Monday.
      final sessions = await _sessionRepo.getByRange(
        userId,
        lastMonday,
        nextMonday,
      );
      _week = WeekStats.from(
        now: today,
        thisWeek: sessions.where((s) => !s.startedAt.isBefore(monday)).toList(),
        lastWeek: sessions.where((s) => s.startedAt.isBefore(monday)).toList(),
      );
    } catch (e) {
      _error = 'Could not load your stats.';
      debugPrint('StatsProvider.load failed: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
