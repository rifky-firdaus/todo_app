
import 'package:flutter/material.dart';

import '../models/task.dart';
import '../models/task_category.dart';
import '../repositories/category_repository.dart';
import '../repositories/task_repository.dart';
import 'dashboard_page.dart';
import 'task_form_page.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final _taskRepo = TaskRepository();
  final _catRepo = CategoryRepository();

  List<TaskCategory> _categories = [];
  Map<int, int> _pending = {};
  List<Task> _tasks = [];

  bool _loading = true;

  // Filter dan pengurutan.
  int? _fCategory;
  Priority? _fPriority;
  bool? _fCompleted;
  String _keyword = '';
  TaskSort _sort = TaskSort.dueDate;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final hasil = await Future.wait([
      _catRepo.getAll(),
      _catRepo.countPending(),
      _taskRepo.getTasks(
        categoryId: _fCategory,
        priority: _fPriority,
        completed: _fCompleted,
        keyword: _keyword,
        sort: _sort,
      ),
    ]);

    if (!mounted) return;

    setState(() {
      _categories = hasil[0] as List<TaskCategory>;
      _pending = hasil[1] as Map<int, int>;
      _tasks = hasil[2] as List<Task>;
      _loading = false;
    });
  }

  Future<bool?> _konfirmasi(String judul, String isi) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Future<void> _bukaForm([Task? task]) async {
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormPage(
          task: task,
          categories: _categories,
        ),
      ),
    );

    if (berubah == true) _load();
  }

  Future<void> _hapusKategori(TaskCategory c) async {
    final jumlah = _tasks
        .where((t) => t.categoryId == c.id)
        .length;

    final yakin = await _konfirmasi(
      'Hapus kategori ${c.name}?',
      'Kategori dan $jumlah tugas di dalamnya akan dihapus.',
    );

    if (yakin != true) return;

    await _catRepo.deleteWithTasks(c.id!);

    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas Saya'),
        actions: [
          IconButton(
            tooltip: 'Dashboard',
            icon: const Icon(Icons.insights),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DashboardPage(),
                ),
              );
              _load();
            },
          ),

          PopupMenuButton<TaskSort>(
            tooltip: 'Urutkan',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (s) {
              setState(() => _sort = s);
              _load();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: TaskSort.dueDate,
                child: Text('Tenggat terdekat'),
              ),
              PopupMenuItem(
                value: TaskSort.priority,
                child: Text('Prioritas tertinggi'),
              ),
              PopupMenuItem(
                value: TaskSort.createdAt,
                child: Text('Terbaru dibuat'),
              ),
            ],
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _categories.isEmpty ? null : () => _bukaForm(),
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          _filterBar(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : CustomScrollView(
                    slivers: _groups(),
                  ),
          ),
        ],
      ),
    );
  }

  // Bagian pencarian dan filter.
  Widget _filterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Cari judul atau deskripsi',
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onChanged: (v) {
              _keyword = v;
              _load();
            },
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                DropdownButton<int?>(
                  value: _fCategory,
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Semua kategori'),
                    ),
                    for (final c in _categories)
                      DropdownMenuItem<int?>(
                        value: c.id,
                        child: Text(c.name),
                      ),
                  ],
                  onChanged: (v) {
                    setState(() => _fCategory = v);
                    _load();
                  },
                ),

                const SizedBox(width: 12),

                DropdownButton<Priority?>(
                  value: _fPriority,
                  items: [
                    const DropdownMenuItem<Priority?>(
                      value: null,
                      child: Text('Semua prioritas'),
                    ),
                    for (final p in Priority.values)
                      DropdownMenuItem<Priority?>(
                        value: p,
                        child: Text(p.label),
                      ),
                  ],
                  onChanged: (v) {
                    setState(() => _fPriority = v);
                    _load();
                  },
                ),

                const SizedBox(width: 12),

                DropdownButton<bool?>(
                  value: _fCompleted,
                  items: const [
                    DropdownMenuItem<bool?>(
                      value: null,
                      child: Text('Semua status'),
                    ),
                    DropdownMenuItem<bool?>(
                      value: false,
                      child: Text('Belum'),
                    ),
                    DropdownMenuItem<bool?>(
                      value: true,
                      child: Text('Selesai'),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() => _fCompleted = v);
                    _load();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Mengelompokkan tugas berdasarkan kategori.
  List<Widget> _groups() {
    final slivers = <Widget>[];

    for (final c in _categories) {
      final items = _tasks
          .where((t) => t.categoryId == c.id)
          .toList();

      if (items.isEmpty) continue;

      slivers.add(
        SliverToBoxAdapter(
          child: _header(c),
        ),
      );

      slivers.add(
        SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, i) => _taskTile(items[i]),
        ),
      );
    }

    if (slivers.isEmpty) {
      slivers.add(
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Text('Tidak ada tugas'),
          ),
        ),
      );
    }

    slivers.add(
      const SliverToBoxAdapter(
        child: SizedBox(height: 88),
      ),
    );

    return slivers;
  }

  // Judul kategori dan badge jumlah tugas belum selesai.
  Widget _header(TaskCategory c) {
    final belum = _pending[c.id] ?? 0;

    return ListTile(
      dense: true,
      leading: CircleAvatar(
        radius: 8,
        backgroundColor: c.color,
      ),
      title: Text(
        c.name,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      trailing: Badge.count(
        count: belum,
        isLabelVisible: belum > 0,
      ),
      onLongPress: () => _hapusKategori(c),
    );
  }

  // Tampilan setiap tugas.
  Widget _taskTile(Task t) {
    final tenggat = t.dueDate == null
        ? 'Tanpa tenggat'
        : 'Tenggat ${formatTanggal(t.dueDate!)}';

    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,

      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),

      confirmDismiss: (_) => _konfirmasi(
        'Hapus tugas?',
        '"${t.title}" akan dihapus.',
      ),

      onDismissed: (_) async {
        // Hapus dari tampilan terlebih dahulu.
        setState(() => _tasks.remove(t));

        await _taskRepo.deleteTask(t.id!);
        _load();
      },

      child: ListTile(
        leading: Checkbox(
          value: t.isCompleted,
          onChanged: (_) async {
            await _taskRepo.toggleComplete(t);
            _load();
          },
        ),

        title: Text(
          t.title,
          style: TextStyle(
            decoration: t.isCompleted
                ? TextDecoration.lineThrough
                : null,
          ),
        ),

        subtitle: Text(
          t.isOverdue
              ? '$tenggat · TERLAMBAT'
              : tenggat,
          style: TextStyle(
            color: t.isOverdue ? Colors.red : null,
          ),
        ),

        trailing: Chip(
          label: Text(t.priority.label),
          side: BorderSide(color: t.priority.color),
          visualDensity: VisualDensity.compact,
        ),

        onTap: () => _bukaForm(t),
      ),
    );
  }
}
