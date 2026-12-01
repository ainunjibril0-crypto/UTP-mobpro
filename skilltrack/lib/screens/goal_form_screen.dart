import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/goal_enums.dart';
import '../models/skill_goal.dart';
import '../providers/goal_provider.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';
import '../utils/responsive.dart';
import '../widgets/gradient_header.dart';

/// Form untuk menambah target (sebagai tab) atau mengedit target
/// (dibuka sebagai halaman baru bila [goal] diisi).
class GoalFormScreen extends StatefulWidget {
  const GoalFormScreen({super.key, this.goal, this.onSaved});

  final SkillGoal? goal;
  final VoidCallback? onSaved;

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late GoalCategory _category;
  late GoalPriority _priority;
  late DateTime _targetDate;
  late double _progress;

  bool get _isEditing => widget.goal != null;

  @override
  void initState() {
    super.initState();
    final g = widget.goal;
    _nameController = TextEditingController(text: g?.name ?? '');
    _descController = TextEditingController(text: g?.description ?? '');
    _category = g?.category ?? GoalCategory.programming;
    _priority = g?.priority ?? GoalPriority.medium;
    _targetDate = g?.targetDate ??
        dateOnly(DateTime.now().add(const Duration(days: 7)));
    _progress = (g?.progress ?? 0).toDouble();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final first = _targetDate.isBefore(today) ? dateOnly(_targetDate) : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: first,
      lastDate: DateTime(today.year + 10),
      helpText: 'Pilih tanggal target',
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final provider = context.read<GoalProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final name = _nameController.text.trim();
    final desc = _descController.text.trim();

    if (_isEditing) {
      await provider.updateGoal(widget.goal!.copyWith(
        name: name,
        description: desc,
        category: _category,
        priority: _priority,
        targetDate: _targetDate,
        progress: _progress.round(),
      ));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Target diperbarui')));
      if (mounted) Navigator.of(context).pop();
    } else {
      await provider.addGoal(SkillGoal(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        description: desc,
        category: _category,
        priority: _priority,
        targetDate: _targetDate,
        createdAt: DateTime.now(),
        progress: _progress.round(),
      ));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Target disimpan')));
      widget.onSaved?.call();
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 20),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      );

  Widget _buildForm() {
    final h = Responsive.horizontalPadding(context);
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(h, 4, h, 32),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _label('Nama skill'),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'Contoh: Belajar Flutter',
                prefixIcon: Icon(Icons.bolt_rounded),
              ),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return 'Nama skill wajib diisi';
                if (value.length < 3) return 'Minimal 3 karakter';
                return null;
              },
            ),
            _label('Deskripsi target'),
            TextFormField(
              controller: _descController,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Apa yang ingin kamu capai?',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Deskripsi target wajib diisi'
                  : null,
            ),
            _label('Kategori'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in GoalCategory.values)
                  ChoiceChip(
                    avatar: Icon(c.icon, size: 18, color: c.color),
                    label: Text(c.label),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            _label('Prioritas'),
            SegmentedButton<GoalPriority>(
              showSelectedIcon: false,
              segments: [
                for (final p in GoalPriority.values)
                  ButtonSegment(value: p, label: Text(p.label)),
              ],
              selected: {_priority},
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            _label('Tanggal target'),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.event_rounded),
                  suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                ),
                child: Text(Formatters.date(_targetDate)),
              ),
            ),
            _label('Progres saat ini: ${_progress.round()}%'),
            Slider(
              value: _progress,
              min: 0,
              max: 100,
              divisions: 20,
              label: '${_progress.round()}%',
              onChanged: (v) => setState(() => _progress = v),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: Icon(
                  _isEditing ? Icons.save_rounded : Icons.add_task_rounded),
              label: Text(_isEditing ? 'Simpan perubahan' : 'Simpan target'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isEditing) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Target')),
        body: _buildForm(),
      );
    }

    return Column(
      children: [
        GradientHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tambah Target',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tentukan skill baru yang ingin kamu kuasai.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        Expanded(child: _buildForm()),
      ],
    );
  }
}
