
import 'package:flutter/material.dart';

class TaskCategory {
  const TaskCategory({
    this.id,
    required this.name,
    required this.colorHex,
  });

  final int? id;
  final String name;
  final String colorHex;

  Color get color =>
      Color(
        int.parse(colorHex.substring(1), radix: 16) |
            0xFF000000,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'color_hex': colorHex,
      };

  factory TaskCategory.fromMap(
    Map<String, dynamic> m,
  ) =>
      TaskCategory(
        id: m['id'] as int,
        name: m['name'] as String,
        colorHex: m['color_hex'] as String,
      );
}
