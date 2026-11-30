import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../widgets/placeholder_screen.dart';

/// Home tab. Built in A8 (real data) with the Start Session button.
/// For now: placeholder + a Start Session button so sessions can be tested.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const PlaceholderScreen('Home', showAppBar: false),
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          child: FilledButton(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.newSession),
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52)),
            child: const Text('Start Session'),
          ),
        ),
      ],
    );
  }
}
