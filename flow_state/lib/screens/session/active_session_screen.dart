import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../providers/session_provider.dart';

/// S7 Active Session (F3): countdown ring, Pause/Resume, End.
class ActiveSessionScreen extends StatefulWidget {
  const ActiveSessionScreen({super.key});

  @override
  State<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends State<ActiveSessionScreen> {
  Timer? _ticker;
  bool _ending = false;

  SessionProvider get _session => context.read<SessionProvider>();

  @override
  void initState() {
    super.initState();
    // the timer only REDRAWS the screen every second;
    // the time itself comes from timestamps in the provider (SRS 7.1)
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    WakelockPlus.enable().catchError((_) {}); // keep screen on (FR-ACT-08)
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    if (_session.isTimeUp) {
      _end(); // countdown reached 0 (FR-ACT-06)
    } else {
      setState(() {});
    }
  }

  void _end() {
    if (_ending) return;
    _ending = true;
    _ticker?.cancel();
    final t = _session.finish();
    _session.reset();

    // F6 will save the session and F7 will open Summary here.
    // For now: show how long it was and go back Home.
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Session ended: ${Formatters.clock(t)} focused')));
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (_) => false);
  }

  void _showHoldHint() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
          const SnackBar(content: Text('Hold the End button to finish')));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SessionProvider>();
    final text = Theme.of(context).textTheme;

    if (!s.hasSession && !_ending) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('No session is running.')),
      );
    }

    // back button is blocked during a session (SRS 5.2)
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showHoldHint();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 24),
                Text(s.subjectName, style: text.headlineMedium),
                if (s.goal != null) ...[
                  const SizedBox(height: 4),
                  Text(s.goal!, style: text.bodyMedium),
                ],
                const Spacer(),
                // countdown ring that empties as time passes (FR-ACT-01)
                SizedBox(
                  width: 260,
                  height: 260,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: s.progressLeft.clamp(0.0, 1.0),
                          strokeWidth: 12,
                          backgroundColor: AppColors.cardBorder,
                          color: AppColors.accent,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(Formatters.clock(s.remaining),
                              style: text.displayMedium),
                          if (s.isPaused)
                            Text('Paused', style: text.bodyMedium),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // F5 will count real interruptions
                Text('Interruptions: 0', style: text.titleMedium),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: s.isPaused ? s.resume : s.pause,
                        style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52)),
                        child: Text(s.isPaused ? 'Resume' : 'Pause'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      // tap shows a hint, long press ends (FR-ACT-05).
                      // F8 adds the filling progress indicator.
                      child: OutlinedButton(
                        onPressed: _showHoldHint,
                        onLongPress: _end,
                        style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52)),
                        child: const Text('Hold to End'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
