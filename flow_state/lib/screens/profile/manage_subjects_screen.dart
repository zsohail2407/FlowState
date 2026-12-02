import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/subject.dart';
import '../../providers/auth_provider.dart';
import '../../providers/subject_provider.dart';

/// Add, rename, delete and drag to reorder subjects (S14, FR-SET-04).
class ManageSubjectsScreen extends StatefulWidget {
  const ManageSubjectsScreen({super.key});

  @override
  State<ManageSubjectsScreen> createState() => _ManageSubjectsScreenState();
}

class _ManageSubjectsScreenState extends State<ManageSubjectsScreen> {
  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid != null) {
      // After the first frame, so we don't notify listeners while building.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<SubjectProvider>().load(uid);
      });
    }
  }

  Future<void> _openEditor([Subject? subject]) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _SubjectDialog(subject: subject),
    );
  }

  Future<void> _confirmDelete(Subject subject) async {
    final provider = context.read<SubjectProvider>();
    final count = await provider.sessionCount(subject);
    if (!mounted) return;

    final message = count == 0
        ? 'Delete "${subject.name}"?'
        : '$count session${count == 1 ? '' : 's'} use "${subject.name}". '
              'Deleting it will also delete '
              '${count == 1 ? 'that session' : 'those sessions'}. '
              'This cannot be undone.';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete subject?'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              count == 0 ? 'Delete' : 'Delete all',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) await provider.delete(subject);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SubjectProvider>();
    final subjects = provider.subjects;
    final text = Theme.of(context).textTheme;

    Widget body;
    if (provider.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (subjects.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.label_outline,
                  size: 48, color: AppColors.textHint),
              const SizedBox(height: 12),
              Text('No subjects yet', style: text.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Add the subjects you study, like Database Systems.',
                style: text.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    } else {
      body = ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: subjects.length,
        onReorderItem: provider.reorder,
        itemBuilder: (context, i) {
          final s = subjects[i];
          return Card(
            key: ValueKey(s.id),
            child: ListTile(
              leading: CircleAvatar(
                radius: 12,
                backgroundColor: Color(s.color),
              ),
              title: Text(s.name),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit ${s.name}',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _openEditor(s),
                  ),
                  IconButton(
                    tooltip: 'Delete ${s.name}',
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.error),
                    onPressed: () => _confirmDelete(s),
                  ),
                  ReorderableDragStartListener(
                    index: i,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.drag_handle,
                          color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Subjects')),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Add subject'),
      ),
    );
  }
}

/// Add (subject == null) or edit one subject: a name and a color.
class _SubjectDialog extends StatefulWidget {
  const _SubjectDialog({this.subject});

  final Subject? subject;

  @override
  State<_SubjectDialog> createState() => _SubjectDialogState();
}

class _SubjectDialogState extends State<_SubjectDialog> {
  late final TextEditingController _name;
  late int _color;
  String? _error;
  bool _saving = false;

  bool get _isEdit => widget.subject != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.subject?.name ?? '');
    _color = widget.subject?.color ?? AppColors.subjectPalette.first.toARGB32();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final provider = context.read<SubjectProvider>();
    setState(() => _saving = true);
    final error = _isEdit
        ? await provider.edit(widget.subject!, _name.text, _color)
        : await provider.add(_name.text, _color);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
    } else {
      setState(() {
        _error = error;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? 'Edit subject' : 'Add subject'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Name',
                errorText: _error,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in AppColors.subjectPalette)
                  Semantics(
                    button: true,
                    selected: c.toARGB32() == _color,
                    label: 'Color',
                    child: GestureDetector(
                      onTap: () => setState(() => _color = c.toARGB32()),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: c,
                        child: c.toARGB32() == _color
                            ? const Icon(Icons.check,
                                size: 18, color: AppColors.onAccent)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saving ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
