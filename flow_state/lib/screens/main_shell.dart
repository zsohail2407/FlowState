import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/routes.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/history_provider.dart';
import '../providers/stats_provider.dart';
import 'history/history_screen.dart';
import 'home/home_screen.dart';
import 'insights/insights_screen.dart';
import 'stats/stats_screen.dart';

/// Bottom navigation shell: Home, Stats, Insights, History.
/// The avatar (top right) opens Profile & Settings from any tab.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _titles = ['Home', 'Stats', 'Insights', 'History'];
  static const _statsTab = 1;
  static const _historyTab = 3;

  void _selectTab(int i) {
    setState(() => _index = i);
    // Reload Stats and History every time they are opened, so newly saved
    // sessions show.
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;
    if (i == _statsTab) context.read<StatsProvider>().load(uid);
    if (i == _historyTab) context.read<HistoryProvider>().load(uid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index],
            style: Theme.of(context).textTheme.headlineMedium),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.card,
                  border: Border.all(color: AppColors.cardBorder),
                ),
                // Becomes the user's initials once auth exists (Z5).
                child: const Icon(Icons.person_outline,
                    size: 20, color: AppColors.textPrimary),
              ),
            ),
          ),
        ],
      ),
      // IndexedStack keeps each tab's state when switching tabs.
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          StatsScreen(),
          InsightsScreen(),
          HistoryScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Stats'),
          NavigationDestination(
              icon: Icon(Icons.lightbulb_outline),
              selectedIcon: Icon(Icons.lightbulb),
              label: 'Insights'),
          NavigationDestination(
              icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}
