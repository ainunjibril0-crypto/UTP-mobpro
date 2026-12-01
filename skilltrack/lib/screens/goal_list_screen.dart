import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/goal_provider.dart';
import '../utils/goal_actions.dart';
import '../utils/responsive.dart';
import '../widgets/empty_state.dart';
import '../widgets/goal_card.dart';
import '../widgets/gradient_header.dart';
import '../models/goal_enums.dart';

/// Daftar semua target dengan pencarian, filter, tandai selesai, dan hapus.
class GoalListScreen extends StatefulWidget {
  const GoalListScreen({super.key, required this.onAddTap});

  final VoidCallback onAddTap;

  @override
  State<GoalListScreen> createState() => _GoalListScreenState();
}

class _GoalListScreenState extends State<GoalListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalProvider>();
    final theme = Theme.of(context);
    final h = Responsive.horizontalPadding(context);
    final goals = provider.filteredGoals;
    final hasFilter = provider.query.trim().isNotEmpty ||
        provider.categoryFilter != null ||
        provider.statusFilter != StatusFilter.all;

    return Column(
      children: [
        GradientHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daftar Target',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${provider.totalCount} target tersimpan',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: provider.setQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Cari skill, deskripsi, atau kategori',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: provider.query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            provider.setQuery('');
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(h, 14, h, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              children: [
                for (final f in StatusFilter.values)
                  ChoiceChip(
                    label: Text(f.label),
                    selected: provider.statusFilter == f,
                    onSelected: (_) => provider.setStatusFilter(f),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: h, vertical: 10),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('Semua kategori'),
                  selected: provider.categoryFilter == null,
                  onSelected: (_) => provider.setCategoryFilter(null),
                ),
              ),
              for (final c in GoalCategory.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(c.icon, size: 16, color: c.color),
                    label: Text(c.label),
                    selected: provider.categoryFilter == c,
                    onSelected: (selected) =>
                        provider.setCategoryFilter(selected ? c : null),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: goals.isEmpty
              ? (hasFilter
                  ? const EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Target tidak ditemukan',
                      message:
                          'Coba ubah kata kunci pencarian atau filter yang dipakai.',
                    )
                  : EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'Daftar masih kosong',
                      message: 'Target yang kamu tambahkan akan muncul di sini.',
                      actionLabel: 'Tambah target',
                      onAction: widget.onAddTap,
                    ))
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(h, 4, h, 24),
                  itemCount: goals.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final goal = goals[index];
                    return GoalCard(
                      key: ValueKey(goal.id),
                      goal: goal,
                      onToggle: () => GoalActions.toggle(context, goal),
                      onTap: () => GoalActions.openEdit(context, goal),
                      onDelete: () => GoalActions.confirmDelete(context, goal),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
