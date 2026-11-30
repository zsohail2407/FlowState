import '../core/constants.dart';

/// One counted interruption: the user was away for 3 s or more.
class AwayRecord {
  const AwayRecord(this.leftAt, this.returnedAt);

  final DateTime leftAt;
  final DateTime returnedAt;

  Duration get duration => returnedAt.difference(leftAt);
}

/// Decides which "left the app" moments count as interruptions (F5).
/// Rules from SRS 7.1:
///   - away for less than 3 s -> ignored (quick accidental swipe)
///   - time away is only counted up to the planned end (FR-ACT-07)
///   - leaving while paused is ignored (the provider simply doesn't
///     call appLeft() while paused)
///
/// Pure Dart: you pass in the times, so it is easy to unit test.
class FocusTracker {
  FocusTracker({this.gracePeriod = AppConstants.gracePeriod});

  final Duration gracePeriod;

  DateTime? _leftAt; // set while the user is outside the app
  final List<AwayRecord> _records = [];

  bool get isAway => _leftAt != null;
  int get count => _records.length; // N
  List<AwayRecord> get records => List.unmodifiable(_records);

  /// D = total time away over all counted interruptions.
  Duration get totalAway =>
      _records.fold(Duration.zero, (sum, r) => sum + r.duration);

  /// The app went to the background.
  void appLeft(DateTime now) {
    _leftAt ??= now; // hidden + paused both fire, keep the first
  }

  /// The app came back. Returns the interruption if it counts, else null.
  AwayRecord? appReturned(DateTime now, {required DateTime plannedEnd}) {
    final left = _leftAt;
    if (left == null) return null;
    _leftAt = null;

    final cut = now.isAfter(plannedEnd) ? plannedEnd : now;
    if (!cut.isAfter(left)) return null; // left after the session ended
    final record = AwayRecord(left, cut);
    if (record.duration < gracePeriod) return null; // under 3 s

    _records.add(record);
    return record;
  }
}
