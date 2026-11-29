import 'package:flutter/material.dart';

import '../../widgets/placeholder_screen.dart';

/// Stats tab. Built in A5 (week chart) and A9 (month view).
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen('Stats', showAppBar: false);
}
