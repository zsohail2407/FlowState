import 'package:flutter/material.dart';

/// Temporary stand-in for a screen that has not been built yet.
/// The owner of the screen replaces its usage in `core/routes.dart`.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen(this.title, {super.key, this.showAppBar = true});

  final String title;

  /// Tab placeholders live inside the shell, which already has an app bar.
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final body = Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Coming soon', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
    if (!showAppBar) return body;
    return Scaffold(appBar: AppBar(title: Text(title)), body: body);
  }
}
