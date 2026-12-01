import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

/// Kategori skill beserta label, ikon, dan warna khasnya.
enum GoalCategory {
  programming('Pemrograman', Icons.code_rounded, Color(0xFF3B82F6)),
  design('Desain', Icons.palette_rounded, Color(0xFFEC4899)),
  language('Bahasa', Icons.translate_rounded, Color(0xFF14B8A6)),
  business('Bisnis', Icons.trending_up_rounded, Color(0xFFF59E0B)),
  creative('Musik & Seni', Icons.music_note_rounded, Color(0xFF8B5CF6)),
  other('Lainnya', Icons.auto_awesome_rounded, Color(0xFF64748B));

  const GoalCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static GoalCategory fromName(String? name) {
    return GoalCategory.values.firstWhere(
      (e) => e.name == name,
      orElse: () => GoalCategory.other,
    );
  }
}

/// Tingkat prioritas target.
enum GoalPriority {
  low('Rendah', Icons.arrow_downward_rounded, AppColors.brightBlue),
  medium('Sedang', Icons.drag_handle_rounded, AppColors.warning),
  high('Tinggi', Icons.arrow_upward_rounded, AppColors.danger);

  const GoalPriority(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static GoalPriority fromName(String? name) {
    return GoalPriority.values.firstWhere(
      (e) => e.name == name,
      orElse: () => GoalPriority.medium,
    );
  }
}
