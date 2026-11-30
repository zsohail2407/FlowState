import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/session_provider.dart';
import '../../services/focus_score_calculator.dart';
import '../../widgets/score_ring.dart';

/// S8 Summary (F7): score ring, message, numbers, note, Done.
class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// Done: saves the note and goes Home (FR-SUM-05).
  Future<void> _done() async {
    setState(() => _saving = true);
    await context.read<SessionProvider>().saveNote(_note.text);
    if (!mounted) return;
    // clears the stack, so Back can't reopen the finished session
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<SessionProvider>();
    final s = provider.lastFinished;
    final text = Theme.of(context).textTheme;

    if (s == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('No finished session.')),
      );
    }

    final score = s.focusScore ?? 0;
    final fullName = context.read<AuthProvider>().user?.name ?? '';
    final firstName =
        fullName.trim().isEmpty ? 'you' : fullName.trim().split(' ').first;

    return PopScope(
      canPop: false, // use Done to leave
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(provider.lastSubjectName,
                  textAlign: TextAlign.center, style: text.titleMedium),
              const SizedBox(height: 24),
              Center(child: ScoreRing(score: score)),
              const SizedBox(height: 16),
              // message based on the score band (FR-SUM-02)
              Text(
                FocusScoreCalculator.message(score, firstName),
                textAlign: TextAlign.center,
                style: text.headlineSmall,
              ),
              const SizedBox(height: 24),
              // numbers (FR-SUM-03)
              _row('Focus time', _minutes(s.focusedSeconds)),
              _row('Interruptions', '${s.interruptionCount}'),
              _row('Best streak', _minutes(s.longestStreakSeconds)),
              _row('Time away', _minutes(s.distractionSeconds)),
              const SizedBox(height: 24),
              // optional note (FR-SUM-04)
              TextField(
                controller: _note,
                maxLength: 300,
                maxLines: 3,
                decoration:
                    const InputDecoration(hintText: 'A note for future you'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _done,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.onAccent,
                ),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Under 1 min shows mm:ss, otherwise "12 min" / "1h 5m".
  String _minutes(int seconds) {
    final d = Duration(seconds: seconds);
    return d.inMinutes < 1 ? Formatters.clock(d) : Formatters.shortDuration(d);
  }

  Widget _row(String label, String value) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: text.bodyLarge),
          const Spacer(),
          Text(value, style: text.titleMedium),
        ],
      ),
    );
  }
}
