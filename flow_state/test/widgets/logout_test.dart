import 'package:flow_state/app.dart';
import 'package:flow_state/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth_service.dart';

/// Starts logged in, on the Home tab, with a phone-sized window.
Future<FakeAuthService> pumpLoggedIn(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final service = FakeAuthService(user: testUser);
  await tester.pumpWidget(FlowStateApp(authProvider: AuthProvider(service)));
  await tester.pumpAndSettle();
  return service;
}

Future<void> openProfile(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.person_outline));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Profile shows the logged-in user', (tester) async {
    await pumpLoggedIn(tester);
    await openProfile(tester);

    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
  });

  testWidgets('Log out asks for confirmation, then goes to Login',
      (tester) async {
    await pumpLoggedIn(tester);
    await openProfile(tester);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Log out'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget); // Login screen
    expect(find.text('Test User'), findsNothing);
  });

  testWidgets('Back after logging out cannot return to the app',
      (tester) async {
    await pumpLoggedIn(tester);
    await openProfile(tester);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Log out'));
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
  });

  testWidgets('Cancel keeps the user logged in', (tester) async {
    await pumpLoggedIn(tester);
    await openProfile(tester);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsNothing);
    expect(find.text('Test User'), findsOneWidget); // still on Profile
  });

  testWidgets('being logged out from outside also routes to Login',
      (tester) async {
    final service = await pumpLoggedIn(tester);
    expect(find.text('Welcome back'), findsNothing);

    // For example the session expired or the account was removed.
    await service.signOut();
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('logging back in after logging out works', (tester) async {
    final service = await pumpLoggedIn(tester);
    await service.signOut();
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'), 'test@example.com');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), 'password123');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsNothing);
    expect(find.text('Coming soon'), findsWidgets);
  });
}
