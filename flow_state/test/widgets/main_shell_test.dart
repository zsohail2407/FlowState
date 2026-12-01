import 'package:flow_state/app.dart';
import 'package:flow_state/providers/auth_provider.dart';
import 'package:flow_state/providers/history_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth_service.dart';
import '../helpers/fake_repositories.dart';

/// Starts the app with someone already logged in, so Splash goes to Home.
Future<void> pumpLoggedInApp(WidgetTester tester) async {
  final auth = AuthProvider(FakeAuthService(user: testUser));
  final history = HistoryProvider(
    sessions: FakeSessionRepository(),
    subjects: FakeSubjectRepository(),
  );
  await tester.pumpWidget(
    FlowStateApp(authProvider: auth, historyProvider: history),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('bottom nav switches between the four tabs', (tester) async {
    await pumpLoggedInApp(tester);

    expect(find.text('Home'), findsWidgets);

    for (final tab in ['Stats', 'Insights']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(find.text('Coming soon'), findsWidgets);
    }

    // History is built (A4): with no sessions it shows the empty state.
    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();
    expect(find.text('No sessions yet — start your first one.'),
        findsOneWidget);
  });

  testWidgets('avatar opens Profile & Settings', (tester) async {
    await pumpLoggedInApp(tester);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();

    expect(find.text('Profile & Settings'), findsWidgets);
  });
}
