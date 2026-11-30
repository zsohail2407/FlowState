import 'package:flow_state/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('bottom nav switches between the four tabs', (tester) async {
    await tester.pumpWidget(const FlowStateApp());

    expect(find.text('Home'), findsWidgets);

    for (final tab in ['Stats', 'Insights', 'History']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(find.text('Coming soon'), findsWidgets);
    }
  });

  testWidgets('avatar opens Profile & Settings', (tester) async {
    await tester.pumpWidget(const FlowStateApp());

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();

    expect(find.text('Profile & Settings'), findsWidgets);
  });
}
