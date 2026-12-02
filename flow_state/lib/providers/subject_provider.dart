import 'package:flutter/foundation.dart';

import '../data/subject_repository.dart';
import '../models/subject.dart';

/// Holds the user's subjects for the Manage Subjects screen (FR-SET-04).
/// All database work goes through [SubjectRepository] (SRS 12.2).
///
/// add / edit return null on success, or a message to show the user.
class SubjectProvider extends ChangeNotifier {
  SubjectProvider(this._repo);

  final SubjectRepository _repo;

  String? _userId;
  List<Subject> _subjects = [];
  bool _loading = false;

  List<Subject> get subjects => List.unmodifiable(_subjects);
  bool get loading => _loading;

  /// Loads the subjects of [userId]. Call when the screen opens.
  Future<void> load(String userId) async {
    _userId = userId;
    _subjects = [];
    _loading = true;
    notifyListeners();
    _subjects = await _repo.getAll(userId);
    _loading = false;
    notifyListeners();
  }

  /// Null if [name] is fine, otherwise why not.
  /// [ignoreId] is the subject being renamed, so it may keep its own name.
  String? validateName(String name, {int? ignoreId}) {
    final clean = name.trim();
    if (clean.isEmpty) return 'Enter a subject name';
    if (clean.length > 40) return 'Keep it under 40 characters';
    final taken = _subjects.any(
      (s) => s.id != ignoreId && s.name.toLowerCase() == clean.toLowerCase(),
    );
    return taken ? 'You already have a subject with this name' : null;
  }

  Future<String?> add(String name, int color) async {
    final problem = validateName(name);
    if (problem != null) return problem;
    try {
      final saved = await _repo.insert(
        Subject(
          userId: _userId!,
          name: name,
          color: color,
          createdAt: DateTime.now(),
        ),
      );
      _subjects = [..._subjects, saved];
      notifyListeners();
      return null;
    } catch (_) {
      return 'Could not save the subject. Try again.';
    }
  }

  Future<String?> edit(Subject subject, String name, int color) async {
    final problem = validateName(name, ignoreId: subject.id);
    if (problem != null) return problem;
    try {
      final changed = subject.copyWith(name: name.trim(), color: color);
      await _repo.update(changed);
      _subjects = [
        for (final s in _subjects) s.id == subject.id ? changed : s,
      ];
      notifyListeners();
      return null;
    } catch (_) {
      return 'Could not save the subject. Try again.';
    }
  }

  /// How many sessions would be deleted along with this subject.
  Future<int> sessionCount(Subject subject) => _repo.countSessions(subject.id!);

  /// Deletes the subject and all its sessions. The screen asks first.
  Future<void> delete(Subject subject) async {
    await _repo.delete(subject.id!);
    _subjects = _subjects.where((s) => s.id != subject.id).toList();
    notifyListeners();
  }

  /// Called by the drag handle (ReorderableListView.onReorderItem), where
  /// [newIndex] is already the final position of the item.
  Future<void> reorder(int oldIndex, int newIndex) async {
    if (newIndex == oldIndex) return;
    final list = [..._subjects];
    list.insert(newIndex, list.removeAt(oldIndex));
    _subjects = list; // update the screen first so the drop feels instant
    notifyListeners();
    await _repo.reorder(list);
  }
}
