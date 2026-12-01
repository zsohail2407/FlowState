import 'package:flow_state/app.dart';
import 'package:flow_state/providers/auth_provider.dart';
import 'package:flow_state/providers/history_provider.dart';
import 'package:flow_state/screens/history/history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth_service.dart';
import '../helpers/fake_repositories.dart';

/// Starts logged in and opens the History tab.
Future<void> openHistory(WidgetTester tester, FakeSessionRepository repo) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final history = HistoryProvider(
    sessions: repo,
    subjects: FakeSubjectRepository([
      fakeSubject(1, 'Database Systems'),
      fakeSubject(2, 'Calculus'),
    ]),
  );
  await tester.pumpWidget(
    FlowStateApp(
      authProvider: AuthProvider(FakeAuthService(user: testUser)),
      historyProvider: history,
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('History').last);
  await tester.pumpAndSettle();
}

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  FakeSessionRepository twoDays() => FakeSessionRepository([
    fakeSession(1, startedAt: today.add(const Duration(minutes: 1)),
        subjectId: 1, score: 85),
    fakeSession(2, startedAt: today.subtract(const Duration(hours: 15)),
        subjectId: 2, score: 35),
  ]);

  testWidgets('shows an empty state when there are no sessions',
      (tester) async {
    await openHistory(tester, FakeSessionRepository());
    expect(find.text('No sessions yet — start your first one.'),
        findsOneWidget);
  });

  testWidgets('groups sessions by day with subject and score',
      (tester) async {
    await openHistory(tester, twoDays());

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Database Systems'), findsOneWidget);
    expect(find.text('Calculus'), findsOneWidget);
    expect(find.text('85'), findsOneWidget);
    expect(find.text('35'), findsOneWidget);
  });

  testWidgets('swipe left then Undo brings the row back and deletes nothing',
      (tester) async {
    final repo = twoDays();
    await openHistory(tester, repo);

    await tester.drag(find.text('Database Systems'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Database Systems'), findsNothing);
    expect(find.text('Session deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Database Systems'), findsOneWidget);
    expect(repo.deletedIds, isEmpty);
  });

  testWidgets('without Undo the session is deleted after 4 seconds',
      (tester) async {
    final repo = twoDays();
    await openHistory(tester, repo);

    await tester.drag(find.text('Calculus'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(repo.deletedIds, isEmpty); // still waiting for Undo

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(repo.deletedIds, [2]);
    expect(find.text('Calculus'), findsNothing);
  });

  test('dayLabel: Today, Yesterday, then the date', () {
    final now = DateTime(2026, 12, 1, 10);
    expect(HistoryScreen.dayLabel(DateTime(2026, 12, 1, 0, 5), now), 'Today');
    expect(HistoryScreen.dayLabel(DateTime(2026, 11, 30, 23), now),
        'Yesterday');
    expect(HistoryScreen.dayLabel(DateTime(2026, 11, 24, 9), now),
        'Tue 24 Nov');
  });
}
