import 'package:flutter/foundation.dart';

import '../models/goal_enums.dart';
import '../models/skill_goal.dart';
import '../services/storage_service.dart';

/// Filter status pada halaman daftar target.
enum StatusFilter {
  all('Semua'),
  active('Aktif'),
  completed('Selesai');

  const StatusFilter(this.label);
  final String label;
}

/// Ringkasan statistik per kategori.
class CategoryStat {
  const CategoryStat({
    required this.category,
    required this.total,
    required this.completed,
    required this.averageProgress,
  });

  final GoalCategory category;
  final int total;
  final int completed;
  final double averageProgress;
}

/// State utama aplikasi: menyimpan daftar target, filter, dan statistik.
/// Setiap perubahan data otomatis disimpan lewat [StorageService].
class GoalProvider extends ChangeNotifier {
  GoalProvider(this._storage) {
    _goals = _storage.loadGoals();
    _userName = _storage.loadUserName();
  }

  final StorageService _storage;

  late List<SkillGoal> _goals;
  late String _userName;

  String _query = '';
  GoalCategory? _categoryFilter;
  StatusFilter _statusFilter = StatusFilter.all;

  // ---------------------------------------------------------------- getters
  String get userName => _userName;
  String get query => _query;
  GoalCategory? get categoryFilter => _categoryFilter;
  StatusFilter get statusFilter => _statusFilter;

  List<SkillGoal> get goals => List.unmodifiable(_goals);

  int get totalCount => _goals.length;
  int get completedCount => _goals.where((g) => g.isCompleted).length;
  int get activeCount => totalCount - completedCount;
  int get overdueCount => _goals.where((g) => g.isOverdue).length;

  /// Persentase target yang berhasil diselesaikan (0.0 - 1.0).
  double get completionRate =>
      totalCount == 0 ? 0 : completedCount / totalCount;

  /// Rata-rata progres seluruh target (0.0 - 1.0).
  double get averageProgress {
    if (_goals.isEmpty) return 0;
    final sum = _goals.fold<double>(0, (s, g) => s + g.progressValue);
    return sum / _goals.length;
  }

  /// Target terbaru berdasarkan waktu dibuat.
  List<SkillGoal> recentGoals({int limit = 5}) {
    final sorted = [..._goals]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList();
  }

  /// Daftar target setelah pencarian dan filter diterapkan.
  List<SkillGoal> get filteredGoals {
    final q = _query.trim().toLowerCase();
    final result = _goals.where((g) {
      if (_statusFilter == StatusFilter.active && g.isCompleted) return false;
      if (_statusFilter == StatusFilter.completed && !g.isCompleted) {
        return false;
      }
      if (_categoryFilter != null && g.category != _categoryFilter) {
        return false;
      }
      if (q.isNotEmpty) {
        final match = g.name.toLowerCase().contains(q) ||
            g.description.toLowerCase().contains(q) ||
            g.category.label.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).toList();

    result.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      return a.targetDate.compareTo(b.targetDate);
    });
    return result;
  }

  /// Statistik tiap kategori yang memiliki minimal satu target.
  List<CategoryStat> get categoryStats {
    final stats = <CategoryStat>[];
    for (final category in GoalCategory.values) {
      final items = _goals.where((g) => g.category == category).toList();
      if (items.isEmpty) continue;
      final done = items.where((g) => g.isCompleted).length;
      final avg =
          items.fold<double>(0, (s, g) => s + g.progressValue) / items.length;
      stats.add(CategoryStat(
        category: category,
        total: items.length,
        completed: done,
        averageProgress: avg,
      ));
    }
    return stats;
  }

  /// Jumlah target aktif untuk tiap prioritas.
  Map<GoalPriority, int> get activePriorityCount {
    final map = {for (final p in GoalPriority.values) p: 0};
    for (final g in _goals.where((g) => !g.isCompleted)) {
      map[g.priority] = (map[g.priority] ?? 0) + 1;
    }
    return map;
  }

  // ---------------------------------------------------------------- filters
  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setCategoryFilter(GoalCategory? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void setStatusFilter(StatusFilter filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  // ------------------------------------------------------------------- CRUD
  Future<void> addGoal(SkillGoal goal) async {
    _goals.insert(0, goal);
    notifyListeners();
    await _storage.saveGoals(_goals);
  }

  Future<void> updateGoal(SkillGoal updated) async {
    final index = _goals.indexWhere((g) => g.id == updated.id);
    if (index < 0) return;
    _goals[index] = updated;
    notifyListeners();
    await _storage.saveGoals(_goals);
  }

  Future<void> deleteGoal(String id) async {
    _goals.removeWhere((g) => g.id == id);
    notifyListeners();
    await _storage.saveGoals(_goals);
  }

  /// Mengembalikan target yang baru dihapus (fitur urungkan).
  Future<void> restoreGoal(SkillGoal goal) async {
    if (_goals.any((g) => g.id == goal.id)) return;
    _goals.add(goal);
    notifyListeners();
    await _storage.saveGoals(_goals);
  }

  /// Mengubah status selesai <-> aktif.
  Future<void> toggleComplete(String id) async {
    final index = _goals.indexWhere((g) => g.id == id);
    if (index < 0) return;
    final goal = _goals[index];
    _goals[index] = goal.isCompleted
        ? goal.copyWith(isCompleted: false, clearCompletedAt: true)
        : goal.copyWith(isCompleted: true, completedAt: DateTime.now());
    notifyListeners();
    await _storage.saveGoals(_goals);
  }

  Future<void> setUserName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _userName = trimmed;
    notifyListeners();
    await _storage.saveUserName(trimmed);
  }
}
