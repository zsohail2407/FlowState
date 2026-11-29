import 'package:intl/intl.dart';

/// Duration and date helpers shared by all screens.
class Formatters {
  Formatters._();

  /// 90 -> "01:30", 3725 -> "1:02:05". Used by the countdown.
  static String clock(Duration d) {
    final total = d.inSeconds < 0 ? 0 : d.inSeconds;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
  }

  /// 45 min -> "45 min", 135 min -> "2h 15m". Used by cards and summaries.
  static String shortDuration(Duration d) {
    final minutes = d.inMinutes;
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  /// "Mon 24 Nov"
  static String dayDate(DateTime d) => DateFormat('EEE d MMM').format(d);

  /// "9:30 AM"
  static String time(DateTime d) => DateFormat('h:mm a').format(d);
}
