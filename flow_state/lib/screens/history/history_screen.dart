import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../models/focus_session.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';

/// History tab (A4): past sessions grouped by day, newest first.
/// Swipe left to delete with Undo (FR-HIST-04), pull down to refresh,
/// tap a row for Session Detail (FR-HIST-03).
///
/// The list is loaded by MainShell each time this tab is opened.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _reload(BuildContext context) async {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid != null) await context.read<HistoryProvider>().load(uid);
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();

    if (history.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (history.error != null && history.sessions.isEmpty) {
      return _Message(
        icon: Icons.error_outline,
        text: history.error!,
        onRetry: () => _reload(context),
      );
    }
    if (history.sessions.isEmpty) {
      return const _Message(
        icon: Icons.history,
        text: 'No sessions yet — start your first one.',
      );
    }

    final items = _groupByDay(history.sessions);
    return RefreshIndicator(
      onRefresh: () => _reload(context),
      // builder only builds the rows on screen, so long lists stay smooth
      // (NFR-02).
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          if (item is String) return _DayHeader(item);
          return _SessionRow(session: item as FocusSession);
        },
      ),
    );
  }

  /// Turns [newest, …] sessions into ["Today", s1, s2, "Yesterday", s3, …]:
  /// a day label (String) before the first session of each day.
  static List<Object> _groupByDay(List<FocusSession> sessions) {
    final items = <Object>[];
    String? lastLabel;
    for (final s in sessions) {
      final label = dayLabel(s.startedAt, DateTime.now());
      if (label != lastLabel) {
        items.add(label);
        lastLabel = label;
      }
      items.add(s);
    }
    return items;
  }

  /// "Today", "Yesterday", or "Mon 24 Nov".
  static String dayLabel(DateTime date, DateTime now) {
    final day = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    final daysAgo = today.difference(day).inDays;
    if (daysAgo == 0) return 'Today';
    if (daysAgo == 1) return 'Yesterday';
    return Formatters.dayDate(date);
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

/// One session. Swipe left to delete.
class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});

  final FocusSession session;

  void _onSwiped(BuildContext context) {
    final history = context.read<HistoryProvider>();
    final index = history.removeLocally(session);

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final snackBar = messenger.showSnackBar(
      SnackBar(
        content: const Text('Session deleted'),
        duration: const Duration(seconds: 4),
        // Snackbars with an action stay open forever unless told otherwise.
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: () {}),
      ),
    );
    // When the snackbar goes away: Undo tapped -> put it back,
    // anything else (timeout, another swipe) -> delete for real.
    snackBar.closed.then((reason) {
      if (reason == SnackBarClosedReason.action) {
        history.undoRemove(session, index);
      } else {
        history.deleteForever(session);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final subject = context.read<HistoryProvider>().subjectOf(session);
    final text = Theme.of(context).textTheme;
    final score = session.focusScore ?? 0;
    final length = Formatters.shortDuration(
      Duration(seconds: session.activeSeconds),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey(session.id),
        direction: DismissDirection.endToStart, // swipe left only
        onDismissed: (_) => _onSwiped(context),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          ),
          child: const Icon(Icons.delete_outline, color: AppColors.error),
        ),
        child: Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.sessionDetail,
              arguments: session.id,
            ),
            leading: CircleAvatar(
              radius: 6,
              backgroundColor: Color(subject?.color ?? 0xFF6B7280),
            ),
            title: Text(
              subject?.name ?? 'Deleted subject',
              style: text.titleMedium,
            ),
            subtitle: Text(
              '${Formatters.time(session.startedAt)} · $length',
              style: text.bodyMedium,
            ),
            trailing: Text(
              '$score',
              style: text.titleLarge?.copyWith(color: scoreColor(score)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Centered icon + text, for the empty and error states.
class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              TextButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          ],
        ),
      ),
    );
  }
}
