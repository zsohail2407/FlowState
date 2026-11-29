import 'package:flow_state/core/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('clock formats minutes and hours', () {
    expect(Formatters.clock(const Duration(seconds: 90)), '01:30');
    expect(Formatters.clock(const Duration(seconds: 3725)), '1:02:05');
  });

  test('shortDuration formats minutes and hours', () {
    expect(Formatters.shortDuration(const Duration(minutes: 45)), '45 min');
    expect(Formatters.shortDuration(const Duration(minutes: 135)), '2h 15m');
  });
}
