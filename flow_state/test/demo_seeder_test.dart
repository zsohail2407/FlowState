import 'package:flow_state/data/database_helper.dart';
import 'package:flow_state/data/demo_seeder.dart';
import 'package:flow_state/data/session_repository.dart';
import 'package:flow_state/data/subject_repository.dart';
import 'package:flow_state/services/insights_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseHelper dbHelper;
  late SessionRepository sessions;
  late SubjectRepository subjects;
  late DemoSeeder seeder;

  final now = DateTime(2026, 12, 1, 18, 0);

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    dbHelper = DatabaseHelper.inMemory();
    sessions = SessionRepository(dbHelper: dbHelper);
    subjects = SubjectRepository(dbHelper: dbHelper);
    seeder = DemoSeeder(sessions: sessions, subjects: subjects);
  });

  tearDown(() => dbHelper.close());

  test('adds the demo subjects and finished, scored sessions', () async {
    final added = await seeder.seed('u1', now: now);

    final list = await sessions.getFinished('u1');
    expect(added, DemoSeeder.sessionCount);
    expect(list.length, added);
    expect((await subjects.getAll('u1')).length, 4);
    for (final s in list) {
      expect(s.isActive, isFalse);
      expect(s.focusScore, inInclusiveRange(0, 100));
      expect(s.startedAt.isBefore(now), isTrue); // nothing in the future
      expect(s.longestStreakSeconds, lessThanOrEqualTo(s.activeSeconds));
    }
  });

  test('interruptions match each session\'s count and distraction time',
      () async {
    await seeder.seed('u1', now: now);

    for (final s in await sessions.getFinished('u1')) {
      final list = await sessions.getInterruptions(s.id!);
      expect(list.length, s.interruptionCount);
      final away = list.fold<int>(0, (sum, i) => sum + i.durationSeconds);
      expect(away, s.distractionSeconds);
      for (final i in list) {
        expect(i.returnedAt!.isAfter(s.endedAt!), isFalse);
      }
    }
  });

  test('has data for this week and last week (Stats week chart)', () async {
    await seeder.seed('u1', now: now);

    final lastWeek = await sessions.getByRange(
      'u1',
      now.subtract(const Duration(days: 14)),
      now.subtract(const Duration(days: 7)),
    );
    final thisWeek = await sessions.getByRange(
      'u1',
      now.subtract(const Duration(days: 7)),
      now,
    );
    expect(lastWeek, isNotEmpty);
    expect(thisWeek, isNotEmpty);
  });

  test('produces all three insights', () async {
    await seeder.seed('u1', now: now);

    final insights = InsightsEngine.generate(
      sessions: await sessions.getFinished('u1'),
      subjects: await subjects.getAll('u1'),
      interruptions: await sessions.getAllInterruptions('u1'),
    );
    expect(insights.map((i) => i.title), [
      'Best time of day',
      'Focus drop-off',
      'Best subject',
    ]);
    expect(insights[0].finding, contains('8–10 AM'));
    expect(insights[2].finding, contains('Database Systems'));
  });

  test('does nothing if the user already has sessions', () async {
    await seeder.seed('u1', now: now);

    expect(await seeder.seed('u1', now: now), 0);
    expect((await sessions.getFinished('u1')).length, DemoSeeder.sessionCount);
  });

  test('only touches the given user', () async {
    await seeder.seed('u1', now: now);
    expect(await sessions.getFinished('u2'), isEmpty);
  });
}
