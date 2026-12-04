
import 'package:flutter/material.dart';

import '../models/task.dart';
import '../models/task_category.dart';
import '../repositories/task_repository.dart';

class TaskFormPage extends StatefulWidget {
  const TaskFormPage({
    super.key,
    this.task,
    required this.categories,
  });

  final Task? task;
  final List<TaskCategory> categories;

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _repo = TaskRepository();

  late final _titleC = TextEditingController(
    text: widget.task?.title,
  );

  late final _descC = TextEditingController(
    text: widget.task?.description,
  );

  late int? _categoryId =
      widget.task?.categoryId ??
      widget.categories.firstOrNull?.id;

  late Priority _priority =
      widget.task?.priority ?? Priority.medium;

  late DateTime? _dueDate = widget.task?.dueDate;

  bool get _modeEdit => widget.task != null;

  @override
  void dispose() {
    _titleC.dispose();
    _descC.dispose();
    super.dispose();
  }

  // Memilih tanggal tenggat.
  Future<void> _pilihTanggal() async {
    final now = DateTime.now();

    final hasil = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );

    if (hasil != null) {
      setState(() => _dueDate = hasil);
    }
  }

  // Menyimpan tugas ke SQLite.
  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final task = Task(
      id: widget.task?.id,
      categoryId: _categoryId!,
      title: _titleC.text.trim(),
      description: _descC.text.trim(),
      priority: _priority,
      dueDate: _dueDate,
      isCompleted: widget.task?.isCompleted ?? false,
      createdAt: widget.task?.createdAt ?? DateTime.now(),
    );

    if (_modeEdit) {
      await _repo.updateTask(task);
    } else {
      await _repo.insertTask(task);
    }

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _modeEdit ? 'Edit Tugas' : 'Tugas Baru',
        ),
      ),

      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleC,
              decoration: const InputDecoration(
                labelText: 'Judul',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty)
                      ? 'Judul wajib diisi'
                      : null,
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _descC,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi (opsional)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<int>(
              initialValue: _categoryId,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final c in widget.categories)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(c.name),
                  ),
              ],
              onChanged: (v) {
                setState(() => _categoryId = v);
              },
              validator: (v) =>
                  v == null ? 'Pilih kategori' : null,
            ),

            const SizedBox(height: 16),

            const Text('Prioritas'),
            const SizedBox(height: 8),

            SegmentedButton<Priority>(
              segments: [
                for (final p in Priority.values)
                  ButtonSegment(
                    value: p,
                    label: Text(p.label),
                  ),
              ],
              selected: {_priority},
              onSelectionChanged: (s) {
                setState(() => _priority = s.first);
              },
            ),

            const SizedBox(height: 8),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text(
                _dueDate == null
                    ? 'Pilih tenggat (opsional)'
                    : 'Tenggat: ${formatTanggal(_dueDate!)}',
              ),
              trailing: _dueDate == null
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() => _dueDate = null);
                      },
                    ),
              onTap: _pilihTanggal,
            ),

            const SizedBox(height: 16),

            FilledButton.icon(
              onPressed: _simpan,
              icon: const Icon(Icons.save),
              label: Text(
                _modeEdit
                    ? 'Simpan Perubahan'
                    : 'Simpan',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
