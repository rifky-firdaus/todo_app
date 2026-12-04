
import 'package:flutter/material.dart';

enum Priority {
  low('Rendah', Colors.green),
  medium('Sedang', Colors.orange),
  high('Tinggi', Colors.red);

  const Priority(this.label, this.color);

  final String label;
  final Color color;
}

/// Format tanggal dd/MM/yyyy.
String formatTanggal(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/${d.year}';

class Task {
  const Task({
    this.id,
    required this.categoryId,
    required this.title,
    this.description = '',
    this.priority = Priority.medium,
    this.dueDate,
    this.isCompleted = false,
    required this.createdAt,
  });

  final int? id;
  final int categoryId;
  final String title;
  final String description;
  final Priority priority;
  final DateTime? dueDate;
  final bool isCompleted;
  final DateTime createdAt;

  /// Terlambat jika belum selesai dan tenggat sebelum hari ini.
  bool get isOverdue {
    if (isCompleted || dueDate == null) {
      return false;
    }

    final now = DateTime.now();

    return dueDate!.isBefore(
      DateTime(now.year, now.month, now.day),
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'category_id': categoryId,
        'title': title,
        'description': description,
        'priority': priority.index,
        'due_date':
            dueDate?.toIso8601String().substring(0, 10),
        'is_completed': isCompleted ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory Task.fromMap(Map<String, dynamic> m) =>
      Task(
        id: m['id'] as int,
        categoryId: m['category_id'] as int,
        title: m['title'] as String,
        description: m['description'] as String,
        priority: Priority.values[m['priority'] as int],
        dueDate: m['due_date'] == null
            ? null
            : DateTime.parse(m['due_date'] as String),
        isCompleted: (m['is_completed'] as int) == 1,
        createdAt:
            DateTime.parse(m['created_at'] as String),
      );
}
