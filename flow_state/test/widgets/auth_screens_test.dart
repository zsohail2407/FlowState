import 'dart:async';

import 'package:flow_state/app.dart';
import 'package:flow_state/providers/auth_provider.dart';
import 'package:flow_state/screens/auth/auth_widgets.dart';
import 'package:flow_state/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth_service.dart';

/// Gives the test a tall phone-sized window instead of the 800x600 default.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Starts the app logged out, so Splash goes to Login.
Future<FakeAuthService> pumpLoggedOutApp(
  WidgetTester tester, {
  AuthException? error,
}) async {
  usePhoneScreen(tester);
  final service = FakeAuthService(signInError: error);
  await tester.pumpWidget(FlowStateApp(authProvider: AuthProvider(service)));
  await tester.pumpAndSettle();
  return service;
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  group('Splash', () {
    testWidgets('logged out goes to Login', (tester) async {
      await pumpLoggedOutApp(tester);
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('logged in goes straight to Home', (tester) async {
      final auth = AuthProvider(FakeAuthService(user: testUser));
      await tester.pumpWidget(FlowStateApp(authProvider: auth));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsNothing);
      expect(find.text('Coming soon'), findsWidgets);
    });
  });

  group('Login form', () {
    testWidgets('shows errors under the fields when empty', (tester) async {
      final service = await pumpLoggedOutApp(tester);

      await tester.tap(find.text('Log in'));
      await tester.pump();

      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
      expect(service.signInCalls, isEmpty);
    });

    testWidgets('rejects a badly formed email', (tester) async {
      await pumpLoggedOutApp(tester);

      await tester.enterText(field('Email'), 'not-an-email');
      await tester.enterText(field('Password'), 'whatever1');
      await tester.tap(find.text('Log in'));
      await tester.pump();

      expect(find.text('Enter a valid email address'), findsOneWidget);
    });

    testWidgets('valid login goes to Home', (tester) async {
      final service = await pumpLoggedOutApp(tester);

      await tester.enterText(field('Email'), 'test@example.com');
      await tester.enterText(field('Password'), 'password123');
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();

      expect(service.signInCalls.single.email, 'test@example.com');
      expect(find.text('Welcome back'), findsNothing);
      expect(find.text('Coming soon'), findsWidgets);
    });

    testWidgets('shows the error message when login fails', (tester) async {
      await pumpLoggedOutApp(
        tester,
        error: const AuthException('Wrong email or password.'),
      );

      await tester.enterText(field('Email'), 'test@example.com');
      await tester.enterText(field('Password'), 'badpassword');
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();

      expect(find.text('Wrong email or password.'), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget); // still on Login
    });

    testWidgets('disables the button and shows a spinner while loading',
        (tester) async {
      usePhoneScreen(tester);
      final service = FakeAuthService()..holdRequests = Completer<void>();
      await tester.pumpWidget(
          FlowStateApp(authProvider: AuthProvider(service)));
      await tester.pumpAndSettle();

      await tester.enterText(field('Email'), 'test@example.com');
      await tester.enterText(field('Password'), 'password123');
      await tester.tap(find.text('Log in'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);

      service.holdRequests!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('password can be shown and hidden', (tester) async {
      await pumpLoggedOutApp(tester);

      bool obscured() => tester
          .widget<TextField>(find.descendant(
              of: find.byType(PasswordField), matching: find.byType(TextField)))
          .obscureText;

      expect(obscured(), isTrue);
      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();
      expect(obscured(), isFalse);
    });
  });

  group('Sign up form', () {
    Future<FakeAuthService> openSignUp(WidgetTester tester) async {
      final service = await pumpLoggedOutApp(tester);
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      return service;
    }

    testWidgets('validates every field', (tester) async {
      final service = await openSignUp(tester);

      await tester.tap(find.text('Sign up'));
      await tester.pump();

      expect(find.text('Please enter your name'), findsOneWidget);
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter a password'), findsOneWidget);
      expect(find.text('Please confirm your password'), findsOneWidget);
      expect(service.signUpCalls, isEmpty);
    });

    testWidgets('rejects short passwords and mismatches', (tester) async {
      await openSignUp(tester);

      await tester.enterText(field('Name'), 'Zoha');
      await tester.enterText(field('Email'), 'zoha@example.com');
      await tester.enterText(field('Password (min 8 characters)'), 'short');
      await tester.enterText(field('Confirm password'), 'different');
      await tester.tap(find.text('Sign up'));
      await tester.pump();

      expect(find.text('Use at least 8 characters'), findsOneWidget);
      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    testWidgets('valid sign up goes to Home', (tester) async {
      final service = await openSignUp(tester);

      await tester.enterText(field('Name'), 'Zoha');
      await tester.enterText(field('Email'), 'zoha@example.com');
      await tester.enterText(
          field('Password (min 8 characters)'), 'password123');
      await tester.enterText(field('Confirm password'), 'password123');
      await tester.tap(find.text('Sign up'));
      await tester.pumpAndSettle();

      expect(service.signUpCalls.single.name, 'Zoha');
      expect(find.text('Create account'), findsNothing);
      expect(find.text('Coming soon'), findsWidgets);
    });
  });

  group('Forgot password', () {
    testWidgets('sends a reset link and confirms', (tester) async {
      final service = await pumpLoggedOutApp(tester);

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      await tester.enterText(field('Email'), 'zoha@example.com');
      await tester.tap(find.text('Send reset link'));
      await tester.pumpAndSettle();

      expect(service.resetCalls.single, 'zoha@example.com');
      expect(find.textContaining('reset link is on its way'), findsOneWidget);
    });
  });
}
