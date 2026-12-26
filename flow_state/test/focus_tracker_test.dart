import 'package:flow_state/services/focus_tracker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 12, 1, 9, 0, 0);
  DateTime at(int seconds) => start.add(Duration(seconds: seconds));
  final end = at(25 * 60); // a 25 min session

  test('leaving for 2 seconds is ignored', () {
    final t = FocusTracker();
    t.appLeft(at(100));
    expect(t.appReturned(at(102), plannedEnd: end), isNull);
    expect(t.count, 0);
  });

  test('leaving for 3 seconds is counted', () {
    final t = FocusTracker();
    t.appLeft(at(100));
    final r = t.appReturned(at(103), plannedEnd: end);
    expect(r, isNotNull);
    expect(r!.duration.inSeconds, 3);
    expect(t.count, 1);
  });

  test('away past the end time is cut at the end time', () {
    final t = FocusTracker();
    t.appLeft(at(25 * 60 - 100)); // left 100 s before the end
    final r = t.appReturned(at(25 * 60 + 500), plannedEnd: end);
    expect(r!.duration.inSeconds, 100);
  });

  test('total away time adds up all interruptions', () {
    final t = FocusTracker();
    t.appLeft(at(100));
    t.appReturned(at(110), plannedEnd: end); // 10 s
    t.appLeft(at(200));
    t.appReturned(at(201), plannedEnd: end); // 1 s, ignored
    t.appLeft(at(300));
    t.appReturned(at(320), plannedEnd: end); // 20 s
    expect(t.count, 2);
    expect(t.totalAway.inSeconds, 30);
  });
}
