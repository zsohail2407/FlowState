import 'package:flow_state/app.dart';
import 'package:flow_state/models/subject.dart';
import 'package:flow_state/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth_service.dart';
import '../helpers/fake_subject_repository.dart';

Subject subject(int id, String name) => Subject(
      id: id,
      userId: testUser.uid,
      name: name,
      color: 0xFFA9C7E9,
      sortOrder: id,
      createdAt: DateTime(2026, 1, 1),
    );

/// Logged in, opens Profile -> Manage subjects.
Future<void> openManageSubjects(
  WidgetTester tester,
  FakeSubjectRepository repo,
) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(FlowStateApp(
    authProvider: AuthProvider(FakeAuthService(user: testUser)),
    subjectRepository: repo,
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.person_outline));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Manage subjects'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows an empty state when there are no subjects',
      (tester) async {
    await openManageSubjects(tester, FakeSubjectRepository());
    expect(find.text('No subjects yet'), findsOneWidget);
  });

  testWidgets('lists the saved subjects', (tester) async {
    final repo = FakeSubjectRepository(
        subjects: [subject(1, 'Math'), subject(2, 'Databases')]);
    await openManageSubjects(tester, repo);
    expect(find.text('Math'), findsOneWidget);
    expect(find.text('Databases'), findsOneWidget);
  });

  testWidgets('adds a subject', (tester) async {
    final repo = FakeSubjectRepository();
    await openManageSubjects(tester, repo);

    await tester.tap(find.text('Add subject'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Physics ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Physics'), findsOneWidget);
    expect(repo.stored.single.name, 'Physics');
  });

  testWidgets('rejects an empty name and a duplicate name', (tester) async {
    final repo = FakeSubjectRepository(subjects: [subject(1, 'Math')]);
    await openManageSubjects(tester, repo);

    await tester.tap(find.text('Add subject'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a subject name'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'math'); // same, other case
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('You already have a subject with this name'),
        findsOneWidget);
    expect(repo.stored.length, 1);
  });

  testWidgets('renames a subject', (tester) async {
    final repo = FakeSubjectRepository(subjects: [subject(1, 'Math')]);
    await openManageSubjects(tester, repo);

    await tester.tap(find.byTooltip('Edit Math'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Maths');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Maths'), findsOneWidget);
    expect(find.text('Math'), findsNothing);
    expect(repo.stored.single.name, 'Maths');
  });

  testWidgets('deletes an unused subject after confirming', (tester) async {
    final repo = FakeSubjectRepository(subjects: [subject(1, 'Math')]);
    await openManageSubjects(tester, repo);

    await tester.tap(find.byTooltip('Delete Math'));
    await tester.pumpAndSettle();
    expect(find.text('Delete "Math"?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repo.stored, isEmpty);
    expect(find.text('No subjects yet'), findsOneWidget);
  });

  testWidgets('warns when sessions use the subject, cancel keeps it',
      (tester) async {
    final repo = FakeSubjectRepository(subjects: [subject(1, 'Math')])
      ..sessionCounts[1] = 3;
    await openManageSubjects(tester, repo);

    await tester.tap(find.byTooltip('Delete Math'));
    await tester.pumpAndSettle();
    expect(find.textContaining('3 sessions use "Math"'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.stored.length, 1);

    // Confirming deletes the subject.
    await tester.tap(find.byTooltip('Delete Math'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete all'));
    await tester.pumpAndSettle();
    expect(repo.stored, isEmpty);
  });

  testWidgets('dragging reorders and saves the new order', (tester) async {
    final repo = FakeSubjectRepository(
        subjects: [subject(1, 'Math'), subject(2, 'Databases')]);
    await openManageSubjects(tester, repo);

    final handle = find.byIcon(Icons.drag_handle).first;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    // Move in steps so the list sees a real drag over the second row.
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 15));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(repo.stored.map((s) => s.name), ['Databases', 'Math']);
  });
}
