import 'package:flutter/material.dart';

import '../../widgets/placeholder_screen.dart';

/// History tab. Built in A4 (list with swipe-to-delete).
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen('History', showAppBar: false);
}
