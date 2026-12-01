import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/subject_repository.dart';
import '../../models/subject.dart';
import '../../providers/auth_provider.dart';
import '../../providers/session_provider.dart';

/// S6 New Session: pick a subject, optional goal, a length, then Begin Focus.
class NewSessionScreen extends StatefulWidget {
  const NewSessionScreen({super.key, this.subjectRepository});

  /// Tests can pass a fake; the app uses the real one.
  final SubjectRepository? subjectRepository;

  @override
  State<NewSessionScreen> createState() => _NewSessionScreenState();
}

class _NewSessionScreenState extends State<NewSessionScreen> {
  // colors given to new subjects, in turn
  static const _palette = [
    0xFFA9C7E9,
    0xFFA8D8C8,
    0xFFE8C27A,
    0xFFE88A80,
    0xFFC3A9E9,
    0xFF8FD3E8,
  ];
  static const _lengths = [25, 45, 60];

  late final SubjectRepository _subjectRepo;
  final _typedSubject = TextEditingController();
  final _goal = TextEditingController();
  final _customMinutes = TextEditingController();

  List<Subject> _subjects = [];
  Subject? _picked;
  int _minutes = AppConstants.defaultSessionMinutes;
  bool _custom = false;
  bool _loading = true;
  bool _starting = false;

  String get _userId => context.read<AuthProvider>().user?.uid ?? 'guest';

  bool get _hasSubject =>
      _picked != null || _typedSubject.text.trim().isNotEmpty;

  /// The chosen length, or null if the custom value is not 5–180.
  int? get _chosenMinutes {
    if (!_custom) return _minutes;
    final m = int.tryParse(_customMinutes.text.trim());
    if (m == null || m < 5 || m > 180) return null;
    return m;
  }

  @override
  void initState() {
    super.initState();
    _subjectRepo = widget.subjectRepository ?? SubjectRepository();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    try {
      final list = await _subjectRepo.getAll(_userId);
      if (!mounted) return;
      setState(() {
        _subjects = list;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _typedSubject.dispose();
    _goal.dispose();
    _customMinutes.dispose();
    super.dispose();
  }

  Future<void> _begin() async {
    final minutes = _chosenMinutes;
    if (minutes == null) return;
    setState(() => _starting = true);

    // a typed name is saved as a new subject (FR-NEW-01)
    final subject = _picked ??
        await _subjectRepo.findOrCreate(
          userId: _userId,
          name: _typedSubject.text,
          color: _palette[_subjects.length % _palette.length],
        );

    if (!mounted) return;
    // F4: start the session, F3: open the Active Session screen
    context.read<SessionProvider>().start(
      userId: _userId,
      subject: subject,
      plannedMinutes: minutes,
      goal: _goal.text,
    );
    Navigator.pushReplacementNamed(context, AppRoutes.activeSession);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final canBegin = _hasSubject && _chosenMinutes != null && !_starting;

    return Scaffold(
      appBar: AppBar(title: const Text('New Session')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Subject', style: text.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in _subjects)
                      ChoiceChip(
                        label: Text(s.name),
                        avatar: CircleAvatar(
                            backgroundColor: Color(s.color), radius: 6),
                        selected: _picked?.id == s.id,
                        onSelected: (_) => setState(() {
                          _picked = s;
                          _typedSubject.clear();
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('subjectField'),
                  controller: _typedSubject,
                  decoration: InputDecoration(
                    hintText: _subjects.isEmpty
                        ? 'Type a subject, e.g. DSA'
                        : 'Or type a new subject',
                  ),
                  onChanged: (_) => setState(() => _picked = null),
                ),
                const SizedBox(height: 24),
                Text('Goal (optional)', style: text.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _goal,
                  maxLength: 100,
                  decoration:
                      const InputDecoration(hintText: 'Revise chapter 3'),
                ),
                const SizedBox(height: 16),
                Text('Length', style: text.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in _lengths)
                      ChoiceChip(
                        label: Text('$m min'),
                        selected: !_custom && _minutes == m,
                        onSelected: (_) => setState(() {
                          _minutes = m;
                          _custom = false;
                        }),
                      ),
                    ChoiceChip(
                      label: const Text('Custom'),
                      selected: _custom,
                      onSelected: (_) => setState(() => _custom = true),
                    ),
                  ],
                ),
                if (_custom) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _customMinutes,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Minutes (5–180)',
                      errorText: _customMinutes.text.isNotEmpty &&
                              _chosenMinutes == null
                          ? 'Enter 5 to 180 minutes'
                          : null,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
                const SizedBox(height: 32),
                FilledButton(
                  key: const Key('beginFocusButton'),
                  // disabled until a subject is chosen (FR-NEW-06)
                  onPressed: canBegin ? _begin : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.onAccent,
                  ),
                  child: _starting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Begin Focus'),
                ),
              ],
            ),
    );
  }
}
