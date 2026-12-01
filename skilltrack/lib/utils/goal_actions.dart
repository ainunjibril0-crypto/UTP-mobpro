import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/skill_goal.dart';
import '../providers/goal_provider.dart';
import '../screens/goal_form_screen.dart';
import 'app_colors.dart';

/// Aksi bersama (tandai selesai, hapus, edit) yang dipakai
/// oleh Dashboard maupun halaman Daftar Target.
class GoalActions {
  GoalActions._();

  static void toggle(BuildContext context, SkillGoal goal) {
    final provider = context.read<GoalProvider>();
    final messenger = ScaffoldMessenger.of(context);
    provider.toggleComplete(goal.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(goal.isCompleted
            ? 'Target dikembalikan ke aktif'
            : 'Target "${goal.name}" selesai'),
      ));
  }

  static Future<void> confirmDelete(
      BuildContext context, SkillGoal goal) async {
    final provider = context.read<GoalProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus target?'),
        content: Text('Target "${goal.name}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(96, 44),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await provider.deleteGoal(goal.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text('Target dihapus'),
        action: SnackBarAction(
          label: 'Urungkan',
          textColor: Colors.white,
          onPressed: () => provider.restoreGoal(goal),
        ),
      ));
  }

  static void openEdit(BuildContext context, SkillGoal goal) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => GoalFormScreen(goal: goal)),
    );
  }
}
