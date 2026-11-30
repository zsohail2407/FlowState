import 'package:flow_state/app.dart';
import 'package:flow_state/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth_service.dart';

/// Starts the app with someone already logged in, so Splash goes to Home.
Future<void> pumpLoggedInApp(WidgetTester tester) async {
  final auth = AuthProvider(FakeAuthService(user: testUser));
  await tester.pumpWidget(FlowStateApp(authProvider: auth));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('bottom nav switches between the four tabs', (tester) async {
    await pumpLoggedInApp(tester);

    expect(find.text('Home'), findsWidgets);

    for (final tab in ['Stats', 'Insights', 'History']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(find.text('Coming soon'), findsWidgets);
    }
  });

  testWidgets('avatar opens Profile & Settings', (tester) async {
    await pumpLoggedInApp(tester);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();

    expect(find.text('Profile & Settings'), findsWidgets);
  });
}
