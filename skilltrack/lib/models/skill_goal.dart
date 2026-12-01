import 'goal_enums.dart';

/// Mengembalikan tanggal tanpa komponen jam/menit/detik.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Model data satu target belajar / skill.
class SkillGoal {
  const SkillGoal({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.priority,
    required this.targetDate,
    required this.createdAt,
    this.isCompleted = false,
    this.completedAt,
    this.progress = 0,
  });

  final String id;
  final String name;
  final String description;
  final GoalCategory category;
  final GoalPriority priority;
  final DateTime targetDate;
  final DateTime createdAt;
  final bool isCompleted;
  final DateTime? completedAt;

  /// Progres manual 0-100 yang diatur pengguna.
  final int progress;

  /// Nilai progres 0.0 - 1.0. Target selesai selalu dianggap 100%.
  double get progressValue => isCompleted ? 1.0 : progress / 100;

  /// Sisa hari menuju tenggat (negatif bila sudah lewat).
  int get daysLeft =>
      dateOnly(targetDate).difference(dateOnly(DateTime.now())).inDays;

  bool get isOverdue => !isCompleted && daysLeft < 0;

  SkillGoal copyWith({
    String? name,
    String? description,
    GoalCategory? category,
    GoalPriority? priority,
    DateTime? targetDate,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    int? progress,
  }) {
    return SkillGoal(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      targetDate: targetDate ?? this.targetDate,
      createdAt: createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      progress: progress ?? this.progress,
    );
  }

  /// Konversi ke Map agar dapat disimpan sebagai JSON.
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category.name,
        'priority': priority.name,
        'targetDate': targetDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'isCompleted': isCompleted,
        'completedAt': completedAt?.toIso8601String(),
        'progress': progress,
      };

  /// Membuat objek dari Map hasil decode JSON.
  factory SkillGoal.fromMap(Map<String, dynamic> map) {
    return SkillGoal(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: GoalCategory.fromName(map['category'] as String?),
      priority: GoalPriority.fromName(map['priority'] as String?),
      targetDate: DateTime.parse(map['targetDate'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
      isCompleted: map['isCompleted'] as bool? ?? false,
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'] as String)
          : null,
      progress: (map['progress'] as num?)?.toInt() ?? 0,
    );
  }
}
