import 'package:flow_state/models/focus_session.dart';
import 'package:flow_state/providers/auth_provider.dart';
import 'package:flow_state/providers/session_provider.dart';
import 'package:flow_state/screens/session/summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_auth_service.dart';
import '../helpers/fake_repositories.dart';

/// A provider that already has a finished session to show.
class _FinishedSessionProvider extends SessionProvider {
  _FinishedSessionProvider(this._session, FakeSessionRepository repository)
    : super(repository: repository);

  final FocusSession _session;

  @override
  FocusSession? get lastFinished => _session;

  @override
  String get lastSubjectName => 'DSA';
}

void main() {
  /// Today at midnight, so the tests work at any time of the day.
  DateTime day(int daysAgo) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - daysAgo);
  }

  Future<void> pumpSummary(
    WidgetTester tester,
    List<FocusSession> sessions, {
    bool fail = false,
  }) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = FakeSessionRepository(sessions)..fail = fail;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(FakeAuthService(user: testUser)),
          ),
          ChangeNotifierProvider<SessionProvider>(
            create: (_) =>
                _FinishedSessionProvider(sessions.first, repository),
          ),
        ],
        child: const MaterialApp(home: SummaryScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Summary shows the daily streak', (tester) async {
    await pumpSummary(tester, [
      fakeSession(1, startedAt: day(0)),
      fakeSession(2, startedAt: day(1)),
    ]);
    expect(find.text('Daily streak'), findsOneWidget);
    expect(find.text('2 days'), findsOneWidget);
    expect(find.textContaining('focused minutes'), findsNothing);
  });

  testWidgets('a short session shows how to add today', (tester) async {
    await pumpSummary(tester, [
      fakeSession(1, startedAt: day(0), activeSeconds: 300),
      fakeSession(2, startedAt: day(1)),
    ]);
    expect(find.text('1 day'), findsOneWidget);
    expect(find.text('Reach 10 focused minutes today to add a day.'),
        findsOneWidget);
  });

  testWidgets('Summary still works if the streak cannot load', (tester) async {
    await pumpSummary(
      tester,
      [fakeSession(1, startedAt: day(0))],
      fail: true,
    );
    expect(find.text('Daily streak'), findsNothing);
    expect(find.text('Done'), findsOneWidget);
  });
}
