import 'package:flutter/material.dart';

import '../../widgets/placeholder_screen.dart';

/// Home tab. Built in A8 (real data) with the Start Session button.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen('Home', showAppBar: false);
}
