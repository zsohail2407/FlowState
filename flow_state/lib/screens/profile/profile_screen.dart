import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/demo_seeder.dart';
import '../../providers/auth_provider.dart';

/// Profile & Settings. Z6 added the account card and Log out.
/// Z8 adds default length, theme and Manage Subjects below.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogOut(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to see your data.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    // On success the app routes to Login by itself (see AuthRouter).
    if (confirmed == true) await auth.signOut();
  }

  /// Debug builds only (A10): fills this account with demo sessions.
  Future<void> _loadDemoData(BuildContext context) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final added = await DemoSeeder().seed(user.uid);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          added == 0
              ? 'This account already has sessions. Use a new account.'
              : 'Added $added demo sessions.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final text = Theme.of(context).textTheme;
    final name = (user?.name.isNotEmpty ?? false) ? user!.name : 'FlowState user';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.iconBox,
                    child: Text(
                      name.characters.first.toUpperCase(),
                      style: text.titleLarge?.copyWith(color: AppColors.accent),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: text.titleLarge),
                        if (user != null && user.email.isNotEmpty)
                          Text(user.email, style: text.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.label_outline),
              title: const Text('Manage subjects'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.manageSubjects),
            ),
          ),
          // kDebugMode is false in release builds, so users never see this.
          if (kDebugMode) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => _loadDemoData(context),
              icon: const Icon(Icons.science_outlined),
              label: const Text('Load demo data (debug)'),
            ),
          ],
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () => _confirmLogOut(context),
            icon: const Icon(Icons.logout, color: AppColors.error),
            label: const Text('Log out',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
