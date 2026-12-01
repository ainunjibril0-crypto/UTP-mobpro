import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/goal_enums.dart';
import '../providers/goal_provider.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';
import '../utils/responsive.dart';
import '../widgets/empty_state.dart';
import '../widgets/gradient_header.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_tile.dart';

/// Statistik: jumlah target, persentase keberhasilan, dan progres per kategori.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key, required this.onAddTap});

  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalProvider>();
    final theme = Theme.of(context);
    final h = Responsive.horizontalPadding(context);
    final stats = provider.categoryStats;
    final priorities = provider.activePriorityCount;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        GradientHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Statistik',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pantau perkembangan skill-mu.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        if (provider.totalCount == 0)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: EmptyState(
              icon: Icons.insights_rounded,
              title: 'Belum ada data statistik',
              message: 'Tambahkan target agar progresmu bisa dianalisis.',
              actionLabel: 'Tambah target',
              onAction: onAddTap,
            ),
          )
        else ...[
          Padding(
            padding: EdgeInsets.fromLTRB(h, 20, h, 0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    ProgressRing(
                      value: provider.completionRate,
                      size: 96,
                      strokeWidth: 10,
                      color: AppColors.accent,
                      child: Text(
                        Formatters.percent(provider.completionRate),
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tingkat keberhasilan',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${provider.completedCount} dari '
                            '${provider.totalCount} target telah diselesaikan.',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(h, 12, h, 0),
            child: Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.layers_rounded,
                    label: 'Total',
                    value: '${provider.totalCount}',
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    icon: Icons.check_circle_rounded,
                    label: 'Selesai',
                    value: '${provider.completedCount}',
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    icon: Icons.flag_rounded,
                    label: 'Aktif',
                    value: '${provider.activeCount}',
                    color: AppColors.brightBlue,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(h, 12, h, 0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Rata-rata progres pengembangan skill',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          Formatters.percent(provider.averageProgress),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: provider.averageProgress,
                        minHeight: 10,
                        color: AppColors.accent,
                        backgroundColor:
                            AppColors.accent.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(h, 20, h, 8),
            child: const SectionHeader(title: 'Progres per kategori'),
          ),
          for (final s in stats)
            Padding(
              padding: EdgeInsets.fromLTRB(h, 0, h, 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: s.category.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(s.category.icon,
                            color: s.category.color, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    s.category.label,
                                    style: theme.textTheme.titleSmall
                                        ?.copyWith(
                                            fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Text(
                                  '${s.completed}/${s.total} selesai',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.textMuted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: s.averageProgress,
                                minHeight: 8,
                                color: s.category.color,
                                backgroundColor:
                                    s.category.color.withValues(alpha: 0.14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        Formatters.percent(s.averageProgress),
                        style: theme.textTheme.labelLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(h, 12, h, 8),
            child: const SectionHeader(title: 'Prioritas target aktif'),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: h),
            child: Row(
              children: [
                for (final p in GoalPriority.values) ...[
                  Expanded(
                    child: StatTile(
                      icon: p.icon,
                      label: p.label,
                      value: '${priorities[p] ?? 0}',
                      color: p.color,
                    ),
                  ),
                  if (p != GoalPriority.values.last) const SizedBox(width: 12),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
