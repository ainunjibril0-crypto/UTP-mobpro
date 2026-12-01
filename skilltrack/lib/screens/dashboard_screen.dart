import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/goal_provider.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';
import '../utils/goal_actions.dart';
import '../utils/responsive.dart';
import '../widgets/empty_state.dart';
import '../widgets/goal_card.dart';
import '../widgets/gradient_header.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_tile.dart';

/// Halaman utama: sapaan, ringkasan progres, dan target terbaru.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  /// Dipanggil untuk berpindah tab (0 Beranda, 1 Tambah, 2 Target, 3 Statistik).
  final ValueChanged<int> onNavigate;

  Future<void> _editName(BuildContext context, GoalProvider provider) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial: provider.userName),
    );
    if (name != null) provider.setUserName(name);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalProvider>();
    final theme = Theme.of(context);
    final h = Responsive.horizontalPadding(context);
    final recent = provider.recentGoals();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        GradientHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.bolt_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'SkillTrack',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Ubah nama',
                    onPressed: () => _editName(context, provider),
                    icon: const Icon(Icons.edit_outlined,
                        color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                '${Formatters.greeting()},',
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: Colors.white70),
              ),
              Text(
                provider.userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(24),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.18)),
                ),
                child: Row(
                  children: [
                    ProgressRing(
                      value: provider.averageProgress,
                      size: 76,
                      strokeWidth: 8,
                      color: Colors.white,
                      trackColor: Colors.white.withValues(alpha: 0.2),
                      child: Text(
                        Formatters.percent(provider.averageProgress),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Progres keseluruhan',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            provider.totalCount == 0
                                ? 'Belum ada target. Mulai dari satu skill.'
                                : '${provider.activeCount} target aktif, '
                                    '${provider.completedCount} selesai',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(h, 20, h, 0),
          child: Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.flag_rounded,
                  label: 'Target aktif',
                  value: '${provider.activeCount}',
                  color: AppColors.brightBlue,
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
                  icon: Icons.schedule_rounded,
                  label: 'Terlambat',
                  value: '${provider.overdueCount}',
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(h, 20, h, 8),
          child: SectionHeader(
            title: 'Target terbaru',
            actionLabel: recent.isEmpty ? null : 'Lihat semua',
            onAction: () => onNavigate(2),
          ),
        ),
        if (recent.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: EmptyState(
              icon: Icons.rocket_launch_rounded,
              title: 'Belum ada target',
              message: 'Tambahkan skill pertamamu dan mulai catat progresnya.',
              actionLabel: 'Tambah target',
              onAction: () => onNavigate(1),
            ),
          )
        else
          for (final goal in recent)
            Padding(
              padding: EdgeInsets.fromLTRB(h, 4, h, 8),
              child: GoalCard(
                goal: goal,
                onToggle: () => GoalActions.toggle(context, goal),
                onTap: () => GoalActions.openEdit(context, goal),
              ),
            ),
      ],
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nama panggilan'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 24,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(hintText: 'Masukkan namamu'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
