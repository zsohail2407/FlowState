import 'package:fl_chart/fl_chart.dart';
import 'package:flow_state/app.dart';
import 'package:flow_state/providers/auth_provider.dart';
import 'package:flow_state/providers/history_provider.dart';
import 'package:flow_state/providers/stats_provider.dart';
import 'package:flow_state/services/week_stats.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth_service.dart';
import '../helpers/fake_repositories.dart';

/// Starts logged in and opens the Stats tab.
Future<void> openStats(WidgetTester tester, FakeSessionRepository repo) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    FlowStateApp(
      authProvider: AuthProvider(FakeAuthService(user: testUser)),
      historyProvider: HistoryProvider(
        sessions: repo,
        subjects: FakeSubjectRepository(),
      ),
      statsProvider: StatsProvider(sessions: repo),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Stats').last);
  await tester.pumpAndSettle();
}

void main() {
  // Monday 00:00 of the real current week, so "today" is always in it.
  final monday = WeekStats.mondayOf(DateTime.now());

  testWidgets('empty week shows the chart, a message and zero cards',
      (tester) async {
    await openStats(tester, FakeSessionRepository());

    expect(find.text('This week'), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.text('No sessions this week yet.'), findsOneWidget);
    expect(find.text('Total focus'), findsOneWidget);
    expect(find.text('No data from last week'), findsOneWidget);
  });

  testWidgets('shows total focus time and the change vs last week',
      (tester) async {
    await openStats(
      tester,
      FakeSessionRepository([
        // this week: 45 min + 45 min = 1h 30m
        fakeSession(1, startedAt: monday.add(const Duration(minutes: 1))),
        fakeSession(2, startedAt: monday.add(const Duration(minutes: 2)),
            longestStreakSeconds: 1500),
        // last week: 45 min, so this week is +100%
        fakeSession(3, startedAt: monday.subtract(const Duration(days: 3))),
      ]),
    );

    expect(find.text('No sessions this week yet.'), findsNothing);
    expect(find.text('1h 30m'), findsOneWidget);
    expect(find.text('↑ 100% vs last week'), findsOneWidget);
    expect(find.text('25 min'), findsOneWidget); // best streak
  });
}
