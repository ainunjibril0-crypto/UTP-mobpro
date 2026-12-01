import 'package:intl/intl.dart';

import '../models/skill_goal.dart';

/// Fungsi pemformatan teks tanggal, sapaan, dan persentase.
class Formatters {
  Formatters._();

  static String date(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);

  static String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  static String percent(double value) => '${(value * 100).round()}%';

  /// Teks status tenggat untuk sebuah target.
  static String deadline(SkillGoal goal) {
    if (goal.isCompleted) {
      final done = goal.completedAt ?? goal.targetDate;
      return 'Selesai ${date(done)}';
    }
    final days = goal.daysLeft;
    if (days < 0) return 'Terlambat ${-days} hari';
    if (days == 0) return 'Tenggat hari ini';
    if (days == 1) return 'Besok';
    return '$days hari lagi';
  }
}
